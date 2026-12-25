import SwiftUI
import WebKit

struct Bookmark: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var url: String
    var folder: String
}

struct HistoryItem: Codable, Identifiable {
    var id = UUID()
    var title: String
    var url: String
    var date: Date
}

enum SearchEngine: String, CaseIterable, Identifiable {
    case duckduckgo = "DuckDuckGo"
    case brave = "Brave Search"
    case startpage = "Startpage"
    var id: String { rawValue }
    var template: String {
        switch self {
        case .duckduckgo: return "https://duckduckgo.com/?q="
        case .brave: return "https://search.brave.com/search?q="
        case .startpage: return "https://www.startpage.com/do/search?q="
        }
    }
}

private func loadJSON<T: Decodable>(_ key: String, _ fallback: T) -> T {
    guard let d = UserDefaults.standard.data(forKey: key),
          let v = try? JSONDecoder().decode(T.self, from: d) else { return fallback }
    return v
}

private func storeJSON<T: Encodable>(_ key: String, _ value: T) {
    if let d = try? JSONEncoder().encode(value) { UserDefaults.standard.set(d, forKey: key) }
}

final class Tab: NSObject, ObservableObject, Identifiable, WKNavigationDelegate {
    let id = UUID()
    let isPrivate: Bool
    let webView: WKWebView
    @Published var title = "New Tab"
    @Published var urlString = ""
    @Published var progress: Double = 0
    @Published var canGoBack = false
    @Published var canGoForward = false
    var onVisit: ((Tab) -> Void)?
    private var observers: [NSKeyValueObservation] = []

    init(isPrivate: Bool) {
        self.isPrivate = isPrivate
        let cfg = WKWebViewConfiguration()
        // Private tabs use a non-persistent store: nothing is written to disk.
        cfg.websiteDataStore = isPrivate ? WKWebsiteDataStore.nonPersistent() : WKWebsiteDataStore.default()
        self.webView = WKWebView(frame: .zero, configuration: cfg)
        super.init()
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        observers = [
            webView.observe(\.title) { [weak self] w, _ in
                DispatchQueue.main.async { self?.title = w.title ?? "New Tab" }
            },
            webView.observe(\.url) { [weak self] w, _ in
                DispatchQueue.main.async { self?.urlString = w.url?.absoluteString ?? "" }
            },
            webView.observe(\.estimatedProgress) { [weak self] w, _ in
                DispatchQueue.main.async { self?.progress = w.estimatedProgress }
            },
            webView.observe(\.canGoBack) { [weak self] w, _ in
                DispatchQueue.main.async { self?.canGoBack = w.canGoBack }
            },
            webView.observe(\.canGoForward) { [weak self] w, _ in
                DispatchQueue.main.async { self?.canGoForward = w.canGoForward }
            }
        ]
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        onVisit?(self)
    }
}

final class BrowserModel: ObservableObject {
    @Published var tabs: [Tab] = []
    @Published var currentID: UUID?
    @Published var bookmarks: [Bookmark] { didSet { storeJSON("bookmarks", bookmarks) } }
    @Published var history: [HistoryItem] { didSet { storeJSON("history", history) } }
    @Published var engine: SearchEngine {
        didSet { UserDefaults.standard.set(engine.rawValue, forKey: "engine") }
    }

    init() {
        bookmarks = loadJSON("bookmarks", [Bookmark]())
        history = loadJSON("history", [HistoryItem]())
        engine = SearchEngine(rawValue: UserDefaults.standard.string(forKey: "engine") ?? "") ?? .duckduckgo
        newTab()
    }

    var current: Tab? { tabs.first { $0.id == currentID } }

    @discardableResult
    func newTab(isPrivate: Bool = false) -> Tab {
        let t = Tab(isPrivate: isPrivate)
        t.onVisit = { [weak self] tab in self?.record(tab) }
        tabs.append(t)
        currentID = t.id
        return t
    }

    func close(_ t: Tab) {
        tabs.removeAll { $0.id == t.id }
        if tabs.isEmpty { newTab() } else if current == nil { currentID = tabs.last?.id }
    }

    /// Quick Close: drops every private tab; their non-persistent data store goes with them.
    func quickClose() {
        tabs.removeAll { $0.isPrivate }
        if tabs.isEmpty { newTab() } else if current == nil { currentID = tabs.last?.id }
    }

    func resolve(_ input: String) -> URL {
        let s = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if !s.contains(" "), s.contains("."),
           let u = URL(string: s.contains("://") ? s : "https://" + s) { return u }
        let q = s.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? s
        return URL(string: engine.template + q) ?? URL(string: "https://duckduckgo.com")!
    }

    func go(_ input: String, in tab: Tab) {
        tab.webView.load(URLRequest(url: resolve(input)))
    }

    private func record(_ tab: Tab) {
        guard !tab.isPrivate, let url = tab.webView.url?.absoluteString else { return }
        history.insert(HistoryItem(title: tab.webView.title ?? url, url: url, date: Date()), at: 0)
        if history.count > 500 { history.removeLast(history.count - 500) }
    }

    func addBookmark(name: String, address: String, folder: String = "") -> Bool {
        let a = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !a.isEmpty, !a.contains(" "),
              let u = URL(string: a.contains("://") ? a : "https://" + a),
              let host = u.host, host.contains(".") || host == "localhost" else { return false }
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        bookmarks.append(Bookmark(name: n.isEmpty ? host : n, url: u.absoluteString,
                                  folder: folder.trimmingCharacters(in: .whitespacesAndNewlines)))
        return true
    }
}
