---
name: redteam-00-notes
description: Use whenever a new piece of information must be recorded during an engagement (live hosts, services, credentials, hostnames, domains, trusts, access gained, findings, downloaded files, raw scan output). This sets up and maintains an organized engagement FOLDER that every other phase reads from and writes to.
---

# Engagement Notes — Organized Folder (Shared Memory)

Purpose: in a large environment (many hosts, multiple domains) a single flat file gets messy fast. This skill creates and maintains a structured **engagement folder** so everything has a place, stays organized, and is easy to find later and turn into a report.

---

## 1. Create the engagement folder (first thing, once)

At the start of an engagement, create this structure in the project directory (if it doesn't exist yet):

```
engagement/
├── notes.md            # central index + running log (the brain — at-a-glance)
├── scope.md            # authorized scope, exclusions, constraints (RoE)
├── hosts/              # one file per host, detailed
│   └── <ip>.md
├── credentials.md      # every credential found / tested
├── findings/           # one file per reportable finding (feeds the report)
│   └── <id>-<slug>.md
├── loot/               # downloaded files & artifacts (configs, keys, dumps)
├── scans/              # raw tool output kept as evidence (nmap, ffuf, ...)
└── report/             # final report goes here (redteam-09-reporting)
```

Create the folders as needed (don't pre-create empty ones you won't use yet; `hosts/`, `loot/`, `scans/` get populated as you go).

---

## 2. What goes where

- **notes.md** — the master index and running log. Keep the at-a-glance tables here (structure below) and **link** to the detailed files. This is what every phase reads first.
- **scope.md** — the authorized range, exclusions, timing/tool constraints. Write it once at the start.
- **hosts/<ip>.md** — detailed per-host notes: services + versions, web-enum detail, candidate entry points, access gained on that host. One file per host keeps it clean.
- **credentials.md** — a table of every credential: source, user, secret type, what it works on, status. **Never paste raw secret material here** — if a secret is a file (keys, configs), save the file in `loot/` and reference its path.
- **findings/<id>-<slug>.md** — one file per reportable finding (e.g. `RT-01-exposed-ovpn.md`), written in report-ready form (see redteam-09-reporting for the anatomy). Create these as you confirm findings, not all at the end.
- **loot/** — anything downloaded or dumped: OpenVPN configs, SSH keys, hashes, dumps, source files. Reference them from notes by path; never paste key material into the notes.
- **scans/** — raw output of tools (nmap, ffuf, bloodhound json, etc.) saved as evidence files, named clearly (`nmap-full-10.200.40.0-24.txt`).

---

## 3. notes.md structure (the central index)

```markdown
# Engagement — <name/date>

## Status / Current Phase
<one line: where we are right now>

## Scope
See scope.md. Allowed: <ranges> · Excluded: <...>

## Live Hosts
| IP | Hostname | OS | Likely role | Detail |
|----|----------|----|-------------|--------|
| ... | ... | ... | ... | hosts/<ip>.md |

## Services  (summary; full detail per host)
| IP | Port | Service | Version | Notes |

## Domains / AD
- Domain(s): ... · DCs: ... · Trusts: ...
- Users discovered: ... (full list: credentials.md / a users file)

## Credentials
See credentials.md  (count: N found, M tested working)

## Access Gained
| Host | User/Context | Method | Privilege | Time |

## Findings
| # | Title | Host(s) | Severity | File |
|---|-------|---------|----------|------|
| RT-01 | ... | ... | ... | findings/RT-01-...md |

## Loot
<list of files in loot/ with one-line description each>

## Next Steps
- <open items / decisions>
```

---

## 4. When to record (reminder)

- Found a live host → `Live Hosts` in notes.md + create `hosts/<ip>.md`
- Scanned ports/services → `hosts/<ip>.md` (summary line in notes.md); save raw output to `scans/`
- Saw a domain / DC / trust / user → `Domains / AD`
- Obtained or tested a credential → `credentials.md` (+ save any key/config file to `loot/`)
- Downloaded or dumped a file → `loot/` + note it in notes.md `Loot`
- Gained access to a host → `Access Gained` + the host's file
- Confirmed something reportable → a `findings/` file + a row in notes.md `Findings`

---

## Golden rules
- **notes.md is the index; details live in the subfiles.** Keep notes.md scannable; link out to depth.
- **Secrets are files, not text.** Save key/credential material to `loot/`; reference by path. Never paste raw keys/hashes into notes.
- **Raw tool output goes to `scans/`** as evidence — don't rely on scrollback.
- Any step performed but not recorded = a step wasted. Documentation matters more than speed.
