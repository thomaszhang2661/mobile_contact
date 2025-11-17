# WA7_Zhang_5301 (Contacts + Notes with Auth)

This workspace contains two related sample apps used for the iOS weekly assignments.

- Contacts sample (JSON API) — implemented under `App11_modular/App11` (project renamed to `WA7_Zhang_5301`).
- Notes + Auth: Added login/register and notes endpoints using the Postman collection `iOS NU Notes API.json`.

How to run

1. Open the workspace (CocoaPods used):

```bash
open /Users/zhangjian/5520/HW7/App11_modular/WA7_Zhang_5301.xcworkspace
```

2. Build & Run in Xcode on the simulator.

3. If not logged in, you'll see a Login screen. Use Register to create an account (or use existing credentials).

Notes on implementation

- Auth endpoints use `APIConfigs.notesBaseURL` (https://apis.sakibnm.work:3000/api/).
- Token is temporarily stored in `UserDefaults` via `TokenStorage`. You can change to Keychain for production security.
- Notes APIs (`NotesAPICalls.swift`) add the `x-access-token` header automatically when token exists.
- Contacts implementation remains as in the assignment but lives in the same workspace under `Main Screen`.

Files added

- `Contact API Configs/TokenStorage.swift` — simple token storage
- `Contact API Configs/AuthAPI.swift` — register/login/logout/me
- `Data Models/Note.swift` — Note model
- `Main Screen/NotesAPICalls.swift` — Notes API layer
- `Main Screen/NotesViewController.swift` — Notes UI
- `Main Screen/AuthViewController.swift` — Login/Register UI
- `SceneDelegate.swift` updated to pick initial VC based on token presence

If you run into network/cert issues (server uses custom port 3000 or self-signed cert), please paste the Xcode console logs and I will fix the ATS or provide a workaround.
