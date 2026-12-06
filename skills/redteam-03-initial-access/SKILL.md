---
name: redteam-03-initial-access
description: Use this to turn candidate entry points (from recon / web-enum) into an initial foothold — a shell or valid credentials — on an authorized target. This is the first phase that performs active exploitation. Works generically across any red team engagement, not one specific room.
---

# Initial Access

## Phase Goal

Convert the candidate entry points identified earlier into an initial foothold: either command execution (a shell) or a set of valid credentials. This is the first phase that sends real exploitation traffic, so it is governed by a strict confirm-before-weaponize method and runs on authorized scope only.

---

## 0. Authorization Gate (before anything)

- Confirm the target is inside the authorized scope recorded in notes.
- This phase performs active exploitation. If scope is unclear, or a target isn't clearly in scope, STOP and ask the user.
- Never act on a target just because it is reachable.

---

## 1. Input

Pull the prioritized candidate entry points from the notes (produced by `redteam-01-recon` and `redteam-02-web-enum`): injectable parameters, login/admin surfaces, identified service/CMS versions, exposed services.

---

## 2. Core Method (applies to every vuln class below)

1. **Confirm** the vulnerability with the smallest, most benign probe possible (a math expression, a timing delay, a harmless marker). Confirmation ≠ exploitation.
2. **Escalate** to real impact (code execution / access) only after confirmation.
3. **Stabilize** the foothold (interactive shell / saved valid credentials).
4. **Log** the finding (vuln, endpoint, evidence) in notes for the report.
5. **Test, don't reason away.** Never conclude a parameter or target is safe from reasoning alone ("it's only used as a literal value", "traversal was negative"). A vuln class is only ruled out once you have actually *sent its probe and seen a negative*. Code-execution classes (command injection, SSTI, deserialization) get tested on every candidate that could reach server-side execution — a negative on one class (e.g. path traversal) says nothing about another (e.g. command injection) on the same parameter.

> Prefer the least intrusive technique that proves the point. Never jump straight to a destructive or noisy payload.

For payload construction, use standard, well-known references (GTFOBins, PayloadsAllTheThings, revshells, HackTricks) rather than hardcoding target-specific strings — this keeps the skill reusable across engagements.

---

## 3. Web Application Vulnerability Classes

For each, the pattern is: **signal → benign confirm → escalate (generic) → note.**

### Weak / Default credentials & Auth bypass
- Signal: a login with no lockout, a default admin panel, a password policy you can mirror.
- Confirm: try documented default pairs, or logic flaws (empty/null password, SQL-auth bypass) carefully.
- **Password candidates from policy:** when a password policy is visible or known (e.g. "8 chars, 1 number, 1 special"), *generate* candidates that fit it (base word + number + special, both orders) instead of only generic top-password lists. Lab/corp passwords usually match the minimum policy (`Password1!`, `Password1@`, `Welcome1!`, `<Company>1!`, service-account variants like `ServicePassword1@`).
- Escalate: authenticated access → look for admin functionality that leads to code exec.

### Broken Access Control (BAC)
- Signal: privileged endpoints/functions that don't re-check authorization.
- Confirm: request a restricted function/page as a lower-privilege (or unauthenticated) context and see if it returns.
- Escalate: reach admin functionality / data you shouldn't; chain toward code exec or sensitive data.

### IDOR
- Signal: object references in requests (`id=`, UUIDs, filenames).
- Confirm: change the reference to another object you don't own; observe the response.
- Escalate: read/modify other users' data; harvest anything useful (tokens, creds, PII in a lab).

### Command Injection
- Signal: **any parameter whose value drives a server-side action** — file/config/certificate generators, converters, pings, archive/export features, anything where your input could become part of a shell command. A parameter being used as a "literal" name or filename does NOT clear it — that's exactly where injection hides.
- **Mandatory:** on every such parameter, test command injection with a benign time-based probe **even if path traversal, LFI, or other tests came back negative.** Try the common separators: `;`, `&&`, `|`, `$()`, backticks, newline — e.g. `value;sleep 5`, `value && sleep 5`, `value$(sleep 5)`. A measurable delay confirms execution.
- Escalate: run commands → obtain a reverse/bind shell.

### Server-Side Template Injection (SSTI)
- Signal: user input rendered back through a template engine (and any CMS/framework known to use one — e.g. Twig, Jinja, Freemarker).
- Confirm: a math expression (`{{7*7}}` → `49`) proves evaluation.
- Escalate: use the engine's documented path to command execution → shell.

### Cross-Site Scripting (XSS)
- Signal: reflected/stored input rendered in a page without encoding.
- Confirm: a harmless unique marker that executes or reflects in the right context (console log / benign string).
- Escalate (in a red-team context): session/credential theft, admin-action forcing, or using a stored XSS to reach an internal admin user. Record impact; avoid affecting non-target real users.

### SSRF
- Signal: the server fetches a URL/host supplied by the user.
- Confirm: point it at a callback you control and confirm the request arrives.
- Escalate: reach internal-only services, cloud metadata (if applicable and in scope), or pivot targets.

### SQL Injection
- Signal: input reaching a database query.
- Confirm: a standard boolean/time-based confirmation (no data destruction).
- Escalate: extract data, dump credentials, or bypass auth. Never use destructive payloads (no DROP/DELETE).

### File Upload / LFI / Path Traversal
- Signal: upload fields, or parameters that include files/paths.
- Confirm: upload or include a harmless test file; confirm it's served/executed, or that traversal reads an expected file.
- Escalate: webshell upload (authorized lab) or read sensitive files → code exec / credentials.

### XXE
- Signal: the app parses XML you supply.
- Confirm: a benign external-entity/DTD probe.
- Escalate: local file read / SSRF, as the parser allows.

### Known CVE for an identified service/CMS version
- Signal: recon identified a specific vulnerable version.
- Confirm: match version precisely; read the documented PoC.
- **Pursue it — don't park it.** A confirmed in-range version is a lead to *exploit*, not just note. If the exploit needs a precondition (e.g. backend login), go get it — reuse a credential you've found, or brute/spray the admin panel with policy-derived candidates — then run the documented technique. Only defer it after you've actually tried the preconditions.

---

## 4. Service / Network-Based Initial Access (non-web)

Red team footholds often come from services, not web apps:

- **Default / weak service credentials:** SSH, RDP, databases, SNMP, management panels — try documented defaults / a careful spray (respect lockout).
- **Anonymous / guest access:** FTP anonymous login, SMB null/guest sessions, NFS exports, unauthenticated Redis/Elasticsearch/MongoDB — enumerate what's readable; pull credentials or keys left behind.
- **Exposed admin / management interfaces:** Jenkins, GitLab, Tomcat manager, Jupyter, etc. — default creds or documented RCE paths.
- **Known service CVEs:** apply documented exploits for a precisely-matched vulnerable service version, authorized scope only.
- **Credential reuse (the main path):** any credential found anywhere → try it against **every** reachable service and host (SMB, RDP, SSH, mail, databases, web logins). Reuse across services is usually how the first real access happens.
- **Spray the right service, not a fixed one.** Don't fixate on SMB. On a mail host, spray/enumerate over SMTP/IMAP/POP3 (e.g. SMTP AUTH on 587). Match the protocol to what the host actually exposes. A spray that fails on one protocol/host is not evidence the username list or passwords are wrong — try the right surface.

---

## 5. Getting & Stabilizing a Shell

- Catch the shell on a listener; immediately upgrade to a fully interactive TTY.
- Record: host, user/context, privilege level, method used → notes `Access Gained`.
- Capture minimal proof (whoami/id/hostname) for the report.

---

## 6. Immediate Local Harvest (do this on every shell — it's usually the key to the domain)

Once on a host, look for credentials before anything else — found creds beat guessed creds every time:
- **Config files with DB/service credentials** — web app configs are the classic win: `db_connect.php`, `config/database.php`, `.env`, `web.config`, `wp-config.php`, connection strings. Read them.
- SSH keys, `.bash_history`/`.ssh/`, scripts with embedded secrets, saved mail/VPN configs.
- Current privilege and sudo rights (a quick `sudo -l`) — hand the detail to the privesc skill.
- **Note the password policy / patterns** you see here — feed them into candidate generation for spraying other hosts/services.

Log every credential found in notes `Credentials`, and immediately try it everywhere (credential reuse, above).

---

## ⚠️ Boundaries Here

- Authorized scope only; this phase sends real attack traffic.
- Confirm before weaponizing — benign probe first, always.
- No destructive actions: no data deletion, no service disruption, no DROP/DELETE, no wiping. Anything that could damage or take a service offline → STOP and ask.
- Don't exfiltrate real third-party data; in a lab, capture only what proves the finding.
- Don't touch real, non-target users (e.g. with XSS).
- If an entry point needs a technique outside this skill, or the impact is uncertain, STOP and ask.

---

## Before You Declare a Dead End

If progress stalls, do NOT stop at "nothing works" until you've checked:
- Is there a candidate parameter/target where a **code-execution class** (command injection, SSTI, deserialization, known-CVE RCE) was *reasoned away but never actually probed*? Probe it now.
- Did you confirm a vulnerable version but never attempt its exploit (incl. getting the precondition creds)? Attempt it.
- Did a credential spray fail on only one protocol/host, or with only generic passwords? Try the right service, and policy-derived candidates.
- Have you read every config file on every shell you hold for leaked creds?
- Query `search_methodology` with what you're observing — it may surface a vector you haven't tried.

"Stuck" almost always means an untested vector, not a truly exhausted target. Re-attack what you haven't actually tested before consolidating.

---

## Documentation & Next Step

Log the full finding (vuln class, endpoint, confirmation evidence, access gained) in notes.

Then route based on what you got:
- **Linux shell** → `redteam-04-privesc`
- **Windows shell** → `redteam-04-privesc`
- **Domain user credentials / a foothold in an AD network** → `redteam-06-ad-enum`
- **A host that reaches new internal networks** → `redteam-05-pivoting`

Keep logging everything via `redteam-00-notes` as you go.
