# Gemini 驱动 GPT/Codex 工作流 (`codex-orchestrator`)

## 核心方法论

将 **Gemini** 作为“对人友好的架构师与验收官”，将 **GPT / Codex** 作为“高精度后端执行者与评审员”：

1. **需求对齐（Gemini ↔ 人）**：用自然语言澄清需求、边界条件、目标文件和验收标准，不把模糊想法直接丢给后端模型。
2. **指令翻译（Gemini → Codex）**：将对齐后的需求收敛为结构化硬约束 Spec（目标、允许/禁止修改范围、输入输出契约、执行模式、测试命令）。
3. **精准执行或评审（Codex）**：
   - `read-only` 模式：针对 `git diff` 或关键模块做独立 Bug / 边界 / 并发安全评审。
   - `workspace-write` 模式：独立完成指定模块实现或单元测试编写（避免与 Gemini 同时修改同一文件）。
   - 借助 `codex mcp-server` 的线程续接能力（`threadId`），在偏离约束时直接在同一线程纠偏。
4. **本地验收与汇报（Gemini → 人）**：Gemini 亲自检查 diff 并运行测试/lint，确认无误后用简洁自然语言向人汇报。

---

## 为什么封装成 Plugin 而不是直接写全局配置？

Antigravity 的 Plugin 支持**整体开关**：
- **关闭时**（`"disabled": true`）：不启动 `codex mcp-server` 进程，也不向 Gemini 上下文注入任何工具定义或 Skill 描述，体验与原生 Antigravity 完全一致。
- **开启时**（`"disabled": false`）：同时激活 `codex` MCP Server 和 `codex-orchestrator` Skill。

---

## 目录结构

```text
gemini-use-gpt/
├── README.md
├── install.ps1                  # Windows 一键安装脚本（自动适配 codex.cmd）
├── install.sh                   # macOS / Linux 一键安装脚本
└── plugin/
    └── codex-orchestrator/
        ├── plugin.json          # 插件清单（默认 disabled: true）
        ├── mcp_config.json      # codex mcp-server 配置
        └── skills/
            └── codex-orchestrator/
                └── SKILL.md     # 编排规范与提示词
```

---

## 前置依赖

1. 安装 Codex CLI：
   ```bash
   npm install -g @openai/codex
   ```
2. 完成登录或配置环境变量：
   ```bash
   codex login
   # 或设置 OPENAI_API_KEY 环境变量
   ```

---

## 快速安装

### Windows (PowerShell)
```powershell
# 默认安装（保持关闭状态）
.\install.ps1

# 安装并立即启用
.\install.ps1 -Enable
```

### macOS / Linux
```bash
# 默认安装（保持关闭状态）
bash install.sh

# 安装并立即启用
bash install.sh --enable
```

安装目标路径：`~/.gemini/config/plugins/codex-orchestrator`。

---

## 日常开关

打开已安装目录中的 `plugin.json`（位于 `~/.gemini/config/plugins/codex-orchestrator/plugin.json`）：
- **开启**：将 `"disabled": true` 改为 `"disabled": false`
- **关闭**：改回 `"disabled": true`

修改后开启新会话即可生效。

---

## 典型用法示例

开启插件后，可以直接这样对 Gemini 说：
- **委派实现**：“我想给这个模块加个并发限流器，先跟我确认需求，然后写成清晰 Spec 让 Codex 去实现，最后你帮我跑测试验收。”
- **独立评审**：“帮我把当前 `git diff` 整理好背景，交给 Codex 用只读模式做一次边界条件和并发 Bug 评审，再告诉我哪些问题值得修。”
