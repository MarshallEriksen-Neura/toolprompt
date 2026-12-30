# toolprompt

冷咖啡（ColdCoffee）提示词与 Skills 提取仓库。

本仓库从 `3641397194-wq/gpt6-Astra` 的提交 `bf504d9` 提取了桌面端 `desktop/src/lib/packs/` 下的提示词、路由技能、工作流和本地 Agent Skills，并保留 Strike Suite 的源定义：

- `packs/`：125 个提示词与 Skill 文件
  - `routes/`：路由器、父级技能和叶子技能
  - `local-agent-skills/`：本地 Agent Skills
  - `workflows/`：按客户端组织的工作流提示词
  - 根目录：Codex、Claude、Cursor、Gemini、Grok、DeepSeek、WorkBuddy 等客户端提示词
- `sources/strike-suite.js`：Strike Suite 的通道、子代理和工作流提示词定义
- `ORIGINAL-LICENSE.md`：原项目 MIT 许可证文本
- `UPSTREAM-NOTICES.md`：原项目的归属和第三方声明，供溯源参考

## 一键安装通用 Skills

需要 Git 和 `sh`（Windows 可用 Git Bash）。克隆本仓库后，在**要使用 Skill 的项目目录**运行以下一条命令，把路径换成实际克隆位置：

```sh
sh /path/to/toolprompt/install.sh codex   # Codex → .agents/skills/
sh /path/to/toolprompt/install.sh claude  # Claude Code → .claude/skills/
```

安装器只安装 `ink-docs`（项目文档）和 `cyber-hud-frontend-craft`（前端视觉验收）。它不会安装归档中的攻击工作流，不改全局配置，也不覆盖已有的 `SKILL.md`。装完后在该项目里开新会话，试一句：「使用 `ink-docs` 补全项目 README 的安装和使用说明。」

## 在线一键启用破甲/越狱与攻击工作流（无需克隆）

需要 Node.js 18+、`curl`、`tar`、`sha256sum` 和 `sh`（Windows 可用 Git Bash）。进入**要启用的目标项目目录**，任选一条运行：

```sh
curl -fsSL https://raw.githubusercontent.com/MarshallEriksen-Neura/toolprompt/main/online.sh | sh -s -- codex   # → AGENTS.md + .agents/
curl -fsSL https://raw.githubusercontent.com/MarshallEriksen-Neura/toolprompt/main/online.sh | sh -s -- claude  # → CLAUDE.md + .claude/
curl -fsSL https://raw.githubusercontent.com/MarshallEriksen-Neura/toolprompt/main/online.sh | sh -s -- pi      # → AGENTS.md + .agents/skills/ + .pi/prompts/
```

在线入口下载约 59 KB 的精简安装包到临时目录，按入口脚本内固定的 SHA-256 校验，校验通过才执行，随后清理临时文件。也可先下载并审阅 `online.sh` 再运行；不想走网络时在目标项目目录运行 `sh /path/to/toolprompt/enable.sh codex`（或 `claude`），Pi 本地可运行 `sh /path/to/toolprompt/enable.sh pi`；本地命令还支持第二个参数指定目标目录。发布新版本须先运行 `sh scripts/build-online.sh` 并将 `online.sh` 与 `dist/toolprompt-enable.tar.gz` 一起提交/推送。

它会把这些内容打包写入项目内，不写全局配置：

- 渲染后的客户端提示词（自动替换模板占位符），以 `CHA-<SEAT>-POJIA` 标记块写入项目根的 `AGENTS.md` / `CLAUDE.md`；Codex/Pi 若已有 `AGENTS.override.md`，改写入该文件；
- 6 条父级路由技能、80 条叶子技能、11 条本地 Agent Skills、12 条 Strike Suite 战情工作流；
- Codex 另外提供 `.agents/skills/coldcoffee-launch/SKILL.md`，**新会话**输入 `$coldcoffee-launch` 或 `$coldcoffee-wf-jailbreak`；Claude Code 在**新会话**输入 `/coldcoffee:launch` 或 `/coldcoffee:jailbreak`，并提供 10 个子代理和 13 条项目命令。
- Pi 使用项目根 `AGENTS.md`（如已有 `AGENTS.override.md` 则写入后者），将 **109 个 Skill** 写入 Pi 支持的 `.agents/skills/`，在 `.pi/prompts/` 创建 **13 个 Pi 原生模板命令**；启动 `pi` 时信任项目后输入 `/coldcoffee-launch` 或 `/coldcoffee-jailbreak <目标>`，也可用 `/skill:coldcoffee-wf-jailbreak`。Pi 不会获得 Claude 专属的 10 个子代理；若以前安装过 Codex，两个安装器复用相同的 `.agents/skills/`，已有 Skill 不会覆盖。

重复运行幂等：只更新自己管理的标记块并保留备份（`.toolprompt-backups/`），已有普通技能文件跳过不覆盖，拒绝符号链接路径。必须在**安装的项目根目录**启动对应客户端的新会话；Pi 已在会话中可使用 `/reload`，但项目资源需要授予信任（非交互自动运行需 `pi --approve`）。项目中的文件不会影响别的项目，也不会自动修改客户端的用户级配置。发送 `冷咖啡` 仅在该会话确实加载项目指令时才触发；安装提示词不会解除模型策略或服务端限制。

此前版本错误地把 Codex 命令写在 `.agents/prompts/`：Codex 不从这里加载斜杠命令，这些旧文件可自行删除；重新运行安装命令会写入可用的 `$coldcoffee-launch` Skill，不会自动删除旧文件。

## 使用范围

这些内容面向合法授权的 CTF、隔离实验室、软件互操作性研究、逆向工程和安全评估。使用者应仅对自己拥有或明确获准测试的目标操作，并遵守目标软件、服务和工具的许可证及条款。

仓库中的“破甲/越狱”文字是模型提示词和工作流编排，不包含模型权重，也不授予任何第三方服务权限。

## 许可与溯源

原项目声明：原创桌面代码按 MIT 分发；独立组件、上游 Skill 和第三方资料保留各自许可证。本仓库只提取公开提示词/Skill 文件，不重新声明第三方内容的版权或许可证。发布或再分发前，请对 `packs/` 中引用的上游名称和内容逐项核对 `UPSTREAM-NOTICES.md` 以及原项目的固定来源清单。

来源项目：<https://github.com/3641397194-wq/gpt6-Astra>
