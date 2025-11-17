# WA6_Zhang_5301 — Contact Manager (iOS)

> A simple, resume-friendly iOS contacts demo app built with Swift and UIKit by Zhang Jian. This project demonstrates RESTful API integration, form validation, image handling, and basic app architecture suitable for a coursework or portfolio sample.

<div align="center">
  <img src="https://img.shields.io/badge/Swift-5.0+-orange.svg" alt="Swift" />
  <img src="https://img.shields.io/badge/iOS-13.0+-blue.svg" alt="iOS" />
  <img src="https://img.shields.io/badge/UIKit-Framework-green.svg" alt="UIKit" />
  <img src="https://img.shields.io/badge/Alamofire-5.0+-red.svg" alt="Alamofire" />
</div>

## 🌟 Quick summary

- Platform: iOS (Swift + UIKit)
- Purpose: Contacts management demo (list, add/edit/delete, photo, validation)
- Audience: Resume / portfolio reviewers — compact, well-documented, and easy to run locally

## Key features

- Contact list with remote data source
- Create / Edit / Delete contacts via a remote Text API
- Add a contact photo from Camera or Photo Library
- Form validation (email format, numeric phone, 5-digit ZIP, duplicate checks)
- NotificationCenter-based refresh after create/edit/delete

## Tech stack

- Language: Swift 5+
- UI: UIKit (programmatic layout)
- Networking: Alamofire (via CocoaPods)
- Dependency manager: CocoaPods

## Project structure (high level)

```
WA6_Zhang_5301/
├── WA6_Zhang_5301/                 # App source code
│   ├── APIService.swift             # Centralized network layer & API calls
│   ├── Contact.swift                # Contact data model
│   ├── MainViewController.swift     # Contact list UI
│   ├── AddNewContactViewController.swift # Add / Edit contact form & image picker
│   └── Assets.xcassets              # Images & icons
├── Pods/                            # CocoaPods (do NOT publish to public repo)
├── WA6_Zhang_5301.xcodeproj
├── WA6_Zhang_5301.xcworkspace
└── README.md
```

## Key implementation details

### Network layer

- `APIService.swift` centralizes all API calls (GET /contacts, POST /contacts, DELETE /contacts/{id}).
- Base URL is configurable via `Info.plist` (`API_BASE_URL`) and the service provides a safe fallback.
- Networking uses Alamofire; errors are surfaced to the UI with user-friendly messages.

### Form validation

- Required fields: name, email, phone, address, city/state, ZIP
- Email validated with regex
- Phone expects digits only (project uses simple numeric check)
- ZIP code validated as 5-digit US-style code
- Local duplicate detection against loaded contacts to avoid duplicate emails/phones

### Image handling

- Supports camera capture and photo library selection (PHPicker / UIImagePicker fallback).
- Images are displayed in the form and included in the Contact model (serialization handled by the API layer).

### Edit flow

- The edit flow implemented here uses a delete-then-add sequence to satisfy the WA6 API contract: Delete original contact on backend, then add the modified contact as a new record. The UI triggers a NotificationCenter update (`ContactListDidUpdate`) after the server operation completes so the main list refreshes.

## Getting started (macOS + Xcode)

### Prerequisites

- macOS 10.15+ (Catalina) or later
- Xcode 12.0 or later
- CocoaPods installed (`sudo gem install cocoapods`)
- iOS 13.0+ simulator or device

### Run locally

1. Clone the repository or copy the project folder locally.

   git clone <your-repo-url>
   cd WA6_Zhang_5301

2. Install CocoaPods dependencies:

   pod install

3. Open the Xcode workspace:

   open WA6_Zhang_5301.xcworkspace

4. Configure API endpoint (optional):

   - Open `WA6_Zhang_5301/Info.plist` and set `API_BASE_URL` to your backend URL.
   - Example default (demo): `http://apis.sakibnm.space:3000/api`

5. Select a simulator/device in Xcode and run (⌘R).

## API configuration

Store the base URL in `Info.plist` using the `API_BASE_URL` key. `APIService.swift` will read it at runtime and fall back to a built-in demo endpoint if missing.

```xml
<key>API_BASE_URL</key>
<string>https://your-api-endpoint.com</string>
```

Supported (expected) endpoints:

- `GET /contacts` — fetch all contacts
- `POST /contacts` — create new contact
- `DELETE /contacts/{id}` — delete a contact

Note: The sample app uses a delete→add pattern for edits; if your backend supports `PUT /contacts/{id}`, you can modify `APIService` accordingly.

## Publish to GitHub (recommended clean steps)

1. Add a sensible `.gitignore` (this repo already has one). Ensure `Pods/`, `build/`, and `.xcworkspace/xcuserdata` are ignored.

2. Create a new GitHub repo and push (simple path):

```
git init
git add .
git commit -m "Initial commit: WA6_Zhang_5301"
git branch -M main
git remote add origin https://github.com/<your-username>/WA6_Zhang_5301.git
git push -u origin main
```

3. If you previously committed `Pods/` or build artifacts and want to remove them from history, consider creating a fresh clone of the project folder (copy necessary source files only) or use `git filter-repo`/BFG to rewrite history. If you prefer the simple route:

```
# Remove local generated folders from the index and commit
git rm -r --cached Pods
git rm -r --cached build
echo "Pods/\nbuild/" >> .gitignore
git add .
git commit -m "Remove generated artifacts and add .gitignore"
git push
```

If you need help with a history rewrite, I can provide exact `git filter-repo` or BFG instructions.

## Suggestions to polish for your resume

- Add 2–3 screenshots (contact list, add form, contact detail). Place them in `README.md` as inline images.
- Add a short "Key implementation" section that explains: the centralized `APIService`, the delete→add edit flow, validation rules, and how images are handled.
- Add a short bullet about what you learned and the skills demonstrated.
- Consider a tiny GitHub Actions workflow that runs `xcodebuild -showBuildSettings` or a linter to show CI capability.

## License

This project is created for educational purposes. You can add an MIT license file if you want to publish it publicly.

---

## Author

**Zhang Jian (Thomas Zhang)**

- GitHub: @thomaszhang2661
- Email: zhang.jian5@northeastern.edu

Last updated: 2025-10-24
日期：2025-10-24
# Aura
