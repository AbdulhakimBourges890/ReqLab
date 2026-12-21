# ReqLab

<p align="center">
  <strong>A Simple and Powerful REST API Testing Tool</strong>
  <br />
  Built with Flutter
</p>

<p align="center">
  <a href="https://github.com/AbdulhakimBourges890/ReqLab">GitHub Repository</a>
  ·
  <a href="https://github.com/AbdulhakimBourges890/ReqLab/issues">Report a Bug</a>
  ·
  <a href="https://github.com/AbdulhakimBourges890/ReqLab/issues">Request a Feature</a>
</p>

---

## About ReqLab

**ReqLab** is a lightweight REST API testing application built with Flutter. It provides a straightforward environment for sending HTTP requests, inspecting server responses, and managing request history.

Designed with simplicity and usability in mind, ReqLab helps developers test and interact with APIs directly from their devices.

## Features

- **HTTP Requests** — Send requests using supported HTTP methods.
- **Custom Headers** — Configure request headers.
- **Request Body** — Send data with requests.
- **Response Viewer** — Inspect server responses and response details.
- **Request History** — Review the latest 100 requests as limited metadata.
- **Local Storage** — Keep application settings and request history locally.
- **Theme Customization** — Switch between light, dark, and system themes.
- **Custom Appearance** — Personalize the application's accent color.
- **Error Handling** — Receive informative feedback when requests fail.

## Screenshots

<!-- Add application screenshots here -->

Screenshots will be added soon.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application framework |
| Dart | Programming language |
| Material UI | User interface |
| HTTP | Network communication |
| Shared Preferences | Local data persistence |
| Font Awesome | Icons |

## Getting Started

### Requirements

Before running ReqLab locally, make sure you have:

- Flutter 3.47 or newer (including its bundled Dart 3.14 SDK).
- The Dart SDK bundled with Flutter.
- Android Studio or another compatible development environment.

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/AbdulhakimBourges890/ReqLab.git
```

**2. Navigate to the project directory**

```bash
cd ReqLab
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Run the application**

```bash
flutter run
```

### Privacy, networking and signing

History stores only the method, server origin, timestamp, status, duration and
response size (and a generic failure marker), up to 100 entries. Paths, query
parameters, headers and bodies are not saved. Origins can themselves be
sensitive; history and settings are not encrypted. On startup legacy history is
rewritten without its previously stored payloads and paths. If migration fails,
the original data is retained; clear history explicitly to recover. Uninstalling
the app or clearing its data removes local history.

Android permits cleartext HTTP to support local and LAN APIs. HTTP traffic is
unencrypted and can be observed or modified on the network; use HTTPS for
sensitive requests. Requests time out after 30 seconds, and responses are limited
to 5 MiB. The response is available in the current session but not in history.

Debug builds need no signing setup. A release build without `android/key.properties`
is unsigned and cannot be installed or published as a signed release. Supply your
own signing configuration for distribution; never commit keys or passwords.

### Verification

```bash
flutter pub get
flutter analyze
flutter test
```

The `screens`, `services`, `theme`, and `widgets` directories separate the UI,
network/persistence logic, styling, and shared controls respectively.

## Project Structure

```text
ReqLab/
├── android/
├── assets/
│   └── images/
├── lib/
│   ├── screens/
│   ├── services/
│   ├── theme/
│   ├── widgets/
│   └── main.dart
├── test/
├── pubspec.yaml
└── README.md
```

## Contributing

Contributions are welcome!

If you have ideas, suggestions, or improvements, feel free to contribute.

1. Fork the repository.
2. Create a new branch.
3. Make your changes.
4. Commit your changes.
5. Open a Pull Request.

For bugs or feature requests, please use the [GitHub Issues](https://github.com/AbdulhakimBourges890/ReqLab/issues) section.

## Developer

**Abdulhakim Bourges**

GitHub: [@AbdulhakimBourges890](https://github.com/AbdulhakimBourges890)

## License

No license has been specified. Contact the repository owner before using or redistributing this code.

---

<p align="center">
  <strong>ReqLab</strong>
  <br />
  Built with Flutter. Made for developers.
</p>
