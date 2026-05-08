# spendsnap

Spendsnap is a cross-platform Flutter app for tracking personal spending, visualizing transactions, and integrating with Firebase services for authentication and cloud storage. It provides a modern, mobile-first UI with analytics and helpful features to manage expenses.

## Key Features

- Add, edit, and remove transactions
- Categorize expenses and income
- Transaction search and filters
- Visual charts and summaries for spending
- Firebase Authentication and Cloud Firestore backend
- Platform support: Android, iOS, Web, Windows, macOS, Linux

## Repository Structure

- `lib/` — Flutter app source code
	- `main.dart` — App entrypoint and router
	- `core/`, `models/`, `providers/`, `screens/`, `services/`, `widgets/`
- `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/` — platform folders
- `test/` — unit and widget tests
- `firebase.json`, `firestore.rules` — Firebase integration

## Getting Started (Development)

Prerequisites

- Flutter (stable channel) — see https://docs.flutter.dev/get-started/install
- Dart SDK (bundled with Flutter)
- Android SDK / Xcode for mobile platforms (as needed)
- Firebase CLI (optional, for local emulators and deploys)

Setup

1. Clone the repository:

	 git clone <your-repo-url>
	 cd spendsnap

2. Install dependencies:

	 flutter pub get

3. Firebase setup

- This project includes a generated `firebase_options.dart` and platform config files. If you need to reconfigure Firebase for your own project, run `flutterfire configure` or follow the Firebase Console steps and update `google-services.json` / `GoogleService-Info.plist`.

4. Run the app

	 - Android emulator or device:

		 flutter run -d <device-id>

	 - Web:

		 flutter run -d chrome

	 - Desktop (Windows/macOS/Linux):

		 flutter run -d windows

Tips

- Use `flutter devices` to list available targets.
- For a faster dev cycle, use `flutter run --hot` (default when debugging).

## Testing

- Run unit and widget tests:

	flutter test

## Code Style & Analysis

- Linting and static analysis are configured via `analysis_options.yaml`.
- Format code with:

	flutter format .

## Building Releases

- Android (APK):

	flutter build apk --release

- iOS (archive for App Store):

	flutter build ios --release

- Web:

	flutter build web

## CI / CD

This repo does not include a CI workflow by default. Recommended steps:

- Add GitHub Actions or other CI to run `flutter analyze`, `flutter test`, and build verification for your target platforms.

## Contributing

- Fork the repository and create feature branches for changes.
- Open pull requests with clear descriptions and testing steps.

## Troubleshooting

- If you encounter build issues, run `flutter doctor` to inspect your environment.
- If Firebase errors occur, verify `firebase_options.dart` and platform config files are present and correctly configured.

## License

This project does not include a license file. Add a `LICENSE` to set terms for reuse.

## Maintainers

For questions or support, open an issue in this repository.

---

Last updated: May 8, 2026
