import {
  db,
  ref,
  set,
  update,
  remove,
  get,
  push,
  onValue,
  ROLE
} from "./firebase.js";

const state = {
  currentUser: null,
  profile: null,
  editingStockKey: "",
  users: {},
  stores: {},
  stock: {},
  transactions: {},
  payments: {},
  stockSearchMode: false,
  stockStatusFilter: getPersistedStockStatusFilter(),
  selectedStockKeys: []
};

const loginForm = document.getElementById("loginForm");
const loginError = document.getElementById("loginError");

const els = {
  loader: document.getElementById("globalLoader"),
  toastContainer: document.getElementById("toastContainer")
};

const SESSION_KEY = "sf-session";
const SESSION_TTL_MS = 1000 * 60 * 60 * 12;
const DEMO_USERS = {
  demo_admin: {
    name: "Demo Admin",
    email: "admin@demo.com",
    password: "admin123",
    role: ROLE.ADMIN,
    storeId: "",
    active: true
  },
  demo_manager: {
    name: "Demo Manager",
    email: "manager@demo.com",
    password: "manager123",
    role: ROLE.MANAGER,
    storeId: "",
    active: true
  },
  demo_store_user: {
    name: "Demo Store User",
    email: "store@demo.com",
    password: "store123",
    role: ROLE.STORE,
    storeId: "demo-store-1",
    active: true
  }
};

const page = window.location.pathname.includes("dashboard") ? "dashboard" : "login";

initTheme();
bindGlobalUi();

if (page === "login") {
  initLoginPage();
}

if (page === "dashboard") {
  initDashboardPage();
}

function initLoginPage() {
  ensureDemoUsers().catch(() => {});

  const session = getSession();
  if (session?.uid && !isSessionExpired(session)) {
    routeToDashboard();
    return;
  }

  loginForm?.addEventListener("submit", async event => {
    event.preventDefault();
    toggleLoader(true);
    hideInlineError();

    const email = loginForm.email.value.trim();
    const password = loginForm.password.value.trim();

    try {
      const profile = await loginWithDatabaseUser(email, password);
      if (!profile?.uid || !profile?.role) {
        throw new Error("Invalid email or password");
      }
      saveSession(profile.uid);
      notify("Login successful");
      routeToDashboard();
    } catch (error) {
      showInlineError(error.message || "Invalid email or password");
    } finally {
      toggleLoader(false);
    }
  });
}

function initDashboardPage() {
  const session = getSession();
  if (!session?.uid || isSessionExpired(session)) {
    clearSession();
    window.location.href = "index.html";
    return;
  }

  toggleLoader(true);

  loadUserProfile(session.uid)
    .then(profile => {
      if (!profile?.role) {
        throw new Error("User role unavailable");
      }
      if (profile.active === false) {
        throw new Error("User account is inactive");
      }
      if (profile.role === ROLE.STORE && !profile.storeId) {
        throw new Error("Store user is not mapped to any store. Contact admin.");
      }

      state.currentUser = { uid: session.uid, email: profile.email || "" };
      state.profile = { ...profile, uid: session.uid };

      bindDashboardUi();
      bindSessionKeepAlive();
      setRoleVisibility(state.profile.role);
      setWelcomeInfo();
      startRealtimeListeners();
      touchSession();
    })
    .catch(error => {
      clearSession();
      notify(error.message || "Failed to initialize dashboard", true);
      window.location.href = "index.html";
    })
    .finally(() => {
      toggleLoader(false);
    });
}

function bindDashboardUi() {
  document.getElementById("logoutBtn")?.addEventListener("click", async () => {
    clearSession();
    window.location.href = "index.html";
  });

  document.getElementById("menuToggle")?.addEventListener("click", () => {
    document.getElementById("sidebar")?.classList.toggle("open");
  });

  document.querySelectorAll(".nav-link").forEach(btn => {
    btn.addEventListener("click", () => {
      showSection(btn.dataset.section);
      document.querySelectorAll(".nav-link").forEach(link => link.classList.remove("active"));
      btn.classList.add("active");
      document.getElementById("sidebar")?.classList.remove("open");

      const stockSection = document.getElementById("stockSection");
      const stockSectionTitle = document.getElementById("stockSectionTitle");
      const searchOnly = btn.dataset.focus === "stock-search";
      if (btn.dataset.section === "stockSection") {
        state.stockSearchMode = searchOnly;
        stockSection?.classList.toggle("stock-search-only", searchOnly);
        if (stockSectionTitle) {
          stockSectionTitle.textContent = searchOnly ? "Stock Search" : "Stock Add";
        }
      } else {
        state.stockSearchMode = false;
        stockSection?.classList.remove("stock-search-only");
        if (stockSectionTitle) {
          stockSectionTitle.textContent = "Stock Add";
        }
      }

      if (searchOnly) {
        window.setTimeout(() => {
          document.getElementById("stockSkuFilter")?.focus();
        }, 0);
      }
    });
  });

  bindStoreForm();
  bindUserForm();
  bindStockForm();
  bindStockFilters();
  bindAssignmentForm();
  bindPaymentForm();
  bindTransactionsFilters();
  bindModals();
}

function bindStockFilters() {
  const filterIds = [
    "stockSkuFilter",
    "stockDateFilter",
    "stockBrandFilter",
    "stockModelFilter",
    "stockRamFilter",
    "stockColorFilter",
    "stockImeiFilter",
    "stockStoreFilter",
    "stockStatusFilter"
  ];

  filterIds.forEach(id => {
    document.getElementById(id)?.addEventListener("input", () => renderStockTable());
    document.getElementById(id)?.addEventListener("change", event => {
      if (id === "stockStatusFilter") {
        state.stockStatusFilter = event.target.value || "all";
        savePersistedStockStatusFilter(state.stockStatusFilter);
      }
      renderStockTable();
    });
  });

  const stockStatusFilter = document.getElementById("stockStatusFilter");
  if (stockStatusFilter) {
    stockStatusFilter.value = state.stockStatusFilter;
  }

  document.getElementById("stockImeiCameraBtn")?.addEventListener("click", () => startScanner("stockImeiFilter"));
}

function bindStoreForm() {
  document.getElementById("storeForm")?.addEventListener("submit", async event => {
    event.preventDefault();
    if (!hasRole(ROLE.ADMIN)) {
      return;
    }

    const storeId = document.getElementById("storeId").value;
    const name = document.getElementById("storeName").value.trim();
    const address = document.getElementById("storeAddress").value.trim();

    if (!name || !address) {
      notify("Store name and address are required", true);
      return;
    }

    const payload = {
      name,
      address,
      updatedAt: Date.now()
    };

    try {
      toggleLoader(true);
      if (storeId) {
        await update(ref(db, `stores/${storeId}`), payload);
        notify("Store updated");
      } else {
        const id = push(ref(db, "stores")).key;
        await set(ref(db, `stores/${id}`), {
          ...payload,
          createdAt: Date.now()
        });
        notify("Store created");
      }
      event.target.reset();
      document.getElementById("storeId").value = "";
    } catch (error) {
      notify(error.message, true);
    } finally {
      toggleLoader(false);
    }
  });
}

function bindUserForm() {
  const userRoleEl = document.getElementById("userRole");
  const userStoreIdEl = document.getElementById("userStoreId");
  const userStoreNameEl = document.getElementById("userStoreName");
  const userStoreAddressEl = document.getElementById("userStoreAddress");

  const syncUserStoreRequirement = () => {
    if (!userRoleEl || !userStoreIdEl) {
      return;
    }
    const isStoreRole = userRoleEl.value === ROLE.STORE;
    if (userStoreNameEl) {
      userStoreNameEl.required = isStoreRole;
    }
    if (userStoreAddressEl) {
      userStoreAddressEl.required = isStoreRole;
    }
    if (!isStoreRole) {
      userStoreIdEl.value = "";
      if (userStoreNameEl) {
        userStoreNameEl.value = "";
      }
      if (userStoreAddressEl) {
        userStoreAddressEl.value = "";
      }
    }
  };

  userRoleEl?.addEventListener("change", syncUserStoreRequirement);
  syncUserStoreRequirement();

  document.getElementById("userForm")?.addEventListener("submit", async event => {
    event.preventDefault();
    if (!hasRole(ROLE.ADMIN)) {
      return;
    }

    const uid = document.getElementById("userUid").value.trim();
    const name = document.getElementById("userName").value.trim();
    const email = document.getElementById("userEmail").value.trim();
    const password = document.getElementById("userPassword").value.trim();
    const role = userRoleEl?.value || "";
    const storeId = (userStoreIdEl?.value || "").trim();
    const storeName = (userStoreNameEl?.value || "").trim();
    const storeAddress = (userStoreAddressEl?.value || "").trim();

    if (!uid || !name || !email || !password || !role) {
      notify("UID, name, email, password and role are required", true);
      return;
    }

    if (role === ROLE.STORE && (!storeName || !storeAddress)) {
      notify("Store role requires store name and address", true);
      return;
    }

    let mappedStoreId = role === ROLE.STORE ? storeId : "";
    let shouldCreateStore = false;
    if (role === ROLE.STORE) {
      if (mappedStoreId && state.stores[mappedStoreId]) {
        shouldCreateStore = false;
      } else {
        shouldCreateStore = true;
        mappedStoreId = push(ref(db, "stores")).key;
      }
    }

    const payload = {
      name,
      email,
      password,
      role,
      storeId: role === ROLE.STORE ? mappedStoreId : "",
      updatedAt: Date.now()
    };

    try {
      toggleLoader(true);
      const existing = await get(ref(db, `users/${uid}`));
      if (!existing.exists()) {
        payload.createdAt = Date.now();
      }
      if (shouldCreateStore && mappedStoreId) {
        await set(ref(db, `stores/${mappedStoreId}`), {
          name: storeName,
          address: storeAddress,
          createdAt: Date.now(),
          updatedAt: Date.now()
        });
      } else if (role === ROLE.STORE && mappedStoreId && state.stores[mappedStoreId]) {
        await update(ref(db, `stores/${mappedStoreId}`), {
          name: storeName,
          address: storeAddress,
          updatedAt: Date.now()
        });
      }
      await update(ref(db, `users/${uid}`), payload);
      event.target.reset();
      syncUserStoreRequirement();
      notify("User role saved");
    } catch (error) {
      notify(error.message, true);
    } finally {
      toggleLoader(false);
    }
  });
}

function bindStockForm() {
  const stockForm = document.getElementById("stockForm");
  const skuInput = document.getElementById("skuInput");
  const ramStorageInput = document.getElementById("ramStorageValue");

  const applySkuAutofill = () => {
    if (!skuInput) {
      return;
    }
    const normalizedSku = normalizeSku(skuInput.value);
    skuInput.value = normalizedSku;
    const existingBySku = findLatestStockBySku(normalizedSku);
    if (existingBySku) {
      populateStockFormFromSku(existingBySku.stock);
    }
  };

  skuInput?.addEventListener("input", applySkuAutofill);
  skuInput?.addEventListener("change", applySkuAutofill);

  ramStorageInput?.addEventListener("blur", () => {
    const normalized = normalizeRamStorage(ramStorageInput.value);
    if (normalized) {
      ramStorageInput.value = normalized;
    }
  });

  stockForm?.addEventListener("submit", async event => {
    event.preventDefault();
    if (!hasRole(ROLE.ADMIN, ROLE.MANAGER)) {
      return;
    }

    const sku = normalizeSku(document.getElementById("skuInput")?.value || "");
    const productName = document.getElementById("productName").value.trim();
    const modelName = document.getElementById("modelName").value.trim();
    const ramStorageValue = normalizeRamStorage(document.getElementById("ramStorageValue").value.trim());
    const colorValue = document.getElementById("colorValue").value.trim();
    const imeiInput = document.getElementById("imeiInput").value.trim();
    const price = Number(document.getElementById("stockPrice").value || 0);
    const quantity = Number(document.getElementById("stockQuantity")?.value || 1);

    if (!sku || !productName || !modelName || !ramStorageValue || !colorValue || !price || quantity < 1) {
      notify("SKU, brand, model, RAM+Storage, color, price and valid quantity are required", true);
      return;
    }

    if (skuInput) {
      skuInput.value = sku;
    }
    if (ramStorageInput) {
      ramStorageInput.value = ramStorageValue;
    }

    try {
      toggleLoader(true);

      const imeiList = imeiInput ? [imeiInput] : [];
      const uniqueImeiList = Array.from(new Set(imeiList));

      const existingImeis = [];
      for (const imei of uniqueImeiList) {
        const existing = findStockByIdentifier(imei);
        if (existing && String(existing.stock?.imei || "") === imei) {
          existingImeis.push(imei);
        }
      }

      let acceptedImeis = uniqueImeiList;
      if (existingImeis.length > 0) {
        const proceed = window.confirm(`${existingImeis.length} IMEI(s) already exist and will be skipped. Continue?`);
        if (!proceed) {
          return;
        }
        const existingSet = new Set(existingImeis);
        acceptedImeis = uniqueImeiList.filter(imei => !existingSet.has(imei));
      }

      const similarCount = Object.values(state.stock).filter(item => {
        return (
          String(item.productName || "").toLowerCase() === productName.toLowerCase() &&
          String(item.modelName || "").toLowerCase() === modelName.toLowerCase() &&
          String(item.ramStorageValue || item.storageValue || "").toLowerCase() === ramStorageValue.toLowerCase() &&
          String(item.colorValue || "").toLowerCase() === colorValue.toLowerCase() &&
          Number(item.price || 0) === price &&
          item.status !== "deleted"
        );
      }).length;

      if (similarCount > 0) {
        const proceed = window.confirm(
          `${similarCount} similar stock item(s) already exist. Continue adding new stock?`
        );
        if (!proceed) {
          return;
        }
      }

      const itemsToCreate = [];
      const resolvedQuantity = Math.max(quantity, acceptedImeis.length || quantity);

      for (let index = 0; index < resolvedQuantity; index += 1) {
        const stockNodeKey = push(ref(db, "stock")).key;
        const currentImei = acceptedImeis[index] || "";
        itemsToCreate.push({
          stockId: stockNodeKey,
          sku,
          productName,
          modelName,
          ramStorageValue,
          colorValue,
          imei: currentImei,
          price,
          status: "in_main",
          assignedStoreId: "",
          createdAt: Date.now(),
          createdBy: state.currentUser.uid
        });
      }

      await Promise.all(
        itemsToCreate.map(item => set(ref(db, `stock/${item.stockId}`), item))
      );

      stockForm.reset();
      const quantityInput = document.getElementById("stockQuantity");
      if (quantityInput) {
        quantityInput.value = "1";
      }
      updateSkuSuggestions();
      notify(`${itemsToCreate.length} stock item(s) added`);
    } catch (error) {
      notify(error.message, true);
    } finally {
      toggleLoader(false);
    }
  });

  document.getElementById("imeiCameraBtn")?.addEventListener("click", () => startScanner("imeiInput"));
  document.getElementById("stopScanBtn")?.addEventListener("click", () => stopScanner());
  document.getElementById("closeScannerModal")?.addEventListener("click", () => stopScanner());
  document.getElementById("editImeiCameraBtn")?.addEventListener("click", () => startScanner("editImei"));
  document.getElementById("bulkDeleteStockBtn")?.addEventListener("click", onBulkDeleteStock);

  updateSkuSuggestions();
}

let qrScanner = null;
let scannerTargetInputId = "imeiInput";
let scannerProcessing = false;
let scannerInlineBatchTotal = 0;

function isInlineImeiTarget(targetInputId) {
  return String(targetInputId || "").startsWith("inlineImei-");
}

function getInlineStockKeyFromTarget(targetInputId) {
  return String(targetInputId || "").replace("inlineImei-", "");
}

function getStockListVisibleEntries() {
  const role = state.profile?.role;
  return Object.entries(state.stock)
    .map(([key, item]) => ({ key, item }))
    .filter(({ item }) => {
      if (item.status === "deleted") {
        return false;
      }
      if (role !== ROLE.STORE) {
        return true;
      }
      return item.assignedStoreId === state.profile?.storeId;
    })
    .sort((a, b) => (b.item.createdAt || 0) - (a.item.createdAt || 0));
}

function getPendingInlineImeiTargetInputIds() {
  return getStockListVisibleEntries()
    .filter(({ item }) => !String(item.imei || "").trim())
    .map(({ key }) => `inlineImei-${key}`);
}

function getNextPendingInlineImeiTarget(currentTargetInputId) {
  const pendingTargets = getPendingInlineImeiTargetInputIds();
  if (!pendingTargets.length) {
    return "";
  }

  const currentIndex = pendingTargets.indexOf(currentTargetInputId);
  if (currentIndex === -1) {
    return pendingTargets[0];
  }

  return pendingTargets[currentIndex + 1] || "";
}

async function saveInlineScannedImei(stockKey, imeiValue) {
  const stock = state.stock[stockKey];
  if (!stock) {
    return { ok: false, message: "Stock not found" };
  }

  if (String(stock.imei || "").trim()) {
    return { ok: false, message: "IMEI is already set for this stock" };
  }

  const normalizedImei = String(imeiValue || "").trim();
  if (!normalizedImei) {
    return { ok: false, message: "Scanned IMEI is empty" };
  }

  const duplicate = Object.entries(state.stock).find(([key, item]) => {
    if (key === stockKey) {
      return false;
    }
    return String(item.imei || "").trim() === normalizedImei;
  });

  if (duplicate) {
    return { ok: false, message: "This IMEI already exists in stock" };
  }

  await update(ref(db, `stock/${stockKey}`), {
    imei: normalizedImei,
    updatedAt: Date.now()
  });

  if (state.stock[stockKey]) {
    state.stock[stockKey].imei = normalizedImei;
    state.stock[stockKey].updatedAt = Date.now();
  }

  return { ok: true };
}

async function startScanner(targetInputId = "imeiInput") {
  if (!window.Html5Qrcode) {
    notify("Barcode scanner library unavailable", true);
    return;
  }

  let resolvedTargetInputId = targetInputId;
  if (isInlineImeiTarget(targetInputId)) {
    const pendingTargets = getPendingInlineImeiTargetInputIds();
    if (!pendingTargets.length) {
      notify("No pending IMEI entries in stock list", true);
      return;
    }
    scannerInlineBatchTotal = pendingTargets.length;
    if (!pendingTargets.includes(targetInputId)) {
      resolvedTargetInputId = pendingTargets[0];
    }
  } else {
    scannerInlineBatchTotal = 0;
  }

  scannerTargetInputId = resolvedTargetInputId;

  if (qrScanner) {
    return;
  }

  const scannerModal = document.getElementById("scannerModal");
  scannerModal?.classList.remove("hidden");
  renderScannerResult("", null, getScannerTargetProductInfo(scannerTargetInputId));

  try {
    qrScanner = new window.Html5Qrcode("reader");
    await qrScanner.start(
      { facingMode: "environment" },
      { fps: 4, qrbox: { width: 260, height: 120 } },
      async decodedText => {
        if (scannerProcessing) {
          return;
        }
        scannerProcessing = true;

        const scannedText = String(decodedText || "").trim();
        const currentTargetInputId = scannerTargetInputId;

        try {
          const imeiInput = document.getElementById(currentTargetInputId);
          if (imeiInput) {
            imeiInput.value = scannedText;
            if (currentTargetInputId === "stockImeiFilter") {
              imeiInput.dispatchEvent(new Event("input", { bubbles: true }));
            }
          }
          flashScanTick(currentTargetInputId);
          renderScannerResult(
            scannedText,
            findStockByIdentifier(scannedText),
            getScannerTargetProductInfo(currentTargetInputId)
          );

          if (isInlineImeiTarget(currentTargetInputId)) {
            const stockKey = getInlineStockKeyFromTarget(currentTargetInputId);
            const saveResult = await saveInlineScannedImei(stockKey, scannedText);
            if (!saveResult.ok) {
              notify(saveResult.message, true);
              return;
            }

            notify("IMEI saved");
            await flashScannerModalTick();

            const nextTargetInputId = getNextPendingInlineImeiTarget(currentTargetInputId);
            if (nextTargetInputId) {
              scannerTargetInputId = nextTargetInputId;
              renderScannerResult("", null, getScannerTargetProductInfo(nextTargetInputId));
              notify("Ready for next missing IMEI");
              return;
            }

            notify("All pending IMEI entries completed");
            await stopScanner();
            return;
          }

          notify("Barcode scanned successfully");
          await flashScannerModalTick();
          await stopScanner();
        } finally {
          scannerProcessing = false;
        }
      },
      () => {}
    );
  } catch (error) {
    qrScanner = null;
    scannerProcessing = false;
    scannerModal?.classList.add("hidden");
    notify("Camera permission denied or unavailable", true);
  }
}

async function stopScanner(keepModalOpen = false) {
  const scannerModal = document.getElementById("scannerModal");
  const modalTick = document.getElementById("scannerSuccessTick");
  if (qrScanner) {
    try {
      await qrScanner.stop();
      await qrScanner.clear();
    } catch (error) {
      console.warn(error);
    }
    qrScanner = null;
    scannerProcessing = false;
  }
  if (!keepModalOpen) {
    scannerModal?.classList.add("hidden");
    renderScannerResult("", null, null);
    modalTick?.classList.add("hidden");
    scannerInlineBatchTotal = 0;
  }
}

function flashScanTick(targetInputId) {
  const inlineTickEl = document.querySelector(`[data-scan-tick-for="${targetInputId}"]`);
  const tickId = targetInputId === "editImei"
    ? "editScanTick"
    : targetInputId === "stockImeiFilter"
      ? "stockImeiScanTick"
      : "addScanTick";
  const tickEl = inlineTickEl || document.getElementById(tickId);
  if (!tickEl) {
    return;
  }

  tickEl.classList.remove("hidden");
  window.setTimeout(() => {
    tickEl.classList.add("hidden");
  }, 1600);
}

async function flashScannerModalTick() {
  const tickEl = document.getElementById("scannerSuccessTick");
  if (!tickEl) {
    return;
  }

  tickEl.classList.remove("hidden");
  await new Promise(resolve => {
    window.setTimeout(() => {
      tickEl.classList.add("hidden");
      resolve();
    }, 700);
  });
}

function getScannerTargetProductInfo(targetInputId) {
  if (targetInputId === "stockImeiFilter") {
    return {
      mode: "search",
      sku: "-",
      brand: "Stock Search",
      model: "IMEI Search",
      ramStorage: "-",
      color: "-",
      progressText: ""
    };
  }

  if (targetInputId.startsWith("inlineImei-")) {
    const stockKey = targetInputId.replace("inlineImei-", "");
    const stock = state.stock[stockKey] || {};
    const pending = getPendingInlineImeiTargetInputIds().length;
    const total = scannerInlineBatchTotal || pending;
    const completed = Math.max(0, total - pending);
    return {
      mode: "list",
      sku: stock.sku || stock.stockId || stockKey,
      brand: stock.productName || "-",
      model: stock.modelName || "-",
      ramStorage: stock.ramStorageValue || stock.storageValue || "-",
      color: stock.colorValue || "-",
      progressText: total > 0 ? `${completed} of ${total} completed` : ""
    };
  }

  const isEdit = targetInputId === "editImei";
  const sku = document.getElementById(isEdit ? "editSku" : "skuInput")?.value?.trim() || "-";
  const brand = document.getElementById(isEdit ? "editBrand" : "productName")?.value?.trim() || "-";
  const model = document.getElementById(isEdit ? "editModel" : "modelName")?.value?.trim() || "-";
  const ramStorage = document.getElementById(isEdit ? "editRamStorage" : "ramStorageValue")?.value?.trim() || "-";
  const color = document.getElementById(isEdit ? "editColor" : "colorValue")?.value?.trim() || "-";

  return {
    mode: isEdit ? "edit" : "add",
    sku,
    brand,
    model,
    ramStorage,
    color
  };
}

function renderScannerResult(scannedText, match, targetInfo = null) {
  const holder = document.getElementById("scannerResult");
  if (!holder) {
    return;
  }

  const targetBlock = targetInfo
    ? targetInfo.mode === "search"
      ? `<strong>Mapping To:</strong> Stock Search<br/><strong>Search Field:</strong> IMEI<br/>`
      : `<strong>Mapping To:</strong> ${targetInfo.mode === "edit" ? "Edit Stock" : targetInfo.mode === "list" ? "Stock List" : "Add Stock"}<br/>`
      + `<strong>Target SKU:</strong> ${escapeHtml(targetInfo.sku)}<br/>`
      + `<strong>Target Product:</strong> ${escapeHtml(targetInfo.brand)} / ${escapeHtml(targetInfo.model)}<br/>`
      + `<strong>Target RAM+Storage:</strong> ${escapeHtml(targetInfo.ramStorage)}<br/>`
      + `<strong>Target Color:</strong> ${escapeHtml(targetInfo.color)}<br/>`
      + (targetInfo.mode === "list" && targetInfo.progressText
        ? `<strong>Batch Progress:</strong> ${escapeHtml(targetInfo.progressText)}<br/>`
        : "")
    : "";

  if (!scannedText) {
    holder.classList.add("muted");
    holder.innerHTML = `${targetBlock}Scan a barcode to preview matched stock details.`;
    return;
  }

  const stock = match?.stock;
  if (!stock) {
    holder.classList.remove("muted");
    holder.innerHTML = `${targetBlock}<strong>Scanned:</strong> ${escapeHtml(scannedText)}<br/><strong>Match:</strong> No matching stock found.`;
    return;
  }

  holder.classList.remove("muted");
  holder.innerHTML = `${targetBlock}<strong>Scanned:</strong> ${escapeHtml(scannedText)}<br/>`
    + `<strong>SKU:</strong> ${escapeHtml(stock.sku || stock.stockId || match.stockKey)}<br/>`
    + `<strong>Brand/Model:</strong> ${escapeHtml(stock.productName || "-")} / ${escapeHtml(stock.modelName || "-")}<br/>`
    + `<strong>RAM+Storage:</strong> ${escapeHtml(stock.ramStorageValue || stock.storageValue || "-")}<br/>`
    + `<strong>Color:</strong> ${escapeHtml(stock.colorValue || "-")}<br/>`
    + `<strong>IMEI:</strong> ${escapeHtml(stock.imei || "-")}<br/>`
    + `<strong>Status:</strong> ${escapeHtml(stock.status || "-")}`;
}

function bindAssignmentForm() {
  const assignStockIdEl = document.getElementById("assignStockId");
  const assignProductEl = document.getElementById("assignProduct");
  const assignStoreEl = document.getElementById("assignStore");
  const assignmentActionEl = document.getElementById("assignmentAction");
  const assignQuantityEl = document.getElementById("assignQuantity");

  [assignStockIdEl, assignProductEl, assignStoreEl, assignmentActionEl, assignQuantityEl]
    .filter(Boolean)
    .forEach(el => {
      el.addEventListener("input", updateAssignmentAvailability);
      el.addEventListener("change", updateAssignmentAvailability);
    });

  document.getElementById("assignmentForm")?.addEventListener("submit", async event => {
    event.preventDefault();
    if (!hasRole(ROLE.ADMIN, ROLE.MANAGER)) {
      return;
    }

    const identifier = document.getElementById("assignStockId").value.trim();
    const productFilter = document.getElementById("assignProduct").value.trim();
    const quantity = Number(document.getElementById("assignQuantity")?.value || 1);
    const storeId = document.getElementById("assignStore").value;
    const action = document.getElementById("assignmentAction").value;

    if (!action) {
      notify("Action is required", true);
      return;
    }

    if (quantity < 1 || !Number.isFinite(quantity)) {
      notify("Enter a valid quantity", true);
      return;
    }

    if (!identifier && !productFilter) {
      notify("Provide SKU/IMEI for single item or Product for bulk quantity transfer", true);
      return;
    }

    try {
      toggleLoader(true);
      const targetUnits = [];
      if (identifier) {
        const match = findStockByIdentifier(identifier);
        if (!match) {
          notify("Stock not found", true);
          return;
        }
        targetUnits.push(match);
      } else {
        targetUnits.push(...getAssignableStockUnits({ action, storeId, productFilter, quantity }));
      }

      if (!targetUnits.length) {
        notify("No eligible stock units found for this action", true);
        return;
      }

      if (!identifier && targetUnits.length < quantity) {
        notify(`Only ${targetUnits.length} unit(s) available for this transfer`, true);
      }

      if (action !== "return" && !storeId) {
        notify("Select a target store", true);
        return;
      }

      for (const unit of targetUnits) {
        const { stockKey, stock } = unit;
        const stockRef = ref(db, `stock/${stockKey}`);
        const now = Date.now();

        if (action === "return") {
          await update(stockRef, {
            assignedStoreId: "",
            status: "in_main",
            updatedAt: now
          });

          await createTransaction({
            type: "return",
            stockId: stock.stockId || stockKey,
            sku: stock.sku || stock.stockId || stockKey,
            imei: stock.imei || "",
            productName: buildProductDisplayName(stock),
            amount: stock.price,
            paidAmount: 0,
            dueAmount: 0,
            paymentStatus: "paid",
            storeId: stock.assignedStoreId || "main",
            fromStoreId: stock.assignedStoreId || "",
            toStoreId: "main"
          });
        } else {
          const previousStoreId = stock.assignedStoreId || "main";
          await update(stockRef, {
            assignedStoreId: storeId,
            status: "assigned",
            updatedAt: now
          });

          await createTransaction({
            type: action,
            stockId: stock.stockId || stockKey,
            sku: stock.sku || stock.stockId || stockKey,
            imei: stock.imei || "",
            productName: buildProductDisplayName(stock),
            amount: stock.price,
            paidAmount: 0,
            dueAmount: stock.price,
            paymentStatus: "unpaid",
            storeId,
            fromStoreId: previousStoreId,
            toStoreId: storeId
          });
        }
      }

      notify(`${targetUnits.length} unit(s) processed for ${action}`);
      event.target.reset();
      const qtyInput = document.getElementById("assignQuantity");
      if (qtyInput) {
        qtyInput.value = "1";
      }
      updateAssignmentAvailability();
    } catch (error) {
      notify(error.message, true);
    } finally {
      toggleLoader(false);
    }
  });

  updateAssignmentAvailability();
}

function bindPaymentForm() {
  document.getElementById("paymentForm")?.addEventListener("submit", async event => {
    event.preventDefault();
    if (!hasRole(ROLE.ADMIN)) {
      return;
    }

    const transactionId = document.getElementById("paymentTransaction").value.trim();
    const amount = Number(document.getElementById("paymentAmount").value || 0);

    if (!transactionId || amount <= 0) {
      notify("Transaction ID and valid amount are required", true);
      return;
    }

    try {
      toggleLoader(true);
      const txRef = ref(db, `transactions/${transactionId}`);
      const txSnap = await get(txRef);

      if (!txSnap.exists()) {
        notify("Transaction not found", true);
        return;
      }

      const tx = txSnap.val();
      const newPaid = Number(tx.paidAmount || 0) + amount;
      const dueAmount = Math.max(0, Number(tx.amount || 0) - newPaid);
      const paymentStatus = dueAmount === 0 ? "paid" : "partial";

      await update(txRef, {
        paidAmount: newPaid,
        dueAmount,
        paymentStatus,
        updatedAt: Date.now()
      });

      const payId = push(ref(db, "payments")).key;
      await set(ref(db, `payments/${payId}`), {
        transactionId,
        storeId: tx.storeId,
        amount,
        method: "manual",
        createdAt: Date.now(),
        createdBy: state.currentUser.uid
      });

      event.target.reset();
      notify("Payment recorded");
    } catch (error) {
      notify(error.message, true);
    } finally {
      toggleLoader(false);
    }
  });
}

function bindTransactionsFilters() {
  document.getElementById("searchInput")?.addEventListener("input", renderTransactionsTable);
  document.getElementById("dateFilter")?.addEventListener("change", renderTransactionsTable);
  document.getElementById("storeFilter")?.addEventListener("change", renderTransactionsTable);
  document.getElementById("exportCsvBtn")?.addEventListener("click", exportTransactionsCsv);
}

function bindModals() {
  document.getElementById("pendingBalanceCard")?.addEventListener("click", () => {
    renderPendingDuesModal();
    document.getElementById("dueModal")?.classList.remove("hidden");
  });

  document.getElementById("closeDueModal")?.addEventListener("click", () => {
    document.getElementById("dueModal")?.classList.add("hidden");
  });

  document.getElementById("closeStockEditModal")?.addEventListener("click", closeStockEditModal);
  document.getElementById("cancelStockEditModal")?.addEventListener("click", closeStockEditModal);
  document.getElementById("stockEditForm")?.addEventListener("submit", onSubmitStockEditModal);
}

function setRoleVisibility(role) {
  const adminOnly = Array.from(document.querySelectorAll(".admin-only"));
  const nonAdminOnly = Array.from(document.querySelectorAll(".non-admin-only"));
  const managerOnly = Array.from(document.querySelectorAll(".manager-only"));
  const privilegedOnly = Array.from(document.querySelectorAll(".privileged-only"));
  const storeOnly = Array.from(document.querySelectorAll(".store-only"));

  adminOnly.forEach(el => {
    if (role !== ROLE.ADMIN) {
      el.classList.add("hidden");
    }
  });

  nonAdminOnly.forEach(el => {
    if (role === ROLE.ADMIN) {
      el.classList.add("hidden");
    }
  });

  managerOnly.forEach(el => {
    if (role !== ROLE.MANAGER && role !== ROLE.ADMIN) {
      el.classList.add("hidden");
    }
  });

  privilegedOnly.forEach(el => {
    if (role !== ROLE.ADMIN && role !== ROLE.MANAGER) {
      el.classList.add("hidden");
    }
  });

  storeOnly.forEach(el => {
    if (role !== ROLE.STORE) {
      el.classList.add("hidden");
    }
  });

  document.getElementById("userRoleLabel").textContent = role.toUpperCase();
}

function setWelcomeInfo() {
  const displayName = state.profile?.name || state.currentUser?.email || "User";
  document.getElementById("welcomeTitle").textContent = `Welcome, ${displayName}`;
  const subtitleEl = document.getElementById("welcomeSubtitle");
  if (!subtitleEl) {
    return;
  }

  const roleText = `Role: ${escapeHtml(state.profile.role || "")}`;
  if (state.profile.role === ROLE.ADMIN) {
    subtitleEl.textContent = roleText;
    return;
  }

  subtitleEl.innerHTML = `${roleText} <span class="owner-contact-tag">Contact Owner: Ayush Jindal | <a class="owner-contact-link" href="tel:8439588304">8439588304</a></span>`;
}

function showSection(sectionId) {
  document.querySelectorAll(".content-section").forEach(section => {
    section.classList.remove("active");
  });
  document.getElementById(sectionId)?.classList.add("active");
}

function startRealtimeListeners() {
  onValue(ref(db, "users"), snap => {
    state.users = snap.val() || {};
    renderUsersTable();
  });

  onValue(ref(db, "stores"), snap => {
    state.stores = snap.val() || {};
    renderStoresTable();
    updateStoreOptions();
  });

  onValue(ref(db, "stock"), snap => {
    state.stock = snap.val() || {};
    updateSkuSuggestions();
    renderStockTable();
    updateSummaryCards();
    updateAssignmentAvailability();
  });

  onValue(ref(db, "transactions"), snap => {
    state.transactions = snap.val() || {};
    renderTransactionsTable();
    updateSummaryCards();
  });

  onValue(ref(db, "payments"), snap => {
    state.payments = snap.val() || {};
    renderPaymentsTable();
  });
}

function renderUsersTable() {
  const tbody = document.querySelector("#usersTable tbody");
  if (!tbody) {
    return;
  }

  const currentUid = state.currentUser?.uid || "";
  const rows = Object.entries(state.users)
    .map(([uid, user]) => {
      const canManage = uid !== currentUid;
      const editBtn = `<button class="btn btn-secondary" data-action="edit-user" data-uid="${uid}">Edit</button>`;
      const deleteBtn = canManage
        ? `<button class="btn btn-ghost" data-action="delete-user" data-uid="${uid}" data-email="${escapeHtml(user.email || "")}">Delete</button>`
        : "-";
      const statusText = user.active === false ? "Inactive" : "Active";
      const mappedStoreName = user.storeId
        ? state.stores[user.storeId]?.name || `Unknown (${user.storeId})`
        : "-";

      return `<tr>
        <td>${escapeHtml(uid)}</td>
        <td>${escapeHtml(user.name || "-")}</td>
        <td>${escapeHtml(user.email || "-")}</td>
        <td>${escapeHtml(user.role || "-")}</td>
        <td>${escapeHtml(mappedStoreName)}</td>
        <td>${statusText}</td>
        <td>${editBtn} ${deleteBtn}</td>
      </tr>`;
    })
    .join("");

  tbody.innerHTML = rows || "<tr><td colspan=\"7\">No user roles found</td></tr>";

  tbody.querySelectorAll("button[data-action='edit-user']").forEach(button => {
    button.addEventListener("click", () => {
      const uid = button.dataset.uid;
      const user = state.users[uid];
      if (!user) {
        return;
      }
      document.getElementById("userUid").value = uid;
      document.getElementById("userName").value = user.name || "";
      document.getElementById("userEmail").value = user.email || "";
      document.getElementById("userPassword").value = user.password || "";
      document.getElementById("userRole").value = user.role || ROLE.STORE;
      document.getElementById("userStoreId").value = user.storeId || "";
      if (user.storeId && state.stores[user.storeId]) {
        document.getElementById("userStoreName").value = state.stores[user.storeId].name || "";
        document.getElementById("userStoreAddress").value = state.stores[user.storeId].address || "";
      } else {
        document.getElementById("userStoreName").value = "";
        document.getElementById("userStoreAddress").value = "";
      }
      document.getElementById("userRole")?.dispatchEvent(new Event("change"));
    });
  });

  tbody.querySelectorAll("button[data-action='delete-user']").forEach(button => {
    button.addEventListener("click", async () => {
      const uid = button.dataset.uid;
      const email = button.dataset.email || "this user";
      const confirmText = `Delete ${email} permanently from users table?`;
      if (!window.confirm(confirmText)) {
        return;
      }

      try {
        toggleLoader(true);
        await remove(ref(db, `users/${uid}`));
        notify("User deleted successfully");
      } catch (error) {
        notify(error.message || "Failed to delete user", true);
      } finally {
        toggleLoader(false);
      }
    });
  });
}

function renderStoresTable() {
  const tbody = document.querySelector("#storesTable tbody");
  if (!tbody) {
    return;
  }

  const rows = Object.entries(state.stores).map(([id, store]) => {
    const editAction = `<button class="btn btn-secondary" data-action="edit" data-id="${id}">Edit</button>`;
    const deleteAction = `<button class="btn btn-ghost" data-action="delete" data-id="${id}">Delete</button>`;
    return `<tr><td>${escapeHtml(store.name || "-")}</td><td>${escapeHtml(store.address || "-")}</td><td>${editAction} ${deleteAction}</td></tr>`;
  });

  tbody.innerHTML = rows.join("") || "<tr><td colspan=\"3\">No stores found</td></tr>";

  tbody.querySelectorAll("button[data-action='edit']").forEach(button => {
    button.addEventListener("click", () => {
      const id = button.dataset.id;
      const store = state.stores[id];
      document.getElementById("storeId").value = id;
      document.getElementById("storeName").value = store.name || "";
      document.getElementById("storeAddress").value = store.address || "";
    });
  });

  tbody.querySelectorAll("button[data-action='delete']").forEach(button => {
    button.addEventListener("click", async () => {
      if (!hasRole(ROLE.ADMIN)) {
        return;
      }

      const id = button.dataset.id;
      if (!window.confirm("Delete this store?")) {
        return;
      }

      try {
        await remove(ref(db, `stores/${id}`));
        notify("Store deleted");
      } catch (error) {
        notify(error.message, true);
      }
    });
  });
}

function renderStockTable() {
  const tbody = document.querySelector("#stockTable tbody");
  if (!tbody) {
    return;
  }

  const role = state.profile.role;
  const filters = getStockTableFilters();

  const existingKeySet = new Set(Object.keys(state.stock));
  state.selectedStockKeys = state.selectedStockKeys.filter(key => existingKeySet.has(key));

  const rows = Object.entries(state.stock)
    .map(([key, item]) => ({ key, item }))
    .filter(({ item }) => {
      const effectiveStatus = getEffectiveStockStatus(item);
      if (effectiveStatus === "deleted") {
        return false;
      }
      if (filters.sku && !String(item.sku || item.stockId || "").toLowerCase().includes(filters.sku)) {
        return false;
      }
      const stockManagedAt = item.updatedAt || item.soldAt || item.createdAt || 0;
      if (filters.date && toDateInput(stockManagedAt) !== filters.date) {
        return false;
      }
      if (filters.brand && !String(item.productName || "").toLowerCase().includes(filters.brand)) {
        return false;
      }
      if (filters.model && !String(item.modelName || "").toLowerCase().includes(filters.model)) {
        return false;
      }
      if (filters.ram && !String(item.ramStorageValue || item.storageValue || "").toLowerCase().includes(filters.ram)) {
        return false;
      }
      if (filters.color && !String(item.colorValue || "").toLowerCase().includes(filters.color)) {
        return false;
      }
      if (filters.imei && !String(item.imei || "").toLowerCase().includes(filters.imei)) {
        return false;
      }
      const storeLabel = item.assignedStoreId ? state.stores[item.assignedStoreId]?.name || "Unknown" : "Main Store";
      if (filters.store && !String(storeLabel).toLowerCase().includes(filters.store) && !String(item.assignedStoreId || "").toLowerCase().includes(filters.store)) {
        return false;
      }
      const selectedFilter = filters.status || "all";
      if (selectedFilter !== "all" && effectiveStatus !== selectedFilter) {
        return false;
      }
      if (role !== ROLE.STORE) {
        return true;
      }
      return item.assignedStoreId === state.profile.storeId;
    })
    .sort((a, b) => (b.item.createdAt || 0) - (a.item.createdAt || 0))
    .map(({ key, item }) => {
      const effectiveStatus = getEffectiveStockStatus(item);
      const unitSku = item.sku || item.stockId || key;
      const stockManagedAt = item.updatedAt || item.soldAt || item.createdAt || 0;
      const stockDateLabel = formatDateOnly(stockManagedAt);
      const storeName = item.assignedStoreId ? state.stores[item.assignedStoreId]?.name || "Unknown" : "Main Store";
      const stockLocationLabel = effectiveStatus === "assigned" ? "Assigned" : "Main";
      const isSold = effectiveStatus === "sold";
      const stockSaleBadge = isSold
        ? `<span class="stock-status-pill stock-status-sale">Sold</span>`
        : "";
      const inlineColorInputId = `inlineColor-${key}`;
      const canInlineUpdateColor = hasRole(ROLE.ADMIN, ROLE.MANAGER);
      const colorCellContent = canInlineUpdateColor
        ? `<div class="inline-color-entry">`
          + `<input id="${inlineColorInputId}" data-action="inline-color-input" data-id="${key}" value="${escapeHtml(item.colorValue || "")}" placeholder="Color" />`
          + `<button class="btn btn-icon table-action-icon btn-secondary" type="button" data-action="inline-save-color" data-id="${key}" data-target="${inlineColorInputId}" aria-label="Save color" title="Save color">`
          + `<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">`
          + `<path d="M5 12l4 4L19 6"></path>`
          + `</svg>`
          + `</button>`
          + `</div>`
        : escapeHtml(item.colorValue || "-");
      const inlineImeiInputId = `inlineImei-${key}`;
      const canInlineUpdateImei = hasRole(ROLE.ADMIN, ROLE.MANAGER) && !String(item.imei || "").trim();
      const imeiCellContent = canInlineUpdateImei
        ? `<div class="inline-imei-entry">`
          + `<div class="imei-input-wrap">`
          + `<input id="${inlineImeiInputId}" data-action="inline-imei-input" data-id="${key}" placeholder="Enter IMEI" />`
          + `<button class="imei-camera-btn" type="button" data-action="inline-scan-imei" data-id="${key}" data-target="${inlineImeiInputId}" aria-label="Scan IMEI" title="Scan IMEI">`
          + `<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">`
          + `<path d="M4 7h3l1.5-2h7L17 7h3a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2z"></path>`
          + `<circle cx="12" cy="13" r="4"></circle>`
          + `</svg>`
          + `</button>`
          + `<span class="scan-tick inline-scan-tick hidden" data-scan-tick-for="${inlineImeiInputId}" aria-hidden="true">✓</span>`
          + `</div>`
          + `<button class="btn btn-icon table-action-icon btn-secondary" type="button" data-action="inline-save-imei" data-id="${key}" data-target="${inlineImeiInputId}" aria-label="Save IMEI" title="Save IMEI">`
          + `<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">`
          + `<path d="M5 12l4 4L19 6"></path>`
          + `</svg>`
          + `</button>`
          + `</div>`
        : escapeHtml(item.imei || "-");
      const canDeleteNow = !hasSoldHistoryForStock(key) && getStockTransactions(key).length === 0 && effectiveStatus !== "assigned" && effectiveStatus !== "sold";
      const selected = state.selectedStockKeys.includes(key) ? "checked" : "";
      const selectCell = hasRole(ROLE.ADMIN, ROLE.MANAGER)
        ? `<td class="privileged-only"><input data-action="select-stock" data-id="${key}" type="checkbox" ${selected} ${canDeleteNow ? "" : "disabled"} /></td>`
        : "";
      const actions = hasRole(ROLE.ADMIN, ROLE.MANAGER)
        ? `<div class="stock-row-actions">`
          + `<button class="btn btn-icon table-action-icon btn-secondary" data-action="edit-stock" data-id="${key}" aria-label="Edit stock" title="Edit stock">`
          + `<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">`
          + `<path d="M3 17.25V21h3.75L19.81 7.94l-3.75-3.75L3 17.25z"></path>`
          + `<path d="M14.06 4.19l3.75 3.75"></path>`
          + `</svg>`
          + `</button>`
          + (isSold ? "" : `<button class="btn btn-icon table-action-icon btn-secondary" data-action="sell-stock" data-id="${key}" aria-label="Mark sold" title="Mark sold">`
          + `<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">`
          + `<circle cx="12" cy="12" r="9"></circle>`
          + `<path d="M8 12l2.5 2.5L16 9"></path>`
          + `</svg>`
          + `</button>`)
          + `<button class="btn btn-icon table-action-icon btn-ghost" data-action="delete-stock" data-id="${key}" aria-label="Delete stock" title="Delete stock">`
          + `<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">`
          + `<path d="M3 6h18"></path>`
          + `<path d="M8 6V4h8v2"></path>`
          + `<path d="M19 6l-1 14H6L5 6"></path>`
          + `<path d="M10 11v6"></path>`
          + `<path d="M14 11v6"></path>`
          + `</svg>`
          + `</button>`
          + `</div>`
        : "-";
      const soldRowClass = isSold ? "stock-row-sold" : "";
      return `<tr class="${soldRowClass}">
        ${selectCell}
        <td>${escapeHtml(unitSku)}</td>
        <td>${escapeHtml(stockDateLabel)}</td>
        <td>${escapeHtml(item.productName || "-")}</td>
        <td>${escapeHtml(item.modelName || "-")}</td>
        <td>${escapeHtml(item.ramStorageValue || item.storageValue || "-")}</td>
        <td>${colorCellContent}</td>
        <td>${imeiCellContent}</td>
        <td>${escapeHtml(storeName)}</td>
        <td>${formatCurrency(item.price)}</td>
        <td>
          <span class="stock-status-pill stock-status-location">${escapeHtml(stockLocationLabel)}</span>
          ${stockSaleBadge}
        </td>
        <td class="privileged-only">${actions}</td>
      </tr>`;
    });

  const stockTableColspan = hasRole(ROLE.ADMIN, ROLE.MANAGER) ? 12 : 10;
  tbody.innerHTML = rows.join("") || `<tr><td colspan="${stockTableColspan}">No stock records found</td></tr>`;

  const selectionInputs = Array.from(tbody.querySelectorAll("input[data-action='select-stock']:not(:disabled)"));
  const selectedCount = selectionInputs.filter(input => input.checked).length;
  const stockSelectAll = document.getElementById("stockSelectAll");
  if (stockSelectAll) {
    stockSelectAll.checked = selectionInputs.length > 0 && selectedCount === selectionInputs.length;
    stockSelectAll.indeterminate = selectedCount > 0 && selectedCount < selectionInputs.length;
    stockSelectAll.onchange = () => {
      const checked = Boolean(stockSelectAll.checked);
      selectionInputs.forEach(input => {
        input.checked = checked;
        const key = input.dataset.id;
        if (!key) {
          return;
        }
        if (checked) {
          if (!state.selectedStockKeys.includes(key)) {
            state.selectedStockKeys.push(key);
          }
        } else {
          state.selectedStockKeys = state.selectedStockKeys.filter(item => item !== key);
        }
      });
    };
  }

  tbody.querySelectorAll("input[data-action='select-stock']").forEach(input => {
    input.addEventListener("change", () => {
      const key = input.dataset.id;
      if (!key) {
        return;
      }
      if (input.checked) {
        if (!state.selectedStockKeys.includes(key)) {
          state.selectedStockKeys.push(key);
        }
      } else {
        state.selectedStockKeys = state.selectedStockKeys.filter(item => item !== key);
      }

      const enabledInputs = Array.from(tbody.querySelectorAll("input[data-action='select-stock']:not(:disabled)"));
      const checkedCount = enabledInputs.filter(node => node.checked).length;
      if (stockSelectAll) {
        stockSelectAll.checked = enabledInputs.length > 0 && checkedCount === enabledInputs.length;
        stockSelectAll.indeterminate = checkedCount > 0 && checkedCount < enabledInputs.length;
      }
    });
  });

  tbody.querySelectorAll("button[data-action='edit-stock']").forEach(button => {
    button.addEventListener("click", () => {
      const stockKey = button.dataset.id;
      openStockEditModal(stockKey);
    });
  });

  tbody.querySelectorAll("button[data-action='delete-stock']").forEach(button => {
    button.addEventListener("click", async () => {
      const stockKey = button.dataset.id;
      const stock = state.stock[stockKey];
      if (!stock) {
        return;
      }
      const effectiveStatus = getEffectiveStockStatus(stock);

      if (hasSoldHistoryForStock(stockKey)) {
        notify("Cannot delete stock with sold history.", true);
        return;
      }

      const hasAnyHistory = getStockTransactions(stockKey).length > 0;
      if (hasAnyHistory || effectiveStatus === "assigned" || effectiveStatus === "sold") {
        notify("Cannot delete stock with transaction/assignment history.", true);
        return;
      }

      if (!window.confirm(`Delete stock item ${stock.sku || stock.stockId || stockKey}?`)) {
        return;
      }

      try {
        await remove(ref(db, `stock/${stockKey}`));
        notify("Stock deleted");
      } catch (error) {
        notify(error.message, true);
      }
    });
  });

  tbody.querySelectorAll("button[data-action='sell-stock']").forEach(button => {
    button.addEventListener("click", async () => {
      const stockKey = button.dataset.id;
      const stock = state.stock[stockKey];
      if (!stock) {
        return;
      }
      const effectiveStatus = getEffectiveStockStatus(stock);

      if (effectiveStatus === "sold") {
        notify("Stock already marked as sold", true);
        return;
      }

      if (effectiveStatus !== "assigned") {
        notify("Only assigned stock can be marked sold", true);
        return;
      }

      try {
        toggleLoader(true);
        await update(ref(db, `stock/${stockKey}`), {
          status: "sold",
          soldAt: Date.now(),
          soldBy: state.currentUser.uid,
          updatedAt: Date.now()
        });

        const latestTx = getLatestAssignmentTransaction(stockKey);
        if (latestTx) {
          const defaultPaid = Number(latestTx.data?.amount || 0);
          const paidInput = window.prompt(
            "Enter received amount now (0 for unpaid):",
            String(defaultPaid)
          );
          if (paidInput !== null) {
            const paidNow = Number(paidInput || 0);
            if (Number.isFinite(paidNow) && paidNow >= 0) {
              const amount = Number(latestTx.data.amount || 0);
              const existingPaid = Number(latestTx.data.paidAmount || 0);
              const newPaid = Math.min(amount, existingPaid + paidNow);
              const dueAmount = Math.max(0, amount - newPaid);
              const paymentStatus = dueAmount === 0 ? "paid" : newPaid > 0 ? "partial" : "unpaid";

              await update(ref(db, `transactions/${latestTx.id}`), {
                paidAmount: newPaid,
                dueAmount,
                paymentStatus,
                updatedAt: Date.now()
              });

              if (paidNow > 0) {
                const payId = push(ref(db, "payments")).key;
                await set(ref(db, `payments/${payId}`), {
                  transactionId: latestTx.id,
                  storeId: latestTx.data.storeId,
                  amount: paidNow,
                  method: "sale",
                  createdAt: Date.now(),
                  createdBy: state.currentUser.uid
                });
              }
            }
          }
        }

        notify("Stock marked as sold");
      } catch (error) {
        notify(error.message, true);
      } finally {
        toggleLoader(false);
      }
    });
  });

  tbody.querySelectorAll("button[data-action='inline-scan-imei']").forEach(button => {
    button.addEventListener("click", () => {
      const targetInputId = button.dataset.target;
      if (!targetInputId) {
        notify("IMEI input not found", true);
        return;
      }
      startScanner(targetInputId);
    });
  });

  tbody.querySelectorAll("button[data-action='inline-save-imei']").forEach(button => {
    button.addEventListener("click", async () => {
      const stockKey = button.dataset.id;
      const targetInputId = button.dataset.target;
      const targetInput = targetInputId ? document.getElementById(targetInputId) : null;
      const imeiValue = String(targetInput?.value || "").trim();
      const stock = state.stock[stockKey];

      if (!stock) {
        notify("Stock not found", true);
        return;
      }

      if (String(stock.imei || "").trim()) {
        notify("IMEI is already set for this stock", true);
        return;
      }

      if (!imeiValue) {
        notify("Enter or scan IMEI first", true);
        return;
      }

      const duplicate = Object.entries(state.stock).find(([key, item]) => {
        if (key === stockKey) {
          return false;
        }
        return String(item.imei || "").trim() === imeiValue;
      });

      if (duplicate) {
        notify("This IMEI already exists in stock", true);
        return;
      }

      try {
        toggleLoader(true);
        await update(ref(db, `stock/${stockKey}`), {
          imei: imeiValue,
          updatedAt: Date.now()
        });
        notify("IMEI saved");
      } catch (error) {
        notify(error.message, true);
      } finally {
        toggleLoader(false);
      }
    });
  });

  tbody.querySelectorAll("button[data-action='inline-save-color']").forEach(button => {
    button.addEventListener("click", async () => {
      const stockKey = button.dataset.id;
      const targetInputId = button.dataset.target;
      const targetInput = targetInputId ? document.getElementById(targetInputId) : null;
      const colorValue = String(targetInput?.value || "").trim();
      const stock = state.stock[stockKey];

      if (!stock) {
        notify("Stock not found", true);
        return;
      }

      if (!colorValue) {
        notify("Color is required", true);
        return;
      }

      if (String(stock.colorValue || "").trim() === colorValue) {
        notify("Color is already up to date");
        return;
      }

      try {
        toggleLoader(true);
        await update(ref(db, `stock/${stockKey}`), {
          colorValue,
          updatedAt: Date.now()
        });
        notify("Color updated");
      } catch (error) {
        notify(error.message, true);
      } finally {
        toggleLoader(false);
      }
    });
  });
}

function getStockTableFilters() {
  if (!state.stockSearchMode) {
    return {
      sku: "",
      date: "",
      brand: "",
      model: "",
      ram: "",
      color: "",
      imei: "",
      store: "",
      status: "all"
    };
  }

  return {
    sku: String(document.getElementById("stockSkuFilter")?.value || "").trim().toLowerCase(),
    date: String(document.getElementById("stockDateFilter")?.value || "").trim(),
    brand: String(document.getElementById("stockBrandFilter")?.value || "").trim().toLowerCase(),
    model: String(document.getElementById("stockModelFilter")?.value || "").trim().toLowerCase(),
    ram: String(document.getElementById("stockRamFilter")?.value || "").trim().toLowerCase(),
    color: String(document.getElementById("stockColorFilter")?.value || "").trim().toLowerCase(),
    imei: String(document.getElementById("stockImeiFilter")?.value || "").trim().toLowerCase(),
    store: String(document.getElementById("stockStoreFilter")?.value || "").trim().toLowerCase(),
    status: String(document.getElementById("stockStatusFilter")?.value || "all").trim().toLowerCase()
  };
}

async function onBulkDeleteStock() {
  if (!hasRole(ROLE.ADMIN, ROLE.MANAGER)) {
    return;
  }

  const selectedKeys = state.selectedStockKeys.filter(key => state.stock[key]);
  if (!selectedKeys.length) {
    notify("Select stock rows to delete", true);
    return;
  }

  const eligibleKeys = selectedKeys.filter(key => {
    const stock = state.stock[key];
    const effectiveStatus = getEffectiveStockStatus(stock);
    if (!stock) {
      return false;
    }
    if (hasSoldHistoryForStock(key)) {
      return false;
    }
    if (getStockTransactions(key).length > 0) {
      return false;
    }
    if (effectiveStatus === "assigned" || effectiveStatus === "sold") {
      return false;
    }
    return true;
  });

  const blockedCount = selectedKeys.length - eligibleKeys.length;
  if (!eligibleKeys.length) {
    notify("Selected stock cannot be deleted due to sold/assignment/transaction history", true);
    return;
  }

  const confirmMessage = blockedCount > 0
    ? `Delete ${eligibleKeys.length} selected stock item(s)? ${blockedCount} item(s) will be skipped due to history.`
    : `Delete ${eligibleKeys.length} selected stock item(s)?`;

  if (!window.confirm(confirmMessage)) {
    return;
  }

  try {
    toggleLoader(true);
    await Promise.all(eligibleKeys.map(key => remove(ref(db, `stock/${key}`))));
    state.selectedStockKeys = state.selectedStockKeys.filter(key => !eligibleKeys.includes(key));
    notify(`Deleted ${eligibleKeys.length} stock item(s)`);
  } catch (error) {
    notify(error.message || "Failed to delete selected stock", true);
  } finally {
    toggleLoader(false);
  }
}

function renderTransactionsTable() {
  const tbody = document.querySelector("#transactionsTable tbody");
  if (!tbody) {
    return;
  }

  const search = (document.getElementById("searchInput")?.value || "").trim().toLowerCase();
  const dateFilter = document.getElementById("dateFilter")?.value || "";
  const storeFilter = document.getElementById("storeFilter")?.value || "";

  const role = state.profile?.role;
  const storeId = state.profile?.storeId;

  const rows = Object.entries(state.transactions)
    .map(([id, tx]) => ({ id, ...tx }))
    .filter(tx => {
      if (role === ROLE.STORE && tx.storeId !== storeId) {
        return false;
      }

      if (storeFilter && tx.storeId !== storeFilter) {
        return false;
      }

      if (dateFilter && toDateInput(tx.createdAt) !== dateFilter) {
        return false;
      }

      if (!search) {
        return true;
      }

      const source = `${tx.productName || ""} ${tx.imei || ""}`.toLowerCase();
      const skuToken = String(tx.sku || tx.stockId || "").toLowerCase();
      if (skuToken.includes(search)) {
        return true;
      }
      return source.includes(search);
    })
    .sort((a, b) => (b.createdAt || 0) - (a.createdAt || 0))
    .map(tx => {
      const storeName = tx.storeId === "main" ? "Main Store" : state.stores[tx.storeId]?.name || "Unknown";
      const paymentStatus = (tx.paymentStatus || "unpaid").toLowerCase();
      const canEdit = hasRole(ROLE.ADMIN);
      const statusAction = canEdit
        ? `<select class="payment-status-select" data-id="${tx.id}">
            <option value="paid" ${paymentStatus === "paid" ? "selected" : ""}>Paid</option>
            <option value="partial" ${paymentStatus === "partial" ? "selected" : ""}>Partial</option>
            <option value="unpaid" ${paymentStatus === "unpaid" ? "selected" : ""}>Unpaid</option>
          </select>`
        : "-";

      return `<tr>
        <td>${formatDate(tx.createdAt)}</td>
        <td>${escapeHtml(storeName)}</td>
        <td>${escapeHtml(tx.productName || "-")}</td>
        <td>${escapeHtml(tx.sku || tx.stockId || "-")}</td>
        <td>${formatCurrency(tx.amount)}</td>
        <td>${formatCurrency(tx.paidAmount || 0)}</td>
        <td>${formatCurrency(tx.dueAmount || 0)}</td>
        <td>${escapeHtml(tx.paymentStatus || "unpaid")}</td>
        <td class="admin-only">${statusAction}</td>
      </tr>`;
    });

  tbody.innerHTML = rows.join("") || "<tr><td colspan=\"9\">No transactions found</td></tr>";

  tbody.querySelectorAll(".payment-status-select").forEach(select => {
    select.addEventListener("change", async () => {
      if (!hasRole(ROLE.ADMIN)) {
        return;
      }
      const id = select.dataset.id;
      const status = select.value;
      const tx = state.transactions[id];

      try {
        const amount = Number(tx.amount || 0);
        const paidAmount = status === "paid" ? amount : status === "partial" ? Number(tx.paidAmount || 0) : 0;
        const dueAmount = Math.max(0, amount - paidAmount);
        await update(ref(db, `transactions/${id}`), {
          paymentStatus: status,
          paidAmount,
          dueAmount,
          updatedAt: Date.now()
        });
        notify("Payment status updated");
      } catch (error) {
        notify(error.message, true);
      }
    });
  });
}

function findStockByIdentifier(identifier) {
  const normalized = String(identifier || "").trim();
  if (!normalized) {
    return null;
  }

  const normalizedSku = normalizeSku(normalized);

  const sortedEntries = Object.entries(state.stock)
    .map(([key, stock]) => ({ key, stock }))
    .sort((a, b) => Number(b.stock?.createdAt || 0) - Number(a.stock?.createdAt || 0));

  for (const { key, stock } of sortedEntries) {
    const stockId = String(stock?.stockId || key);
    const sku = normalizeSku(stock?.sku || "");
    const imei = String(stock?.imei || "");
    if (stockId === normalized || imei === normalized || key === normalized || sku === normalizedSku) {
      return {
        stockKey: key,
        stock
      };
    }
  }

  return null;
}

function normalizeSku(value) {
  return String(value || "")
    .trim()
    .replace(/\s+/g, "-")
    .toUpperCase();
}

function findLatestStockBySku(sku) {
  const normalizedSku = normalizeSku(sku);
  if (!normalizedSku) {
    return null;
  }

  const entries = Object.entries(state.stock)
    .map(([stockKey, stock]) => ({ stockKey, stock }))
    .filter(entry => normalizeSku(entry.stock?.sku || "") === normalizedSku)
    .sort((a, b) => Number(b.stock?.createdAt || 0) - Number(a.stock?.createdAt || 0));

  return entries[0] || null;
}

function populateStockFormFromSku(stock) {
  if (!stock) {
    return;
  }

  const productName = document.getElementById("productName");
  const modelName = document.getElementById("modelName");
  const ramStorageValue = document.getElementById("ramStorageValue");
  const colorValue = document.getElementById("colorValue");
  const stockPrice = document.getElementById("stockPrice");

  if (productName) {
    productName.value = stock.productName || "";
  }
  if (modelName) {
    modelName.value = stock.modelName || "";
  }
  if (ramStorageValue) {
    ramStorageValue.value = normalizeRamStorage(stock.ramStorageValue || stock.storageValue || "");
  }
  if (colorValue) {
    colorValue.value = stock.colorValue || "";
  }
  if (stockPrice) {
    stockPrice.value = String(stock.price || "");
  }
}

function updateSkuSuggestions() {
  const datalist = document.getElementById("skuSuggestions");
  if (!datalist) {
    return;
  }

  const skus = Array.from(new Set(
    Object.values(state.stock)
      .map(stock => normalizeSku(stock?.sku || ""))
      .filter(Boolean)
  )).sort();

  datalist.innerHTML = skus.map(sku => `<option value="${escapeHtml(sku)}"></option>`).join("");
}

function normalizeRamStorage(value) {
  const raw = String(value || "").trim();
  if (!raw) {
    return "";
  }

  const normalizedRaw = raw
    .replace(/\s+/g, " ")
    .replace(/[+|/\\-]/g, " ")
    .trim();

  const matches = [...normalizedRaw.matchAll(/(\d+(?:\.\d+)?)\s*(gb|g|tb|t)?/gi)]
    .map(m => ({
      value: Number(m[1]),
      unit: String(m[2] || "gb").toLowerCase()
    }))
    .filter(item => Number.isFinite(item.value) && item.value > 0);

  if (!matches.length) {
    return raw;
  }

  const normalizedParts = matches.slice(0, 2).map(item => {
    const unit = item.unit.startsWith("t") ? "TB" : "GB";
    return `${item.value}${unit}`;
  });

  if (normalizedParts.length === 1) {
    return normalizedParts[0];
  }

  return `${normalizedParts[0]} + ${normalizedParts[1]}`;
}

function getStockTransactions(stockId) {
  return Object.values(state.transactions).filter(tx => String(tx.stockId || "") === String(stockId || ""));
}

function hasSoldHistoryForStock(stockId) {
  const stock = state.stock[stockId];
  if (stock?.status === "sold") {
    return true;
  }
  return getStockTransactions(stockId).some(tx => {
    const paid = Number(tx.paidAmount || 0) > 0;
    const status = String(tx.paymentStatus || "").toLowerCase();
    return paid || status === "paid" || status === "partial";
  });
}

function getLatestAssignmentTransaction(stockId) {
  const entries = Object.entries(state.transactions)
    .map(([id, tx]) => ({ id, data: tx }))
    .filter(entry => {
      const tx = entry.data;
      return String(tx.stockId || "") === String(stockId || "") && (tx.type === "assign" || tx.type === "reassign");
    })
    .sort((a, b) => Number(b.data.createdAt || 0) - Number(a.data.createdAt || 0));

  return entries[0] || null;
}

function buildProductDisplayName(stock) {
  const parts = [stock?.productName, stock?.modelName, stock?.ramStorageValue || stock?.storageValue, stock?.colorValue]
    .map(v => String(v || "").trim())
    .filter(Boolean);
  return parts.join(" ");
}

function getEffectiveStockStatus(stock) {
  const rawStatus = String(stock?.status || "").toLowerCase();
  if (rawStatus === "deleted") {
    return "deleted";
  }
  if (rawStatus === "sold") {
    return "sold";
  }
  if (stock?.assignedStoreId) {
    return "assigned";
  }
  return "in_main";
}

function getAssignableStockUnits({ action, storeId, productFilter, quantity }) {
  const productFilterLower = String(productFilter || "").trim().toLowerCase();
  const allUnits = Object.entries(state.stock)
    .map(([key, stock]) => ({ stockKey: key, stock }))
    .filter(unit => {
      const stock = unit.stock;
      const effectiveStatus = getEffectiveStockStatus(stock);
      if (!stock || effectiveStatus === "deleted" || effectiveStatus === "sold") {
        return false;
      }

      if (productFilterLower && !buildProductDisplayName(stock).toLowerCase().includes(productFilterLower)) {
        return false;
      }

      if (action === "assign") {
        return effectiveStatus === "in_main";
      }

      if (action === "reassign") {
        return Boolean(stock.assignedStoreId) && effectiveStatus === "assigned" && stock.assignedStoreId !== storeId;
      }

      if (action === "return") {
        return Boolean(stock.assignedStoreId) && effectiveStatus === "assigned";
      }

      return false;
    })
    .sort((a, b) => Number(a.stock.createdAt || 0) - Number(b.stock.createdAt || 0));

  return allUnits.slice(0, quantity);
}

function getEligibleAssignableUnitsCount({ action, storeId, productFilter }) {
  const productFilterLower = String(productFilter || "").trim().toLowerCase();
  return Object.values(state.stock).filter(stock => {
    const effectiveStatus = getEffectiveStockStatus(stock);
    if (!stock || effectiveStatus === "deleted" || effectiveStatus === "sold") {
      return false;
    }

    if (productFilterLower && !buildProductDisplayName(stock).toLowerCase().includes(productFilterLower)) {
      return false;
    }

    if (action === "assign") {
      return effectiveStatus === "in_main";
    }

    if (action === "reassign") {
      return Boolean(stock.assignedStoreId) && effectiveStatus === "assigned" && stock.assignedStoreId !== storeId;
    }

    if (action === "return") {
      return Boolean(stock.assignedStoreId) && effectiveStatus === "assigned";
    }

    return false;
  }).length;
}

function updateAssignmentAvailability() {
  const holder = document.getElementById("assignAvailability");
  if (!holder) {
    return;
  }

  holder.classList.remove("availability-ok", "availability-warn", "availability-error");

  const identifier = document.getElementById("assignStockId")?.value?.trim() || "";
  const productFilter = document.getElementById("assignProduct")?.value?.trim() || "";
  const action = document.getElementById("assignmentAction")?.value || "assign";
  const storeId = document.getElementById("assignStore")?.value || "";
  const quantity = Number(document.getElementById("assignQuantity")?.value || 1);

  if (identifier) {
    const match = findStockByIdentifier(identifier);
    if (match) {
      holder.classList.add("availability-ok");
      holder.textContent = "Available units: 1 (single SKU/IMEI matched)";
    } else {
      holder.classList.add("availability-error");
      holder.textContent = "Available units: 0 (SKU/IMEI not found)";
    }
    return;
  }

  const available = getEligibleAssignableUnitsCount({ action, storeId, productFilter });
  const requested = Number.isFinite(quantity) && quantity > 0 ? quantity : 1;
  const canProcess = Math.min(available, requested);

  if (canProcess === 0) {
    holder.classList.add("availability-error");
  } else if (canProcess < requested) {
    holder.classList.add("availability-warn");
  } else {
    holder.classList.add("availability-ok");
  }

  holder.textContent = `Available units: ${available} | Requested: ${requested} | Will process: ${canProcess}`;
}

function renderPaymentsTable() {
  const tbody = document.querySelector("#paymentsTable tbody");
  if (!tbody) {
    return;
  }

  const role = state.profile?.role;
  const rows = Object.values(state.payments)
    .filter(payment => {
      if (role !== ROLE.STORE) {
        return true;
      }
      return payment.storeId === state.profile.storeId;
    })
    .sort((a, b) => (b.createdAt || 0) - (a.createdAt || 0))
    .map(payment => {
      const storeName = state.stores[payment.storeId]?.name || "Unknown";
      return `<tr>
        <td>${formatDate(payment.createdAt)}</td>
        <td>${escapeHtml(storeName)}</td>
        <td>${escapeHtml(payment.transactionId || "-")}</td>
        <td>${formatCurrency(payment.amount || 0)}</td>
        <td>${escapeHtml(payment.method || "manual")}</td>
      </tr>`;
    });

  tbody.innerHTML = rows.join("") || "<tr><td colspan=\"5\">No payments recorded</td></tr>";
}

function renderPendingDuesModal() {
  const tbody = document.querySelector("#dueTable tbody");
  if (!tbody) {
    return;
  }

  const role = state.profile?.role;
  const rows = Object.values(state.transactions)
    .filter(tx => Number(tx.dueAmount || 0) > 0)
    .filter(tx => {
      if (role !== ROLE.STORE) {
        return true;
      }
      return tx.storeId === state.profile.storeId;
    })
    .sort((a, b) => (b.createdAt || 0) - (a.createdAt || 0))
    .map(tx => {
      const storeName = tx.storeId === "main" ? "Main Store" : state.stores[tx.storeId]?.name || "Unknown";
      return `<tr>
        <td>${formatDate(tx.createdAt)}</td>
        <td>${escapeHtml(storeName)}</td>
        <td>${escapeHtml(tx.sku || tx.stockId || "-")}</td>
        <td>${formatCurrency(tx.dueAmount || 0)}</td>
      </tr>`;
    });

  tbody.innerHTML = rows.join("") || "<tr><td colspan=\"4\">No pending dues</td></tr>";
}

function updateSummaryCards() {
  const role = state.profile?.role;
  const storeId = state.profile?.storeId;

  const stockItems = Object.values(state.stock).filter(item => {
    if (item.status === "sold" || item.status === "deleted") {
      return false;
    }
    if (role !== ROLE.STORE) {
      return true;
    }
    return item.assignedStoreId === storeId;
  });

  const transactions = Object.values(state.transactions).filter(tx => {
    if (role !== ROLE.STORE) {
      return true;
    }
    return tx.storeId === storeId;
  });

  const totalStock = stockItems.length;
  const totalRevenue = transactions.reduce((sum, tx) => sum + Number(tx.paidAmount || 0), 0);
  const pendingBalance = transactions.reduce((sum, tx) => sum + Number(tx.dueAmount || 0), 0);
  const totalBalance = transactions.reduce((sum, tx) => sum + Number(tx.amount || 0), 0);

  setText("totalStock", totalStock);
  setText("totalRevenue", formatCurrency(totalRevenue));
  setText("pendingBalance", formatCurrency(pendingBalance));
  setText("totalBalance", formatCurrency(totalBalance));
}

function updateStoreOptions() {
  const options = Object.entries(state.stores)
    .map(([id, store]) => `<option value="${id}">${escapeHtml(store.name || id)}</option>`)
    .join("");

  setSelectHtml("assignStore", `<option value="">Select Store</option>${options}`);
  setSelectHtml("storeFilter", `<option value="">All Stores</option>${options}`);
  setSelectHtml("editAssignedStore", `<option value="">Main Store</option>${options}`);
}

function openStockEditModal(stockIdentifier) {
  const entry = resolveStockEntry(stockIdentifier);
  if (!entry) {
    notify("Stock record not found", true);
    return;
  }

  const { stockKey, stock } = entry;
  state.editingStockKey = stockKey;

  const normalizedRamStorage = normalizeRamStorage(stock.ramStorageValue || stock.storageValue || "");
  document.getElementById("editSku").value = stock.sku || stock.stockId || stockKey;
  document.getElementById("editBrand").value = stock.productName || "";
  document.getElementById("editModel").value = stock.modelName || "";
  document.getElementById("editRamStorage").value = normalizedRamStorage;
  document.getElementById("editColor").value = stock.colorValue || "";
  document.getElementById("editImei").value = stock.imei || "";
  document.getElementById("editPrice").value = String(stock.price || "");
  document.getElementById("editStatus").value = stock.status || "in_main";
  document.getElementById("editAssignedStore").value = stock.assignedStoreId || "";

  document.getElementById("stockEditModal")?.classList.remove("hidden");
}

function closeStockEditModal() {
  state.editingStockKey = "";
  stopScanner();
  document.getElementById("stockEditModal")?.classList.add("hidden");
}

async function onSubmitStockEditModal(event) {
  event.preventDefault();
  if (!hasRole(ROLE.ADMIN, ROLE.MANAGER)) {
    return;
  }

  const stockKey = state.editingStockKey;
  const current = stockKey ? state.stock[stockKey] : null;
  if (!stockKey || !current) {
    notify("No stock selected for editing", true);
    return;
  }

  const sku = normalizeSku(document.getElementById("editSku").value.trim());
  const productName = document.getElementById("editBrand").value.trim();
  const modelName = document.getElementById("editModel").value.trim();
  const ramStorageValue = normalizeRamStorage(document.getElementById("editRamStorage").value.trim());
  const colorValue = document.getElementById("editColor").value.trim();
  const imei = document.getElementById("editImei").value.trim();
  const status = document.getElementById("editStatus").value;
  const assignedStoreId = document.getElementById("editAssignedStore").value;
  const price = Number(document.getElementById("editPrice").value || 0);

  if (!sku || !productName || !modelName || !ramStorageValue || !colorValue || !status || !Number.isFinite(price) || price <= 0) {
    notify("Fill all required fields with valid values", true);
    return;
  }

  if (status === "assigned" && !assignedStoreId) {
    notify("Assigned status requires an assigned store", true);
    return;
  }

  if (imei) {
    for (const [key, stock] of Object.entries(state.stock)) {
      if (key === stockKey) {
        continue;
      }
      if (String(stock.imei || "") === imei) {
        notify("IMEI already exists on another stock unit", true);
        return;
      }
    }
  }

  const hasSoldHistory = hasSoldHistoryForStock(stockKey);
  if (hasSoldHistory) {
    notify("Sold history exists. Past transaction values remain unchanged.");
  }

  const payload = {
    sku,
    productName,
    modelName,
    ramStorageValue,
    colorValue,
    imei,
    price,
    status,
    assignedStoreId: status === "in_main" ? "" : assignedStoreId,
    updatedAt: Date.now(),
    updatedBy: state.currentUser.uid
  };

  try {
    toggleLoader(true);
    await update(ref(db, `stock/${stockKey}`), payload);
    updateSkuSuggestions();
    notify("Stock updated successfully");
    closeStockEditModal();
  } catch (error) {
    notify(error.message || "Failed to update stock", true);
  } finally {
    toggleLoader(false);
  }
}

function resolveStockEntry(identifier) {
  if (!identifier) {
    return null;
  }
  if (state.stock[identifier]) {
    return { stockKey: identifier, stock: state.stock[identifier] };
  }
  return findStockByIdentifier(identifier);
}

async function createTransaction(tx) {
  const id = push(ref(db, "transactions")).key;
  await set(ref(db, `transactions/${id}`), {
    ...tx,
    createdAt: Date.now(),
    createdBy: state.currentUser.uid
  });
}

function exportTransactionsCsv() {
  const rows = Object.entries(state.transactions).map(([id, tx]) => ({
    id,
    date: formatDate(tx.createdAt),
    store: tx.storeId === "main" ? "Main Store" : state.stores[tx.storeId]?.name || "Unknown",
    product: tx.productName || "",
    sku: tx.sku || tx.stockId || "",
    imei: tx.imei || "",
    amount: tx.amount || 0,
    paid: tx.paidAmount || 0,
    due: tx.dueAmount || 0,
    status: tx.paymentStatus || "unpaid"
  }));

  if (!rows.length) {
    notify("No transactions to export", true);
    return;
  }

  const headers = ["id", "date", "store", "product", "sku", "imei", "amount", "paid", "due", "status"];
  const csv = [headers.join(",")]
    .concat(rows.map(row => headers.map(h => csvEscape(row[h])).join(",")))
    .join("\n");

  const blob = new Blob([csv], { type: "text/csv;charset=utf-8;" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = url;
  link.download = `transactions-${Date.now()}.csv`;
  link.click();
  URL.revokeObjectURL(url);
  notify("CSV exported");
}

async function loadUserProfile(uid) {
  const snap = await get(ref(db, `users/${uid}`));
  return snap.exists() ? snap.val() : null;
}

async function ensureDemoUsers() {
  const usersRef = ref(db, "users");
  const snap = await get(usersRef);
  const existingUsers = snap.exists() ? snap.val() : {};
  const updates = {};

  for (const [uid, user] of Object.entries(DEMO_USERS)) {
    if (!existingUsers[uid]) {
      updates[`users/${uid}`] = {
        ...user,
        createdAt: Date.now(),
        updatedAt: Date.now()
      };
    }
  }

  if (Object.keys(updates).length > 0) {
    await update(ref(db), updates);
  }
}

function routeToDashboard() {
  if (!window.location.pathname.includes("dashboard")) {
    window.location.href = "dashboard.html";
  }
}

async function loginWithDatabaseUser(email, password) {
  const snap = await get(ref(db, "users"));
  const users = snap.exists() ? snap.val() : {};
  const found = Object.entries(users).find(([, user]) => {
    return String(user?.email || "").toLowerCase() === String(email || "").toLowerCase() && String(user?.password || "") === String(password || "");
  });

  if (!found) {
    throw new Error("Invalid email or password");
  }

  const [uid, user] = found;
  if (user.active === false) {
    throw new Error("User account is inactive");
  }

  return { uid, ...user };
}

function getSession() {
  const raw = localStorage.getItem(SESSION_KEY);
  if (!raw) {
    return null;
  }

  try {
    const parsed = JSON.parse(raw);
    if (!parsed?.uid || !parsed?.expiresAt) {
      return null;
    }
    return parsed;
  } catch {
    return null;
  }
}

function saveSession(uid) {
  const now = Date.now();
  localStorage.setItem(
    SESSION_KEY,
    JSON.stringify({
      uid,
      issuedAt: now,
      expiresAt: now + SESSION_TTL_MS
    })
  );
}

function clearSession() {
  localStorage.removeItem(SESSION_KEY);
}

function touchSession() {
  const session = getSession();
  if (!session?.uid) {
    return;
  }
  saveSession(session.uid);
}

function isSessionExpired(session) {
  return Number(session?.expiresAt || 0) <= Date.now();
}

function bindSessionKeepAlive() {
  const events = ["click", "keydown", "mousemove", "touchstart"];
  const refresh = throttle(() => {
    touchSession();
  }, 60 * 1000);

  events.forEach(eventName => {
    window.addEventListener(eventName, refresh, { passive: true });
  });
}

function throttle(fn, waitMs) {
  let lastRun = 0;
  return (...args) => {
    const now = Date.now();
    if (now - lastRun < waitMs) {
      return;
    }
    lastRun = now;
    fn(...args);
  };
}

function hasRole(...allowedRoles) {
  const role = state.profile?.role;
  return allowedRoles.includes(role);
}

function setText(id, value) {
  const el = document.getElementById(id);
  if (el) {
    el.textContent = String(value);
  }
}

function setSelectHtml(id, html) {
  const el = document.getElementById(id);
  if (el) {
    el.innerHTML = html;
  }
}

function toggleLoader(show) {
  els.loader?.classList.toggle("hidden", !show);
}

function notify(message, isError = false) {
  const container = els.toastContainer;
  if (!container) {
    return;
  }

  const toast = document.createElement("div");
  toast.className = `toast ${isError ? "error" : ""}`.trim();
  toast.textContent = message;
  container.appendChild(toast);
  window.setTimeout(() => toast.remove(), 3200);
}

function showInlineError(message) {
  if (!loginError) {
    return;
  }
  loginError.textContent = message;
  loginError.classList.remove("hidden");
}

function hideInlineError() {
  loginError?.classList.add("hidden");
}

function bindGlobalUi() {
  document.getElementById("darkModeToggle")?.addEventListener("click", () => {
    const dark = document.body.classList.toggle("dark");
    localStorage.setItem("sf-dark", dark ? "1" : "0");
  });
}

function initTheme() {
  const stored = localStorage.getItem("sf-dark");
  if (stored === "1") {
    document.body.classList.add("dark");
  }
}

function formatCurrency(value) {
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 2
  }).format(Number(value || 0));
}

function formatDate(timestamp) {
  if (!timestamp) {
    return "-";
  }
  return new Date(timestamp).toLocaleString();
}

function formatDateOnly(timestamp) {
  if (!timestamp) {
    return "-";
  }
  return new Date(timestamp).toLocaleDateString();
}

function getPersistedStockStatusFilter() {
  const value = window.localStorage.getItem("sf-stock-status-filter");
  return ["all", "in_main", "assigned", "sold"].includes(value) ? value : "all";
}

function savePersistedStockStatusFilter(value) {
  window.localStorage.setItem("sf-stock-status-filter", value || "all");
}

function toDateInput(timestamp) {
  if (!timestamp) {
    return "";
  }
  const d = new Date(timestamp);
  const yyyy = d.getFullYear();
  const mm = String(d.getMonth() + 1).padStart(2, "0");
  const dd = String(d.getDate()).padStart(2, "0");
  return `${yyyy}-${mm}-${dd}`;
}

function escapeHtml(value) {
  return String(value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/\"/g, "&quot;")
    .replace(/'/g, "&#039;");
}

function csvEscape(value) {
  const text = String(value ?? "");
  if (/[",\n]/.test(text)) {
    return `"${text.replace(/"/g, '""')}"`;
  }
  return text;
}
