import SwiftUI

struct AppView: View {
    @StateObject private var viewModel = AppViewModel()
    @State private var selectedBrandId: UUID?

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            Group {
                if let brand = viewModel.brands.first(where: { $0.id == selectedBrandId }) {
                    BrandDashboardView(brand: brand, viewModel: viewModel)
                } else {
                    WelcomeView(viewModel: viewModel)
                }
            }
        }
        .frame(minWidth: 900, minHeight: 600)
        .onAppear {
            if selectedBrandId == nil, let first = viewModel.brands.first {
                selectedBrandId = first.id
            }
        }
    }

    private var sidebar: some View {
        List(selection: $selectedBrandId) {
            Section("Brands") {
                ForEach(viewModel.brands) { brand in
                    BrandRow(brand: brand)
                        .tag(brand.id)
                }
                .onDelete { offsets in
                    offsets.map { viewModel.brands[$0] }.forEach(viewModel.deleteBrand)
                }

                Button {
                    showingAddBrand = true
                } label: {
                    Label("Add Brand", systemImage: "plus")
                }
            }

            Section("Global") {
                Label("All Follow-ups (\(viewModel.openFollowUps.count))", systemImage: "flag.circle")
                    .foregroundStyle(.secondary)
                    .onTapGesture {
                        selectedBrandId = nil
                    }
            }
        }
        .listStyle(.sidebar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddBrand = true
                } label: {
                    Image(systemName: "plus")
                }
                .help("Add Brand")
            }
        }
        .sheet(isPresented: $showingAddBrand) {
            AddBrandView(viewModel: viewModel)
        }
    }

    @State private var showingAddBrand = false
}

private struct BrandRow: View {
    let brand: Brand

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(brand.accentColor)
                .frame(width: 10, height: 10)
            Text(brand.name)
                .font(.body)
            Spacer()
            Text("\(refCount(for: brand))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func refCount(for brand: Brand) -> Int {
        // placeholder; computed properly in dashboard
        0
    }
}

private struct WelcomeView: View {
    let viewModel: AppViewModel

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "building.2")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)

            Text("Design Hub")
                .font(.largeTitle.bold())

            Text("Pick a brand from the sidebar to see its references, follow-ups and notes in one place.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            if viewModel.brands.isEmpty {
                Button("Add your first brand") {
                    // handled by parent sheet binding
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct AppView_Previews: PreviewProvider {
    static var previews: some View {
        AppView()
    }
}
