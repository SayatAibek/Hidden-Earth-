
# Hidden Earth — Getting Started

Status: **planning / instructor approval pending**.

No Flutter implementation yet.

## 1. Create the initial repository

1. Create one shared GitHub repository named `hidden-earth-flutter` (initialize with README).
2. Clone it on Mac:

```sh
cd ~/Desktop
git clone https://github.com/YOUR_ACCOUNT/hidden-earth-flutter.git HiddenEarth
```

3. Copy these files to the cloned folder (keep `.gitignore` and `docs/`).
4. Update `PROPOSAL.md` and `TEAM.md`: real partner names, feature ownership, API URLs, project decisions.
5. Commit by Pull Request:

```sh
git switch -c feature/proposal-setup
git add .
git commit -m "Add project proposal and team agreement"
git push -u origin feature/proposal-setup
```

Open a PR; your teammate reviews and merges.

## 2. Check both APIs

Follow `docs/API_CHECKLIST.md`.

Save Postman screenshots in `docs/` before writing Dart.

Obtain instructor approval of your one-page proposal.

## 3. After approval: generate Flutter project

From repo root (`HiddenEarth`), run:

```sh
flutter doctor
flutter create --project-name hidden_earth --org kz.merey --platforms=android,ios .
flutter pub get
flutter analyze
flutter test
```

After that work in feature branches, beginning with:

- core/api
- sealed exceptions
- fake repositories
- immutable models
- tests
- four list states

Do not write screens directly against HTTP.

## 4. Milestones from assignment

**Week 15:**

- GitHub Release `v1.0.0`
- Signed arm64 APK
- 5 screens
- 10 tests
- Working with HTTP and `USE_FAKES=true`

**Final defence:**

- Release `v1.1.0` or later
- 7 screens
- At least 15 tests under 15 seconds offline
- R1–R45 and F1–F18
- Functional APK
- Complete README and CHANGELOG
- Screen recording
- Documented decisions

Actual user/partner names, the MockAPI endpoint, and API keys are not supplied in this pack.

Do not commit secrets.
