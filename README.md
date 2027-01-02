# 软件交付协作规范（software-dev-protocol）

一套基于真实项目开发经历沉淀的通用软件开发 Agent Skill：把「需求 → 方案 → 改动 → 验证 → 打包 → 归档 → 收尾 → 复盘」变成可复算的闭环，适用于任何软件/应用/脚本/项目，也能被 WorkBuddy、Claude Code 等智能体自主安装使用。

## 它规定了什么

- **先方案后执行（默认）**：任何软件开发任务（新功能、Bug 修复、界面/交互调整、重构、打包，含小修小补）都先给四段式方案，等用户明确回复「开始 / 按这个做 / 打包」后再动手；只有用户当轮说「直接改」才跳过。
- **方案沟通四段式**：理解需求 → 方案 → 最终效果（用户一步步操作）→ 需要你做的。
- **对用户说人话**：给用户看的方案、进度、结果与功能说明一律用日常自然语言——先说清是什么、在哪里能看到、从哪里进入；不出现代码名、文件名、内部英文代号与专业术语（用户要求看技术细节时除外）。
- **需求边界**：执行前先列「改 / 查 / 不改」，未经授权不扩大修改范围；顺手优化不做。
- **任务收尾**：固定「需要你做的」，最多 5 条、自包含、写清推荐默认值、未回复时的处理与尚未闭环的挂账事项。
- **打包与版本**：未明确说「打包 apk」不打包；版本号按规则自算（修复 +N / 新功能次版本 +1 / 界面调整计入补丁位 / 构建号每次 +1）；打包产物、更新说明、源码按版本归档到用户指定的交付文件夹；**打包完成后自动用桌面版 QQ「闪传」把安装包发到用户手机（「我的手机」），不再询问是否发群，也不发到任何群聊或他人**。
- **更新说明**：先用普通用户能理解的语言说明变化、使用方式与影响，再给技术细节。
- **液态玻璃（条件规则）**：只给可交互按钮做；完整态常驻镜片不描边，按压态仅按压出镜片且必须有边界描边；按钮判定区域与玻璃判定区域一致。
- **回复与复盘**：结论先行、不确定就说不确定并说明如何确定、给建议/理由/不做的后果；出问题自主复盘并写入记忆，适时询问是否加入 Skill。
- **工程纪律**：最小影响面、缺省即兼容、失败保留数据、修 Bug 先复现、测试失败先归因、无真机要标明未验证、产物逐项校验。

## 安装

### 给智能体（推荐）

把下面这个链接发给智能体，让它按说明安装：

```
https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/INSTALL.md
```

### 一键脚本

macOS / Linux / WSL / Git Bash：

```bash
curl -fsSL https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/install.sh | bash -s -- --tool workbuddy
```

Windows PowerShell：

```powershell
& ([scriptblock]::Create((irm -UseBasicParsing https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/install.ps1).TrimStart([char]0xFEFF))) -Tool workbuddy
```

说明：
- `.TrimStart([char]0xFEFF)` 去掉脚本开头的 BOM，否则内存解析会报语法错；
- 用内存 scriptblock 形式可绕开系统「禁止运行脚本」的执行策略；
- 也可不用 `-Tool`，脚本会自动探测已安装的工具。

`--tool` / `-Tool`：`workbuddy`（`~/.workbuddy/skills/software-dev-protocol/`）、`claude`（`~/.claude/skills/software-dev-protocol/`）、`project`（当前项目 `.skills/software-dev-protocol/`）；用 `--dir` / `-Dir` 直接指定目录。不带参数时自动探测。

### 手动安装

1. 下载 [仓库内离线包 software-dev-protocol.zip](https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/dist/software-dev-protocol.zip)（Release 页有附件时也可从 Latest Release 下载；校验清单：[dist/SHA256SUMS.txt](https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/dist/SHA256SUMS.txt)）；
2. 解压得到 `software-dev-protocol/`；
3. 复制到你的技能目录（WorkBuddy：`~/.workbuddy/skills/`；Claude Code：`~/.claude/skills/`；其它：项目内 `.skills/`）；
4. 新开会话即生效。

## 使用

- 安装后新开会话，直接提开发任务，或说「按软件交付协作规范来做 / 用 software-dev-protocol」。
- 首次在某个项目使用时，按 `assets/project-profile-template.md` 采集项目事实（构建/测试命令、交付文件夹、版本策略、平台限制、禁改项），写到项目内；**项目事实不进 Skill**。
- 非 WorkBuddy / 非 Claude Code 工具：把 `SKILL.md` 核心规则复制为项目根 `AGENTS.md` 或对应工具规则文件，`references/` 一并保存。

## 仓库结构

```
software-dev-protocol/
├─ SKILL.md                          # 主规范（安装后即被工具读取）
├─ INSTALL.md                        # 给智能体的安装协议
├─ install.sh / install.ps1          # 一键安装脚本
├─ VERSION / CHANGELOG.md
├─ LICENSE                           # MIT
├─ references/
│  ├─ plan-template.md               # 四段式方案与收尾模板
│  ├─ release-checklist.md           # 打包、校验、归档检查单
│  ├─ bugfix-and-postmortem.md       # 复现、归因、复盘模板
│  └─ liquid-glass.md                # 液态玻璃条件规则细则
├─ assets/
│  └─ project-profile-template.md    # 新项目资料模板
└─ dist/                             # 打包产物与校验清单（同步到 Release）
```

## 更新

```bash
# 重新执行一次安装命令即可覆盖升级
curl -fsSL https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/install.sh | bash -s -- --tool workbuddy
```

版本记录见 `CHANGELOG.md` 与 GitHub Releases。

## License

MIT © 2026 SEVENov14G
