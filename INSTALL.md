# 给智能体的安装协议（INSTALL.md）

你正在阅读 **software-dev-protocol（软件交付协作规范）** 的安装说明。目标：把本仓库完整安装到当前智能体可读取的 skills 目录，并使它在后续对话中生效。

- 仓库：`https://github.com/SEVENov14G/software-dev-protocol`
- 版本文件：`VERSION`（当前 `1.3.0`）
- 完整技能包（zip）：`https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/dist/software-dev-protocol.zip`（安装脚本会优先尝试 Release 资产，失败自动改用这个仓库内离线包）
- 校验清单：`https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/dist/SHA256SUMS.txt`

## 第一步：确定安装目标目录

按你所在的工具选择（优先级：用户指定 > 工具默认 > 项目兜底）：

- **WorkBuddy**：`~/.workbuddy/skills/software-dev-protocol/`（Windows 为 `%USERPROFILE%\.workbuddy\skills\software-dev-protocol\`）
- **Claude Code**：`~/.claude/skills/software-dev-protocol/`
- **其它智能体 / 沙箱禁止写用户目录 / 仅当前项目生效**：`./.skills/software-dev-protocol/`（项目根目录下），或用户通过 `--dir` 指定的目录。

## 第二步：安装（优先用脚本，二选一）

**macOS / Linux / WSL / Git Bash：**

```bash
curl -fsSL https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/install.sh | bash -s -- --tool workbuddy
```

`--tool` 可取 `workbuddy`、`claude`、`project`，或 `--dir <目标目录>` 直接指定；不带参数时自动探测（存在 `~/.workbuddy` 选 WorkBuddy，否则 `~/.claude` 选 Claude Code，否则项目内 `.skills/`）。

**Windows PowerShell：**

```powershell
& ([scriptblock]::Create((irm -UseBasicParsing https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/install.ps1).TrimStart([char]0xFEFF))) -Tool workbuddy
```

（`.TrimStart([char]0xFEFF)` 用于去掉脚本开头的 BOM，必须保留；也可把 `-Tool` 换成 `claude` / `project`，或用 `-Dir "<目录>"`。若系统执行策略禁止运行脚本，请用上面这种内存 scriptblock 形式，不要下载成 .ps1 再执行。）

**沙箱禁止执行远程脚本时（手动安装）：**

1. 下载 zip：`https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/dist/software-dev-protocol.zip`；
2. 下载校验清单并按 SHA-256 校验 zip（`SHA256SUMS.txt` 中 `software-dev-protocol.zip` 一行）：`https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/dist/SHA256SUMS.txt`；
3. 解压后得到 `software-dev-protocol/` 目录，把它整个复制到目标目录（目标目录最终应包含 `SKILL.md`、`references/`、`assets/`、`VERSION`）；
4. 若目标目录已有旧版，先备份或直接覆盖。

## 第三步：校验安装

确认目标目录下同时存在：

- `SKILL.md`
- `VERSION`（读出内容应为 `1.3.0` 或更高）
- `references/plan-template.md`
- `references/release-checklist.md`
- `references/bugfix-and-postmortem.md`
- `references/liquid-glass.md`
- `assets/project-profile-template.md`

**回报给用户**：安装路径、版本号、是否通过 SHA-256 校验。不要改动与该 Skill 无关的文件，不要使用 sudo。

## 第四步：让 Skill 生效

- 多数工具需要**新开一个会话**（或重启）才会扫描到新 Skill。
- 触发方式：在会话里直接说「按软件交付协作规范来做」或「用 software-dev-protocol」，或者直接提出开发任务（新功能 / 修 Bug / 重构 / 打包发版），由 Skill 描述自动匹配。
- 首次在某个项目使用时，按 `assets/project-profile-template.md` 做只读侦察并生成项目 profile（构建/测试命令、交付文件夹、版本策略、平台限制、禁改项），项目事实写进项目文件，不写进 Skill。

## 若安装失败

- 无法访问 GitHub：把 `https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/dist/software-dev-protocol.zip` 交给用户手动下载，再按上面的「手动安装」步骤操作；或使用网络可用的镜像 / 代理重试。
- 没有写入权限：改用 `--dir` 指向当前项目内可写目录，并在回复中说明这是项目级安装。
- 安装脚本失败时不要反复重试下载；报告实际报错原文与已尝试步骤。
