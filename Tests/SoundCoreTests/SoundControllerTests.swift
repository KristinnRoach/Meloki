import Foundation
import SoundCore
import Testing

// Serialized: tests share one defaults suite.
@MainActor
@Suite(.serialized)
struct SoundControllerTests {
    let defaults: UserDefaults

    init() {
        let suite = "SoundCoreTests.SoundController"
        UserDefaults().removePersistentDomain(forName: suite)
        defaults = UserDefaults(suiteName: suite)!
    }

    private let soundsDirectory = URL.temporaryDirectory.appending(path: "SoundCoreTests-\(UUID().uuidString)")

    private func makeController() -> SoundController {
        SoundController(defaults: defaults, soundsDirectory: soundsDirectory, isLive: false)
    }

    @Test func defaultSettings() {
        let controller = makeController()
        #expect(controller.soundBankName == nil)
        #expect(controller.program == 0)
        #expect(controller.volume == 100)
    }

    @Test func settingsPersist() {
        let controller = makeController()
        controller.soundBankName = "Piano.sf2"
        controller.program = 12
        controller.volume = 40

        let restored = makeController()
        #expect(restored.soundBankName == "Piano.sf2")
        #expect(restored.program == 12)
        #expect(restored.volume == 40)
    }
}
