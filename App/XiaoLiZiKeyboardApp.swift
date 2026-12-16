import SwiftUI
import AVFoundation

extension Color {
    init(hex: String) { self.init(UIColor(hex: hex)) }
    var hexString: String { UIColor(self).hexString }
}

@main
struct XiaoLiZiKeyboardApp: App {
    @StateObject private var state = AppState()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(state)
        }
    }
}

final class AppState: ObservableObject {
    @Published var settings: KeyboardSettings {
        didSet { SharedStore.save(settings) }
    }
    private var player: AVAudioPlayer?

    init() { settings = SharedStore.load() }

    var currentTheme: KeyboardTheme { SharedStore.currentTheme(settings) }
    var currentSwitch: SwitchProfile { SharedStore.currentSwitch(settings) }
    var allThemes: [KeyboardTheme] { SharedStore.allThemes(settings) }

    func applyTheme(_ theme: KeyboardTheme) { settings.themeID = theme.id }
    func applySwitch(_ sw: SwitchProfile) {
        settings.switchID = sw.id
        playPreview(sw)
    }

    func playPreview(_ sw: SwitchProfile) {
        let variant = Int.random(in: 1...3)
        guard let url = Bundle.main.url(forResource: "\(sw.soundPrefix)_\(variant)", withExtension: "wav") else { return }
        player = try? AVAudioPlayer(contentsOf: url)
        player?.volume = Float(settings.volume * sw.volumeScale)
        player?.play()
    }

    func upsertCustomTheme(_ theme: KeyboardTheme) {
        if let idx = settings.customThemes.firstIndex(where: { $0.id == theme.id }) {
            settings.customThemes[idx] = theme
        } else {
            settings.customThemes.append(theme)
        }
        settings.themeID = theme.id
    }

    func deleteCustomTheme(_ theme: KeyboardTheme) {
        settings.customThemes.removeAll { $0.id == theme.id }
        if settings.themeID == theme.id { settings.themeID = BuiltInThemes.all[0].id }
    }

    func duplicateTheme(_ theme: KeyboardTheme) {
        var copy = theme
        copy.id = "custom-\(UUID().uuidString)"
        copy.name = theme.name + " 副本"
        settings.customThemes.append(copy)
        settings.themeID = copy.id
    }
}
