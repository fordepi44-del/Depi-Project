---
name: redteam-07-ad-attacks
description: Use this to act on the opportunities found during AD enumeration — Kerberoasting/AS-REP, credential dumping, DCSync, ACL and delegation abuse, MSSQL abuse, pass-the-hash/ticket, and ticket forging — to obtain credentials and escalate toward domain/forest compromise on an authorized target. Generic across any engagement.
---

# Active Directory Attacks

## Phase Goal

Convert the attack opportunities identified in `redteam-06-ad-enum` into usable credentials, tickets, and elevated access — up to domain and forest compromise. Prefer offline/low-impact techniques; any change to the directory is a deliberate, logged action.

**Reference tooling (generic):** impacket (GetUserSPNs, GetNPUsers, secretsdump, psexec, ticketer), Rubeus, mimikatz/Kiwi, netexec/crackmapexec, hashcat/John, BloodHound, PowerView, Certipy (AD CS). Methodology over specific tool.

---

## 0. Context & Authorization

- Pull the target accounts / paths from notes (produced by `06-ad-enum`).
- Several techniques here **modify the directory** (reset a password, add to a group, create a computer, forge a ticket, DCSync). These are real, visible changes. Before any such change: confirm it's in scope, and record exactly what you changed so it can be reverted. If uncertain, STOP and ask.
- Route everything through your tunnel if applicable.

---

## 1. Core Method

1. Prefer techniques that **crack offline** (Kerberoast, AS-REP) — no account changes, no lockouts.
2. Prefer **reading** credentials (dumping where you already have admin) over **changing** the directory.
3. When a change is required (ACL/delegation abuse, password reset), make the **minimal** change, log it, and plan the revert.
4. Re-use every credential/hash/ticket everywhere (credential reuse is the backbone of AD compromise).

---

## 2. Credential Access — Offline Roasting

- **Kerberoasting:** request TGS tickets for accounts with SPNs → crack the ticket hashes offline (hashcat/John + wordlist). Service accounts often have weak, long-unchanged passwords.
- **AS-REP roasting:** for pre-auth-disabled accounts, request the AS-REP → crack offline.

Log any cracked credential in `Credentials`.

---

## 3. Credential Access — Dumping (where you already have admin on a host)

- **SAM / LSA secrets** — local accounts and cached service creds.
- **LSASS** — logged-on users' hashes/tickets/plaintext (mimikatz/Kiwi/nanodump). Note: touching LSASS is often where EDR fires — see Boundaries.
- **Cached domain creds (DCC2)** — crackable offline.
- **DPAPI** — stored secrets/credentials/browser data.
- **secretsdump** — convenient remote/local dump with admin creds.

## 4. Credential Access — DCSync (with replication rights)

- If a principal has **Replicating Directory Changes (All)** / DCSync rights, request replication of a target account's secrets (e.g. `-just-dc-user krbtgt`, or the full domain) — this yields NTLM hashes including **krbtgt** without touching a DC's disk.
- This is the usual pivot from "DCSync rights" → full domain credential material.

---

## 5. Using Credentials & Hashes (no plaintext needed)

- **Pass-the-Hash (PtH):** authenticate with an NTLM hash (NTLM auth needs the hash, not the password).
- **Overpass-the-Hash / Pass-the-Key:** turn a hash into a Kerberos TGT.
- **Pass-the-Ticket (PtT):** inject a captured/forged ticket into a session.
- *Note:* to PtH over RDP (RestrictedAdmin), the target may need `DisableRestrictedAdmin` set — a documented registry change; treat it as a logged modification.

---

## 6. ACL Abuse (from BloodHound findings)

For each abusable right, the documented primitive:
- **GenericAll / GenericWrite over a user:** set an SPN → targeted Kerberoast, or force-change the password.
- **ForceChangePassword over a user:** reset their password (logged change).
- **GenericAll / GenericWrite over a group:** add a principal you control to the group.
- **WriteDACL / WriteOwner over an object/domain:** grant yourself DCSync or other rights, then abuse.
- **RBCD:** if you can write `msDS-AllowedToActOnBehalfOfOtherIdentity` on a computer (and can add a machine account via Machine Account Quota), configure RBCD and use an S4U chain to impersonate.

Every directory change here is logged with its revert.

---

## 7. Delegation Abuse

- **Unconstrained delegation:** on a host with unconstrained delegation, coerce a privileged account/DC to authenticate to it (documented coercion techniques) and capture its TGT → impersonate.
- **Constrained delegation:** use S4U2Self/S4U2Proxy to obtain a ticket to the allowed service as any user.
- **RBCD:** as in §6.

## 8. MSSQL Abuse

- Where your creds are **sysadmin** on an instance: enable/execute `xp_cmdshell` for command execution.
- **Linked servers:** crawl links (`openquery` chains) to reach and execute on other instances, sometimes with higher privilege.
- A command-exec foothold on the SQL host with **SeImpersonate** → chain to SYSTEM via `redteam-04-privesc` (Windows branch, token abuse).

---

## 9. Domain & Forest Dominance

- **Golden Ticket:** with the **krbtgt** hash (from DCSync), forge a TGT as any user — persistent domain access. High impact; see Boundaries.
- **Silver Ticket:** with a service account's hash, forge a service ticket for that specific service.
- **Cross-domain / forest:** inject a privileged SID (e.g. **Enterprise Admins**, forest root) into a Golden Ticket's SID history to reach other domains; or abuse the trust key / inter-realm TGT across a trust. Enumerate `SIDFiltering` status first (from `06`) — it decides whether SID history works.

---

## 10. Confirm, Log, Hand Off

- After each success: confirm access, and log (what you got, from where, what you changed) → `Access Gained`, `Credentials`, and a reportable `Finding`.
- With credentials/tickets/hashes in hand, move to `redteam-08-lateral-movement` to spread, and `redteam-09-reporting` to capture the chain.

---

## ⚠️ Boundaries Here

- Authorized domain only.
- **Directory-modifying actions** (password resets, group changes, adding computer/user accounts, ACL edits, forging tickets, DCSync) are real, high-visibility changes. Confirm scope first, make the minimal change, and **record exactly what changed so it can be reverted/cleaned up**.
- **krbtgt / Golden Ticket and domain-wide dumps are maximum-impact.** In a real engagement these are coordinated with the client; even in a lab, do them deliberately and log them — don't scatter forged tickets around.
- LSASS access / credential dumping is where detection commonly triggers — expected in a lab, but note it; don't disable security controls that others rely on without explicit authorization (and never an audit log of your own actions).
- No destructive actions (no mass password resets, no deleting accounts, no disrupting services). If a step could lock out real users or break the domain, STOP and ask.
- Persistence beyond what the engagement needs: confirm first, log it.

---

## Next Step

- **Spread with the new credentials/tickets** → `redteam-08-lateral-movement`
- **Capture the full chain for the client** → `redteam-09-reporting`

Keep logging everything via `redteam-00-notes` as you go.
