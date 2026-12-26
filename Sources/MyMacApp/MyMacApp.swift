import SwiftUI

@main
struct MyMacApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unifiedCompact)
    }
}

struct ContentView: View {
    @State private var serverURL = "https://api.example.com"
    @State private var status = "Ready"
    @State private var isConnected = false

    var body: some View {
        VStack(spacing: 24) {
            // Header
            HStack {
                Image(systemName: "macbook.and.desktop")
                    .font(.system(size: 40))
                    .foregroundColor(.accentColor)

                VStack(alignment: .leading, spacing: 4) {
                    Text("My Mac App")
                        .font(.title2.bold())
                    Text("Team collaboration tool")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                ConnectionBadge(isConnected: isConnected)
            }

            Divider()

            // Configuration
            VStack(alignment: .leading, spacing: 8) {
                Text("Team Server")
                    .font(.headline)

                TextField("API endpoint", text: $serverURL)
                    .textFieldStyle(.roundedBorder)
                    .disabled(isConnected)

                Button {
                    Task {
                        isConnected.toggle()
                        status = isConnected ? "Connected to \(serverURL)" : "Disconnected"

                        if isConnected {
                            // Simulate connection
                            try? await Task.sleep(nanoseconds: 800_000_000)
                            status = "Connected"
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: isConnected ? "disconnect" : "connect")
                        Text(isConnected ? "Disconnect" : "Connect")
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(serverURL.isEmpty)
            }
            .padding(.horizontal)

            Divider()

            // Status
            VStack(alignment: .leading, spacing: 8) {
                Text("Status")
                    .font(.headline)

                HStack {
                    Circle()
                        .fill(isConnected ? Color.green : Color.gray)
                        .frame(width: 10, height: 10)

                    Text(status)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal)

            Spacer()
        }
        .padding(40)
        .frame(minWidth: 500, minHeight: 400)
    }
}

struct ConnectionBadge: View {
    let isConnected: Bool

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(isConnected ? Color.green : Color.red)
                .frame(width: 8, height: 8)

            Text(isConnected ? "Online" : "Offline")
                .font(.caption.bold())
                .foregroundStyle(isConnected ? .green : .red)
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill((isConnected ? Color.green : Color.red).opacity(0.15))
        )
    }
}

#Preview {
    ContentView()
}
