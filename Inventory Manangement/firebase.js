import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";
import {
  getDatabase,
  ref,
  set,
  update,
  remove,
  get,
  push,
  onValue,
  query,
  orderByChild,
  equalTo
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-database.js";
import {
  getFunctions,
  httpsCallable
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-functions.js";

const firebaseConfig = {
  apiKey: "AIzaSyDR2AHeHSeZ4y7TTfnFj4AS99AOaTOlqDQ",
  authDomain: "inventorymanagement-50932.firebaseapp.com",
  databaseURL: "https://inventorymanagement-50932-default-rtdb.firebaseio.com",
  projectId: "inventorymanagement-50932",
  storageBucket: "inventorymanagement-50932.firebasestorage.app",
  messagingSenderId: "866413677276",
  appId: "1:866413677276:web:09e540d2e34821d1d48219",
  measurementId: "G-48Q9B7WYQV"
};

const app = initializeApp(firebaseConfig);
const db = getDatabase(app);
const functions = getFunctions(app);

export {
  db,
  functions,
  ref,
  set,
  update,
  remove,
  get,
  push,
  onValue,
  query,
  orderByChild,
  equalTo,
  httpsCallable
};

export const ROLE = {
  ADMIN: "admin",
  STORE: "store",
  MANAGER: "manager"
};
