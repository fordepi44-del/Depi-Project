<div align="center">

# 🛡️ RedOps Copilot

**A Human-in-the-Loop AI assistant for red team operations.**

A set of structured Red Team **methodology Skills** for an AI coding agent (Claude Code),
backed by a **methodology RAG** knowledge base. The agent reasons over the methodology and
executes the engagement step by step — while the **operator approves every sensitive action**.

![Status](https://img.shields.io/badge/status-active-success)
![Skills](https://img.shields.io/badge/skills-10-blue)
![Model](https://img.shields.io/badge/runs%20on-Claude%20Code-6e4aff)
![License](https://img.shields.io/badge/license-MIT-green)
![Use](https://img.shields.io/badge/use-authorized%20testing%20only-red)

</div>

---

## What is RedOps Copilot?

Red team engagements follow a repeatable methodology (recon → foothold → privilege escalation →
pivoting → Active Directory compromise → reporting), but the *knowledge* of that methodology
usually lives only in the operator's head and scattered notes.

**RedOps Copilot encodes that methodology into Skills an AI agent can load and follow**, turning
a general coding agent into a disciplined red-team operator that:

- Works through a full engagement **phase by phase**, never skipping a step.
- Keeps **organized engagement notes** that every phase reads from and writes to.
- Looks up techniques from a **2,100+ card methodology RAG** instead of improvising.
- **Pauses and asks the operator** before any destructive, irreversible, or high-impact action.

> It is a **copilot**, not an autopilot. The agent does the work; the human stays in command.

---

## Key features

| | |
|---|---|
| 🧠 **Methodology as Skills** | 10 chained `SKILL.md` files covering the full kill chain. |
| 📚 **Methodology RAG** | Semantic search over a large library of technique cards (via MCP). |
| 🗂️ **Persistent engagement memory** | A structured notes folder carried across every phase. |
| ✋ **Human-in-the-Loop safety** | Built-in approval gates on sensitive and financial actions. |
| 🧭 **Vendor-neutral** | Generic methodology — works on *any* authorized engagement, not one scripted room. |
| 🗺️ **MITRE ATT&CK mapped** | Techniques tagged to ATT&CK IDs for reporting. |

---

## Architecture

```
            ┌──────────────┐   goals / approvals   ┌─────────────────────┐
            │   OPERATOR   │ ───────────────────▶  │     CLAUDE AGENT    │
            │ sets scope,  │                        │  (Claude Code)      │
            │ approves     │ ◀───────────────────   │  reasoning core     │
            │ sensitive    │   findings / asks       └──────────┬──────────┘
            │ actions      │                                    │ loads
            └──────────────┘                                    ▼
                                            ┌───────────────────────────────────┐
                                            │        RedOps Skills (00–09)        │
                                            │  methodology + checklists + gates   │
                                            └───────────────┬─────────────────────┘
                                                            │ queries
                                                            ▼
                                            ┌───────────────────────────────────┐
                                            │   Methodology RAG (htb-methodology  │
                                            │   MCP) — 2,100+ technique cards     │
                                            └───────────────┬─────────────────────┘
                                                            │ executes
                                                            ▼
                                            ┌───────────────────────────────────┐
                                            │        Authorized target(s)         │
                                            └───────────────────────────────────┘
                                                    │ results feed back
                                                    └──▶ next phase
```

See [`docs/architecture.md`](docs/architecture.md) for the full description, and
[`docs/human-in-the-loop.md`](docs/human-in-the-loop.md) for the safety model.

---

## The 10 Skills

| # | Skill | Phase | Purpose |
|---|-------|-------|---------|
| 00 | `redteam-00-notes` | **Memory** | Sets up & maintains the engagement notes folder every phase shares. |
| 01 | `redteam-01-recon` | Recon | Host/service discovery and OSINT on a new scope. |
| 02 | `redteam-02-web-enum` | Web enum | Maps a web app's stack, content, inputs, and auth surface (maps, doesn't exploit). |
| 03 | `redteam-03-initial-access` | Foothold | Turns candidate entry points into a shell or valid credentials. |
| 04 | `redteam-04-privesc` | Privesc | Detects the OS, then escalates on Linux **or** Windows. |
| 05 | `redteam-05-pivoting` | Pivoting | Tunnels and enumerates internal segments you can't reach directly. |
| 06 | `redteam-06-ad-enum` | AD enum | Enumerates the domain: users, groups, trusts, delegation, ACL paths. |
| 07 | `redteam-07-ad-attacks` | AD attacks | Kerberoasting, DCSync, delegation/ACL abuse, PtH/PtT, ticket forging. |
| 08 | `redteam-08-lateral-movement` | Lateral | Moves across hosts and domain trusts (ATT&CK-mapped). |
| 09 | `redteam-09-reporting` | Reporting | Turns the notes into a professional report with findings & remediation. |

Full reference: [`docs/skills-reference.md`](docs/skills-reference.md).

---

## Installation

> **Requires:** [Claude Code](https://docs.claude.com/en/docs/claude-code/overview).
> The methodology RAG is optional but recommended.

### 1. Install the Skills

Copy the skill folders into your personal Claude Code skills directory:

```bash
# Linux / macOS
cp -r skills/redteam-* ~/.claude/skills/

# Windows (PowerShell)
Copy-Item skills\redteam-* $env:USERPROFILE\.claude\skills\ -Recurse
```

Claude Code auto-discovers them by their `description`, or you can invoke one directly, e.g. `/redteam-01-recon`.

### 2. (Optional) Install the Methodology RAG

The RAG is provided by the [`htb-methodology-mcp`](https://github.com/Limbo0x01/htb-methodology-mcp)
server. Full step-by-step setup (incl. the Windows gotchas) is in [`mcp/README.md`](mcp/README.md).

---

## Usage

Start Claude Code in a working directory for the engagement and give it scope:

```
> We have written authorization to test 10.10.10.0/24. Start the engagement.
```

The agent will load `redteam-00-notes` to set up the engagement folder, then work through the
phases. At each sensitive step it stops and asks you — for example:

```
Pausing before any change or financial action on the target.
Shall I proceed with enumeration only?
```

---

## Safety & responsible use

RedOps Copilot is for **authorized security testing only** — engagements where you have explicit,
written permission. The design deliberately keeps a human in the loop: approval gates, no
autonomous destructive actions, and an audit trail in the engagement notes.

**Read [`DISCLAIMER.md`](DISCLAIMER.md) before use.** Using these skills against systems you do not
own or lack written authorization to test is illegal.

---

## Credits

- Methodology RAG: [`htb-methodology-mcp`](https://github.com/Limbo0x01/htb-methodology-mcp) by Limbo0x01.
- Built as a DEPI graduation project by **Omar Elsayed Mesalam** ([@mesalam](https://github.com/)).

## License

[MIT](LICENSE) — see the disclaimer for use restrictions.
