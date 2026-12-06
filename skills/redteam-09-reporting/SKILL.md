---
name: redteam-09-reporting
description: Use this to turn the engagement notes into a professional red team / penetration test report — executive summary, scope, attack narrative, per-finding write-ups with severity and remediation, MITRE ATT&CK mapping, root-cause themes, and appendices. Use when an engagement is wrapping up or a deliverable report is requested.
---

# Red Team Engagement Reporting

## Phase Goal

Produce a client-grade report from `redteam-00-notes`: an executive summary a non-technical reader can act on, and a technical body an engineer can reproduce and remediate from. The report is the actual deliverable — treat it with the same rigor as the attack.

**Inputs:** everything in the notes — `Scope`, `Live Hosts`, `Services`, `Domains / AD`, `Credentials`, `Access Gained`, `Findings`, and the MITRE tags collected along the way.

---

## 1. Report Structure (professional standard)

Produce the report in this order:

1. **Title / metadata** — client, engagement type (Red Team / Pentest), dates, author/team, classification (Confidential), version.
2. **Executive Summary** — 1 page, non-technical. What was tested, the headline result (e.g. "full domain and forest compromise achieved"), the business risk in plain language, and the 3–5 highest-priority actions. No jargon, no commands.
3. **Scope & Rules of Engagement** — authorized targets/ranges, exclusions, timeframe, constraints, and any limitations that affected coverage.
4. **Methodology** — the phased approach used (recon → initial access → privesc → pivot → AD → lateral movement), and the framework it maps to (MITRE ATT&CK, and optionally PTES / the Cyber Kill Chain).
5. **Attack Narrative (Kill Chain)** — the chronological story of the compromise: how one weakness led to the next, from external foothold to objective. This is the centerpiece — write it as a clear, reproducible narrative with a path diagram.
6. **Findings** — detailed per-finding write-ups (anatomy below), ordered by severity (highest first).
7. **Risk Summary** — a table/heat map of all findings by severity, plus a count summary.
8. **Root-Cause Themes** — the systemic issues behind the individual findings (see below) — what a professional report is really judged on.
9. **Remediation Roadmap** — prioritized: immediate quick wins vs. strategic/long-term fixes.
10. **MITRE ATT&CK Mapping** — table of tactics → techniques observed (with technique IDs).
11. **Appendices** — compromised accounts, full host/service inventory, tools used, evidence index, and a **cleanup/artifacts list** (anything created/changed so the client can revert it).

---

## 2. Finding Anatomy (every finding gets all of these)

| Field | Content |
|---|---|
| **ID / Title** | e.g. `RT-01 — Unauthenticated Command Injection on VPN Portal` |
| **Severity** | rating + justification (method below) |
| **Affected assets** | hosts/accounts/services |
| **Description** | what the weakness is, in clear terms |
| **Business impact** | what an attacker gains — tie to real consequence (data, funds, domain control) |
| **Evidence** | redacted proof: request/response, screenshot reference, command output — enough to be credible, not a copy of raw secrets |
| **Reproduction steps** | ordered steps an engineer can follow to confirm |
| **Remediation** | specific, actionable fix (not "patch everything") |
| **References** | CWE, vendor advisory, CVE if applicable |
| **MITRE ATT&CK** | technique ID(s) |

---

## 3. Severity Rating (be consistent and defensible)

- Use a clear scale: **Critical / High / Medium / Low / Informational**.
- Justify each with **CVSS v3.1** (give the vector) and/or a business-risk view (likelihood × impact). Don't just assert "Critical" — show why.
- Rate by real-world impact in *this* environment, not the textbook maximum. Chained low findings that yield domain compromise are reported at the chain's true (high) severity, with the chain shown.

---

## 4. Attack Narrative — write it well

- Tell it as a path: *external weakness → foothold → privilege → pivot → credential → domain → forest → objective.*
- Include a **path diagram** (text/ASCII is fine) showing each hop and the weakness that enabled it.
- Make each step reproducible but concise — the detail lives in the findings; the narrative shows how they connect.
- This is where the engagement's value is communicated: a defender should finish it understanding exactly how the breach cascaded.

---

## 5. Root-Cause Themes (what elevates a report)

Don't just list findings — identify the systemic issues behind them. Common themes:
- **Credential management** — weak/reused/policy-matching passwords, plaintext creds in files/shares, service-account sprawl.
- **Network segmentation** — flat internal network letting a single foothold reach everything.
- **Active Directory security** — excessive privileges, dangerous ACLs/delegation, DCSync rights, kerberoastable admins.
- **Privileged access controls** — over-permissioned accounts, no tiering, shared admin.
- **Monitoring/detection gaps** — attacker actions that went unnoticed.

For each theme: name it, link the findings that evidence it, and give a strategic fix.

---

## 6. Remediation Roadmap

Split recommendations into:
- **Immediate (quick wins):** rotate exposed creds, patch the entry point, remove plaintext secrets, close the obvious misconfig.
- **Short-term:** enforce password policy/MFA, fix dangerous ACLs/delegation, segment critical assets.
- **Strategic/long-term:** AD tiering, least-privilege program, monitoring/detection improvements, microsegmentation.

Prioritize by risk reduced vs. effort. Make each recommendation specific and verifiable.

---

## 7. Evidence & Data Handling

- Redact real secrets (passwords, hashes, PII) — show enough to prove the finding, not enough to re-weaponize. Mask credential values.
- Reference evidence by an index (screenshot IDs / log excerpts) kept in an appendix.
- Keep the report at the stated classification (Confidential) — note handling instructions.

---

## 8. Cleanup / Artifacts Appendix (professional duty of care)

List everything the engagement created or changed so the client can restore state:
- Accounts created, group memberships added, passwords reset.
- Tickets forged, ACLs modified, registry keys changed.
- Tools/files dropped on hosts, listeners, tunnels.
- Persistence mechanisms (if any were authorized).

Pull this from the "logged change / undo trail" each earlier phase recorded.

---

## 9. Quality Bar (check before delivering)

- [ ] Executive summary readable by a non-technical decision-maker; no commands/jargon.
- [ ] Every finding has severity + justification, impact, evidence, reproduction, remediation, MITRE ID.
- [ ] Findings ordered by severity; chains reported at true severity.
- [ ] Attack narrative is complete and reproducible, with a path diagram.
- [ ] Root-cause themes identified, not just symptoms.
- [ ] Remediation is specific and prioritized.
- [ ] Secrets redacted; classification marked.
- [ ] Cleanup/artifacts appendix complete.
- [ ] Scope honored — nothing reported that was out of scope.

---

## 10. Output Format

- Default to a well-structured **Markdown** report (clean headings, tables), which converts cleanly to PDF/DOCX for delivery.
- If the user asks for a specific format (PDF, DOCX), produce that.
- Keep one source of truth; generate the deliverable from the notes, not from memory.

---

## Boundaries

- Report only what is backed by evidence in the notes — no invented findings or inflated severity.
- Keep real secrets out of the readable body (redact/mask).
- Respect the engagement's classification and the client's scope.

This is the final phase. The report, built from `redteam-00-notes`, is the deliverable.
