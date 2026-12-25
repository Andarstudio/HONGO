import SwiftUI
import WebKit

struct WebViewContainer: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        attach(v)
        return v
    }

    func updateUIView(_ v: UIView, context: Context) { attach(v) }

    private func attach(_ v: UIView) {
        guard webView.superview !== v else { return }
        v.subviews.forEach { $0.removeFromSuperview() }
        webView.frame = v.bounds
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        v.addSubview(webView)
    }
}

struct ContentView: View {
    @EnvironmentObject var model: BrowserModel
    @AppStorage("theme") private var theme = "black"
    @State private var sheet: Sheet?

    enum Sheet: String, Identifiable {
        case tabs, bookmarks, history, settings
        var id: String { rawValue }
    }

    var body: some View {
        VStack(spacing: 0) {
            if let tab = model.current {
                AddressBar(tab: tab)
                WebViewContainer(webView: tab.webView).id(tab.id)
                Divider()
                BottomBar(tab: tab, sheet: $sheet)
            } else {
                Spacer()
            }
        }
        .background(theme == "light" ? Color.white : Color.black)
        .sheet(item: $sheet) { s in
            Group {
                switch s {
                case .tabs: TabsView()
                case .bookmarks: BookmarksView()
                case .history: HistoryView()
                case .settings: SettingsView()
                }
            }
            .environmentObject(model)
            .preferredColorScheme(theme == "light" ? .light : .dark)
        }
    }
}

struct AddressBar: View {
    @EnvironmentObject var model: BrowserModel
    @ObservedObject var tab: Tab
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                if tab.isPrivate { Image(systemName: "eye.slash") }
                TextField("Search or enter address", text: $text)
                    .focused($focused)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.webSearch)
                    .submitLabel(.go)
                    .onSubmit { model.go(text, in: tab); focused = false }
                Button { tab.webView.reload() } label: { Image(systemName: "arrow.clockwise") }
            }
            .padding(10)
            .background(Color.gray.opacity(0.2))
            .cornerRadius(10)
            .padding(.horizontal, 10)
            .padding(.top, 6)
            ProgressView(value: tab.progress).opacity(tab.progress < 1 ? 1 : 0)
        }
        .onChange(of: tab.urlString) { new in if !focused { text = new } }
        .onAppear { text = tab.urlString }
    }
}

struct BottomBar: View {
    @EnvironmentObject var model: BrowserModel
    @ObservedObject var tab: Tab
    @Binding var sheet: ContentView.Sheet?

    var body: some View {
        HStack {
            Button { tab.webView.goBack() } label: { Image(systemName: "chevron.left") }
                .disabled(!tab.canGoBack)
            Spacer()
            Button { tab.webView.goForward() } label: { Image(systemName: "chevron.right") }
                .disabled(!tab.canGoForward)
            Spacer()
            Button { sheet = .bookmarks } label: { Image(systemName: "book") }
            Spacer()
            Button { sheet = .tabs } label: {
                Text("\(model.tabs.count)").font(.footnote.bold()).padding(6)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(lineWidth: 1.5))
            }
            Spacer()
            Menu {
                Button("New Tab") { model.newTab() }
                Button("New Private Tab") { model.newTab(isPrivate: true) }
                Button("Quick Close (private tabs)", role: .destructive) { model.quickClose() }
                Button("Bookmark This Page") {
                    if let u = tab.webView.url { _ = model.addBookmark(name: tab.title, address: u.absoluteString) }
                }
                Button("History") { sheet = .history }
                Button("Settings") { sheet = .settings }
            } label: { Image(systemName: "ellipsis.circle") }
        }
        .font(.title3)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }
}

struct TabRow: View {
    @ObservedObject var tab: Tab
    let selected: Bool

    var body: some View {
        HStack {
            if tab.isPrivate { Image(systemName: "eye.slash") }
            VStack(alignment: .leading) {
                Text(tab.title).lineLimit(1)
                Text(tab.urlString).font(.caption).foregroundColor(.secondary).lineLimit(1)
            }
            Spacer()
            if selected { Image(systemName: "checkmark") }
        }
    }
}

struct TabsView: View {
    @EnvironmentObject var model: BrowserModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(model.tabs) { t in
                    TabRow(tab: t, selected: t.id == model.currentID)
                        .contentShape(Rectangle())
                        .onTapGesture { model.currentID = t.id; dismiss() }
                }
                .onDelete { offsets in
                    offsets.map { model.tabs[$0] }.forEach { model.close($0) }
                }
            }
            .navigationTitle("Tabs")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                ToolbarItemGroup(placement: .bottomBar) {
                    Button("New") { model.newTab(); dismiss() }
                    Button("Private") { model.newTab(isPrivate: true); dismiss() }
                    Button("Quick Close", role: .destructive) { model.quickClose(); dismiss() }
                }
            }
        }
    }
}

struct BookmarksView: View {
    @EnvironmentObject var model: BrowserModel
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var domain = ""
    @State private var folder = ""
    @State private var error = ""

    private var folderNames: [String] {
        Array(Set(model.bookmarks.map { $0.folder })).sorted()
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Add website") {
                    TextField("Name", text: $name)
                    TextField("Domain (example.com)", text: $domain)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                    TextField("Folder (optional)", text: $folder)
                    Button("Add") {
                        if model.addBookmark(name: name, address: domain, folder: folder) {
                            name = ""; domain = ""; error = ""
                        } else {
                            error = "Enter a valid domain."
                        }
                    }
                    if !error.isEmpty { Text(error).foregroundColor(.red) }
                }
                ForEach(folderNames, id: \.self) { f in
                    Section(f.isEmpty ? "Bookmarks" : f) {
                        let items = model.bookmarks.filter { $0.folder == f }
                        ForEach(items) { b in
                            Button {
                                if let t = model.current { model.go(b.url, in: t) }
                                dismiss()
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(b.name)
                                    Text(b.url).font(.caption).foregroundColor(.secondary)
                                }
                            }
                        }
                        .onDelete { offsets in
                            let ids = offsets.map { items[$0].id }
                            model.bookmarks.removeAll { ids.contains($0.id) }
                        }
                    }
                }
            }
            .navigationTitle("Bookmarks")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

struct HistoryView: View {
    @EnvironmentObject var model: BrowserModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(model.history) { h in
                Button {
                    if let t = model.current { model.go(h.url, in: t) }
                    dismiss()
                } label: {
                    VStack(alignment: .leading) {
                        Text(h.title).lineLimit(1)
                        Text(h.url).font(.caption).foregroundColor(.secondary).lineLimit(1)
                    }
                }
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Clear", role: .destructive) { model.history = [] }
                }
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var model: BrowserModel
    @AppStorage("theme") private var theme = "black"
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Picker("Search engine", selection: $model.engine) {
                    ForEach(SearchEngine.allCases) { Text($0.rawValue).tag($0) }
                }
                Picker("Theme", selection: $theme) {
                    Text("Black").tag("black")
                    Text("Light").tag("light")
                }
                Section("About") {
                    Text("HONGO for iOS uses Apple's WebKit. Browse Beyond.")
                }
            }
            .navigationTitle("Settings")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
