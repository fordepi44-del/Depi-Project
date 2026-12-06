# Architecture

RedOps Copilot has four moving parts: the **operator**, the **agent**, the **skills**, and the
**methodology RAG**. They form a single loop around an authorized target.

## 1. Operator (human-in-command)

The operator defines the engagement — scope, rules of engagement, objective — and is the **only**
party that can approve a sensitive action. The operator does not have to remember the methodology;
that is the skills' job. The operator's role is **judgment and authorization**.

## 2. Claude Agent (reasoning core)

Runs inside [Claude Code](https://docs.claude.com/en/docs/claude-code/overview). It reads the
current state from the engagement notes, decides which phase/skill applies, and executes the
concrete commands on the target. It is the component that *acts*, under the operator's approval.

## 3. Skills (methodology)

Ten `SKILL.md` files, one per phase. A skill is loaded automatically when its `description` matches
the situation, or invoked directly (e.g. `/redteam-06-ad-enum`). Each skill contains:

- **When to use it** (the trigger).
- **The method** — an ordered checklist of what to try and in what order.
- **Boundaries** — what the phase does *not* do (e.g. web-enum maps but does not exploit).
- **Gates** — points where the agent must stop and ask the operator.

The skills are **chained**: the output of one phase (recorded in the notes) is the input to the
next. `redteam-00-notes` is the shared memory that makes the chain work.

## 4. Methodology RAG (htb-methodology-mcp)

An MCP server exposing a `search_methodology` tool over 2,100+ technique cards. When a skill tells
the agent to "look up techniques for X", the agent queries the RAG instead of relying on its own
recall. This keeps the methodology **grounded and consistent** across engagements.

## The loop

```
Operator sets goal
      │
      ▼
Agent loads the matching skill ──► queries RAG for techniques
      │                                   │
      ▼                                   ▼
Agent executes on target  ◄──── methodology grounds the action
      │
      ▼
Sensitive step? ──yes──► STOP, ask operator ──► operator approves ──► continue
      │ no
      ▼
Record result in engagement notes
      │
      ▼
Next phase (repeat)
```

## Why phase-separated skills?

Splitting the kill chain into discrete skills (rather than one giant prompt) gives three benefits:

1. **Focus** — only the relevant methodology is loaded, so the agent doesn't drift.
2. **Auditability** — each phase is a clear, nameable step in the notes.
3. **Reusability** — the same skill works on any engagement; nothing is hardcoded to one target.
