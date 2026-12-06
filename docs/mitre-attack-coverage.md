# MITRE ATT&CK Coverage

RedOps Copilot's skills map to the following ATT&CK tactics and representative techniques. This is a
coverage summary for reporting; each skill applies techniques only against authorized targets.

| Tactic | Representative techniques | Skill |
|--------|---------------------------|-------|
| Reconnaissance | Active Scanning (T1595), Gather Victim Host Info (T1592) | 01-recon |
| Reconnaissance | Search Open Websites/Domains (T1593) | 01-recon |
| Initial Access | Exploit Public-Facing Application (T1190) | 03-initial-access |
| Initial Access | Valid Accounts (T1078) | 03-initial-access |
| Execution | Command and Scripting Interpreter (T1059) | 03 / 08 |
| Execution | Windows Management Instrumentation (T1047) | 08-lateral-movement |
| Execution | Scheduled Task/Job (T1053) | 08-lateral-movement |
| Privilege Escalation | Abuse Elevation Control / Sudo (T1548) | 04-privesc |
| Privilege Escalation | Valid Accounts (T1078) | 04 / 07 |
| Credential Access | OS Credential Dumping — LSASS/SAM/LSA (T1003) | 04 / 07 |
| Credential Access | Steal or Forge Kerberos Tickets — Kerberoasting (T1558.003) | 07-ad-attacks |
| Credential Access | AS-REP Roasting (T1558.004) | 07-ad-attacks |
| Credential Access | DCSync (T1003.006) | 07-ad-attacks |
| Discovery | Account / Domain Trust Discovery (T1087 / T1482) | 06-ad-enum |
| Discovery | Permission Groups Discovery (T1069) | 06-ad-enum |
| Lateral Movement | Remote Services — SMB/WinRM (T1021) | 08-lateral-movement |
| Lateral Movement | Use Alternate Authentication Material — PtH/PtT (T1550) | 07 / 08 |
| Lateral Movement | Pass the Ticket / Golden Ticket (T1550.003, T1558.001) | 07-ad-attacks |
| Command & Control | Protocol Tunneling (T1572) | 05-pivoting |
| Command & Control | Internal Proxy (T1090.001) | 05-pivoting |

> Each per-finding write-up produced by `redteam-09-reporting` includes the specific ATT&CK IDs that
> applied during that engagement.
