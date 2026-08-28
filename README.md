# cute_budget

## GitHub Pages

The workflow in `.github/workflows/deploy-pages.yml` builds and publishes the Flutter web app whenever `main` is updated. Upload this project to a GitHub repository, then choose **Settings > Pages > Source: GitHub Actions**. The app will be available at `https://YOUR-ACCOUNT.github.io/YOUR-REPOSITORY/` without your PC running.

Budget data is stored in each user's browser, so the deployed app can continue working offline after its first load.

## Use from anywhere

The Dart server listens on all network interfaces at port `8080`. The hidden
startup task launches the server and Tunnelmole automatically at sign-in.
Keep the tunnel URL private: this app currently has no login, so anyone who has
the URL can read and change the budget data.

To run it automatically in the background whenever your Windows account signs
in, with automatic retries after failures, run PowerShell once:

```powershell
.\install_budget_startup.ps1
```

The server and tunnel logs are written to `budget_server.log` and
`tunnelmole.log`. To disable automatic startup, run
`.\uninstall_budget_startup.ps1`.

The startup task uses Tunnelmole and retries the launcher up to three
times after failures.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
