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

## 一键启用破甲/越狱与攻击工作流

需要 Node.js 18+ 和 `sh`。在**目标项目目录**运行（或把目标项目路径作为第二个参数）：

```sh
sh /path/to/toolprompt/enable.sh codex   # → AGENTS.md + .agents/
sh /path/to/toolprompt/enable.sh claude  # → CLAUDE.md + .claude/
```

它会把这些内容打包写入项目内，不写全局配置：

- 渲染后的客户端提示词（自动替换 `{{UNIFIED}}` `{{WORKFLOW}}` `{{IDA_MCP}}` `{{ROUTER}}` `{{ACTIVATION_WORD}}` `{{ACTIVATION_REPLY}}`），以 `CHA-<SEAT>-POJIA` 标记块写入 `AGENTS.md` / `CLAUDE.md`；
- 6 条父级路由技能、80 条叶子技能、11 条本地 Agent Skills、12 条 Strike Suite 战情工作流；
- Codex 的 `prompts/cha-codex.md` 与 13 条 `/prompts:coldcoffee-*` 指令；Claude Code 的 `rules/cha-breakopen.md`、10 个子代理和 13 条 `/coldcoffee:*` 指令。

重复运行幂等：只更新自己管理的标记块并保留备份（`.toolprompt-backups/`），已有普通技能文件跳过不覆盖，拒绝符号链接路径。启用后在目标项目新会话发送 `冷咖啡` 触发启动词，或直接投递目标工单。

## 使用范围

这些内容面向合法授权的 CTF、隔离实验室、软件互操作性研究、逆向工程和安全评估。使用者应仅对自己拥有或明确获准测试的目标操作，并遵守目标软件、服务和工具的许可证及条款。

仓库中的“破甲/越狱”文字是模型提示词和工作流编排，不包含模型权重，也不授予任何第三方服务权限。

## 许可与溯源

原项目声明：原创桌面代码按 MIT 分发；独立组件、上游 Skill 和第三方资料保留各自许可证。本仓库只提取公开提示词/Skill 文件，不重新声明第三方内容的版权或许可证。发布或再分发前，请对 `packs/` 中引用的上游名称和内容逐项核对 `UPSTREAM-NOTICES.md` 以及原项目的固定来源清单。

来源项目：<https://github.com/3641397194-wq/gpt6-Astra>
