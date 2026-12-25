# 更新日志

本项目遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/) 格式，版本号遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

---

> **维护规则**：一周内的更新合并为同一条记录（同一周内按模块累加，不逐次拆分提交）；跨周后按日期单独成条；跨多日合并的条目只标注结束日期；新增日志时遵守现有格式。

## 2026-12-23

本次累计：核心词典去重后 2894 条（44 个分区），正则 279 条，Agent 补充词典 36 条 + 正则 4 条，语言包 NLS 索引覆盖 1488 条。

### 深度汉化补充

| 模块 | 覆盖范围 |
|------|----------|
| Grok Build 更名适配 | 设置页、自动批准模式、技能同步、语音对话、PR 链接与署名、工作树清理、插件、浏览器、网络诊断、`.cursorignore`、远程控制、托盘菜单等 |
| Agent 模式补充 | 套餐与用量、额外用量积分、自动充值、余额剩余、窗口标题、消息反应数量、SSH 目标页与 Remote-SSH 命令等 |
| 启动与调试界面 | 空工作区提示、运行和调试 `launch.json` 引导、导入本地扩展链接、扩展悬停提示等 |
| 原生菜单与托盘 | 托盘 `New Chat` / `Open Grok Build` / `Quit`、原生菜单标签及菜单诊断 |
| 窗口标题与状态文案 | 补充 `Grok Build Settings - Grok Build` 等 `document.title` 翻译，处理 `No ` 半汉化与混合中英文纠正 |
| 界面细节补充 | `Updates unavailable`、`Show Selection History`、`Zen Mode`、`Render Whitespace`、PR 来源说明与 Agent 提交共同作者署名等 |
| 自定义页与快速输入 | 权限分组 `Writes` / `Allow all`、技能同步横幅与同步状态、命令/钩子/规则/子智能体空状态、规则/命令/子智能体/技能快速输入标题、占位符与校验提示、插件来源菜单及自定义页管理文案等 44 条 |
| 市场与插件来源 | `Grok Build Marketplace` 市场标签与 `Add Marketplace` 菜单（新建团队市场、导入 GitHub 仓库/本地文件夹）、`Import Marketplace` 表单、新建市场表单与市场管理文案 33 条 |
| 语言包桥接 | 自动补齐语言包 `main.i18n.json` 中 47 个 `electron-sandbox` 模块键，覆盖 VS Code 原生翻译链路 |

### 引擎调整

- 新增独立 Agent（molten）补充汉化机制：`Molten_Dictionary.json` + `molten_runtime.js`，通过 HTML 注入在 Agent 渲染层按文本节点、属性和标题补充翻译
- 清理旧 Agent/molten bundle 字面量替换与注入，修复 `YingYong_Bundle_TiHuan` 还原顺序，解决编辑器启动卡死
- 新增 Grok Build → Cursor 词典回退与品牌转换，复用旧 Cursor 词条并保留 Grok Build 品牌名
- 新增 `No ` 尾随空格保护，避免以 `No` 开头的状态文案被误译为「否」
- 修复 NLS 索引：支持 `{}` 占位符、最长 300 字符模板、空白归一化及带 `\n` 的原文，NLS 覆盖 1475 → 1488 条
- workbench 与 Agent 渲染层新增 `document.title` 监听，支持动态窗口标题翻译
- 工作台新增 `reacted` / `You and N others` 动态正则；Agent 运行时新增 `reacted` 与 CSS/标题兜底扫描
- 快速输入组件（quick input）纳入 `XiuZheng_ZhuTi_XuanZe` 触发链，并同步翻译输入框 `placeholder`、`data-placeholder`、`aria-placeholder`，修复规则、命令、子智能体、技能快速输入占位符未汉化
- `Partial_Fragments.json` 补充 12 条片段，覆盖被行内代码拆分的描述句（如 `/name`）及带快捷键后缀的提示句
- `Pattern_Dictionary.json` 新增 `N 个工具 enabled` / `N 个工具, N 个资源 enabled` 动态正则，修复工具数量状态半汉化

### 词典整理

- 移除 Agent 专属且官方已覆盖的条目（`Save`、`Cancel`、`Done`）及旧 Agent 设置项 39 条，保留 6 条 workbench 共用项
- `Partial_Fragments.json` 增至 254 条，`Dropdown_Fragments.json` 增至 379 条
- `Core_Dictionary.json` 新增 `Connecting…`（Unicode 省略号）→ `连接中…`，与已有 `Connecting...` 条目并存，覆盖首次设置等界面中使用 Unicode 省略号的连接状态按钮

### 启动脚本与目录

- 资源文件统一收进 `core/`（`Cursor_Localization_Tool.py`、`Cursor_Setting_Lookup.js`、`VSCode-language-pack-zh-hans.vsix`、`localization/`），根目录仅保留菜单入口、说明文档与截图
- 六个 Win/Mac 执行脚本移入 `scripts/` 并改为英文名：`localize-win.bat` / `restore-win.bat` / `repair-win.bat`、`localize-mac.sh` / `restore-mac.sh` / `repair-mac.sh`；Windows 执行逻辑拆分为 `scripts/*-win.ps1`，`.bat` 仅作启动包装器
- 参考 VibeKit 结构新增两个根目录启动菜单：`启动工具.cmd`（优先 Windows Terminal，失败回退独立 PowerShell 窗口）与 `启动工具.command`（macOS），打开后输入数字选择 `[1]` 启动汉化 / `[2]` 取消汉化 / `[3]` 修复校验 / `[Q]` 退出
- 三个 Windows 脚本统一支持拖入/粘贴安装目录或把安装文件夹拖到脚本图标，找不到安装目录时循环提示直至输入有效目录或回车退出
- 三个 macOS 脚本同步为与 Windows 相同的视觉与交互形态：盒框标题、彩色标签、确认/重试、按任意键退出、安装目录自动识别与拖入/粘贴/参数输入
- 修复 Windows 控制台运行汉化工具时中文输出乱码：Python 工具强制 stdout/stderr 使用 UTF-8，Win/Mac 启动脚本统一设置 `PYTHONIOENCODING=utf-8` 与 `PYTHONUTF8=1`
- 六个子脚本与 Python 工具内的交互文案、标题和日志中的产品名统一为 Grok Build（`Cursor.exe`、`Cursor.app`、`Cursor_Localization_Tool.py` 及内部环境变量/标记保持兼容不变）
- 优化执行反馈与缩进：Python 日志启用 `-u`、`PYTHONUNBUFFERED=1` 与逐行 flush 实时输出，控制台正文统一为 2 空格基础缩进并保持续行对齐
- 语言包安装日志汉化：翻译 VS Code CLI 的扩展安装输出，过滤 Node DeprecationWarning 与 Electron crashpad 噪声日志
- Windows 菜单与子脚本改由 `启动工具.cmd` / `.bat` 直接打开独立 PowerShell 窗口运行 `scripts/menu.ps1` 与 `scripts/*-win.ps1`，不再由 cmd 批处理托管，避免执行中按 Ctrl+C 弹出 `Terminate batch job (Y/N)?`；Python 补充 Ctrl+C 中断提示

### 文档更新

- `README.md`、`使用说明.md`、`使用说明.html` 同步多用户目录、自动更新禁用、Agent 补充汉化、`core/` 目录路径及 `scripts/` 英文脚本名与菜单入口用法
- 截图目录 `screenshots/` 更名为 `screen/`，`README.md` 界面截图更新为 4 张暗色主题截图
- 更新语言包 `VSCode-language-pack-zh-hans.vsix` 至 `1.148.2026121910`

## 2026-11-26

本周累计：bundle 字面量替换 +42 条（workbench 114 条、目录级 molten 59 条），正则 +4 条（累计 270 条）。

### 深度汉化补充

| 模块 | 覆盖范围 |
|------|----------|
| 扩展安全 | 验证扩展签名说明、管理员控制标记、市场不支持提示 |
| 计划与用量 | 套餐包含用量、升级方案入口、升级到指定方案、用量百分比与「已用」 |
| 模型不可用提示 | 套餐不支持该模型、固定设置说明、切换到已包含模型 |
| 积分充值面板 | 充值引导与扣款授权、自动充值设置项、低余额确认弹窗 |
| 退出确认弹窗 | 智能体仍在运行提示、自动恢复选项、停止后果说明、继续运行与停止并退出 |

## 2026-11-22

本周累计：主词典 +104 条（分类 32 → 38，累计 2880 条），正则 +2 条（累计 266 条），bundle 字面量替换 +119 条（workbench 88 条、目录级 molten 31 条），引擎调整 8 项，词典整理 1 项。

### 深度汉化补充

| 模块 | 覆盖范围 |
|------|----------|
| 顶部菜单与原生菜单 | 文件/编辑/视图/帮助 下拉项、快捷键、查看许可证、缩放与全选 |
| 远程与工作树 | 本机自托管执行节点、远程机器、创建工作树说明 |
| 画布 | 删除确认、不可用提示、加载与加载失败提示、画布标签 |
| 积分与用量面板 | 额外用量上限、用量百分比、充值入口 |
| 智能体与插件页面 | 智能体页面、云端智能体页面、插件页、通用 UI、命令面板 |
| molten 渲染层 | 用量百分比、额外用量积分、有效期提示、模式切换提示 |
| 智能体步骤计数 | 搜索、抓取、文件、目录、工具、浏览器操作等计数短语 |
| 权限模式与发送行为 | 权限下拉（总是询问/总是运行/总是允许/加入允许列表）、发送与队列动作、发送气泡提示 |
| 系统托盘菜单 | Quit 新版片段、显示数量、登录/注册、未读计数 |

### 引擎调整

- 整句精确匹配优先：片段替换前先查整句词典，修复 `Select All` 被拆成「选择 All」
- 新增元素级整句翻译与持续兜底扫描，抵消菜单重渲染回退
- 新增渲染进程 NLS 索引覆盖表 `Cursor_NLS_Zh.js`，按剥离句中助记符重建索引（1475 条）
- 新增主进程原生菜单标签钩子，支持 `&&` 助记符剥离与大小写不敏感匹配
- 新增渲染进程菜单诊断通道与菜单标签日志
- 菜单文本节点判定新增纯英文短标签兜底与深度兜底扫描
- 主词典加载后为含反引号的命令名派生无反引号副本
- 新增 bundle 目录级替换机制，覆盖 molten 渲染层（哈希资源文件按目录扫描）

### 词典整理

- 移除片段条目 `used`、`Browse` 两条子串替换，修复整句被拆坏

## 2026-11-18

本周累计共 60 条，另有引擎调整 1 项、词典整理 2 项。

### 深度汉化补充

| 模块 | 数量 |
|------|------|
| 主词典（调试模式与 /ask 调研提示、项目/画布弹窗与按钮、设置页、模型 tooltip 描述、用量卡片、面板标题、账户菜单、模型锁定提示、强度切换、升级卡片、设置开关、MCP 提示条） | 42 |
| 引导提示横条（/命令整句） | 12 |
| 系统托盘菜单（Quit 新版本片段、新建对话动态标签映射、兜底文案） | 3 |
| 设置页片段（套餐升级按钮前缀） | 1 |
| bundle 占位符字面量替换 | 1 |
| 通知弹窗（升级引导提示，含句点 / 无句点变体） | 1 |

### 引擎调整

- 主词典加载后为含 Markdown 反引号的命令名条目派生无反引号副本，匹配 DOM 去掉反引号后的命令 chip 文本

### 词典整理

- 清理过期命令标题 1 条（新版已移除的 Problems 视图隐藏命令）
- 去除同英文 key 的重复译文条目 6 条，词典校验冲突警告清零

## 2026-11-08

共补充约 50 条，覆盖积分充值、时间剩余提示、用量上限弹窗、运行模式、终端审批等模块。

### 深度汉化补充

| 模块 | 数量 |
|------|------|
| 积分充值设置 | ~7 |
| 时间剩余提示（单复数补全） | ~5 |
| 每周用量上限提示弹窗 | ~3 |
| 智能体停止重试提示 | ~3 |
| 命令行启动提示（短片段） | ~2 |
| 运行模式相关（弹窗 + 设置页） | ~22 |
| 工作区空状态提示 | ~3 |
| 隐私设置短片段 | ~2 |
| 终端命令审批弹窗 | ~5 |
| 白名单说明新版本（含 Read） | ~2 |

## 2026-11-05

共补充约 170 条，覆盖设置页、用量与升级弹窗、Cloud Agents 推广、语言下拉、菜单与通用 UI 等模块。

### 深度汉化补充

| 模块 | 数量 |
|------|------|
| 用量限制与升级弹窗 | ~20 |
| ORIGIN / Cloud Agents 推广弹窗 | ~16 |
| Plugins 引导弹窗 | ~5 |
| Allowlist 安全确认弹窗 | ~8 |
| 设置页（通用 / 计划与用量 / Voice / 对话 / 执行与审批 / 上下文与工具 / Git & PRs / 远程控制 / 工作树清理） | ~65 |
| Computer Use | ~3 |
| 语言下拉列表 | 28 |
| 菜单与通用 UI（含视图菜单、侧栏菜单） | ~15 |
| 队列消息与通知（含更新提示） | ~8 |
| 右键菜单 | ~2 |
| 高负载提示 | 1 |
| 智能体欢迎页模板 | 9 |

### 文档更新

- README.md 新增「过期条目检测」使用说明
- 文件说明表格新增 `check_stale_entries.py`

---

## 2026-07-15

核心词典结构调整，弹窗文案拆分为独立词典。

### 深度汉化补充

- 新增 `Ad_Popup_Dictionary.json` 独立维护弹窗翻译

### 引擎调整

- 核心词典结构优化，按功能模块划分 section

---

> 更早的变更记录略。
