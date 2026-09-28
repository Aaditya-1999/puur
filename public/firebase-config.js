// ═══════════════════════════════════════════════════════════════
//  Firebase Configuration — REPLACE with your own Firebase project
// ═══════════════════════════════════════════════════════════════
//
//  1. Go to https://console.firebase.google.com/
//  2. Create a new project (or use existing)
//  3. Go to Project Settings → General → Your apps → Web app
//  4. Copy the config values below
//  5. Enable Authentication → Email/Password in Firebase Console
//
const firebaseConfig = {
    apiKey: "AIzaSyA0X-YXF5UOEnYdLvvptGbjPj3mnKvLFNY",
    authDomain: "meeshotool.firebaseapp.com",
    projectId: "meeshotool",
    storageBucket: "meeshotool.firebasestorage.app",
    messagingSenderId: "402181536349",
    appId: "1:402181536349:web:e5a7ae67b72f15c0992bb4",
    measurementId: "G-0NN3PW8J2J"
};

// Initialize Firebase
firebase.initializeApp(firebaseConfig);
const auth = firebase.auth();

// Session persistence — stays logged in until explicit logout
auth.setPersistence(firebase.auth.Auth.Persistence.LOCAL);

// ─── Auth Guard: call this on every protected page ──────────
// Fast check — no Firestore call. Disabled check happens only at login.
function requireAuth() {
    return new Promise((resolve, reject) => {
        const unsubscribe = auth.onAuthStateChanged(user => {
            unsubscribe();
            if (user) {
                resolve(user);
            } else {
                window.location.href = 'login.html';
                reject('Not authenticated');
            }
        });
    });
}

// ─── Admin Emails — only these can access admin panel ───────
const adminEmails = ['aadityaw1@gmail.com']; // ← add your admin email(s) here

// ─── Admin Auth Guard: call this on admin pages ─────────────
function requireAdminAuth() {
    return new Promise((resolve, reject) => {
        const unsubscribe = auth.onAuthStateChanged(user => {
            unsubscribe(); // stop listening after first check
            if (user && adminEmails.includes(user.email.toLowerCase())) {
                resolve(user);
            } else {
                if (user) auth.signOut(); // log out non-admin
                window.location.href = 'admin-login.html';
                reject('Not admin');
            }
        });
    });
}

// ─── Guest / View-only auth check ───────────────────────────
let isLoggedIn = false;
let currentUser = null;

function checkAuthForViewing() {
    return new Promise(resolve => {
        const unsubscribe = auth.onAuthStateChanged(user => {
            unsubscribe();
            if (user) {
                isLoggedIn = true;
                currentUser = user;
                resolve(user);
            } else {
                isLoggedIn = false;
                currentUser = null;
                resolve(null);
            }
        });
    });
}

function requireLoginPopup() {
    if (isLoggedIn) return true;
    showLoginPopup();
    return false;
}

function showLoginPopup() {
    if (document.getElementById('loginPopupOverlay')) return;

    const overlay = document.createElement('div');
    overlay.id = 'loginPopupOverlay';
    Object.assign(overlay.style, {
        position: 'fixed', inset: '0', zIndex: '99999',
        background: 'rgba(0,0,0,0.7)', backdropFilter: 'blur(6px)',
        display: 'flex', alignItems: 'center', justifyContent: 'center',
        animation: 'lpFadeIn .25s ease'
    });

    overlay.innerHTML = `
        <style>
            @keyframes lpFadeIn { from { opacity:0 } to { opacity:1 } }
            @keyframes lpSlideUp { from { transform:translateY(30px);opacity:0 } to { transform:translateY(0);opacity:1 } }
            .lp-box { background:linear-gradient(135deg,#1a1740,#2a2560); border:1px solid rgba(255,255,255,0.12);
                border-radius:20px; padding:36px 32px; max-width:400px; width:90%; text-align:center;
                box-shadow:0 20px 60px rgba(0,0,0,0.5); animation:lpSlideUp .3s ease; font-family:'Segoe UI',Tahoma,sans-serif; }
            .lp-icon { font-size:3.2rem; margin-bottom:12px; }
            .lp-title { font-size:1.4rem; font-weight:700; color:#fff; margin-bottom:8px; }
            .lp-msg { color:#aaa; font-size:0.92rem; line-height:1.6; margin-bottom:20px; }
            .lp-insta { display:inline-flex; align-items:center; gap:8px; background:linear-gradient(90deg,#f09433,#e6683c,#dc2743,#cc2366,#bc1888);
                color:#fff; font-weight:700; font-size:0.95rem; padding:10px 20px; border-radius:10px;
                text-decoration:none; margin-bottom:20px; transition:transform .2s,box-shadow .2s; }
            .lp-insta:hover { transform:translateY(-2px); box-shadow:0 6px 20px rgba(225,48,108,0.4); }
            .lp-insta svg { width:20px; height:20px; fill:#fff; }
            .lp-btn { width:100%; padding:13px; border:none; border-radius:10px; font-size:1rem; font-weight:700;
                cursor:pointer; background:linear-gradient(90deg,#f7971e,#ffd200); color:#000;
                text-transform:uppercase; letter-spacing:.5px; transition:transform .2s,box-shadow .2s; }
            .lp-btn:hover { transform:translateY(-2px); box-shadow:0 6px 20px rgba(247,151,30,0.4); }
        </style>
        <div class="lp-box">
            <div class="lp-icon">🔒</div>
            <div class="lp-title">Login Required</div>
            <div class="lp-msg">You need to log in to use this tool.<br>For access, connect with me on Instagram:</div>
            <a href="https://www.instagram.com/Aaditya.1999" target="_blank" rel="noopener" class="lp-insta">
                <svg viewBox="0 0 24 24"><path d="M12 2.163c3.204 0 3.584.012 4.85.07 1.17.054 1.97.24 2.43.403a4.08 4.08 0 011.47.957c.453.453.78.898.957 1.47.163.46.349 1.26.404 2.43.058 1.266.07 1.646.07 4.85s-.012 3.584-.07 4.85c-.055 1.17-.241 1.97-.404 2.43a4.08 4.08 0 01-.957 1.47 4.08 4.08 0 01-1.47.957c-.46.163-1.26.349-2.43.404-1.266.058-1.646.07-4.85.07s-3.584-.012-4.85-.07c-1.17-.055-1.97-.241-2.43-.404a4.08 4.08 0 01-1.47-.957 4.08 4.08 0 01-.957-1.47c-.163-.46-.349-1.26-.404-2.43C2.175 15.584 2.163 15.204 2.163 12s.012-3.584.07-4.85c.055-1.17.241-1.97.404-2.43a4.08 4.08 0 01.957-1.47A4.08 4.08 0 015.064 2.293c.46-.163 1.26-.349 2.43-.404C8.416 2.175 8.796 2.163 12 2.163zm0-2.163C8.741 0 8.333.014 7.053.072c-1.277.058-2.15.261-2.913.558A5.88 5.88 0 001.89 1.89 5.88 5.88 0 00.63 4.14C.333 4.903.13 5.776.072 7.053.014 8.333 0 8.741 0 12s.014 3.668.072 4.948c.058 1.277.261 2.15.558 2.913a5.88 5.88 0 001.26 2.25 5.88 5.88 0 002.25 1.26c.763.297 1.636.5 2.913.558C8.333 23.986 8.741 24 12 24s3.668-.014 4.948-.072c1.277-.058 2.15-.261 2.913-.558a5.88 5.88 0 002.25-1.26 5.88 5.88 0 001.26-2.25c.297-.763.5-1.636.558-2.913.058-1.28.072-1.688.072-4.948s-.014-3.668-.072-4.948c-.058-1.277-.261-2.15-.558-2.913a5.88 5.88 0 00-1.26-2.25A5.88 5.88 0 0019.86.63C19.097.333 18.224.13 16.948.072 15.668.014 15.259 0 12 0zm0 5.838a6.163 6.163 0 100 12.325 6.163 6.163 0 000-12.325zM12 16a4 4 0 110-8 4 4 0 010 8zm6.406-11.845a1.44 1.44 0 100 2.88 1.44 1.44 0 000-2.88z"/></svg>
                @Aaditya.1999
            </a>
            <br><br>
            <button class="lp-btn" id="lpLoginBtn">Go to Login</button>
        </div>`;

    document.body.appendChild(overlay);
    document.getElementById('lpLoginBtn').addEventListener('click', () => {
        window.location.href = 'login.html';
    });
    overlay.addEventListener('click', e => {
        if (e.target === overlay) overlay.remove();
    });
}

// ─── Logout ─────────────────────────────────────────────────
function logout() {
    auth.signOut().then(() => {
        window.location.href = 'login.html';
    });
}

function adminLogout() {
    auth.signOut().then(() => {
        window.location.href = 'admin-login.html';
    });
}
