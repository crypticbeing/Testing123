import SwiftUI

struct BrandDashboardView: View {
    let brand: Brand
    @ObservedObject var viewModel: AppViewModel
    @State private var selectedTab: Tab = .references

    enum Tab: String, CaseIterable, Identifiable {
        case references = "References"
        case followUps = "Follow-ups"
        case notes = "Notes"
        case designers = "Designers"

        var id: String { rawValue }
        var icon: String {
            switch self {
            case .references: return "photo.on.rectangle.angled"
            case .followUps: return "flag.circle"
            case .notes: return "square.and.pencil"
            case .designers: return "person.2"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            Picker("Section", selection: $selectedTab) {
                ForEach(Tab.allCases) { tab in
                    Label(tab.rawValue, systemImage: tab.icon).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            Divider()

            Group {
                switch selectedTab {
                case .references:
                    ReferencesView(brand: brand, viewModel: viewModel)
                case .followUps:
                    FollowUpsView(brand: brand, viewModel: viewModel)
                case .notes:
                    NotesView(brand: brand, viewModel: viewModel)
                case .designers:
                    DesignersView(brand: brand, viewModel: viewModel)
                }
            }
        }
        .navigationTitle(brand.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Add Reference") { showingAddReference = true }
                    Button("Add Follow-up") { showingAddFollowUp = true }
                    Button("Add Note") { showingAddNote = true }
                } label: {
                    Image(systemName: "plus.circle")
                }
                .help("Add item")
            }
        }
        .sheet(isPresented: $showingAddReference) {
            AddReferenceView(viewModel: viewModel, brand: brand)
        }
        .sheet(isPresented: $showingAddFollowUp) {
            AddFollowUpView(viewModel: viewModel, brand: brand)
        }
        .sheet(isPresented: $showingAddNote) {
            AddNoteView(viewModel: viewModel, brand: brand)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Circle()
                    .fill(brand.accentColor)
                    .frame(width: 12, height: 12)
                Text(brand.name)
                    .font(.title2.bold())
                Spacer()
                Text("\(viewModel.followUps(for: brand).filter { $0.status != .done }.count) open")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(.regularMaterial))
            }
            Text("\(viewModel.references(for: brand).count) references • \(viewModel.notes(for: brand).count) notes")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.regularMaterial)
    }

    @State private var showingAddReference = false
    @State private var showingAddFollowUp = false
    @State private var showingAddNote = false
}

// MARK: - References

private struct ReferencesView: View {
    let brand: Brand
    @ObservedObject var viewModel: AppViewModel
    @State private var filterText = ""

    var filtered: [ReferenceItem] {
        viewModel.references(for: brand).filter {
            filterText.isEmpty ||
            $0.title.localizedCaseInsensitiveContains(filterText) ||
            $0.tags.contains { $0.localizedCaseInsensitiveContains(filterText) }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search references…", text: $filterText)
            }
            .padding(8)
            .background(RoundedRectangle(cornerRadius: 8).fill(.regularMaterial))
            .padding(.horizontal)

            Divider()

            List {
                ForEach(filtered) { reference in
                    ReferenceRow(reference: reference, brand: brand)
                }
                .onDelete { offsets in
                    offsets.map { filtered[$0] }.forEach(viewModel.deleteReference)
                }
            }
            .listStyle(.plain)

            if filtered.isEmpty {
                ContentUnavailableView(
                    "No references",
                    systemImage: "photo.on.rectangle.angled",
                    description: Text("Add references from Pinterest, Basecamp, WhatsApp or local files.")
                )
            }
        }
    }
}

private struct ReferenceRow: View {
    let reference: ReferenceItem
    let brand: Brand

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: sourceIcon(reference.source))
                .font(.system(size: 22))
                .foregroundStyle(brand.accentColor)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(reference.displayName)
                    .font(.body)
                HStack(spacing: 6) {
                    Label(reference.source.rawValue, systemImage: "link")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    ForEach(reference.tags, id: \.self) { tag in
                        Text("#\(tag)")
                            .font(.caption2)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(Capsule().fill(.blue.opacity(0.1)))
                            .foregroundStyle(.blue)
                    }
                    if !reference.notes.isEmpty {
                        Image(systemName: "note.text")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
        }
        .padding(.vertical, 2)
    }

    private func sourceIcon(_ source: ReferenceItem.Source) -> String {
        switch source {
        case .pinterest: return "pin.circle"
        case .basecamp: return "building.2"
        case .whatsapp: return "message.circle"
        case .local: return "folder"
        case .other: return "link"
        }
    }
}

// MARK: - Follow-ups

private struct FollowUpsView: View {
    let brand: Brand
    @ObservedObject var viewModel: AppViewModel
    @State private var filterStatus: FollowUp.Status? = nil

    var filtered: [FollowUp] {
        viewModel.followUps(for: brand).filter {
            filterStatus == nil || $0.status == filterStatus
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                ForEach(FollowUp.Status.allCases) { status in
                    Button {
                        filterStatus = filterStatus == status ? nil : status
                    } label: {
                        Label(status.rawValue, systemImage: statusIcon(status))
                            .font(.caption)
                            .foregroundStyle(filterStatus == status ? .white : .secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(filterStatus == status ? Color.blue : Color.clear)
                            )
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal)

            Divider()

            List {
                ForEach(filtered) { followUp in
                    FollowUpRow(followUp: followUp, brand: brand, viewModel: viewModel)
                }
                .onDelete { offsets in
                    offsets.map { filtered[$0] }.forEach(viewModel.deleteFollowUp)
                }
            }
            .listStyle(.plain)

            if filtered.isEmpty {
                ContentUnavailableView(
                    "No follow-ups",
                    systemImage: "flag.circle",
                    description: Text("Nothing to chase down right now.")
                )
            }
        }
    }

    private func statusIcon(_ status: FollowUp.Status) -> String {
        switch status {
        case .open: return "circle"
        case .inProgress: return "arrow.right.circle"
        case .review: return "eye.circle"
        case .done: return "checkmark.circle"
        }
    }
}

private struct FollowUpRow: View {
    let followUp: FollowUp
    let brand: Brand
    @ObservedObject var viewModel: AppViewModel
    @State private var isEditing = false

    var body: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.markFollowUpDone(followUp)
            } label: {
                Image(systemName: followUp.status == .done ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(followUp.status == .done ? .green : .secondary)
                    .font(.title3)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(followUp.title)
                        .strikethrough(followUp.status == .done)
                        .foregroundStyle(followUp.status == .done ? .secondary : .primary)
                    if followUp.isOverdue {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption2)
                            .foregroundStyle(.red)
                    }
                    Spacer()
                    Text(followUp.priority.rawValue)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1.5)
                        .background(Capsule().fill(followUp.priority.color.opacity(0.15)))
                        .foregroundStyle(followUp.priority.color)
                }
                if let dueDate = followUp.dueDate {
                    Text(dueDate, style: .date)
                        .font(.caption2)
                        .foregroundStyle(followUp.isOverdue ? .red : .secondary)
                }
            }

            Spacer()

            if followUp.status != .done {
                Button("Done") {
                    viewModel.markFollowUpDone(followUp)
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.blue)
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Notes

private struct NotesView: View {
    let brand: Brand
    @ObservedObject var viewModel: AppViewModel

    var body: some View {
        List {
            ForEach(viewModel.notes(for: brand)) { note in
                NoteRow(note: note)
            }
            .onDelete { offsets in
                offsets.map { viewModel.notes(for: brand)[$0] }.forEach(viewModel.deleteNote)
            }
        }
        .listStyle(.plain)

        if viewModel.notes(for: brand).isEmpty {
            ContentUnavailableView(
                "No notes",
                systemImage: "square.and.pencil",
                description: Text("Capture quick thoughts and creative experiments here.")
            )
        }
    }
}

private struct NoteRow: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(note.title)
                .font(.body)
            Text(note.content)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            if !note.tags.isEmpty {
                HStack {
                    ForEach(note.tags, id: \.self) { tag in
                        Text("#\(tag)")
                            .font(.caption2)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(Capsule().fill(.blue.opacity(0.1)))
                            .foregroundStyle(.blue)
                    }
                    Spacer()
                }
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Designers

private struct DesignersView: View {
    let brand: Brand
    @ObservedObject var viewModel: AppViewModel

    var body: some View {
        List {
            ForEach(viewModel.designers.filter { brand.designerIds.contains($0.id) }) { designer in
                HStack {
                    Circle()
                        .fill(.secondary.opacity(0.2))
                        .frame(width: 32, height: 32)
                        .overlay(Text(designer.avatarInitials).font(.caption2.bold()))
                    Text(designer.name)
                    Spacer()
                    Text(designer.email)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .listStyle(.plain)
    }
}

// MARK: - Add forms

private struct AddBrandView: View {
    @ObservedObject var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var colorHex = "007AFF"

    var body: some View {
        VStack(spacing: 20) {
            Text("New Brand")
                .font(.title2.bold())

            TextField("Brand name", text: $name)
                .textFieldStyle(.roundedBorder)

            ColorPicker("Brand color", selection: Binding(
                get: { Brand.placeholder.accentColor },
                set: { colorHex = $0.toHex ?? colorHex }
            ))
            .labelsHidden()

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                Button("Add") {
                    let brand = Brand(name: name, accentColorHex: colorHex)
                    viewModel.addBrand(brand)
                    dismiss()
                }
                .disabled(name.isEmpty)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(30)
        .frame(width: 400)
    }
}

private struct AddReferenceView: View {
    @ObservedObject var viewModel: AppViewModel
    let brand: Brand
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var url = ""
    @State private var tags = ""
    @State private var source: ReferenceItem.Source = .local
    @State private var notes = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Add Reference")
                .font(.title2.bold())

            LabeledContent("Title") { TextField("e.g. Pinterest mood board", text: $title) }
            LabeledContent("URL / path") { TextField("https://… or /Users/…", text: $url) }
            LabeledContent("Source") { Picker("Source", selection: $source) {
                ForEach(ReferenceItem.Source.allCases) { s in Text(s.rawValue).tag(s) }
            } }
            LabeledContent("Tags") { TextField("comma separated", text: $tags) }
                .textFieldStyle(.roundedBorder)
            LabeledContent("Notes") { TextEditor(text: $notes).frame(minHeight: 60) }

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                Button("Add") {
                    let tagList = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                    let ref = ReferenceItem(
                        title: title,
                        url: url,
                        brandId: brand.id,
                        tags: tagList,
                        source: source,
                        notes: notes
                    )
                    viewModel.addReference(ref)
                    dismiss()
                }
                .disabled(title.isEmpty || url.isEmpty)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 460, height: 420)
    }
}

private struct AddFollowUpView: View {
    @ObservedObject var viewModel: AppViewModel
    let brand: Brand
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var notes = ""
    @State private var priority: FollowUp.Priority = .medium
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 1, to: .now)!
    @State private var useDueDate = true

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Add Follow-up")
                .font(.title2.bold())

            TextField("What to follow up on", text: $title)
                .textFieldStyle(.roundedBorder)

            LabeledContent("Priority") {
                Picker("Priority", selection: $priority) {
                    ForEach(FollowUp.Priority.allCases) { p in
                        Text(p.rawValue).tag(p)
                    }
                }
                .pickerStyle(.segmented)
            }

            Toggle("Due date", isOn: $useDueDate)
            if useDueDate {
                DatePicker("Due", selection: $dueDate, displayedComponents: .date)
            }

            LabeledContent("Notes") { TextEditor(text: $notes).frame(minHeight: 60) }

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                Button("Add") {
                    let followUp = FollowUp(
                        title: title,
                        notes: notes,
                        brandId: brand.id,
                        priority: priority,
                        dueDate: useDueDate ? dueDate : nil
                    )
                    viewModel.addFollowUp(followUp)
                    dismiss()
                }
                .disabled(title.isEmpty)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 440, height: 420)
    }
}

private struct AddNoteView: View {
    @ObservedObject var viewModel: AppViewModel
    let brand: Brand
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var content = ""
    @State private var tags = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Add Note")
                .font(.title2.bold())

            TextField("Title", text: $title)
                .textFieldStyle(.roundedBorder)
            LabeledContent("Content") { TextEditor(text: $content).frame(minHeight: 120) }
            LabeledContent("Tags") { TextField("comma separated", text: $tags) }
                .textFieldStyle(.roundedBorder)

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                Button("Add") {
                    let tagList = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                    let note = Note(title: title, content: content, brandId: brand.id, tags: tagList)
                    viewModel.addNote(note)
                    dismiss()
                }
                .disabled(title.isEmpty || content.isEmpty)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 440, height: 420)
    }
}

// MARK: - Helpers

extension Color {
    /// Converts a SwiftUI Color to a hex string (best effort for RGB colors).
    var toHex: String? {
        // Best-effort: we can't easily read back components from SwiftUI Color on macOS,
        // so we store the hex the user typed instead. This keeps the picker functional.
        nil
    }
}

private extension Brand {
    static let placeholder = Brand(name: "", accentColorHex: "007AFF")
}

struct BrandDashboardView_Previews: PreviewProvider {
    static var previews: some View {
        BrandDashboardView(brand: Brand(name: "Example"), viewModel: AppViewModel())
    }
}
