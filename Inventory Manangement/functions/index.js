import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getDatabase } from "firebase-admin/database";
import { HttpsError, onCall } from "firebase-functions/v2/https";

initializeApp();

const ALLOWED_ROLES = new Set(["admin", "manager", "store"]);

async function assertAdmin(callerUid) {
  if (!callerUid) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }

  const db = getDatabase();
  const callerRoleSnap = await db.ref(`users/${callerUid}/role`).get();
  const callerRole = callerRoleSnap.val();

  if (callerRole !== "admin") {
    throw new HttpsError("permission-denied", "Only admin can perform this action.");
  }

  return db;
}

export const createUserWithRole = onCall(async request => {
  const callerUid = request.auth?.uid;
  const db = await assertAdmin(callerUid);

  const { name, email, password, role, storeId = "" } = request.data || {};

  if (!name || !email || !password || !role) {
    throw new HttpsError("invalid-argument", "name, email, password, and role are required.");
  }

  if (!ALLOWED_ROLES.has(role)) {
    throw new HttpsError("invalid-argument", "Invalid role.");
  }

  if (password.length < 6) {
    throw new HttpsError("invalid-argument", "Password must be at least 6 characters.");
  }

  if (role === "store" && !storeId) {
    throw new HttpsError("invalid-argument", "storeId is required for store role.");
  }

  let userRecord;
  try {
    userRecord = await getAuth().createUser({
      email,
      password,
      displayName: name
    });
  } catch (error) {
    throw new HttpsError("already-exists", error.message || "Unable to create auth user.");
  }

  const timestamp = Date.now();
  await db.ref(`users/${userRecord.uid}`).set({
    name,
    email,
    role,
    storeId: role === "store" ? storeId : "",
    archived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    createdBy: callerUid
  });

  return {
    ok: true,
    uid: userRecord.uid,
    email: userRecord.email,
    role
  };
});

export const resetUserPassword = onCall(async request => {
  const callerUid = request.auth?.uid;
  await assertAdmin(callerUid);

  const { uid, newPassword } = request.data || {};
  if (!uid || !newPassword) {
    throw new HttpsError("invalid-argument", "uid and newPassword are required.");
  }
  if (newPassword.length < 6) {
    throw new HttpsError("invalid-argument", "Password must be at least 6 characters.");
  }
  if (uid === callerUid) {
    throw new HttpsError("failed-precondition", "Use account settings to change your own password.");
  }

  await getAuth().updateUser(uid, { password: newPassword });
  return { ok: true };
});

export const setUserDisabledState = onCall(async request => {
  const callerUid = request.auth?.uid;
  const db = await assertAdmin(callerUid);

  const { uid, disabled } = request.data || {};
  if (!uid || typeof disabled !== "boolean") {
    throw new HttpsError("invalid-argument", "uid and disabled(boolean) are required.");
  }
  if (uid === callerUid) {
    throw new HttpsError("failed-precondition", "You cannot disable your own account.");
  }

  await getAuth().updateUser(uid, { disabled });
  await db.ref(`users/${uid}`).update({
    disabled,
    updatedAt: Date.now(),
    updatedBy: callerUid
  });

  return { ok: true, disabled };
});

export const setUserArchivedState = onCall(async request => {
  const callerUid = request.auth?.uid;
  const db = await assertAdmin(callerUid);

  const { uid, archived } = request.data || {};
  if (!uid || typeof archived !== "boolean") {
    throw new HttpsError("invalid-argument", "uid and archived(boolean) are required.");
  }
  if (uid === callerUid) {
    throw new HttpsError("failed-precondition", "You cannot archive your own account.");
  }

  await getAuth().updateUser(uid, { disabled: archived });
  await db.ref(`users/${uid}`).update({
    archived,
    disabled: archived,
    archivedAt: archived ? Date.now() : null,
    updatedAt: Date.now(),
    updatedBy: callerUid
  });

  return { ok: true, archived };
});

export const deleteUserAccount = onCall(async request => {
  const callerUid = request.auth?.uid;
  const db = await assertAdmin(callerUid);

  const { uid } = request.data || {};
  if (!uid) {
    throw new HttpsError("invalid-argument", "uid is required.");
  }
  if (uid === callerUid) {
    throw new HttpsError("failed-precondition", "You cannot delete your own account.");
  }

  const profileSnap = await db.ref(`users/${uid}`).get();
  if (!profileSnap.exists() || !profileSnap.val()?.archived) {
    throw new HttpsError("failed-precondition", "Archive the user before permanent deletion.");
  }

  try {
    await getAuth().deleteUser(uid);
  } catch (error) {
    throw new HttpsError("not-found", error.message || "Auth user not found.");
  }

  await db.ref(`users/${uid}`).remove();
  return { ok: true, uid };
});
