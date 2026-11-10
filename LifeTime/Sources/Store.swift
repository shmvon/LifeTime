import Foundation
import Combine
import AppKit

public struct SchemeItem: Identifiable, Hashable {
    public var id: String { fileName }
    public let fileName: String      // e.g. "healthy-lifestyle"
    public let displayName: String   // e.g. "Healthy lifestyle"
}

public final class SchemeStore: ObservableObject {
    public static let shared = SchemeStore()
    @Published public var availableSchemes: [SchemeItem] = []
    @Published public var activeSchemeId: String = "healthy-lifestyle"
    @Published public var currentScheme: Scheme?
    @Published public var warnings: [ParseWarning] = []

    public let schemesDirectory: URL
    private var source: DispatchSourceFileSystemObject?
    private var dirFileDescriptor: Int32 = -1

    public init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("LifeTime/schemes", isDirectory: true)
        self.schemesDirectory = dir

        setupDirectory()
        refreshList()
        loadActiveScheme()
        startWatching()
    }

    private func setupDirectory() {
        let fm = FileManager.default
        if !fm.fileExists(atPath: schemesDirectory.path) {
            try? fm.createDirectory(at: schemesDirectory, withIntermediateDirectories: true)
        }

        // Clean out deprecated schemes if present
        let deprecated = ["standard-week", "deep-work", "balanced-health"]
        for old in deprecated {
            let f = schemesDirectory.appendingPathComponent("\(old).lifetime")
            if fm.fileExists(atPath: f.path) {
                try? fm.removeItem(at: f)
            }
        }

        // Seed new pre-defined schemes
        for (name, content) in SchemeTemplates.allPredefined {
            let targetFile = schemesDirectory.appendingPathComponent("\(name).lifetime")
            if !fm.fileExists(atPath: targetFile.path) {
                try? content.write(to: targetFile, atomically: true, encoding: .utf8)
            }
        }
    }

    public func refreshList() {
        let fm = FileManager.default
        var items: [SchemeItem] = []

        if let files = try? fm.contentsOfDirectory(atPath: schemesDirectory.path) {
            let schemeFiles = files.filter { $0.hasSuffix(".lifetime") || $0.hasSuffix(".txt") }.sorted()
            for file in schemeFiles {
                let baseName = (file as NSString).deletingPathExtension
                let fileURL = schemesDirectory.appendingPathComponent(file)
                var title = baseName.replacingOccurrences(of: "-", with: " ").capitalized
                if let content = try? String(contentsOf: fileURL, encoding: .utf8) {
                    title = SchemeParser.extractSchemeName(from: content, defaultName: title)
                }
                items.append(SchemeItem(fileName: baseName, displayName: title))
            }
        }

        // Fallback default list if empty
        if items.isEmpty {
            items = SchemeTemplates.allPredefined.map { item in
                let title = SchemeParser.extractSchemeName(from: item.content, defaultName: item.id)
                return SchemeItem(fileName: item.id, displayName: title)
            }
        }

        DispatchQueue.main.async {
            self.availableSchemes = items
        }
    }

    public func createNewScheme(fileName: String, templateContent: String) {
        let cleanName = fileName.lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: ".lifetime", with: "")
        let targetFile = schemesDirectory.appendingPathComponent("\(cleanName).lifetime")
        try? templateContent.write(to: targetFile, atomically: true, encoding: .utf8)
        refreshList()
        selectScheme(cleanName)
    }

    public func currentSchemeText() -> String {
        let candidateLifetime = schemesDirectory.appendingPathComponent("\(activeSchemeId).lifetime")
        let candidateTxt = schemesDirectory.appendingPathComponent("\(activeSchemeId).txt")
        let url = FileManager.default.fileExists(atPath: candidateLifetime.path) ? candidateLifetime : candidateTxt

        if let text = try? String(contentsOf: url, encoding: .utf8) {
            return text
        }
        return fallbackText(for: activeSchemeId)
    }

    public func saveSchemeText(_ newText: String) {
        let targetFile = schemesDirectory.appendingPathComponent("\(activeSchemeId).lifetime")
        try? newText.write(to: targetFile, atomically: true, encoding: .utf8)
        refreshList()
        loadScheme(named: activeSchemeId)
    }

    public func loadScheme(named name: String) {
        let candidateLifetime = schemesDirectory.appendingPathComponent("\(name).lifetime")
        let candidateTxt = schemesDirectory.appendingPathComponent("\(name).txt")
        let url = FileManager.default.fileExists(atPath: candidateLifetime.path) ? candidateLifetime : candidateTxt

        var contentText: String? = nil
        if FileManager.default.fileExists(atPath: url.path) {
            contentText = try? String(contentsOf: url, encoding: .utf8)
        } else {
            contentText = fallbackText(for: name)
        }

        guard let text = contentText else { return }
        let res = SchemeParser.parse(text: text, defaultName: name)
        DispatchQueue.main.async {
            self.activeSchemeId = name
            self.currentScheme = res.scheme
            self.warnings = res.warnings
        }
    }

    public func loadActiveScheme() {
        let saved = UserDefaults.standard.string(forKey: "activeSchemeName") ?? "healthy-lifestyle"
        loadScheme(named: saved)
    }

    public func selectScheme(_ name: String) {
        UserDefaults.standard.set(name, forKey: "activeSchemeName")
        loadScheme(named: name)
    }

    private func fallbackText(for name: String) -> String {
        if let match = SchemeTemplates.allPredefined.first(where: { $0.id == name }) {
            return match.content
        }
        return SchemeTemplates.baselineNewScheme
    }

    private func startWatching() {
        let fd = open(schemesDirectory.path, O_EVTONLY)
        guard fd >= 0 else { return }
        self.dirFileDescriptor = fd

        let src = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: [.write, .extend, .attrib, .link], queue: .main)
        src.setEventHandler { [weak self] in
            self?.refreshList()
            if let active = self?.activeSchemeId {
                self?.loadScheme(named: active)
            }
        }
        src.setCancelHandler {
            close(fd)
        }
        src.resume()
        self.source = src
    }

    deinit {
        source?.cancel()
    }
}
