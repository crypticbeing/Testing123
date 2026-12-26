# My Mac App

A native macOS application built for your team. Built with **SwiftUI** and distributed via CI.

## Getting Started

### Prerequisites
- macOS 14.0 or later
- Xcode 15.0 or later

### Build Locally

```bash
git clone https://github.com/your-org/my-mac-app.git
cd my-mac-app
swift build
```

### Run

```bash
swift run
```

Or open in Xcode:

```bash
swift package generate-xcodeproj
```

Then open `MyMacApp.xcodeproj` in Xcode and hit **Run**.

## Team Setup

1. Add teammates as collaborators on the GitHub repo
2. Configure your Apple Developer team in Xcode (Signing & Capabilities)
3. Push a branch → open a Pull Request → CI builds & signs → merge to deploy

## Distribution

Each release is built, signed, and notarized via GitHub Actions. Teammates can install from the GitHub Releases page or via your internal Homebrew tap.

## License

MIT
