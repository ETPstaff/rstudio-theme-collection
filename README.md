# rstudio-theme-collection

把 Emacs 的 **doom-one**、**modus-themes** 與 Neovim 的 **nordic.nvim** 配色帶進 RStudio 的 R 套件。

| 主題 id | RStudio 中的名稱 | 類型 |
|---|---|---|
| `doom-one` | Doom One | 暗色 |
| `modus-vivendi` | Modus Vivendi | 暗色 |
| `nordic` | Nordic | 暗色 |
| `modus-operandi-tinted` | Modus Operandi Tinted | 亮色 |

## 安裝

```r
# install.packages("remotes")
remotes::install_github("ETPstaff/rstudio-theme-collection")
```

> 套件名稱是 `rsthemecollection`（R 套件名稱不能有 `-`），GitHub repo 名稱則是 `rstudio-theme-collection`。

## 使用

以下指令要在 RStudio 裡執行：

```r
library(rsthemecollection)

list_themes()                     # 列出內建主題
install_themes()                  # 全部安裝到 RStudio（之後也能在 Global Options > Appearance 裡選）
use_theme("doom-one")             # 安裝並套用
use_theme("modus-operandi-tinted")
remove_themes()                   # 移除（目前正在使用的主題會被略過）
```

## 自訂顏色

每個主題就是 `inst/palettes/` 底下的一個 `.dcf` 檔，一行一個 `欄位: 顏色`。

**只想自己用：** 複製一份 palette 檔，改顏色和 `name`，然後直接套用那個檔案：

```r
file.copy(system.file("palettes", "doom-one.dcf", package = "rsthemecollection"),
          "~/my-theme.dcf")
# 編輯 ~/my-theme.dcf 後：
use_theme("~/my-theme.dcf")
```

**想加進套件：** 在 `inst/palettes/` 新增一個 `.dcf`，重新安裝套件就會出現在 `list_themes()` 裡。

想看產生出來的 CSS：`file.edit(write_theme("doom-one"))`

### Palette 欄位

| 欄位 | 用途 |
|---|---|
| `name` | RStudio 中顯示的主題名稱 |
| `is_dark` | `TRUE` / `FALSE`，決定 RStudio 介面用暗色或亮色 |
| `background`, `foreground` | 編輯器底色、文字顏色 |
| `gutter_bg`, `gutter_fg` | 行號欄底色、行號顏色 |
| `gutter_active_bg`, `gutter_active_fg` | 目前行的行號 |
| `cursor` | 游標 |
| `selection` | 選取範圍 |
| `active_line` | 目前行的底色 |
| `bracket_border` | 對應括號的外框 |
| `print_margin`, `invisible`, `indent_guide` | 邊界線、不可見字元、縮排參考線 |
| `comment` | 註解 |
| `keyword` | `if`、`function`、`for` 等關鍵字 |
| `operator` | `<-`、`+`、`|>` 等運算子 |
| `constant` | `TRUE`、`FALSE`、`NULL`、`NA` |
| `number` | 數字 |
| `string` | 字串 |
| `function` | 函式呼叫（需開啟 Global Options > Code > Display > Highlight R function calls） |
| `type`, `variable`, `tag` | 型別、參數、HTML 標籤 |
| `error`, `warning` | 錯誤、警告 |
| `heading`, `markup_list`, `link` | Markdown 標題、清單、連結 |
| `chunk_bg` | R Markdown / Quarto code chunk 的底色 |
| `debug_line` | 除錯時目前執行行的底色 |
| `rainbow_1` … `rainbow_7` | 彩虹括號（需開啟 Global Options > Code > Display > Use rainbow parentheses） |

### RStudio 介面欄位（選填）

這些欄位控制編輯器以外的部分：分頁、工具列、窗格之間的空隙、彈出選單、捲軸。沒填的話會自動沿用括號裡的編輯器顏色，所以舊的 palette 檔不用改也能用。

| 欄位 | 用途 |
|---|---|
| `ui_background` | 整個視窗底色，也就是窗格之間的空隙（`gutter_bg`） |
| `ui_border` | 窗格邊框（`gutter_bg`） |
| `ui_tab_bg`, `ui_tab_fg` | 分頁列與未選取分頁（`gutter_bg`, `gutter_fg`） |
| `ui_tab_hover_bg` | 滑鼠移到分頁上（`active_line`） |
| `ui_tab_active_bg`, `ui_tab_active_fg` | 目前選取的分頁（`background`, `foreground`） |
| `ui_toolbar_bg`, `ui_toolbar_fg` | 主工具列、各窗格工具列、`View()` 表頭（`background`, `foreground`） |
| `ui_search_bg` | 搜尋框（`gutter_bg`） |
| `ui_progress` | 背景工作 / Build 的進度條（`cursor`） |
| `ui_menu_bg`, `ui_menu_fg` | 自動完成、下拉選單（`background`, `foreground`） |
| `ui_menu_selected_bg`, `ui_menu_selected_fg` | 選單中選取的項目（`selection`, `foreground`） |
| `ui_menu_border` | 選單外框（`print_margin`） |
| `ui_scrollbar_track`, `ui_scrollbar_thumb` | 捲軸軌道、捲軸本體（`background`, `selection`） |

範本在 `inst/templates/template.rstheme`，裡面每個 `{{欄位}}` 會被換成 palette 的值；新增欄位時兩邊都要加。

## 注意事項

- RStudio 不讓你覆寫**正在使用中**的主題。改完顏色後用 `use_theme()` 重新套用就好，它會自動先切到內建主題、重裝、再切回來；`install_themes()` 遇到這種情況則會報錯並提示你先切換。
- 需要 RStudio 1.2 以上，RStudio theme 請用預設的 **Modern**（Global Options > Appearance）。
- Windows / macOS 桌面版最上面的選單列（File、Edit…）是作業系統原生的，主題改不到。
- 介面部分用的不是 RStudio 官方承諾穩定的 class，RStudio 改版後可能有少數地方要調整。

## 致謝

- [doom-themes](https://github.com/doomemacs/themes)（doom-one 配色）
- [modus-themes](https://protesilaos.com/emacs/modus-themes)，作者 Protesilaos Stavrou（modus-operandi-tinted、modus-vivendi 配色）
- [nordic.nvim](https://github.com/AlexvZyl/nordic.nvim)，作者 Alexander van Zyl（nordic 配色，MIT 授權）
- [rsthemes](https://github.com/gadenbuie/rsthemes)，作者 Garrick Aden-Buie（RStudio 介面的 CSS selector 參考自此，MIT 授權）
