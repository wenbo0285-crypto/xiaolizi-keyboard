import Foundation
import UIKit

// MARK: - Theme model (data-driven; add new colorways by adding entries or via JSON import)

public struct KeyboardTheme: Codable, Identifiable, Equatable {
    public var id: String
    public var name: String
    public var background: String      // hex, e.g. "#DCDCE1"
    public var key: String             // normal keycap
    public var specialKey: String      // 123 / delete / shift etc.
    public var enter: String
    public var enterText: String
    public var text: String
    public var border: String
    public var cornerRadius: Double
    public var borderWidth: Double
    public var shadowOpacity: Double
    public var backgroundImageName: String?  // file name inside App Group container

    public init(id: String, name: String, background: String, key: String, specialKey: String,
                enter: String, enterText: String, text: String, border: String,
                cornerRadius: Double, borderWidth: Double, shadowOpacity: Double,
                backgroundImageName: String? = nil) {
        self.id = id; self.name = name; self.background = background; self.key = key
        self.specialKey = specialKey; self.enter = enter; self.enterText = enterText
        self.text = text; self.border = border; self.cornerRadius = cornerRadius
        self.borderWidth = borderWidth; self.shadowOpacity = shadowOpacity
        self.backgroundImageName = backgroundImageName
    }
}

public enum BuiltInThemes {
    public static let all: [KeyboardTheme] = [
        .init(id: "cotton", name: "棉花糖", background: "#DCDCE1", key: "#FFFDF6", specialKey: "#FFFDF6",
              enter: "#FFFDF6", enterText: "#222222", text: "#222222", border: "#2B2B2B",
              cornerRadius: 15, borderWidth: 1.6, shadowOpacity: 0.12),
        .init(id: "classic", name: "經典米綠", background: "#E7E3D8", key: "#F7F4EC", specialKey: "#D8D2C4",
              enter: "#5F7F6A", enterText: "#FFFFFF", text: "#33302A", border: "#CFC8B8",
              cornerRadius: 10, borderWidth: 1.0, shadowOpacity: 0.15),
        .init(id: "glass", name: "液態玻璃", background: "#CFD6DD", key: "#EEF1F4", specialKey: "#DDE3E9",
              enter: "#DFE6EC", enterText: "#2C333A", text: "#2C333A", border: "#FFFFFF",
              cornerRadius: 13, borderWidth: 1.0, shadowOpacity: 0.10),
        .init(id: "night", name: "夜幕御用", background: "#161A26", key: "#262C3D", specialKey: "#1E2434",
              enter: "#F59E0B", enterText: "#1C1405", text: "#F2F4FF", border: "#3D465E",
              cornerRadius: 13, borderWidth: 1.0, shadowOpacity: 0.30),
        .init(id: "sakura", name: "櫻花奶油", background: "#F6DDE2", key: "#FFF8F3", specialKey: "#F3CBD4",
              enter: "#E56B8C", enterText: "#FFFFFF", text: "#5A3540", border: "#E5A9B8",
              cornerRadius: 17, borderWidth: 1.2, shadowOpacity: 0.12),
        .init(id: "matcha", name: "植物抹茶", background: "#DCE8D4", key: "#F6FAF0", specialKey: "#C4D8B4",
              enter: "#6E9A52", enterText: "#FFFFFF", text: "#33402A", border: "#A9C48F",
              cornerRadius: 12, borderWidth: 1.0, shadowOpacity: 0.14),
        .init(id: "strawberry", name: "草莓牛奶", background: "#FBE3E8", key: "#FFF5F7", specialKey: "#F6C3CF",
              enter: "#E75480", enterText: "#FFFFFF", text: "#5E2A38", border: "#EFA9BC",
              cornerRadius: 16, borderWidth: 1.2, shadowOpacity: 0.12),
        .init(id: "banana", name: "香蕉牛奶", background: "#FBF0D2", key: "#FFFBEF", specialKey: "#F3DF9E",
              enter: "#E8B33D", enterText: "#4A3603", text: "#4D3D14", border: "#E4C878",
              cornerRadius: 16, borderWidth: 1.2, shadowOpacity: 0.12),
        .init(id: "olivia", name: "暗夜玫瑰", background: "#1D1B22", key: "#2E2A36", specialKey: "#241F2B",
              enter: "#B76E79", enterText: "#FFFFFF", text: "#EDE7F0", border: "#463F52",
              cornerRadius: 12, borderWidth: 1.0, shadowOpacity: 0.30),
        .init(id: "rgb", name: "RGB 電競", background: "#0E0F1A", key: "#1B1E33", specialKey: "#14162A",
              enter: "#7C3AED", enterText: "#FFFFFF", text: "#A5F3FC", border: "#22D3EE",
              cornerRadius: 10, borderWidth: 1.4, shadowOpacity: 0.35),
        .init(id: "systemLight", name: "系統淺色", background: "#D1D4DB", key: "#FFFFFF", specialKey: "#ABB0BA",
              enter: "#FFFFFF", enterText: "#000000", text: "#000000", border: "#FFFFFF",
              cornerRadius: 8, borderWidth: 0.0, shadowOpacity: 0.18),
        .init(id: "systemDark", name: "系統深色", background: "#2B2B2E", key: "#5A5A5E", specialKey: "#3A3A3C",
              enter: "#5A5A5E", enterText: "#FFFFFF", text: "#FFFFFF", border: "#5A5A5E",
              cornerRadius: 8, borderWidth: 0.0, shadowOpacity: 0.25),
        .init(id: "lavender", name: "薰衣草霧", background: "#E4DEF2", key: "#F7F4FF", specialKey: "#CDBFEA",
              enter: "#8B7BC7", enterText: "#FFFFFF", text: "#3A3157", border: "#B7A6DE",
              cornerRadius: 15, borderWidth: 1.2, shadowOpacity: 0.12),
        .init(id: "ocean", name: "深海藍", background: "#12324A", key: "#1D4A68", specialKey: "#163A54",
              enter: "#2FA3A0", enterText: "#FFFFFF", text: "#E6F4FA", border: "#2E6B8F",
              cornerRadius: 12, borderWidth: 1.0, shadowOpacity: 0.28)
    ]
}

// MARK: - Switch model

public struct SwitchProfile: Codable, Identifiable, Equatable {
    public var id: String
    public var name: String
    public var subtitle: String
    public var soundPrefix: String   // resource files: <prefix>_1.wav ... _3.wav
    public var volumeScale: Double
}

public enum BuiltInSwitches {
    public static let all: [SwitchProfile] = [
        .init(id: "blue",     name: "青軸",     subtitle: "清脆段落 · clicky",   soundPrefix: "switch_blue",     volumeScale: 1.0),
        .init(id: "brown",    name: "茶軸",     subtitle: "輕段落 · tactile",     soundPrefix: "switch_brown",    volumeScale: 0.9),
        .init(id: "red",      name: "紅軸",     subtitle: "線性柔順 · linear",    soundPrefix: "switch_red",      volumeScale: 0.8),
        .init(id: "black",    name: "黑軸",     subtitle: "重手線性 · heavy",     soundPrefix: "switch_black",    volumeScale: 0.95),
        .init(id: "cream",    name: "奶油軸",   subtitle: "厚實 thock",           soundPrefix: "switch_cream",    volumeScale: 0.95),
        .init(id: "lavender", name: "薰衣草紫軸", subtitle: "脆爽段落",            soundPrefix: "switch_lavender", volumeScale: 0.95),
        .init(id: "jade",     name: "翡翠軸",   subtitle: "BOX 段落 · crisp",     soundPrefix: "switch_jade",     volumeScale: 1.0),
        .init(id: "magnetic", name: "磁軸",     subtitle: "快速觸發 · 俐落",       soundPrefix: "switch_magnetic", volumeScale: 0.75),
        .init(id: "silent",   name: "靜音軸",   subtitle: "悶聲低噪",             soundPrefix: "switch_silent",   volumeScale: 0.55),
        .init(id: "panda",    name: "聖熊貓風軸", subtitle: "強段落 · 扎實",       soundPrefix: "switch_panda",    volumeScale: 1.0),
        .init(id: "space",    name: "太空風軸", subtitle: "空靈回彈",             soundPrefix: "switch_space",    volumeScale: 0.9)
    ]
}

// MARK: - Settings

public struct KeyboardSettings: Codable, Equatable {
    public var themeID: String = "cotton"
    public var switchID: String = "blue"
    public var volume: Double = 0.9
    public var haptics: Bool = true
    public var showCandidates: Bool = true
    public var customThemes: [KeyboardTheme] = []
    public init() {}
}

// MARK: - Shared store (App Group, dynamically resolved for AltStore/SideStore)

public enum SharedStore {
    public static let declaredGroupID = "group.com.xiaolizi.keyboard"
    private static let settingsKey = "xiaolizi.settings.v1"

    /// AltStore/SideStore rewrite the App Group id (append team id) and record the
    /// granted ids in the ALTAppGroups Info.plist key of both app and appex.
    /// Resolve dynamically; never hard-code only the declared id.
    public static func resolvedGroupID() -> String? {
        var candidates: [String] = []
        if let arr = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] {
            candidates.append(contentsOf: arr)
        } else if let single = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? String {
            candidates.append(single)
        }
        candidates.append(declaredGroupID)
        for id in candidates {
            if FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: id) != nil {
                return id
            }
        }
        return nil
    }

    public static var defaults: UserDefaults {
        if let gid = resolvedGroupID(), let d = UserDefaults(suiteName: gid) {
            return d
        }
        return .standard  // fallback: never crash, settings just won't be shared
    }

    public static var containerURL: URL? {
        guard let gid = resolvedGroupID() else { return nil }
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: gid)
    }

    public static func load() -> KeyboardSettings {
        guard let data = defaults.data(forKey: settingsKey),
              let s = try? JSONDecoder().decode(KeyboardSettings.self, from: data) else {
            return KeyboardSettings()
        }
        return s
    }

    public static func save(_ settings: KeyboardSettings) {
        if let data = try? JSONEncoder().encode(settings) {
            defaults.set(data, forKey: settingsKey)
        }
    }

    public static func allThemes(_ settings: KeyboardSettings) -> [KeyboardTheme] {
        BuiltInThemes.all + settings.customThemes
    }

    public static func currentTheme(_ settings: KeyboardSettings) -> KeyboardTheme {
        allThemes(settings).first(where: { $0.id == settings.themeID }) ?? BuiltInThemes.all[0]
    }

    public static func currentSwitch(_ settings: KeyboardSettings) -> SwitchProfile {
        BuiltInSwitches.all.first(where: { $0.id == settings.switchID }) ?? BuiltInSwitches.all[0]
    }

    // Background images live in the App Group container so the extension can read them.
    @discardableResult
    public static func saveBackgroundImage(_ data: Data, name: String) -> String? {
        guard let dir = containerURL else { return nil }
        let url = dir.appendingPathComponent(name)
        do { try data.write(to: url, options: .atomic); return name } catch { return nil }
    }

    public static func backgroundImage(named name: String?) -> UIImage? {
        guard let name, let dir = containerURL else { return nil }
        return UIImage(contentsOfFile: dir.appendingPathComponent(name).path)
    }

    // Theme JSON import/export (array of KeyboardTheme, see README for format)
    public static func exportThemesJSON(_ themes: [KeyboardTheme]) -> String {
        let enc = JSONEncoder(); enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? enc.encode(themes) else { return "[]" }
        return String(data: data, encoding: .utf8) ?? "[]"
    }

    public static func importThemesJSON(_ text: String) -> [KeyboardTheme]? {
        guard let data = text.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode([KeyboardTheme].self, from: data)
    }
}

// MARK: - Color helpers

public extension UIColor {
    convenience init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        let r, g, b, a: CGFloat
        if s.count == 8 {
            r = CGFloat((v >> 24) & 0xFF) / 255; g = CGFloat((v >> 16) & 0xFF) / 255
            b = CGFloat((v >> 8) & 0xFF) / 255;  a = CGFloat(v & 0xFF) / 255
        } else {
            r = CGFloat((v >> 16) & 0xFF) / 255; g = CGFloat((v >> 8) & 0xFF) / 255
            b = CGFloat(v & 0xFF) / 255;          a = 1
        }
        self.init(red: r, green: g, blue: b, alpha: a)
    }

    var hexString: String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}
