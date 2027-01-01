# 鼠鬚管 Liquid Glass

[简体中文](README.md) · **繁體中文**　｜　[下載 1.1.2.2 正式版](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.2/Squirrel-Liquid-Glass-1.1.2.2-universal-notarized.pkg) · [更新紀錄](CHANGELOG.md) · [驗證與建置](docs/BUILD.md)

以 [官方鼠鬚管 1.1.2](https://github.com/rime/squirrel/releases/tag/1.1.2) 為基礎的 macOS 輸入法社群版，在 macOS 26 以上版本採用原生 Liquid Glass。候選字視窗支援直排與橫排，淺色與深色外觀隨系統切換。玻璃背景、選取項目的藍色底色與文字分開繪製，調低背景的不透明度後，候選字依然清晰。

**macOS 13 以上版本** · 支援 Apple 晶片與 Intel 處理器 · 已使用 Developer ID 簽署並通過 Apple 公證

## 從官方版直接升級

**官方鼠鬚管 1.1.2 可以直接升級至 1.1.2.2，無須先解除安裝。** 新版會取代鼠鬚管程式，沿用 `~/Library/Rime/` 裡的設定與詞庫。原有的佈景主題檔案也會保留，候選字視窗預設改用直排玻璃外觀。

| 項目 | 升級後的變化 | 需要做什麼 |
| --- | --- | --- |
| 輸入方案、快速鍵、各 App 的設定 | **保留**。繼續讀取原有設定檔。 | 無須搬移或合併 YAML 檔案。 |
| 個人詞庫與學習紀錄 | **保留**。繼續使用原有的 `*.userdb`。 | 無須匯出或重新匯入。 |
| 自行安裝的辭典與模型 | **保留**。沿用使用者資料夾內的白霜拼音、萬象模型等。 | 無須重新下載。本套件未附白霜或萬象。 |
| 自訂佈景主題 | **保留檔案，切換外觀**。首次啟動時先備份佈景主題設定，再套用玻璃配色。 | 想換回原來的外觀時，從選單選取[「還原原有佈景主題」](#原本使用自訂佈景主題)。 |
| 官方預設佈景主題 | **改用玻璃外觀**。仍可選擇原生配色 `native`。 | 若選單沒有還原選項，可[手動改回原生配色](#原本使用官方預設佈景主題)。 |
| 鼠鬚管程式 | **取代** `/Library/Input Methods/Squirrel.app`，無法與官方版並存。 | 若曾手動將辭典、外掛模組或佈景主題放進 App 內，請事先另存。 |

> [!IMPORTANT]
> **自動備份僅包含佈景主題相關檔案。** 若日後需要完整還原，請在安裝前將原 App 與整個 `~/Library/Rime/` 另存到其他位置。

[外觀預覽](#候選字視窗) · [安裝步驟](#安裝與升級) · [備份位置](#備份內容) · [還原佈景主題或程式](#如何還原) · [直排、橫排與透明度](#切換排列方式與調整玻璃效果)

## 候選字視窗

![淺色模式下，金門大橋的落日映在海面上。左側直排顯示「海上生明月」，右側橫排顯示「天涯共此時」。](assets/golden-gate-light.png)

![深色模式下，月光與橋燈映在金門海峽。候選字視窗採用深色玻璃，選取項目以藍色標示。](assets/golden-gate-dark.png)

<details>
<summary>展開比較同一張日落桌布下的深色效果</summary>

![同一張日落桌布上的深色候選字視窗，可與第一張圖片比較。](assets/golden-gate-dusk.png)

</details>

macOS 13–15 採用系統的霧面玻璃效果。以上畫面擷取自 macOS 27.3.1，使用本專案的候選字視窗程式碼與內建配色。為方便比較，示範畫面並排顯示兩種排列方式，字級與間距放大約 2.5 倍。實際輸入時只會顯示一種排列方式。

## 安裝與升級

1. 儲存正在編輯的文件，完成目前的輸入。[下載已通過公證的 PKG](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.2/Squirrel-Liquid-Glass-1.1.2.2-universal-notarized.pkg)，按兩下開啟，依照系統提示安裝。無須下載原始碼、執行舊版指令稿或移走 `squirrel.custom.yaml`。
2. 登出 macOS 再登入，讓系統更新輸入方式和選單列。若找不到「鼠鬚管」，請前往「系統設定 → 鍵盤 → 文字輸入 → 編輯」加入。
3. 切換到鼠鬚管，在文字欄位中輸入。原有使用者可繼續使用原來的輸入方案，首次安裝的使用者可先使用套件隨附的官方基本方案。

<details>
<summary>升級時還有哪些檔案會更新？</summary>

Rime 會正常更新 `build/` 快取、`installation.yaml`、`user.yaml` 和詞庫中的學習紀錄。部署時會優先採用使用者資料夾內的 `default.yaml`、`squirrel.yaml` 和 `*.schema.yaml`，即使內建檔案與它們同名也一樣。

本版沿用官方鼠鬚管 1.1.2 的 librime 1.16.0、基本辭典與外掛模組。若原先使用其他自行編譯的版本，隨 App 安裝的引擎和外掛模組也會一併更換。

</details>

## 備份內容

在 Finder 中按 **⇧⌘G**，貼上下列路徑，再按 Return 鍵。

```text
~/Library/Application Support/Squirrel Liquid Glass/FirstLaunch/
```

每個 macOS 帳號首次正常啟動時，鼠鬚管會從 `~/Library/Rime/` 複製下列**已經存在**的檔案，保留原有的相對路徑。備份成功後，重新啟動、重新部署或覆蓋安裝都不會改寫這份備份。

| 檔案 | 用途 |
| --- | --- |
| `squirrel.custom.yaml` | 鼠鬚管原有的自訂設定，可能包含配色、字體和各 App 的選項。 |
| `squirrel.yaml` | 自行放入使用者資料夾的完整設定檔。多數使用者沒有這個檔案。 |
| `build/squirrel.yaml` | 當時部署產生的設定檔，僅供比對。 |

若沒有舊設定，備份資料夾內可能沒有 YAML 檔案。佈景主題引用的其他檔案須另行備份。請保留備份資料夾及其上層資料夾中用於驗證和記錄狀態的隱藏檔案。若遇到符號連結、權限異常或驗證失敗，程式會略過自動切換佈景主題的步驟。

## 如何還原

### 原本使用自訂佈景主題

從選單列開啟鼠鬚管選單，選取 **「還原原有佈景主題」**。鼠鬚管會停用自動切換，立即依照目前的設定顯示。舊備份不會覆寫現有檔案，安裝後調整的快速鍵和各 App 的設定都會保留。

這個選項只在自動套用佈景主題時出現。還原後，再次啟動也不會強制切回玻璃配色。

### 原本使用官方預設佈景主題

若選單中有「還原原有佈景主題」，可以先選取這一項。若沒有這個選項，或重新部署後仍顯示玻璃外觀，請在 `~/Library/Rime/squirrel.custom.yaml` 中指定官方的 `native` 配色，再從選單選取「重新部署」。

```yaml
patch:
  style/color_scheme: native
  style/color_scheme_dark: native
```

若檔案中已有 `patch:`，只需在該區塊新增或修改這兩個配色設定。若檔案不存在，可新建檔案並貼上完整範例。

### 找回備份時的設定或換回官方程式

- **找回舊設定**　先另存目前的設定檔，再對照[首次備份](#備份內容)裡的 `squirrel.custom.yaml` 或 `squirrel.yaml`，將需要的設定合併到使用者資料夾內的同名檔案。若有「還原原有佈景主題」，請先選取該項目，再選取「重新部署」。`build/squirrel.yaml` 僅供比對。
- **換回官方程式**　重新安裝[官方鼠鬚管](https://github.com/rime/squirrel/releases)，登出後再登入。若曾手動指定本專案的配色，請改回原來的配色並重新部署。保留現有的使用者詞庫，以免遺失升級後新學到的詞彙。

## 切換排列方式與調整玻璃效果

若已使用本專案內建的直排或橫排配色，並選用對應的深色配色或將該項留空，升級後會沿用原來的排列方式。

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

<details>
<summary>查看原始碼的主要變更</summary>

| 檔案 | 主要變更 |
| --- | --- |
| [GlassFirstLaunch.swift](sources/GlassFirstLaunch.swift) | 首次啟動時備份並驗證檔案、記住還原選擇、保護使用者的同名設定檔 |
| [SquirrelConfig.swift](sources/SquirrelConfig.swift) 與 [SquirrelApplicationDelegate.swift](sources/SquirrelApplicationDelegate.swift) | 在記憶體中套用玻璃配色，視需要重新載入原有設定 |
| [SquirrelInputController.swift](sources/SquirrelInputController.swift) | 在輸入法選單中提供還原選項 |
| [SquirrelPanel.swift](sources/SquirrelPanel.swift) 與 [SquirrelTheme.swift](sources/SquirrelTheme.swift) | 繪製玻璃背景、選取區域與文字，讀取排列方式和透明度設定 |
| [postinstall](scripts/postinstall) 與 [InputSource.swift](sources/InputSource.swift) | 在目前登入的使用者環境中，依實際的 App 路徑註冊輸入方式 |

</details>

本版沿用官方的 Sparkle 更新來源。安裝上游更新可能會切換回官方版。若要保留本專案的功能，請從[本專案的發行頁面](https://github.com/roverdogee/squirrel-liquid-glass/releases)下載後續版本。

## 致謝與授權

感謝 [Rime](https://rime.im/) 與[鼠鬚管](https://github.com/rime/squirrel)的開發者。原生玻璃檢視元件移植自鼠鬚管上游的 [PR #1141](https://github.com/rime/squirrel/pull/1141)（[提交紀錄 88dad5d](https://github.com/rime/squirrel/commit/88dad5d1b9453228185a17011f8d7c95819a60a6)）。

特別感謝 **[Lufs X](https://github.com/LufsX)** 分享 [macos12_light 原作](https://github.com/LufsX/rime/blob/master/squirrel.yaml)。本專案以這套佈景主題為基礎，調整了選取項目的底色、背景、圓角、字級與間距，並加入直排、橫排與深色配色。

本專案由社群獨立建置，依 [GPL v3](LICENSE.txt) 授權發布。各項相依套件與資料均保留原有授權，詳見[來源與授權說明](docs/BUILD.md#sources)。螢幕快照中的 macOS 介面與金門大橋桌布歸原權利人所有。
