# Grok Build 深度汉化工具：一键把界面变成中文

> **更名说明**：Cursor 已更名为 **Grok Build**，本工具随之更名（原名「Cursor 深度汉化工具」）。环境变量（如 `CURSOR_INSTALL_DIR`）及默认安装路径（如 `Cursor.exe`、`%APPDATA%\Cursor`）暂未变动，请以本机实际安装为准。

> 本工具面向日常使用 Grok Build 的用户，在**不修改 Grok Build 核心程序**的前提下，将界面中的英文菜单、按钮、提示和说明替换为中文，降低阅读和操作成本。**目前官方智能体模式（Agent）已自带中文语言，本工具当前主要针对 IDE 编辑器模式（Editor）进行深度汉化**（并对少量残留英文提供补充翻译）。


## 工具介绍

Grok Build 官方目前已在智能体模式（Agent）中内置中文，但 **IDE 编辑器模式（Editor）** 仍未提供完整的中文界面。常见做法是安装 VS Code 汉化扩展，标准菜单和通用设置会变成中文，但编辑器模式下的侧栏、Grok Build 设置、插件市场等 **Grok Build 专有界面** 往往仍是英文，给习惯中文界面的用户增加了学习和使用成本。

**Grok Build 深度汉化工具** 在自动安装 VS Code 汉化包的同时，向工作台注入带词典的运行时脚本，把 **Grok Build 专有界面** 也替换成中文，让日常使用的界面尽量一眼能读懂。

### 覆盖区域

- **设置页**：账户、模型、规则、工具与 MCP、隐私等选项
- **智能体窗口**：对话、命令面板、模式切换（计划 / 询问 / 调试 / 多任务）等
- **插件市场**：插件名称、简介、获取按钮及市场相关文案
- **其它界面**：欢迎页、Git 变更面板、部分通知与推广弹窗等

### 主要特点

- **自动安装 VS Code 汉化包**：一键安装官方简体中文扩展（覆盖标准菜单、通用设置等）；如有更新，将自动根据 Grok Build 内置 VS Code 版本下载匹配的语言包并安装，无需手动去扩展市场搜索安装。
- **双层汉化，覆盖面更全**：通过注入脚本 + 本地词典，完整翻译 Grok Build 专有界面，例如智能体侧栏、Grok Build 设置（账户 / 模型 / 规则 / MCP）、插件市场、欢迎页、Git 面板及部分通知弹窗等。
- **不改动界面逻辑，可一键还原**：主要修改工作台文件（如 `workbench.html`）；系统托盘菜单会替换主进程 `main.js` 中少量固定文案。需要英文时在 `启动工具.cmd` / `启动工具.command` 菜单选择「取消汉化」即可恢复；已安装的 VSCode 汉化包 可保留。
- **维护成本低**：Grok Build 小版本更新后若有个别位置变回英文，再运行一次启动脚本即可，一般无需重装软件。
- **其它说明**：日常点得到的界面大多已是中文；个别菜单、动态文案或新版本新增词条可能仍为英文，可在词典中补充后重新注入。Agent 对话与模型生成内容不属于界面汉化范围。

## 界面截图

<img width="1120" height="798" alt="Grok Build 汉化后主界面" src="screen/Cursor-dark-01.png" />

<img width="1120" height="795" alt="Grok Build 汉化后编辑器界面" src="screen/Cursor-dark-02.png" />

<img width="1120" height="795" alt="Grok Build 汉化后设置页" src="screen/Cursor-dark-03.png" />

<img width="1120" height="795" alt="Grok Build 汉化后模型设置" src="screen/Cursor-dark-04.png" />


## 如何使用

### 环境要求

汉化工具依赖 **Python 3.8+**（Windows 通过 `启动工具.cmd` 菜单调用，Mac/Linux 通过 `启动工具.command` 菜单或 `scripts/` 下的 shell 脚本调用）。

1. 下载并解压汉化工具（内含 `启动工具.cmd` / `启动工具.command` 菜单入口）。
2. **Windows**：双击 `启动工具.cmd`。**Mac / Linux**：双击 `启动工具.command`（或在终端执行）。
3. 按菜单提示输入数字选择操作：`[1]` 启动汉化、`[2]` 取消汉化、`[3]` 修复校验、`[Q]` 退出。
4. 启动汉化会安装语言包并注入汉化，按提示可选打开 Grok Build。
5. **完全退出并重启** Grok Build（不要只重载窗口）。

```text
[1] 启动汉化  -  注入并更新汉化脚本，可选启动 Grok Build
[2] 取消汉化  -  恢复工作台文件为原始英文状态
[3] 修复校验  -  修复 product.json 校验，解决「安装已损坏」提示
[Q] 退出
```

**Mac 在终端中运行启动菜单：**
1. 打开**终端**：按 `Cmd + 空格`，输入「终端」后回车。
2. 在终端输入 `zsh` 加空格，再把 `启动工具.command` 拖入窗口补全路径后回车，输入 `1` 选择「启动汉化」，再按提示输入 `Y` 确认。

> 若双击或运行提示没有执行权限，先在项目根目录执行 `chmod +x 启动工具.command`（`scripts/*.sh` 同理）。

**若安装后顶部菜单仍为英文**，请手动切换显示语言：
1. 按 `Ctrl+Shift+P`（macOS：`Cmd+Shift+P`）打开**命令面板**
2. 输入 `Configure Display Language`，选择 **配置显示语言**
3. 在列表中选择 **中文(简体)**（`zh-cn`）
4. 按提示**完全退出并重启** Grok Build

若没有 **中文(简体)** 选项，在扩展市场中搜索并安装 **Chinese (Simplified) Language Pack**，再重新执行上述步骤。

## 恢复英文

Windows 双击 `启动工具.cmd` 输入 `2`；Mac / Linux 运行 `启动工具.command` 输入 `2`（也可直接运行 `scripts/restore-win.bat` / `scripts/restore-mac.sh`）。

同样要**完全退出并重启**。语言包会保留，只是撤销注入、恢复备份文件。

## 路径配置

默认自动检测 Grok Build 安装位置，一般无需修改。

**Windows**：Grok Build 装在非默认路径时，运行 `启动工具.cmd` 选择对应功能后按提示**直接拖入或粘贴安装文件夹路径**即可；也可以把安装文件夹直接拖到 `scripts/` 下对应的 `.bat` 图标上。如需预设路径，可在运行前设置环境变量 `CURSOR_INSTALL_DIR`（`set` 仅对当前终端窗口生效，长期使用可写入系统环境变量）：

```bat
set "CURSOR_INSTALL_DIR=D:\Program Files\cursor"
```

路径需指向**含 `Cursor.exe` 的安装文件夹**（拖入 `Cursor.exe` 或 `resources\app` 等子目录也会自动识别到安装根目录）。若用户数据目录也不在默认位置，可额外设置（一般不用改）：

```bat
set CURSOR_USER_DATA_DIR=C:\Users\你的用户名\AppData\Roaming\Cursor
```

**macOS / Linux**：默认自动识别 `/Applications/Cursor.app`；找不到时脚本会提示直接粘贴路径或把 `Cursor.app` 拖入终端窗口。也可在 `scripts/localize-mac.sh`（或 `scripts/restore-mac.sh`、`scripts/repair-mac.sh`）开头增加：

```bash
export CURSOR_INSTALL_DIR="/Applications/Cursor.app"
```

或运行前临时指定：`export CURSOR_INSTALL_DIR="/Applications/Cursor.app"`（Linux 指向包含 `resources/app` 的安装目录），也可把目录作为参数传入：`bash scripts/localize-mac.sh "/Applications/Cursor.app"`。用户数据目录可选：

```bash
export CURSOR_USER_DATA_DIR="$HOME/Library/Application Support/Cursor"
```

保存后重新运行启动脚本。

也可通过环境变量 `CURSOR_INSTALL_DIR`、`CURSOR_USER_DATA_DIR` 覆盖（见下表），由 `core/Cursor_Localization_Tool.py` 优先读取：

| 变量 | 含义 |
| --- | --- |
| `CURSOR_INSTALL_DIR` | 安装根目录（含 `Cursor.exe` 或 `Cursor.app`） |
| `CURSOR_USER_DATA_DIR` | 用户数据目录（默认 `%APPDATA%\Cursor` 或 macOS `~/Library/Application Support/Cursor`） |

## 文件说明

| 文件 | 说明 |
| --- | --- |
| `core/Cursor_Localization_Tool.py` | 主程序（组装注入脚本 + 语言包安装） |
| `core/localization/runtime/` | 注入用 JS 运行时（`bootstrap.js` / `engine.js` / `market.js` / `init.js` / `helpers.js` / `keywords.js`） |
| `core/localization/Core_Dictionary.json` | 通用界面主词典（设置、Agent、菜单等） |
| `core/localization/Partial_Fragments.json` | 设置页长句部分匹配（`TiHuan_BuFen_WenBen`） |
| `core/localization/Dropdown_Fragments.json` | 下拉/快速选择文本片段（`FanYi_XiaLa_WenBen`） |
| `core/localization/Cursor_Settings_Fragments.json` | Grok Build 设置页 MCP/域名片段（`Cursor_SheZhi_*_SuiPian`） |
| `core/localization/runtime/helpers.js` | 通用 DOM 补丁辅助（`FanYi_Scope_*`、`FanYi_SheZhiGen_*`、`FanYi_Cursor_SheZhi_*`、`FanYi_ZiShu_QuYu`） |
| `core/localization/runtime/keywords.js` | 合并后的 `QuanJu_BaoHan_GuanJianCi` 关键词表（按补丁标签引用） |
| `core/localization/Pattern_Dictionary.json` | 动态文本正则替换规则 |
| `core/localization/Ad_Popup_Dictionary.json` | 左下角推广 / 通知弹窗词典 |
| `core/localization/Hints_Dictionary.json` | Composer 欢迎页 / 命令引导提示横条整句（`Use /xxx to ...`） |
| `core/localization/Plugin_Marketplace_Dictionary.json` | 插件市场专用词典（注入后首次进入市场页才加载到内存） |
| `core/localization/Bundle_Replacements.json` | workbench bundle 内受控重建组件的固定字面量替换（同托盘机制，直接改源码字符串） |
| `core/VSCode-language-pack-zh-hans.vsix` | 官方简体中文语言包（core 目录；版本不匹配时自动从市场下载覆盖） |
| `启动工具.cmd` / `启动工具.command` | 根目录启动菜单：输入数字选择启动汉化 / 取消汉化 / 修复校验 |
| `scripts/menu.ps1` | Windows 启动菜单（被 `启动工具.cmd` 以独立 PowerShell 窗口直接运行） |
| `scripts/localize-win.ps1` / `scripts/restore-win.ps1` / `scripts/repair-win.ps1` | Windows 实际执行脚本（PowerShell） |
| `scripts/localize-win.bat` / `scripts/restore-win.bat` / `scripts/repair-win.bat` | Windows 启动包装器（可单独双击或拖入安装目录，直接打开 PowerShell 窗口） |
| `scripts/localize-mac.sh` / `scripts/restore-mac.sh` / `scripts/repair-mac.sh` | macOS / Linux 实际执行脚本 |
| `core/Cursor_Setting_Lookup.js` | 辅助查找设置页英文原文 |

## 维护翻译

修改对应文件后，在项目根目录运行 `python core/Cursor_Localization_Tool.py` 并重启 Grok Build。

| 维护对象 | 编辑文件 | 格式 |
| --- | --- | --- |
| 通用界面 | `core/localization/Core_Dictionary.json` | `sections[].entries`: `[英文, 中文]` |
| 动态文案（含数字等） | `core/localization/Pattern_Dictionary.json` | `patterns`: `{regex, flags, replacement}` |
| 插件市场 | `core/localization/Plugin_Marketplace_Dictionary.json` | `pluginNames`、`descriptionFragments` 等字段 |
| 广告弹窗 | `core/localization/Ad_Popup_Dictionary.json` | `entries`: `[英文, 中文]` |
| 引导提示横条 | `core/localization/Hints_Dictionary.json` | `entries`: `[英文, 中文]`，命令名保留英文 |
| 受控重建组件占位符 | `core/localization/Bundle_Replacements.json` | `files`（相对 app 根目录）+ `replacements`: `[源码片段, 中文片段]` |

若词典仍平铺在 `core/` 目录下（旧版路径），程序也会自动识别；`core/localization/` 优先。

校验词典（可选）：

```bash
python core/localization/tools/validate_dictionary.py
```

**注意**：中文译文中不要使用全角引号 `""`，以免生成的 JS 报错。

### 市场页可选开关（开发者工具控制台）

```javascript
localStorage.setItem('Cursor_Localization_Market_Translate', '0')  // 关闭市场中文描述
localStorage.setItem('Cursor_Localization_Market_Online_Translate', '1')  // 开启在线翻译兜底
```

修改后重启 Grok Build。

## 工作原理（简述）

汉化由**两层机制**叠加完成：

| 层级 | 机制 | 覆盖范围 |
| --- | --- | --- |
| 官方语言包 | 自动安装 `VSCode-language-pack-zh-hans.vsix` | VS Code 标准菜单、设置项、内置扩展 |
| 注入脚本 | `Cursor_Localization.js` 运行时替换 | Grok Build 专有界面（智能体、市场、弹窗等） |

执行步骤：

1. 检测 Grok Build 内置 VS Code 版本，必要时从市场自动下载匹配的 `VSCode-language-pack-zh-hans.vsix` 并覆盖 core 目录中的文件
2. 安装/更新官方简体中文语言包，并设置 `locale.json` 为 `zh-cn`
3. 桥接 Grok Build 私有扩展翻译到语言包通道
4. 备份 `workbench.html`、`product.json`
5. 生成 `Cursor_Localization.js` 并注入到 `workbench.html`
6. 同步更新 `product.json` 中的文件校验值（避免「安装损坏」提示）

取消汉化（`--restore`）会恢复备份文件，**不会卸载**已安装的语言包扩展。

## 常见问题

- **更新 Grok Build 后汉化失效了**：重新再运行一次汉化脚本即可。
- **已经执行汉化但是没有生效**：确认已完全重启了 Grok Build。
- **汉化后顶部菜单仍是英文**：按 `Ctrl+Shift+P`（Mac 用 `Cmd+Shift+P`）→ 输入「Configure Display Language」→ 选 **中文(简体) / zh-cn** → 再完全重启一次。如果没有 **中文(简体)** 选项，在扩展市场中搜索并安装 **Chinese (Simplified) Language Pack** 后重新设置。
- **系统托盘右键菜单仍是英文**：托盘菜单在主进程 `main.js` 里。请**以管理员身份**重新运行汉化脚本，然后完全退出 Grok Build（托盘图标也要关掉）再打开。Grok Build 更新后需再运行一次。
- **执行脚本找不到 Grok Build**：一般是因为 Grok Build 未装在默认目录中。运行 `启动工具.cmd` 选择对应功能（或直接运行 `scripts/` 下的对应脚本）后按提示把安装文件夹**拖入窗口或粘贴路径**回车即可；也可以把安装文件夹直接拖到对应脚本图标上，或用记事本在 `scripts/` 对应脚本开头 `cd /d "%~dp0"` 后面增加一行指定安装目录，保存后重新运行。

```bat
set "CURSOR_INSTALL_DIR=D:\Program Files\cursor"
```

Mac / Linux 可在 `scripts/localize-mac.sh` 开头增加 `export CURSOR_INSTALL_DIR="/Applications/Cursor.app"`，详见上文「路径配置」。

- **执行脚本时仍然出错**：直接将汉化脚本拖入 Grok Build 对话框，发送以下提示词：

```
我需要安装这个汉化工具，汉化时出现了报错，帮我检查并重新执行脚本，我安装目录是：XXX
```

### 其它情况

| 现象 | 处理 |
| --- | --- |
| 运行脚本报错 / 弹出 Microsoft Store / 汉化无输出 | 多半是 **未安装真正的 Python**，仅有 Windows「应用执行别名」占位程序。运行 `where python`，若路径为 `...\Microsoft\WindowsApps\python.exe` 即属此情况。从 [python.org](https://www.python.org/downloads/) 安装 Python 3（勾选 **Add python.exe to PATH**），或 `winget install Python.Python.3.12`；安装后重开终端，用 `python --version` 验证。可选：在 **设置 → 应用 → 高级应用设置 → 应用执行别名** 关闭 `python.exe` / `python3.exe` 商店快捷方式 |
| 提示 installation appears to be corrupt / 安装已损坏 | 先运行 `启动工具.cmd` 输入 `3`（或 `scripts/repair-win.bat`），或执行 `python core/Cursor_Localization_Tool.py --fix-checksum`；若提示权限不足，Windows 请**以管理员身份运行**启动/修复脚本；完成后完全重启 Grok Build |
| 标准菜单仍是英文（语言包未装上） | 确认网络可访问 VS Code 市场并重跑脚本；或手动将匹配版本的 VSIX 重命名为 `VSCode-language-pack-zh-hans.vsix` 放入 `core/` 目录后重跑 |
| 语言包自动安装失败 | 命令面板运行 **Extensions: Install from VSIX...** 安装 `core/` 目录中的 VSIX，再运行 **Configure Display Language** 选 **zh-cn**，重启 Grok Build |
| 离线环境 | 从 [语言包市场页](https://marketplace.visualstudio.com/items?itemName=MS-CEINTL.vscode-language-pack-zh-hans) 下载与 Grok Build 内置 VS Code 主版本一致的 VSIX（如 `1.105.1` 对应 `1.105.x`），重命名后放入 `core/` 目录 |
| 部分英文未翻译 | 在对应词典中补充条目后重新注入 |
| Grok Build 大版本升级后语言包报错 | 重新运行汉化脚本，会自动下载与新版匹配的语言包 |
| 需要恢复原版 | `启动工具.cmd` 输入 `2`（或 `scripts/restore-win.bat`），或 `--restore` |
