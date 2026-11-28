import Foundation
import Testing
@testable import MelokiKit

struct FileLibraryTests {
    let library = FileLibrary(
        directory: .temporaryDirectory.appending(path: "MelokiTests-\(UUID().uuidString)"),
        fileTypes: []
    )

    @Test func addCopiesAndReplacesByName() throws {
        let source = URL.temporaryDirectory.appending(path: "Song \(UUID().uuidString).mid")
        try Data("one".utf8).write(to: source)
        try library.add(source)
        try Data("two".utf8).write(to: source)
        let name = try library.add(source)

        #expect(library.fileNames() == [name])
        #expect(try Data(contentsOf: library.url(for: name)) == Data("two".utf8))
    }
}

extension FileLibraryTests {
    @Test func addingAFileFromTheLibraryKeepsIt() throws {
        let source = URL.temporaryDirectory.appending(path: "Sound \(UUID().uuidString).sf2")
        try Data("bank".utf8).write(to: source)
        let name = try library.add(source)

        try library.add(library.url(for: name))
        #expect(try Data(contentsOf: library.url(for: name)) == Data("bank".utf8))
    }
}
