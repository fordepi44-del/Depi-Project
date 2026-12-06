# Skills Reference

Each skill is a self-contained `SKILL.md` with YAML frontmatter (`name`, `description`) and a body
describing when to use it, the method, boundaries, and approval gates. They are designed to be
**chained** through the shared engagement notes.

---

### `redteam-00-notes` — Engagement memory
Sets up and maintains an organized engagement **folder** that every other phase reads from and
writes to: live hosts, services, credentials, hostnames, domains, trusts, access gained, findings,
downloaded files, and raw scan output. This is the backbone of the whole chain — load it first.

### `redteam-01-recon` — Recon
Run when starting on a new IP range or network, before any detailed probing. Host and service
discovery plus an OSINT phase, with gate checks on scope.

### `redteam-02-web-enum` — Web enumeration
Run when a web server/app is found. Maps technology stack, content, inputs, and auth surface, and
produces candidate entry points. **Boundary:** it maps, it does not exploit.

### `redteam-03-initial-access` — Foothold
Turns candidate entry points into a shell or valid credentials. The first phase that performs active
exploitation. Emphasises *testing* vulnerability classes rather than reasoning them away (e.g. always
testing for command injection on parameters that drive server-side generation), credential reuse, and
"don't declare a dead end" discipline.

### `redteam-04-privesc` — Privilege escalation
Run after a low-privilege shell on **Linux or Windows**. Step 1 detects the OS, then follows the
matching branch: enumeration, common misconfiguration vectors, and safe confirmation.

### `redteam-05-pivoting` — Pivoting
Run after compromising a host that can reach internal networks you can't reach directly. SOCKS
proxies, port forwarding, multi-hop chains, and scanning through the tunnel.

### `redteam-06-ad-enum` — Active Directory enumeration
Run once you've reached an AD environment with at least one valid credential. Enumerates users,
groups, computers, DCs, trusts, shares, delegation, GPOs, LAPS/GMSA, MSSQL, sessions, and ACL-based
attack paths. Prioritises credential sourcing (reuse/harvest over blind spraying) and policy-derived
password candidates.

### `redteam-07-ad-attacks` — Active Directory attacks
Acts on what enumeration found: Kerberoasting/AS-REP, credential dumping, DCSync, ACL and delegation
abuse, MSSQL abuse, pass-the-hash/ticket, and ticket forging — toward domain/forest compromise.

### `redteam-08-lateral-movement` — Lateral movement
Run once you hold credentials, hashes, or tickets. Remote-execution methods, alternate-authentication
usage, session hijacking, and cross-domain (trust) movement, with MITRE ATT&CK mapping.

### `redteam-09-reporting` — Reporting
Turns the engagement notes into a professional report: executive summary, scope, attack narrative,
per-finding write-ups with severity and remediation, MITRE ATT&CK mapping, root-cause themes, and
appendices.
