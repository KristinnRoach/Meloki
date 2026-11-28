import AppKit
import UniformTypeIdentifiers

/// A folder of user-imported files (sounds or songs).
/// Files are copied in, so they keep working if the original moves (and the sandbox needs no bookmarks).
struct FileLibrary {
    let directory: URL
    let fileTypes: [UTType]

    init(directory: URL, fileTypes: [UTType]) {
        self.directory = directory
        self.fileTypes = fileTypes
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    /// File names, sorted for display.
    func fileNames() -> [String] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? []
        return names.filter { !$0.hasPrefix(".") }.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    func url(for fileName: String) -> URL {
        directory.appending(path: fileName)
    }

    /// Copies a file in, replacing any file with the same name. Returns the copy's name.
    @discardableResult
    func add(_ source: URL) throws -> String {
        let destination = url(for: source.lastPathComponent)
        if source.standardizedFileURL != destination.standardizedFileURL {
            // Copy next to the destination first, so a failed copy never loses the existing file.
            let staged = directory.appending(path: ".import-\(UUID().uuidString)")
            try FileManager.default.copyItem(at: source, to: staged)
            _ = try FileManager.default.replaceItemAt(destination, withItemAt: staged)
        }
        return destination.lastPathComponent
    }

    /// Lets the user pick files to add. Returns the names of the added files.
    @MainActor
    func addFromOpenPanel() -> [String] {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = fileTypes
        panel.allowsMultipleSelection = true
        NSApp.activate()
        guard panel.runModal() == .OK else { return [] }
        return panel.urls.compactMap { try? add($0) }
    }

    @MainActor
    func showInFinder() {
        NSWorkspace.shared.open(directory)
    }
}
