---
name: redteam-08-lateral-movement
description: Use this once you hold credentials, hashes, or tickets and need to move to new hosts, spread through the network, and traverse domain trusts toward the objective. Covers remote-execution methods, alternate-authentication usage, session hijacking, and cross-domain movement, with MITRE ATT&CK mapping. Generic across any engagement.
---

# Lateral Movement

## Phase Goal

Use the credentials/hashes/tickets obtained so far to move from your current foothold to new hosts, spread toward high-value targets, and cross domain/forest trusts. Prefer the quietest viable method; every hop is logged.

**Reference tooling (generic):** impacket (psexec/smbexec/wmiexec/atexec), evil-winrm, CrackMapExec/netexec, Rubeus, mimikatz, native OS tools (PowerShell Remoting, WMI, RDP, SSH). "Living off the Land" (LotL) — using built-in admin tools — blends in best.

---

## 0. Context & Authorization

- Pull the credentials/hashes/tickets and target hosts from notes (`Credentials`, `Access Gained`, `Domains / AD`).
- Confirm each target host is in scope before touching it. A reachable host is not automatically authorized.
- Route through your tunnel where applicable.

---

## 1. Core Method

1. **Reuse everything:** try each credential/hash/ticket against every reachable host and service — credential reuse is the main driver of spread.
2. **Pick the quietest method that works** for the access you have (prefer native/LotL tools over dropping binaries).
3. **Verify** access on each new host (whoami/privilege), **log the hop** (source → target, method, creds used), then **harvest** new credentials there (loops back to `redteam-07-ad-attacks`).
4. Keep an undo trail — anything you changed or dropped on each host.

---

## 2. Remote Execution Methods (the toolbox)

Choose based on the auth material and open services. Each accepts plaintext, and most accept a hash/ticket (PtH/PtT):

| Method | Uses | MITRE |
|---|---|---|
| **SMB / PsExec-style** (psexec, smbexec) | SMB (445) + admin rights → service/SCM exec | T1021.002, T1570 |
| **WMI** (wmiexec) | WMI over RPC → process create, stealthier than PsExec | T1047 |
| **WinRM / PS Remoting** (evil-winrm, Enter-PSSession, Invoke-Command) | 5985/5986 → remote PowerShell | T1021.006 |
| **DCOM** | DCOM objects → remote exec | T1021.003 |
| **RDP** (xfreerdp, mstsc) | 3389 → interactive GUI | T1021.001 |
| **SSH** | 22 → remote shell (Linux, or Windows OpenSSH) | T1021.004 |

> Across these, **most servers accept SMB/WinRM/RDP/RPC internally** — try them in that order based on what's open and what's quietest.

---

## 3. Using Alternate Authentication Material (no plaintext needed)

(These come from `redteam-07-ad-attacks`; here you *use* them to move.)
- **Pass-the-Hash (PtH)** — authenticate to SMB/WMI/WinRM with an NTLM hash. MITRE T1550.002.
- **Pass-the-Ticket (PtT)** / **Overpass-the-Hash** — inject a TGT/TGS to authenticate via Kerberos. MITRE T1550.003.
- *Note:* to PtH over RDP (RestrictedAdmin), the target may need `DisableRestrictedAdmin` set (a logged change).

---

## 4. Session Hijacking (no creds needed)

- **RDP session hijacking** — resume another user's disconnected RDP session (e.g. via `tscon` from SYSTEM) to inherit their access without their password. MITRE T1563.002.
- **SSH hijacking** — abuse an active SSH agent/socket or ControlMaster to ride a legitimate session. MITRE T1563.001.

---

## 5. Lateral Tool Transfer (when you must move a tool)

- Move payloads/tools between hosts over SMB, impacket, or native downloaders (certutil, PowerShell). MITRE T1570.
- OPSEC: dropping binaries is noisier and more detectable than LotL — prefer in-memory / native tools, and log and clean up anything you drop.

---

## 6. Credential Harvest on Each New Host (feeds the loop)

On every host you reach, look for material that unlocks the next hop (then hand back to `07-ad-attacks`):
- LSASS / cached creds / tickets.
- **DPAPI secrets and browser cookies** — can pivot to cloud/O365 and bypass MFA (session already authenticated). MITRE T1550.004.
- SSH keys / config files / history.

---

## 7. Cross-Domain & Forest Movement

This is how you go from one domain to the whole forest (e.g. child → parent → sibling):
- With a **Golden Ticket + SID history** (Enterprise Admins SID), authenticate across the trust to other domains' DCs (from `07`).
- Abuse **trust keys / inter-realm TGTs** across a trust.
- Check **SID filtering** status first (from `06`) — it decides whether SID-history traversal works.
- Then reuse the §2 methods (PsExec/WinRM/RDP) against the new domain's hosts with the forged ticket.

---

## 8. Internal Spear Phishing (only if in scope)

- With a compromised mailbox, internal phishing is highly effective (trusted sender). MITRE T1534.
- **Boundary:** only against lab/simulated users explicitly in scope. **Never phish real people**, and never send to real external recipients. If the engagement doesn't clearly authorize it, skip it.

---

## ⚠️ Boundaries Here

- Authorized hosts/domains only; confirm each target is in scope before moving to it.
- These techniques are detectable by design — be deliberate, don't spray noisy exec across every host blindly.
- Don't disrupt hosts or services; a broken host or killed session can cut off access or affect real users.
- Log every hop and anything dropped/changed, so the path can be retraced and cleaned up.
- Don't disable security controls others rely on, and never touch an audit log of your own activity.
- Internal phishing: lab/simulated, in-scope users only — never real people.

---

## Next Step

- **New segment/domain reached** → loop back to `redteam-06-ad-enum` / `redteam-07-ad-attacks` on it.
- **Objective reached / engagement winding down** → `redteam-09-reporting` to capture the full chain (the MITRE tags above drop straight into the report).

Keep logging everything via `redteam-00-notes` as you go.
