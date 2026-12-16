import SwiftUI
import PhotosUI

struct CustomThemesView: View {
    @EnvironmentObject var state: AppState
    @State private var editing: KeyboardTheme?
    @State private var showImport = false
    @State private var importText = ""
    @State private var message: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        editing = KeyboardTheme(
                            id: "custom-\(UUID().uuidString)", name: "我的花色",
                            background: "#D8E6F5", key: "#FFFFFF", specialKey: "#C9D9EC",
                            enter: "#F59E0B", enterText: "#FFFFFF", text: "#22344A",
                            border: "#7AA5D2", cornerRadius: 15, borderWidth: 1.4,
                            shadowOpacity: 0.15)
                    } label: {
                        Label("新增花色", systemImage: "plus.circle.fill")
                    }
                }
                Section("我的自訂主題") {
                    if state.settings.customThemes.isEmpty {
                        Text("還沒有自訂花色，點上方「新增花色」開始。")
                            .foregroundColor(.secondary)
                    }
                    ForEach(state.settings.customThemes) { theme in
                        HStack {
                            Button { state.applyTheme(theme) } label: {
                                HStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(hex: theme.background))
                                        .overlay(RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color(hex: theme.border), lineWidth: 1.5))
                                        .frame(width: 44, height: 32)
                                    Text(theme.name).foregroundColor(.primary)
                                    if state.settings.themeID == theme.id {
                                        Image(systemName: "checkmark.circle.fill").foregroundColor(.orange)
                                    }
                                }
                            }
                            Spacer()
                            Button("編輯") { editing = theme }
                        }
                        .swipeActions {
                            Button("複製") { state.duplicateTheme(theme) }.tint(.blue)
                            Button("刪除", role: .destructive) { state.deleteCustomTheme(theme) }
                        }
                    }
                }
                Section("主題包匯入／匯出") {
                    Button("複製全部自訂主題 JSON") {
                        UIPasteboard.general.string =
                            SharedStore.exportThemesJSON(state.settings.customThemes)
                        message = "已複製 JSON，可貼給小李子或存成檔案備份。"
                    }
                    Button("貼上 JSON 匯入主題") { showImport = true }
                }
                if let message {
                    Section { Text(message).font(.caption).foregroundColor(.secondary) }
                }
            }
            .navigationTitle("自訂花色")
            .sheet(item: $editing) { theme in
                ThemeEditorView(theme: theme) { saved in
                    state.upsertCustomTheme(saved)
                    editing = nil
                }
            }
            .sheet(isPresented: $showImport) {
                NavigationStack {
                    VStack {
                        TextEditor(text: $importText)
                            .font(.system(.caption, design: .monospaced))
                            .border(Color.secondary.opacity(0.3))
                        Button("匯入") {
                            if let themes = SharedStore.importThemesJSON(importText) {
                                for t in themes { state.upsertCustomTheme(t) }
                                message = "已匯入 \(themes.count) 款主題。"
                            } else {
                                message = "JSON 格式不正確，匯入失敗。"
                            }
                            showImport = false
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    .navigationTitle("匯入主題 JSON")
                }
            }
        }
    }
}

struct ThemeEditorView: View {
    @State var theme: KeyboardTheme
    var onSave: (KeyboardTheme) -> Void
    @State private var photoItem: PhotosPickerItem?

    private func colorBinding(_ keyPath: WritableKeyPath<KeyboardTheme, String>) -> Binding<Color> {
        Binding(
            get: { Color(hex: theme[keyPath: keyPath]) },
            set: { theme[keyPath: keyPath] = $0.hexString }
        )
    }

    /// Keyboard extensions have a tight memory ceiling. Store a keyboard-sized
    /// copy instead of the original photo so a large image cannot get the
    /// extension terminated when it appears in another app.
    private static func keyboardSizedJPEG(from image: UIImage) -> Data? {
        let maxDimension: CGFloat = 1600
        let longestSide = max(image.size.width, image.size.height)
        guard longestSide > 0 else { return nil }
        let scale = min(1, maxDimension / longestSide)
        let targetSize = CGSize(width: image.size.width * scale,
                                height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let resized = UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return resized.jpegData(compressionQuality: 0.82)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("預覽") {
                    KeyboardPreview(theme: theme).frame(height: 170)
                }
                Section("名稱") {
                    TextField("花色名稱", text: $theme.name)
                }
                Section("顏色") {
                    ColorPicker("底色", selection: colorBinding(\.background))
                    ColorPicker("鍵帽", selection: colorBinding(\.key))
                    ColorPicker("特殊鍵（123／刪除）", selection: colorBinding(\.specialKey))
                    ColorPicker("Enter 鍵", selection: colorBinding(\.enter))
                    ColorPicker("Enter 文字", selection: colorBinding(\.enterText))
                    ColorPicker("鍵帽文字", selection: colorBinding(\.text))
                    ColorPicker("邊框", selection: colorBinding(\.border))
                }
                Section("形狀") {
                    VStack(alignment: .leading) {
                        Text("鍵帽圓角 \(Int(theme.cornerRadius))")
                        Slider(value: $theme.cornerRadius, in: 0...22, step: 1)
                    }
                    VStack(alignment: .leading) {
                        Text("邊框寬度 \(theme.borderWidth, specifier: "%.1f")")
                        Slider(value: $theme.borderWidth, in: 0...3, step: 0.2)
                    }
                    VStack(alignment: .leading) {
                        Text("鍵帽陰影 \(Int(theme.shadowOpacity * 100))%")
                        Slider(value: $theme.shadowOpacity, in: 0...0.5, step: 0.05)
                    }
                }
                Section("背景圖") {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label(theme.backgroundImageName == nil ? "從相簿選背景圖" : "更換背景圖",
                              systemImage: "photo")
                    }
                    if theme.backgroundImageName != nil {
                        Button("移除背景圖", role: .destructive) {
                            theme.backgroundImageName = nil
                        }
                    }
                }
            }
            .navigationTitle("編輯花色")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存並套用") { onSave(theme) }
                }
            }
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                Task { @MainActor in
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data),
                       let jpeg = Self.keyboardSizedJPEG(from: image) {
                        let name = "bg-\(theme.id).jpg"
                        if SharedStore.saveBackgroundImage(jpeg, name: name) != nil {
                            theme.backgroundImageName = name
                        }
                    }
                }
            }
        }
    }
}
