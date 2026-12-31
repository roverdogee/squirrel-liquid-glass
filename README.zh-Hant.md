# 鼠鬚管 Liquid Glass

[简体中文](README.md) · **繁體中文**　｜　[下載 1.1.2.2 預先發行版 PKG](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.2/Squirrel-Liquid-Glass-1.1.2.2-universal-signed.pkg) · [更新紀錄](CHANGELOG.md) · [驗證與建置](docs/BUILD.md)

以 [Rime 鼠鬚管 1.1.2](https://github.com/rime/squirrel/releases/tag/1.1.2) 為基礎的 macOS 輸入法社群版。在 macOS 26 以上版本，候選字視窗採用原生 Liquid Glass。玻璃背景、選取項目的藍色底色與文字分開繪製，即使調低背景的不透明度，候選字依然清晰。

**macOS 13 以上版本** · 支援 Apple 晶片與 Intel 處理器 · 預先發行版 · 已使用 Developer ID 簽署，**尚未送交 Apple 公證**

> [!WARNING]
> macOS 可能會阻擋從網路下載、尚未取得公證的安裝套件。日常使用可選擇[已通過公證的 1.1.2.1](https://github.com/roverdogee/squirrel-liquid-glass/releases/tag/v1.1.2.1)，該版本沒有首次備份和選單還原功能。[Apple 的安裝安全說明](https://support.apple.com/zh-tw/102445)

**1.1.2.2 新增首次啟動時自動備份與一鍵還原功能。** 每個 macOS 帳號第一次啟動鼠鬚管時，程式會先備份現有的佈景主題檔案，再顯示玻璃效果的候選字視窗。你可以繼續使用原有的輸入方案、詞庫和快速鍵。想換回原來的外觀，只要從鼠鬚管選單選取 **「還原原有佈景主題」**。

[安裝與升級](#安裝與升級) · [備份內容](#備份內容) · [如何還原](#如何還原) · [直排、橫排與透明度](#切換排列方式與調整玻璃效果)

![淺色模式下，金門大橋的落日映在海面上。左側直排顯示「海上生明月」，右側橫排顯示「天涯共此時」。](assets/golden-gate-light.png)

![深色模式下，月光與橋燈映在金門海峽。候選字視窗採用深色玻璃，選取項目以藍色標示。](assets/golden-gate-dark.png)

<details>
<summary>展開比較同一張日落桌布下的深色效果</summary>

![同一張日落桌布上的深色候選字視窗，可與第一張圖片比較。](assets/golden-gate-dusk.png)

</details>

螢幕快照擷取自 macOS 27.3.1，解析度為 3024 × 1234。展示程式使用本版候選字視窗的原始碼和安裝套件內的配色，將字級與間距放大至約 2.5 倍，並排呈現兩種排列方式。搜尋欄和範例詞彙僅供示範，實際輸入時只會顯示其中一種排列方式。macOS 13–15 使用系統的霧面玻璃效果，外觀會隨桌布和「降低透明度」設定而變化。

## 安裝與升級

> [!IMPORTANT]
> 這是完整的輸入法安裝套件。安裝時會取代 `/Library/Input Methods/Squirrel.app`，無法與官方版並存。**自動備份僅包含佈景主題相關檔案。** 如果日後需要還原整個程式或詞庫，請先另行備份原本的 App 與 `~/Library/Rime/`。

1. 完成目前的輸入，儲存正在編輯的文件。[下載 PKG](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.2/Squirrel-Liquid-Glass-1.1.2.2-universal-signed.pkg)，按兩下開啟，依照系統提示安裝。無須下載原始碼、解壓縮到指定位置，或執行舊版佈景主題的安裝指令稿。
2. 安裝後請登出 macOS 再登入，讓系統更新輸入方式和選單列。若找不到「鼠鬚管」，請前往「系統設定 → 鍵盤 → 文字輸入 → 編輯」，加入鼠鬚管。
3. 切換到鼠鬚管，在任一文字欄位使用原有輸入方案打字。無須先移走 `squirrel.custom.yaml`。

### 哪些項目會變更，哪些會保留

| 項目 | 安裝或升級後的行為 |
| --- | --- |
| 候選字視窗 | 每個帳號首次啟動時，預設使用直排的玻璃佈景主題，淺色與深色外觀隨系統切換。若已使用本專案內建的橫排或直排配色，且深色配色與之相符或未指定，則沿用原來的排列方式。 |
| 自訂設定 | 自動切換佈景主題時，只在記憶體中套用配色，保留原有的 YAML 檔案、各 App 的個別設定和快速鍵。部署時，若使用者資料夾中有與內建檔案同名的 `default.yaml`、`squirrel.yaml` 或 `*.schema.yaml`，會優先採用使用者的檔案。 |
| 輸入方案、辭典與模型 | 沿用 `~/Library/Rime/` 內既有的輸入方案、詞庫、學習紀錄與模型。安裝套件保留官方基本方案、辭典與外掛模組，未附白霜拼音、萬象模型或任何個人詞庫。 |
| 輸入法引擎 | 與本專案公開發行的 1.1.2.1 版相同，沿用官方鼠鬚管 1.1.2 的 librime 1.16.0。若原先使用其他自行編譯的版本，引擎和隨附的外掛模組也會隨 App 一併更換。 |

Rime 仍會正常更新 `build/` 快取、`installation.yaml`、`user.yaml` 和使用者詞庫中的學習紀錄。

## 備份內容

在 Finder 中按 **⇧⌘G**，貼上下列路徑，再按 Return 鍵。

```text
~/Library/Application Support/Squirrel Liquid Glass/FirstLaunch/
```

首次正常啟動時，鼠鬚管會從 `~/Library/Rime/` 複製下列**已經存在**的檔案，保留原有的相對路徑。備份成功後，重新啟動、重新部署或覆蓋安裝都不會改寫這份備份。

| 檔案 | 用途 |
| --- | --- |
| `squirrel.custom.yaml` | 鼠鬚管原有的自訂設定，可能包含配色、字體和各 App 的選項。 |
| `squirrel.yaml` | 自行放入使用者資料夾的完整設定檔。多數使用者沒有這個檔案。 |
| `build/squirrel.yaml` | 當時部署產生的設定檔，僅供比對。 |

首次安裝的使用者可能沒有舊檔案。備份不包含原本的程式、其他輸入方案、使用者詞庫或語言模型。請保留備份資料夾及其上層資料夾中用於驗證和記錄狀態的隱藏檔案。若遇到符號連結、權限異常或驗證失敗，程式會略過自動切換佈景主題的步驟。

## 如何還原

**只想換回原來的外觀**　從選單列打開鼠鬚管選單，選取 **「還原原有佈景主題」**。程式會立即停用自動切換功能，重新讀取目前的設定，日後啟動時也不會再強制切換。舊檔案不會覆寫目前的設定，因此安裝後調整的快速鍵和各 App 的設定都會保留。

**選單中沒有這個選項**　只有自動套用的佈景主題生效時才會顯示這個選項。若原本就使用內建配色、已還原過，或已自行更換配色並重新部署，請直接依照下一節調整配色。全新安裝且沒有舊佈景主題時，預設外觀仍是 Liquid Glass。

**想找回備份當時的設定**　先另存目前的設定檔，再將備份中的 `squirrel.custom.yaml` 或 `squirrel.yaml` 與 `~/Library/Rime/` 下的同名檔案比對，合併需要的設定。若選單中仍有「還原原有佈景主題」，請先選取該項目，再選取「重新部署」。請勿將 `build/squirrel.yaml` 當作原始設定檔複製回去，也無須覆寫使用者詞庫。

**想換回原本的程式**　重新安裝[官方鼠鬚管](https://github.com/rime/squirrel/releases)或原先使用的版本，登出後再登入。若曾手動指定本專案的配色，請還原原先的配色設定並重新部署。保留目前的使用者詞庫，以免遺失新學到的詞彙。

## 切換排列方式與調整玻璃效果

以下以橫排為例。請將設定合併到 `~/Library/Rime/squirrel.custom.yaml`，儲存後從鼠鬚管選單選取「重新部署」。若檔案中已有 `patch:`，只需更新其中對應的設定。手動變更配色名稱後，程式會沿用你的選擇，不再自動切換佈景主題。

```yaml
patch:
  style/color_scheme: squirrel_glass_horizontal
  style/color_scheme_dark: squirrel_glass_horizontal_dark
  style/glass_alpha: 0.91
  style/border_line_width: 0.4
```

| 排列方式 | 淺色配色 | 深色配色 | 預設行距 |
| --- | --- | --- | --- |
| 直排 | `squirrel_glass_vertical` | `squirrel_glass_vertical_dark` | 8 |
| 橫排 | `squirrel_glass_horizontal` | `squirrel_glass_horizontal_dark` | 1 |

- **玻璃層**　`glass_alpha` 可設為 0 到 1，預設為 0.91。數值越小，玻璃層越透明。設為 0 時，仍會保留配色中指定的背景色。
- **外框**　`border_line_width` 預設為 0.4 pt，設為 0 可關閉外框。自訂配色須指定 `border_color`。
- 若要單獨調整某款配色，請先停用自動切換功能，指定上表中的配色，再於 `patch:` 下加入對應的參數。例如 `preset_color_schemes/squirrel_glass_vertical/line_spacing: 10` 只會增加淺色直排的行距。

若使用者資料夾中有完整的舊版 `squirrel.yaml`，手動切換前請確認檔案內有所選的配色。若缺少配色，可從 [data/squirrel.yaml](data/squirrel.yaml) 的 `preset_color_schemes` 合併對應的淺色和深色配色定義。請勿編輯 `build/` 中自動產生的檔案。

## 原始碼與更新

[本版變更](CHANGELOG.md) · [建置與測試](docs/BUILD.md) · [上游說明](README.upstream.md)

| 檔案 | 主要變更 |
| --- | --- |
| [GlassFirstLaunch.swift](sources/GlassFirstLaunch.swift) | 首次啟動時備份並驗證檔案、記住還原選擇、保護使用者的同名設定檔 |
| [SquirrelConfig.swift](sources/SquirrelConfig.swift) 與 [SquirrelApplicationDelegate.swift](sources/SquirrelApplicationDelegate.swift) | 在記憶體中套用玻璃配色，視需要重新載入原有設定 |
| [SquirrelInputController.swift](sources/SquirrelInputController.swift) | 在輸入法選單中提供還原選項 |
| [SquirrelPanel.swift](sources/SquirrelPanel.swift) 與 [SquirrelTheme.swift](sources/SquirrelTheme.swift) | 繪製玻璃背景、選取區域與文字，讀取排列方式和透明度設定 |
| [postinstall](scripts/postinstall) 與 [InputSource.swift](sources/InputSource.swift) | 在目前登入的使用者環境中，依實際的 App 路徑註冊輸入方式 |

本版沿用官方的 Sparkle 更新來源。安裝上游更新可能會切換回官方版。若要保留本專案的功能，請從[本專案的發行頁面](https://github.com/roverdogee/squirrel-liquid-glass/releases)下載後續版本。

## 致謝與授權

感謝 [Rime](https://rime.im/) 與[鼠鬚管](https://github.com/rime/squirrel)的開發者。原生玻璃檢視元件移植自[鼠鬚管上游的 0cd71a6 提交紀錄](https://github.com/rime/squirrel/commit/0cd71a6130a5866b0ae6ba0494929ebdc8211194)。

特別感謝 **[Lufs X](https://github.com/LufsX)** 分享 [macos12_light 原作](https://github.com/LufsX/rime/blob/master/squirrel.yaml)。本專案以這套佈景主題為基礎，調整了選取項目的底色、背景、圓角、字級與間距，並加入直排、橫排與深色配色。

本專案由社群獨立建置，依 [GPL v3](LICENSE.txt) 授權發布。各項相依套件與資料均保留原有授權，詳見[來源與授權說明](docs/BUILD.md#sources)。螢幕快照中的 macOS 介面與金門大橋桌布歸原權利人所有。
