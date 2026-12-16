import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            SwitchesView()
                .tabItem { Label("軸體", systemImage: "keyboard") }
            ThemesView()
                .tabItem { Label("主題", systemImage: "paintpalette") }
            CustomThemesView()
                .tabItem { Label("自訂", systemImage: "paintbrush") }
            SettingsView()
                .tabItem { Label("設定", systemImage: "gearshape") }
        }
    }
}

// MARK: - Keyboard preview (shared by theme pages)

struct KeyboardPreview: View {
    let theme: KeyboardTheme
    private let rows: [[String]] = [
        ["ㄅ", "ㄉ", "ˇ", "ˋ", "ㄓ", "ˊ", "˙", "ㄚ", "ㄞ", "ㄢ", "ㄦ"],
        ["ㄆ", "ㄊ", "ㄍ", "ㄐ", "ㄔ", "ㄗ", "ㄧ", "ㄛ", "ㄟ", "ㄣ"],
        ["ㄇ", "ㄋ", "ㄎ", "ㄑ", "ㄕ", "ㄘ", "ㄨ", "ㄜ", "ㄠ", "ㄥ"]
    ]
    var body: some View {
        ZStack {
            Color(hex: theme.background)
            if let img = SharedStore.backgroundImage(named: theme.backgroundImageName) {
                Image(uiImage: img).resizable().scaledToFill()
            }
            VStack(spacing: 5) {
                ForEach(rows.indices, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(rows[r], id: \.self) { k in
                            Text(k)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Color(hex: theme.text))
                                .frame(maxWidth: .infinity, minHeight: 30)
                                .background(Color(hex: theme.key))
                                .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius * 0.7)
                                    .stroke(Color(hex: theme.border), lineWidth: theme.borderWidth))
                                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius * 0.7))
                        }
                    }
                }
                HStack(spacing: 4) {
                    Text("123").font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: theme.text))
                        .frame(width: 52, height: 30)
                        .background(Color(hex: theme.specialKey))
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius * 0.7))
                    Text("空白").font(.system(size: 12))
                        .foregroundColor(Color(hex: theme.text))
                        .frame(maxWidth: .infinity, minHeight: 30)
                        .background(Color(hex: theme.key))
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius * 0.7))
                    Text("↵").font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: theme.enterText))
                        .frame(width: 64, height: 30)
                        .background(Color(hex: theme.enter))
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius * 0.7))
                }
            }
            .padding(8)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Switches

struct SwitchesView: View {
    @EnvironmentObject var state: AppState
    var body: some View {
        NavigationStack {
            List(BuiltInSwitches.all) { sw in
                Button { state.applySwitch(sw) } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(sw.name).font(.headline).foregroundColor(.primary)
                            Text(sw.subtitle).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "play.circle").foregroundColor(.orange)
                        if state.settings.switchID == sw.id {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.orange)
                        }
                    }
                }
            }
            .navigationTitle("軸體")
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 4) {
                    Text("目前主題：\(state.currentTheme.name)")
                        .font(.caption).foregroundColor(.secondary)
                    KeyboardPreview(theme: state.currentTheme).frame(height: 150).padding(.horizontal)
                }
                .padding(.bottom, 6)
                .background(.ultraThinMaterial)
            }
        }
    }
}

// MARK: - Themes

struct ThemesView: View {
    @EnvironmentObject var state: AppState
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("目前使用").font(.headline)
                    KeyboardPreview(theme: state.currentTheme).frame(height: 170)
                    Text("全部主題（點選套用）").font(.headline)
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(state.allThemes) { theme in
                            Button { state.applyTheme(theme) } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    KeyboardPreview(theme: theme).frame(height: 96)
                                    HStack {
                                        Text(theme.name).font(.subheadline.weight(.semibold))
                                            .foregroundColor(.primary)
                                        Spacer()
                                        if state.settings.themeID == theme.id {
                                            Image(systemName: "checkmark.circle.fill").foregroundColor(.orange)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("鍵盤主題")
        }
    }
}

// MARK: - Settings

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    var body: some View {
        NavigationStack {
            Form {
                Section("打字回饋") {
                    VStack(alignment: .leading) {
                        Text("按鍵音量 \(Int(state.settings.volume * 100))%")
                        Slider(value: $state.settings.volume, in: 0...1)
                    }
                    Toggle("震動回饋", isOn: $state.settings.haptics)
                    Toggle("顯示候選字列", isOn: $state.settings.showCandidates)
                }
                Section("啟用鍵盤（第一次使用）") {
                    Text("1. 打開「設定 → 一般 → 鍵盤 → 鍵盤 → 新增鍵盤」，選擇「小李子鍵盤」。")
                    Text("2. 點進「小李子鍵盤」，開啟「允許完整取用」——按鍵音效與自訂主題共用需要它，本 App 不收集任何輸入內容。")
                    Text("3. 在 LINE 等 App 打字時，長按地球鍵切換到小李子鍵盤。")
                }
                Section("自動續約（SideStore）") {
                    Text("免費 Apple ID 簽名 7 天到期。請在「捷徑」App 建立每日自動化：連接 LocalDevVPN → 等待 3 秒 → 執行 SideStore 的「Refresh All Apps」，即可自動續約。詳細步驟見專案 README。")
                    Text("若超過 7 天未續約，鍵盤會暫時停用，回到 SideStore 手動 Refresh 後即恢復，主題與設定不會消失。")
                }
                Section("關於") {
                    Text("小李子鍵盤：原創主題與合成軸體音效，可任意新增自己的花色。")
                    Text("App Group：\(SharedStore.resolvedGroupID() ?? "未解析（將使用本機設定）")")
                        .font(.caption).foregroundColor(.secondary)
                }
            }
            .navigationTitle("設定")
        }
    }
}
