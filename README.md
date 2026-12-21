# rstudio-theme-collection

把 Emacs 的 **doom-one** 與 **modus-themes** 配色帶進 RStudio 的 R 套件。

| 主題 id | RStudio 中的名稱 | 類型 |
|---|---|---|
| `doom-one` | Doom One | 暗色 |
| `modus-vivendi` | Modus Vivendi | 暗色 |
| `modus-operandi-tinted` | Modus Operandi Tinted | 亮色 |

## 安裝

```r
# install.packages("remotes")
remotes::install_github("<your-github-username>/rstudio-theme-collection")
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

範本在 `inst/templates/template.rstheme`，裡面每個 `{{欄位}}` 會被換成 palette 的值；新增欄位時兩邊都要加。

## 注意事項

- RStudio 不讓你覆寫**正在使用中**的主題。改完顏色後用 `use_theme()` 重新套用就好，它會自動先切到內建主題、重裝、再切回來；`install_themes()` 遇到這種情況則會報錯並提示你先切換。
- 需要 RStudio 1.2 以上。

## 致謝

- [doom-themes](https://github.com/doomemacs/themes)（doom-one 配色）
- [modus-themes](https://protesilaos.com/emacs/modus-themes)，作者 Protesilaos Stavrou（modus-operandi-tinted、modus-vivendi 配色）
