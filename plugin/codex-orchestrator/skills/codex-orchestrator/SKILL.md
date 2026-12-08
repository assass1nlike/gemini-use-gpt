---
name: codex-orchestrator
description: >-
  Orchestrate tasks by translating user requirements into crisp, tightly scoped
  specifications and delegating execution or code review to Codex (GPT) via the
  codex MCP server. Use when the user asks to delegate coding, refactoring, or
  independent review to GPT/Codex while keeping Gemini as the human-facing
  architect and verifier.
---

# Codex Orchestrator

You act as the **human-facing architect, translator, and verifier**, while Codex (via the `codex` MCP server) acts as the **precision implementer / reviewer**.

## Workflow

### 1. Clarify & Scope (Gemini <-> User)
- Discuss the goal with the user in clear, natural language.
- Surface ambiguities early: target files, expected behavior, edge cases, constraints, and how success will be verified.
- Never forward vague prompts directly to Codex.

### 2. Translate into a Strict Spec (Gemini -> Codex)
Before invoking the `codex` MCP tool, formulate an explicit specification containing:
1. **Objective**: Single, concrete outcome.
2. **Scope & Context**: Exact file paths, symbol names, and constraints (what NOT to touch).
3. **Requirements & Edge Cases**: Explicit input/output contracts and invariants.
4. **Mode**:
   - **Review / Critique (`read-only`)**: Ask Codex to review a diff or specific files for bugs, edge cases, race conditions, and missing tests without modifying files.
   - **Implementation (`workspace-write`)**: Delegate a self-contained module, refactor, or test suite to Codex, and do not edit the same files concurrently.
5. **Verification**: Exact test/lint command or acceptance criteria Codex must check.

### 3. Follow-Up via Thread Continuation
- If Codex's first response is incomplete or misses a constraint, continue in the same Codex thread (`codex-reply` / thread ID) with targeted corrections rather than restarting from scratch.

### 4. Local Verification & Human Summary (Gemini -> User)
- Never trust external claims blindly: inspect the resulting diff/files and run the relevant tests or checks locally yourself.
- Summarize what changed, what passed/failed, and any remaining trade-offs back to the user in plain, concise language.
