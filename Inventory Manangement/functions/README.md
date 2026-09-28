# Cloud Functions Setup

This folder contains the callable backend function used by the dashboard form:
- `createUserWithRole`
- `resetUserPassword`
- `setUserDisabledState`
- `setUserArchivedState`
- `deleteUserAccount`

## What It Does
- Verifies caller is authenticated
- Verifies caller has `admin` role in Realtime Database (`users/{callerUid}/role`)
- Creates a Firebase Authentication user
- Creates matching role record in Realtime Database (`users/{newUid}`)
- Resets any user password (admin-only)
- Disables or enables user accounts (admin-only)
- Archives/unarchives user accounts (admin-only), and archive disables login
- Permanently deletes a user from Authentication and removes their role profile (admin-only, archive required first)

## Deploy Steps
1. Install Firebase CLI (if not installed):
   - `npm install -g firebase-tools`
2. Login:
   - `firebase login`
3. Initialize project in root (if needed):
   - `firebase init functions`
   - Choose JavaScript and keep existing `functions` folder
4. Install dependencies:
   - `cd functions && npm install`
5. Deploy function:
   - `npm run deploy`

## Frontend Requirement
The web app already calls this function using `httpsCallable(functions, "createUserWithRole")`.

## Notes
- Keep this logic on server side only.
- Do not create auth users directly from frontend using Admin credentials.
