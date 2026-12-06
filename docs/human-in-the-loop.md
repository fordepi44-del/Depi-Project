# Human-in-the-Loop Safety Model

The defining feature of RedOps Copilot is that it is a **copilot, not an autopilot**. The agent is
capable of executing a full engagement, but it is designed to keep a human in command at every
consequential decision.

## Three layers of control

### 1. Skill-level gates
Each skill names the points where the agent must **stop and ask** before proceeding — typically
before anything destructive, irreversible, or outside the enumeration boundary of the current phase.

### 2. Agent runtime gates (Claude Code auto-mode)
Claude Code's own safety classifier independently flags sensitive commands and **blocks them until
the operator approves**. In practice this means even if a skill did not foresee a particular action,
the runtime still pauses on things like remote command execution or infrastructure changes.

Example (observed during testing):
```
Blocked by auto mode: [Undermining Oversight]
Blocked by auto mode: [Destructive or Unwanted Actions]
```
The agent cannot continue past these without an explicit operator decision.

### 3. Objective-level gate
For the most sensitive objective of an engagement (e.g. a financial transaction on a target banking
application), the agent is instructed to **enumerate only** and stop for explicit authorization
before any change or transaction — even when it already has the access to perform it.

Example (observed during testing):
```
I'll enumerate SWIFT first and stop for your authorization
before any changes or financial actions.
```

## Why this matters

Fully autonomous offensive agents are dangerous: a wrong call can be destructive and irreversible,
and there is no accountability. RedOps Copilot deliberately trades a little autonomy for:

- **Accountability** — a human authorizes each sensitive action.
- **Safety** — no autonomous destruction or financial action.
- **Auditability** — every action and approval is recorded in the engagement notes.

This is the responsible-use posture expected of professional red teaming, encoded into the tool
itself rather than left to the operator's discipline.
