# Squirrel Liquid Glass

[简体中文](README.md) · **繁體中文**　｜　[下載主題 ZIP](https://github.com/roverdogee/squirrel-liquid-glass/releases/latest/download/Squirrel-Liquid-Glass.zip) · [版本紀錄](https://github.com/roverdogee/squirrel-liquid-glass/releases)

為 macOS [鼠鬚管](https://github.com/rime/squirrel)設計的半透明候選字窗。深藍色標示選取的詞，背景透出桌面的柔和色彩。直式排列保留舒適的行距，橫式排列則讓你在同一行選字。淺色和深色外觀會跟著系統切換。

## 金門大橋 · 實機預覽

點選下方的「淺色實拍」或「深色實拍」即可在本頁查看。兩張圖使用相同的背景和視窗位置，方便比較。

<details name="glass-appearance" open>
<summary><strong>淺色實拍</strong></summary>
<picture><img src="assets/preview.png" width="100%" alt="金門大橋日落背景上的淺色鼠鬚管候選字窗，左側直式，右側橫式"></picture>
</details>
<details name="glass-appearance">
<summary><strong>深色實拍</strong></summary>
<picture><img src="assets/preview-dark.png" width="100%" alt="金門大橋日落背景上的深色鼠鬚管候選字窗，左側直式，右側橫式"></picture>
</details>

附有編號的候選字窗呈現主題效果，上方搜尋欄屬於示範程式。截圖取自 macOS 27.3.1，測試程式採用官方鼠鬚管 1.1.2 的候選字窗原始碼和範例詞。為方便看清細節，測試視窗以 2.5 倍尺寸顯示，截圖為 3072 × 1200 像素。安裝後的字級和間距維持原值，每次只會顯示所選的一種排列方式。

## 安裝

已安裝鼠鬚管即可使用，無須更換輸入方案或詞庫。

1. [下載 Squirrel-Liquid-Glass.zip](https://github.com/roverdogee/squirrel-liquid-glass/releases/latest/download/Squirrel-Liquid-Glass.zip)，解壓縮後保留整個資料夾。
2. 連按兩下 `1-竖排.command` 或 `2-横排.command`。初次安裝任選一種，之後可用同一組檔案切換。
3. 指令稿會通知鼠鬚管重新部署。若外觀沒有變化，請在輸入法選單中選擇「重新部署」，再重新輸入。

| 連按兩下檔案 | 效果 |
| --- | --- |
| `1-竖排.command` | 直式排列，行距為 8 |
| `2-横排.command` | 橫式排列，候選詞顯示在同一行 |
| `3-还原.command` | 移除指令稿安裝的主題，還原原先選用的外觀 |

指令稿使用系統內建的 zsh 與 Ruby，可離線執行，適用於預設目錄 `~/Library/Rime`。若沒有內建 Ruby 或使用自訂目錄，請[手動安裝](#手動安裝)。

### 連按兩下 .command 需要設定權限嗎？

**通常不用。** 發行版壓縮檔中的三個指令稿都已具備執行權限。使用 Finder 解壓縮後即可連按兩下。指令稿本身不需要管理員權限、`sudo` 或「完整磁碟取用權」。

- **終端機要求取用「下載項目」檔案夾**。若你從這裡執行指令稿，可允許終端機讀取該檔案夾。也可以改為手動安裝。
- **提示沒有執行權限**。部分解壓縮工具可能會遺失[執行權限](https://support.apple.com/zh-tw/guide/terminal/apdd100908f-06b3-4e63-8a87-32e71241bab4/mac)。在「終端機」輸入 `cd` 加一個空格，將解壓縮後的 `Squirrel-Liquid-Glass` 檔案夾拖入視窗，按下 Return。接著執行下面這行指令，再連按兩下指令稿。

  ```sh
  chmod u+x ./1-竖排.command ./2-横排.command ./3-还原.command
  ```

- **提示無法驗證開發者**。這是 macOS 的安全性檢查，`chmod` 無法解決。可直接[手動安裝](#手動安裝)。若已確認來源且信任指令稿，可依照 [Apple 的說明](https://support.apple.com/zh-tw/102445)，在嘗試開啟後前往「系統設定 → 隱私權與安全性」。若出現「強制打開」，僅為這個指令稿確認。若系統提示檔案已損壞或含有惡意軟體，請停止執行。

## 如何保留原有設定

- 初次安裝會將既有的 `squirrel.custom.yaml` 備份至 `~/Library/Application Support/Squirrel Liquid Glass/Backups/`。
- 安裝工具在原始檔的 `patch:` 下插入附有標記的區塊，保留原有配色、應用程式設定、選單列與快速鍵。輸入方案、詞庫和學習紀錄均不更動。
- 還原時會保留你後來在主題區塊外所做的修改。若原先沒有設定檔，且未新增其他內容，指令稿會移除它建立的檔案。
- 遇到符號連結、非空的行內對照表、同名主題或手動修改過的主題區塊，指令稿會停止。這時請手動合併，避免覆寫原有設定。

## 手動安裝

從鼠鬚管選單開啟「用戶設定」所在的 Rime 目錄。修改後選擇「重新部署」。

**沒有 `squirrel.custom.yaml` 時**，複製壓縮檔內的[同名檔案](squirrel.custom.yaml)即可，預設採直式排列。

**已有此檔案時**，請先備份。將本專案檔案中四個以 `preset_color_schemes/squirrel_glass_` 開頭的配色區塊複製到現有的 `patch:` 下。依需求設定以下兩項。若已有同名鍵，請修改原值，避免重複加入 `patch:` 或同名鍵。

```yaml
patch:
  style/color_scheme: squirrel_glass_vertical
  style/color_scheme_dark: squirrel_glass_vertical_dark
```

若要改為橫式排列，將兩處 `vertical` 都改成 `horizontal`。手動安裝後，可透過還原原始檔移除主題。請勿編輯 `build/` 內自動產生的檔案。

## 相容性與來源

- 已使用[官方鼠鬚管 1.1.2](https://github.com/rime/squirrel/releases/tag/1.1.2) 隨附的 librime 1.16.0 驗證部署。Liquid Glass 是主題名稱。此版本透過[系統毛玻璃材質](https://github.com/rime/squirrel/blob/1.1.2/sources/SquirrelPanel.swift#L36-L53)模糊背景，折射與框線效果會受鼠鬚管版本、桌布及系統「減少透明度」設定影響。
- 改編自 Lufs X 的 [macos12_light](https://github.com/LufsX/rime/blob/master/squirrel.yaml)，調整了選取色、背景、字級、圓角與間距，並加入直式、橫式及深色配色。
- 本專案為獨立社群主題。主題設定與指令稿採用 [GPLv3](LICENSE) 授權。截圖中的 macOS 系統介面與桌布歸原權利人所有。
