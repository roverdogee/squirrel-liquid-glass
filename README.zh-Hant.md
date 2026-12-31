# 鼠鬚管 Liquid Glass

[简体中文](README.md) · **繁體中文**　｜　[下載 1.1.2.1 安裝套件](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.1/Squirrel-Liquid-Glass-1.1.2.1-universal-notarized.pkg) · [版本說明與校驗碼](https://github.com/roverdogee/squirrel-liquid-glass/releases/tag/v1.1.2.1)

以 [Rime 鼠鬚管 1.1.2](https://github.com/rime/squirrel/releases/tag/1.1.2) 為基礎的 macOS 輸入法社群版。在 macOS 26 以上版本，候選字視窗採用原生 Liquid Glass，透出桌面的色彩。文字與選取項目的藍色底色分開繪製，即使調低玻璃層的不透明度，候選字依然清晰。

**macOS 13 以上版本** · 支援 Apple 晶片與 Intel 處理器 · 已使用 Developer ID 簽署並通過 Apple 公證

![淺色模式下，金門大橋的落日映在海面上。左側直排顯示「海上生明月」，右側橫排顯示「天涯共此時」。](assets/golden-gate-light.png)

![深色模式下，月光與橋燈映在金門海峽。候選字視窗採用深色玻璃，選取項目以藍色標示。](assets/golden-gate-dark.png)

<details>
<summary>展開比較同一張日落桌布下的深色效果</summary>

![同一張日落桌布上的深色候選字視窗，可與第一張圖片比較。](assets/golden-gate-dusk.png)

</details>

螢幕快照擷取自 macOS 27.3.1，解析度為 3024 × 1234。展示程式使用本版候選字視窗的原始碼和安裝套件內的配色，將字級與間距放大至約 2.5 倍，並排呈現兩種排列方式。搜尋欄和範例詞彙僅供示範，實際輸入時只會顯示其中一種排列方式。macOS 13–15 使用系統的霧面玻璃效果，外觀會隨桌布和「降低透明度」設定而變化。

## 安裝與升級

> [!IMPORTANT]
> 這是完整的輸入法安裝套件。它與官方鼠鬚管使用相同的 App 識別碼和安裝路徑，**會取代現有的鼠鬚管，安裝後須登出**。請先儲存正在編輯的文件。

1. **已安裝鼠鬚管**的使用者請先備份 `~/Library/Rime` 與 `/Library/Input Methods/Squirrel.app`。首次安裝可略過這個步驟。
2. [下載已公證的 PKG](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.1/Squirrel-Liquid-Glass-1.1.2.1-universal-notarized.pkg)，按兩下開啟，依照系統提示授權安裝，登出後再登入。無須解壓縮原始碼或執行舊版佈景主題的安裝指令稿。
3. 在選單列選取「鼠鬚管」。若清單中沒有這個選項，請前往「系統設定 → 鍵盤 → 文字輸入 → 編輯」，加入鼠鬚管。

安裝套件保留官方的基本輸入方案、辭典與外掛模組。原有使用者會繼續沿用自己的 Rime 資料夾。套件未附白霜、萬象、個人詞庫或學習紀錄。

**從舊版佈景主題升級**時，原有的 `squirrel.custom.yaml` 可能會覆寫內建配色。請先備份這個檔案。若先前使用舊版 ZIP 安裝，且仍保留原始資料夾，可在升級前執行其中的 `3-还原.command`。若需手動合併，請只調整舊主題的配色和排列設定，保留自己的 App 設定與快速鍵。

## 切換排列方式與調整玻璃效果

預設為直排，淺色與深色外觀會隨系統切換。若要改成橫排，請在 `~/Library/Rime/squirrel.custom.yaml` 中加入以下設定，再從輸入法選單選取「重新部署」。若檔案中已有 `patch:`，請將設定合併到同一區塊，避免重複。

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
- **只調整一款配色**　配色內的設定優先於 `style`。例如，在 `patch:` 下加入 `preset_color_schemes/squirrel_glass_vertical/line_spacing: 10`，即可單獨增加淺色直排的行距。

所有內建配色都收錄在 [data/squirrel.yaml](data/squirrel.yaml)。請修改自己的 `squirrel.custom.yaml`，重新部署時會覆寫 `build/` 下自動產生的檔案。

## 更新與還原

本版沿用官方的 Sparkle 更新來源。安裝上游更新可能會切換回官方版。若要保留本專案的功能，請從[本專案的發行頁面](https://github.com/roverdogee/squirrel-liquid-glass/releases)下載後續版本。

若要回到官方版，請重新安裝[官方鼠鬚管](https://github.com/rime/squirrel/releases)，還原備份的佈景主題設定，再重新部署。請保留現有的使用者詞庫，以免遺失安裝後新學到的詞彙。

## 原始碼與驗證

[建置與測試](docs/BUILD.md) · [與官方 1.1.2 的程式碼差異](LiquidGlass-1.1.2.1.patch) · [上游說明](README.upstream.md)

| 檔案 | 主要變更 |
| --- | --- |
| [SquirrelPanel.swift](sources/SquirrelPanel.swift) | 採用原生玻璃背景，將背景、候選字區域與文字分層繪製 |
| [SquirrelTheme.swift](sources/SquirrelTheme.swift) | 讀取不透明度、外框寬度與深淺色配色，保留第三方佈景主題的預設行為 |
| [squirrel.yaml](data/squirrel.yaml) | 為直排與橫排各提供淺色、深色兩款配色 |
| [project.pbxproj](Squirrel.xcodeproj/project.pbxproj) | 將版本號碼設為 1.1.2.1 |

## 致謝與授權

感謝 [Rime](https://rime.im/) 與[鼠鬚管](https://github.com/rime/squirrel)的開發者。原生玻璃檢視元件移植自[鼠鬚管上游的 0cd71a6 提交紀錄](https://github.com/rime/squirrel/commit/0cd71a6130a5866b0ae6ba0494929ebdc8211194)。

特別感謝 **[Lufs X](https://github.com/LufsX)** 分享 [macos12_light 原作](https://github.com/LufsX/rime/blob/master/squirrel.yaml)。本專案以這套佈景主題為基礎，調整了選取項目的底色、背景、圓角、字級與間距，並加入直排、橫排與深色配色。

本專案由社群獨立建置，依 [GPL v3](LICENSE.txt) 授權發布。各項相依套件與資料均保留原有授權，詳見[來源與授權說明](docs/BUILD.md#sources)。螢幕快照中的 macOS 介面與金門大橋桌布歸原權利人所有。
