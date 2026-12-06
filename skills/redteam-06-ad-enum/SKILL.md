---
name: redteam-06-ad-enum
description: Use this once you have reached an Active Directory environment (and ideally one valid domain credential) to enumerate the domain — users, groups, computers, DCs, trusts, shares, delegation, GPOs, LAPS/GMSA, MSSQL, sessions, and ACL-based attack paths. Enumeration and analysis; the actual credential attacks live in the next skill. Generic across any engagement.
---

# Active Directory Enumeration

## Phase Goal

Map the AD environment and find a route to higher privilege: enumerate every object class and misconfiguration that could lead to escalation, then output a prioritized list of attack opportunities handed to `redteam-07-ad-attacks`. This phase identifies; it does not crack or exploit.

**Reference tooling (generic):** netexec/crackmapexec, enum4linux-ng, ldapsearch, rpcclient, BloodHound (+SharpHound/bloodhound.py), PowerView, adPEAS/Invoke-ADEnum, PowerUpSQL, kerbrute, Responder/Inveigh, impacket. Use what's available; the methodology matters more than the specific tool. (On Windows, run impacket/netexec from WSL if the host's antivirus quarantines them.)

---

## 0. Context Check

- What do you have to start with? (a shell on a domain host, and/or one valid domain credential — even a low-privilege user is enough)
- Which DC(s) and domain name? Reaching through a tunnel? Route all tools accordingly.
- Confirm the domain is in scope.

---

## 1. Establish a Starting Credential (if you don't have one yet)

You need at least one valid domain credential to enumerate effectively. **Found credentials beat guessed ones — exhaust the sources below before, and in preference to, blind spraying.**

1. **Reuse what you already have.** Any credential found anywhere (a web/service shell, a config file, a cracked hash) → try it against the DC and every reachable host/service. Reuse is the most common way the first domain cred is obtained.
2. **Harvest from any host you hold.** If you have a shell on a reachable host (web server, VPN host, workstation), read its config files first — `db_connect.php`, `config/database.php`, `.env`, `web.config`, connection strings, saved mail/VPN configs, scripts. These routinely contain a password that is reused as a domain credential. **If you have no credential and no shell yet, the fastest source is usually a host compromise — go back to `redteam-03-initial-access` on an un-rooted reachable host rather than spraying blindly.**
3. **Password spraying — done right:**
   - **Spray the service the host actually exposes, not a fixed one.** A mail host → SMTP/IMAP/POP3 auth (e.g. SMTP AUTH on 587). A workstation/DC → SMB/Kerberos (kerbrute). Match the protocol to the target.
   - **Build candidates from the password policy**, not a generic top-list. When the policy is known (e.g. "8 chars, 1 number, 1 special"), generate fitting passwords (base word + number + special, both orders): `Password1!`, `Password1@`, `Welcome1!`, `<Season><Year>!`, `<Company>1!`, service-account variants like `ServicePassword1@`.
   - One password across many users, never many passwords against one user. Read the lockout policy first and stay well under it.
   - **A spray that fails is not proof the username list is wrong** — it may be the wrong protocol, host, or password set. Try the right service and policy-derived candidates before doubting the list.
4. **SMB null / guest sessions** — sometimes allow user/share enumeration with no creds.
5. **AS-REP roasting** — accounts with Kerberos pre-auth disabled (requestable without a password); identify here, crack in the next skill. (Needs reachability to the KDC / port 88.)
6. **LLMNR/NBT-NS/mDNS poisoning** (Responder on Linux, Inveigh on Windows) — capture NTLMv2 hashes to crack. **Noisy, and affects other users on the segment** — in a shared lab, be cautious and confirm with the user first.

Log every valid credential in notes `Credentials`.

---

## 2. Baseline Domain Enumeration (with a valid cred)

Using SMB/LDAP/RPC tooling:
- **Users** — full list; check **description / info fields** (passwords are often hidden there); last-set dates, AdminCount=1 (privileged).
- **Groups** — Domain Admins, Enterprise Admins, and custom privileged groups + members.
- **Computers** — DCs, servers, workstations, OS versions, roles.
- **Password policy** — lockout threshold (governs spraying), complexity.
- **Shares** — what each credential can read across hosts.

Record all of it under `Domains / AD` in notes.

---

## 3. BloodHound Collection & Analysis (the core of this phase)

- Collect graph data with a SharpHound/bloodhound.py collector against the DC (through your tunnel if needed; DNS-over-TCP as the proxy requires).
- Import and analyze. Look specifically for:
  - **Shortest paths to Domain Admins / high-value targets.**
  - **DCSync rights** (Replicating Directory Changes) on any reachable account.
  - **Kerberoastable accounts** (users with SPNs) and **AS-REP roastable** accounts.
  - **ACL abuses** — GenericAll / GenericWrite / WriteDACL / WriteOwner / ForceChangePassword over users, groups, computers, or GPOs.
  - **Sessions** of privileged users on reachable hosts (credential-theft opportunities).
  - **Local admin rights** your current principals already have.

Write the identified path(s) and target accounts into notes as the plan for the next phase.

---

## 4. High-Value Enumeration Targets (feed the attacks phase)

Identify (don't abuse yet) each of these — they're the most common escalation routes:

- **Kerberos:** SPN accounts (kerberoast candidates), pre-auth-disabled accounts (AS-REP candidates).
- **Delegation:**
  - *Unconstrained* — computers that can capture any authenticating user's TGT.
  - *Constrained* — accounts trusted to delegate to specific services (S4U abuse).
  - *Resource-Based Constrained Delegation (RBCD)* — write access to a computer's `msDS-AllowedToActOnBehalfOfOtherIdentity`; combine with **Machine Account Quota** (can you add a computer?).
- **GPO abuse:** GPOs you have edit rights over (push a scheduled task / local admin).
- **LAPS:** which principals can read local-admin passwords (`ms-Mcs-AdmPwd`).
- **GMSA:** group-managed service accounts and who may read their passwords.
- **SID history:** accounts/trusts where SID history is relevant (cross-domain).
- **MSSQL:** discover instances (PowerUpSQL / SPN scan), check accessibility, and **linked servers** (can chain to other instances / command exec). Note any instance where your creds are sysadmin.
- **Shares / files (credential hunting):** hunt for creds in shares — config files (`web.config` / connection strings), `*.ps1`/`*.bat`/`unattend*`/`*.bak`, SYSVOL GPP `cpassword`. Tools: Snaffler, Find-InterestingDomainShareFile.
- **User hunting:** where are privileged users logged in? (Find-LocalAdminAccess, Invoke-UserHunter) — maps credential-theft targets.

Record each finding; the actual extraction/abuse happens in `redteam-07-ad-attacks`.

---

## 5. Trust Enumeration (critical for multi-domain / forest)

- Enumerate domain and forest trusts: direction, transitivity, SID filtering status.
- Map parent/child and cross-forest relationships — these decide whether compromising one domain reaches another (key in multi-domain environments).
- Note Enterprise Admins (forest-root group) — relevant to forest-wide escalation later.

Record the trust map; it drives the lateral-movement phase.

---

## ⚠️ Boundaries Here

- Authorized domain only.
- **Respect lockout policy** when spraying — read it first, stay well under the threshold, space attempts out.
- LLMNR/NBT-NS poisoning and similar capture techniques affect other users on the segment — in a shared/lab environment, be cautious and confirm first.
- This phase enumerates and identifies. Cracking, ticket extraction, DCSync, delegation/ACL abuse, and ticket forging belong to the next skill.
- No destructive changes here (no password resets, no group edits, no adding computer accounts) — those are deliberate actions for later phases, confirmed as needed.

---

## If You're Stuck With No Credential

Before concluding AD-enum is blocked, check:
- Have you **reused every credential found** against every service/host?
- Have you **read the config files on every shell you hold** (web/VPN/service hosts often leak a reused password)?
- Did spraying fail only because of the **wrong protocol/host or generic passwords**? Retry on the right service with policy-derived candidates.
- Is there still a **reachable host you haven't compromised** that would yield a credential? Go back to `redteam-03-initial-access` for it.

A missing first credential is almost always a host you haven't fully exploited yet — not a reason to stop.

---

## Next Step

- Hand the identified attack paths and target accounts to `redteam-07-ad-attacks`.
- Keep logging everything via `redteam-00-notes` as you go.
