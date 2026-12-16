# 小李子鍵盤（XiaoLiZi Keyboard）

原創的 iOS 自訂鍵盤 App：能在 LINE、IG、備忘錄等其他 App 直接輸入，
主題花色與機械軸體音效可任意新增、切換。功能面比照市面機械鍵盤 App，
但名稱、美術、音效與程式碼全部原創（音效為程式合成，非錄音取樣）。

- 注音（大千式）／英文／數字符號鍵盤，候選字列與組字顯示
- 11 款軸體音效：青、茶、紅、黑、奶油、薰衣草紫、翡翠、磁軸、靜音、聖熊貓風、太空風
- 14 款內建主題＋自訂花色（顏色、圓角、邊框、陰影、背景圖）
- 主題 JSON 匯入／匯出，方便備份與分享花色
- 不需要 Mac、不需要付費開發者帳號：GitHub Actions 雲端編譯＋SideStore 側載自動續約

> 目前版本：1.0.1（上傳前修正版）。若手邊同時有舊 zip，請改用這一版上傳。

## 一、上傳 GitHub 觸發雲端編譯

1. 在 GitHub 建立一個新 repo（例如 `xiaolizi-keyboard`；公開 repo 的 macOS
   Actions 額度較寬裕，私人 repo 也可以但分鐘數消耗較快）。
2. 把本專案全部檔案上傳到 repo 根目錄（包含 `.github/workflows/build-ipa.yml`）。
3. 推送到 `main` 分支後，Actions 會自動在 macOS runner 上：
   安裝 XcodeGen → 產生 Xcode 專案 → 編譯未簽名 App → ad-hoc 簽名並帶上
   App Group entitlements → 打包成 `XiaoLiZiKeyboard-unsigned.ipa`。
4. 到 repo 的 **Actions** 分頁，點最新一次執行，下載 artifact
   `XiaoLiZiKeyboard-unsigned-ipa`，解壓得到 IPA。也可以手動按
   **Run workflow** 重新編譯。

## 二、SideStore 一次性安裝（Windows）

只需做一次，之後手機自己續約，不用再靠電腦。

1. iPhone 從 App Store 安裝 **LocalDevVPN**，打開並連接（它只是讓手機
   跟自己通訊的本地 VPN，不會把流量送到外面）。
2. Windows 電腦安裝 **iloader**（SideStore 官方文件 docs.sidestore.io
   提供的工具；請只從官方連結下載）。
3. iPhone 用 USB 連接電腦並信任，iloader 登入 Apple ID
   （強烈建議用備用 Apple ID，不要用主力帳號），選擇裝置，
   安裝 **SideStore (Stable)**。
4. iPhone「設定 → 一般 → VPN 與裝置管理」信任該 Apple ID 描述檔；
   「設定 → 隱私權與安全性 → 開發者模式」開啟並重新開機。
5. 打開 SideStore，登入同一個 Apple ID，確認 LocalDevVPN 已連接。

## 三、安裝小李子鍵盤並啟用

1. 把 `XiaoLiZiKeyboard-unsigned.ipa` 傳到 iPhone（檔案 App）。
2. SideStore → My Apps → ＋ → 選 IPA 安裝。
   **若跳出 app extensions 提示，務必選擇保留 extensions**——鍵盤本體
   就是 extension，拿掉就只剩主 App、鍵盤不會出現。
3. 「設定 → 一般 → 鍵盤 → 鍵盤 → 新增鍵盤」選擇「小李子鍵盤」。
4. 點進「小李子鍵盤」，開啟**允許完整取用**（按鍵音效與自訂主題
   共用需要它；本 App 不收集、不上傳任何輸入內容）。
5. 在 LINE 等 App 打字時長按地球鍵，切換到小李子鍵盤。

## 四、捷徑自動化每日自動續約

免費 Apple ID 簽名 7 天到期，設定一次自動化就不必惦記：

1. 打開「捷徑」App → 自動化 → ＋ → 特定時間（例如每天凌晨 3:00，
   選「立即執行」不要詢問）。
2. 依序加入動作：
   - 「設定 VPN」→ 連接 → LocalDevVPN
   - 「等待」3 秒
   - 再一次「設定 VPN」→ 連接 → LocalDevVPN，再「等待」3 秒
   - SideStore 的「Refresh All Apps」（放最後，關閉「執行時顯示」）
3. 之後每天會自動重簽，7 天期限永遠不會到。手機需連 Wi-Fi。

### AltStore 備選路線

若不想用 SideStore：Windows 安裝 AltServer（altstore.io），USB 安裝
AltStore 後匯入同一個 IPA（同樣保留 extensions）。續約條件是電腦開著
AltServer 且與 iPhone 同一個 Wi-Fi，AltStore 會在背景自動 refresh。

## 五、免費帳號限制（先講明）

- 同時最多 **3 個**側載 App：SideStore 佔 1 個、小李子鍵盤佔 1 個。
- 每週最多註冊 **10 個 App ID**：主 App＋鍵盤擴充共用 2 個。
- 簽名 **7 天**到期，靠自動續約維持；超過未續約鍵盤會停用，
  手動 Refresh 後恢復，主題與設定不會消失。
- 密碼欄位 iOS 會強制使用原廠鍵盤，這是所有第三方鍵盤的共同限制。

## 六、新增自己的花色

### 方法 A：App 內自訂（推薦）

打開小李子鍵盤 App →「自訂」→「新增花色」：命名、改底色／鍵帽／
特殊鍵／Enter／文字／邊框顏色、圓角、邊框寬度、陰影，還可從相簿
選背景圖。儲存後立即套用，鍵盤下次出現就是新花色。

### 方法 B：主題 JSON

「自訂」頁可複製全部自訂主題 JSON 備份，或貼上 JSON 匯入。格式為
主題物件陣列：

```json
[
  {
    "id": "custom-my-theme",
    "name": "我的花色",
    "background": "#D8E6F5",
    "key": "#FFFFFF",
    "specialKey": "#C9D9EC",
    "enter": "#F59E0B",
    "enterText": "#FFFFFF",
    "text": "#22344A",
    "border": "#7AA5D2",
    "cornerRadius": 15,
    "borderWidth": 1.4,
    "shadowOpacity": 0.15,
    "backgroundImageName": null
  }
]
```

### 方法 C：加進內建主題（改程式）

在 `Shared/SharedModels.swift` 的 `BuiltInThemes.all` 加一筆
`KeyboardTheme`，重新上傳 GitHub 編譯、SideStore 更新即可。
軸體同理：`BuiltInSwitches.all` 加一筆，並在
`Tools/generate_switch_sounds.py` 加 profile 後執行產生音檔。

## 七、疑難排解

- **鍵盤沒出現在新增鍵盤清單**：安裝 IPA 時 extensions 被拿掉了，
  刪除後重裝並保留 extensions；也確認開發者模式已開啟。
- **鍵盤能打字但沒聲音／主題沒同步**：沒開「允許完整取用」，
  到鍵盤設定開啟；候選列也會提示。
- **續約失敗**：確認 LocalDevVPN 已連接、手機連 Wi-Fi、SideStore
  登入的 Apple ID 與安裝時相同；手動在 SideStore 點 Refresh All。
- **SideStore 登入卡住、503 或一直轉圈**：先停下，不要反覆輸入密碼，
  也不要急著刪除 SideStore。記下 SideStore 版本、iOS 版本與錯誤畫面，
  對照官方文件／GitHub Releases 的最新說明，再決定用 iloader 更新或重裝；
  SideStore 近期不同版本曾出現登入相容性問題，版本選擇以官方當下公告為準。
- **App Group 讀不到（設定不共用）**：程式會動態解析 AltStore/
  SideStore 重寫後的 group id（ALTAppGroups），若仍失敗會 fallback
  本機設定不崩潰；請確認 IPA 是用本專案 workflow 打包（ad-hoc 簽名
  帶 entitlements），不要用會剝除 App Group 的簽名工具。
- **GitHub Actions 編譯失敗**：看 Actions log 第一個 error；
  常見原因是檔案沒上傳完整（特別是 `.github` 資料夾被忽略）。

## 專案結構

```
App/            主 App（SwiftUI：軸體／主題／自訂／設定）
Keyboard/       鍵盤擴充（UIInputViewController）
Shared/         共用模型、主題與軸體資料、注音字典、App Group 儲存
Resources/      合成軸體音效（33 個 wav）
Tools/          音效合成腳本
project.yml     XcodeGen 專案定義
.github/        雲端編譯 workflow
altsource.json  AltStore/SideStore 更新來源範本
```
