---
name: redteam-04-privesc
description: Use this after gaining a low-privilege shell on any host (Linux OR Windows) to escalate privileges on an authorized target. Step 1 detects the OS, then follows the matching branch. Covers enumeration, common misconfiguration vectors, and safe confirmation. Generic across any engagement.
---

# Privilege Escalation (Linux & Windows)

## Phase Goal

Starting from a low-privilege shell, escalate to the highest available privilege on the compromised host (root on Linux, SYSTEM/Administrator on Windows). Prefer misconfiguration routes over anything that could destabilize the host. Authorized scope only.

---

## 0. Context Check

- Confirm you have a working, stabilized shell on this host (from `redteam-03-initial-access`, logged in `Access Gained`).
- This is an already-compromised, authorized host. No new scope question, but destructive actions are still out (see Boundaries).

---

## 1. Detect the OS (do this first — it decides the branch)

Determine whether the host is Linux or Windows from what you already know, or a single quick command:
- Clues you already have: the service/banner from recon, the shell type, the exploit used.
- Quick confirm: `uname -a` (Linux) / `systeminfo` or `ver` (Windows), or check environment variables.

Then follow the matching branch below. If the host is Windows, skip the Linux section entirely, and vice versa.

---

# ── BRANCH A: LINUX ──

## A1. Situational Awareness
- Current user, groups, id (`id`, `whoami`).
- Hostname, OS, kernel version.
- Network position (interfaces, reachable hosts — feeds pivoting).
- Other users; who is logged in.

## A2. Automated Enumeration (first pass)
- Run a LinPEAS/LinEnum-style helper (or manual checks if restricted). Treat output as leads; verify manually.

## A3. Core Vectors (check each: identify → confirm abusable → escalate; use GTFOBins)
- **Sudo rights:** `sudo -l`; any `NOPASSWD` binary with a GTFOBins shell-escape → root.
- **SUID/SGID:** unusual SUID/SGID binaries cross-referenced with GTFOBins.
- **Capabilities:** files with dangerous caps (e.g. `cap_setuid`).
- **Cron jobs:** root jobs calling a writable script/path → inject.
- **Writable sensitive files / PATH:** writable `/etc/passwd`, service unit files, root-invoked scripts; relative-path PATH hijack.
- **Credentials on disk:** configs, history, SSH keys, `.env`, mounts → reuse everywhere.
- **Group-based:** dangerous groups (`docker`, `lxd`, `disk`) → documented escalation.
- **NFS:** `no_root_squash` exports.
- **Kernel/software exploit (last resort):** documented local exploit — see Boundaries (can crash the host).

---

# ── BRANCH B: WINDOWS ──

## B1. Situational Awareness
- `whoami /all` — user, groups, and especially **privileges** (`whoami /priv`).
- `systeminfo` — OS build, patch level, architecture.
- Network position (reachable hosts/subnets — feeds pivoting).
- Local users/admins; domain membership (feeds the AD phase).

## B2. Automated Enumeration (first pass)
- Run WinPEAS / PowerUp / Seatbelt-style enumeration. Treat output as leads; verify manually.

## B3. Core Vectors (check each: identify → confirm abusable → escalate)
- **Token privileges:** `SeImpersonate`/`SeAssignPrimaryToken` (Potato-family → SYSTEM), `SeBackup`/`SeRestore`, `SeDebug`, `SeTakeOwnership` — each has a documented abuse path.
- **Service misconfigurations:** unquoted service paths, services whose binary or config you can modify, weak service permissions → point the service at your payload.
- **AlwaysInstallElevated:** if both registry keys set → install a crafted MSI as SYSTEM.
- **Scheduled tasks:** tasks running as a higher-priv user that call a writable file.
- **Autoruns / writable PATH:** startup entries or PATH dirs you can write to.
- **Stored credentials:** `cmdkey`/Credential Manager, registry autologon, saved configs, Unattend/sysprep files, PowerShell history, VNC/app configs → reuse.
- **DLL hijacking:** a privileged process loading a DLL from a writable location.
- **UAC bypass:** local-admin-but-medium-integrity → high integrity via a documented technique.
- **Kernel exploit (last resort):** unpatched build with a documented local exploit — see Boundaries (can crash the host).

> Credential material (hashes, LSASS, cached creds, tickets) is collected in the post-escalation harvest and in the AD phase — don't skip logging it.

---

## 2. Confirm, Stabilize, Log (both branches)
- Confirm the new context (`id` = uid 0, or `whoami` = SYSTEM/Administrator).
- Log: host, method used, new privilege level → `Access Gained`, plus a `Finding` entry (the misconfiguration is reportable).

## 3. Post-Escalation Harvest (feeds later phases)
With elevated access, collect what unlocks the network:
- Local credentials, hashes, cached domain creds, Kerberos tickets.
- SSH keys / known_hosts (Linux), saved creds (Windows).
- Domain-membership indicators (→ AD phase) and new reachable subnets (→ pivoting).

Log everything.

---

## ⚠️ Boundaries Here

- Authorized host only.
- No destructive actions: don't damage the system, delete data, or disrupt running services.
- Prefer low-impact misconfig routes over kernel exploits. Before running any exploit that could crash or destabilize the host (kernel exploits especially), STOP and confirm with the user — especially on shared/lab infrastructure.
- Persistence / backdoors / new admin accounts: only if the engagement explicitly calls for it; confirm first and record exactly what was added so it can be cleaned up.
- If no documented route works, say so and stop — don't improvise risky actions.

---

## Next Step
- **Reaches new internal networks** → `redteam-05-pivoting`
- **Domain-joined / found domain credentials** → `redteam-06-ad-enum`

Keep logging everything via `redteam-00-notes` as you go.
