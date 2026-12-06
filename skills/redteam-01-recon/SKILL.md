---
name: redteam-01-recon
description: Use this when starting work on a new IP range or network in an engagement, before any detailed probing or access attempts.
---

# Recon & Initial Enumeration

## Phase Goal

Identify all live targets within the scope, and build a general understanding of each one (ports, services, versions, technologies) — starting with open-source information before any direct interaction with the target. This phase is entirely read-only / exploratory.

---

## 0. Tool Availability Check (before anything else)

Confirm availability of: nmap, masscan (or an alternative), curl, dig/whois.

- If a core tool (nmap) is missing, tell the user and stop.
- If a secondary tool (masscan) is missing, fall back to what's available and note that scanning will be slower.

---

## Before You Start

- What is the exact authorized scope/range? Any excluded IPs/assets?
- Are there any cloud-hosted assets in scope (storage buckets, etc.)?
- Is this a shared or detection-sensitive environment (possible IDS/IPS)? If so, what level of caution is required (very slow scanning, or preferring passive sources for as long as possible)?

If anything is unclear, ask the user before executing anything.

---

## Phase 0: OSINT / Passive Recon (before any active scanning)

Before touching the target with any direct scan, gather everything available from open sources that require no direct interaction with the target:

- **Certificate Transparency logs** — reveal subdomains even if not currently active.
- **DNS history** — old records can reveal assets that were later moved or decommissioned.
- **Passive internet-scan data** (e.g. Shodan/Censys) — gives information about exposed services without you scanning the target yourself.
- **Public code platforms** (e.g. GitHub) — search for any mention of the domain, employee names, or accidentally leaked secrets.

**Why this order matters:** (a) It gives you a wider picture without ever touching the network directly. (b) It surfaces assets that a plain port scan won't show (forgotten subdomains, cloud assets, old staging environments).

**✅ Gate Check:**
- [ ] Checked certificate transparency logs
- [ ] Checked DNS history (if available)
- [ ] Checked passive service-data sources (if available)
- [ ] Searched for any public leaks tied to the domain

Log all of this before moving to any active scanning.

---

## Steps (Active Recon)

### 1. Discovery — Who is alive?

- Run a lightweight sweep across the whole scope to identify live hosts.
- Record every responding IP in one list.

**⚠️ If the primary method returns nothing:** try an alternative at the same layer → fall back to ARP if local → try common TCP/UDP probes → or treat the target as "up" and proceed if you have good reason to believe it is.

**✅ Gate Check:** Final list of all live IPs (active + anything surfaced during OSINT), logged.

---

### 2. DNS Enumeration (detailed)

- **Certificate transparency** (if not already done in the OSINT phase): fastest, safest way to reveal subdomains.
- **Rate-respectful brute force**: try a list of common subdomain names, at a reasonable request rate — don't flood the server (respect whatever constraints were agreed at the start).
- **Zone Transfer (AXFR) attempt**: a standard read attempt, usually rejected by a properly configured server; if it succeeds, it reveals the whole zone at once. This is a standard, well-known read technique (not exploitation), but it is active and will show up in server logs — log the attempt either way.

**✅ Gate Check:** Checked for hidden subdomains via all three methods (or logged that they were tried with no result).

---

### 3. Enumeration — What's on each live host?

Scan in two passes: quick (most common ports) then thorough (full port range for anything that looks important).

For each open port: identify service and version, capture any extra details from the response itself (headers), check for additional hidden virtual hosts on any web server.

**Quick reference — common port significance (guidance, not a to-do list):**

| Port | Expected Service | Interest Level |
|---|---|---|
| 3306 / 5432 / 1433 | Databases (MySQL/Postgres/MSSQL) | Very high if internet-facing |
| 27017 / 6379 | MongoDB / Redis | Very high if unauthenticated |
| 21 | FTP | High (possible anonymous login) |
| 9200 | Elasticsearch | High (possible data exposure) |
| 8080/8081/8443/3000/9090 | Admin interfaces / internal APIs | Medium-high |
| 25/587 | SMTP | Medium (possible open relay) |

**⚠️ Note the open port only. Do not attempt an actual connection or auth test** (even a simple PING to Redis or anonymous FTP) — anything like that is a real action and requires a stop-and-ask first.

**WAF/CDN check:** inspect response headers to see if there's a protection layer in front of the real server (purely passive read).

**✅ Gate Check:** Every live host scanned, every open port's service identified, WAF/CDN presence known.

---

### 4. Cloud Assets (if in scope)

- If any cloud storage domains are known, check whether storage is exposed for public read access. This is a simple read check (list directory), same sensitivity level as a normal port scan.
- **Boundary note:** probing any internal server-metadata endpoint is out of scope for this phase — that usually implies you're already on a host (a different context entirely), and belongs in a later skill, not here.

**✅ Gate Check:** Status of any known cloud storage confirmed (or logged as not applicable).

---

### 5. Match Versions to Known Vulnerabilities

For each identified service/version, check whether known, documented vulnerabilities exist for it (knowledge only, not exploitation).

**✅ Gate Check:** Every identified version checked against known vulnerabilities.

---

### 6. Prioritization (automatic)

Automatically rank targets based on: (1) known documented vulnerabilities, (2) high-interest ports/services from the table, (3) wider attack surface, (4) ease of quick, low-impact verification. State the ranking and reasoning.

**Exception (must ask):** a genuine tie, or a ranking that would mean ignoring an entire path for a long time.

---

## Logging Negative Results (important for the report)

Document not just what you found, but what you checked that turned up nothing, such as:

- Ports scanned and found closed
- Subdomains brute-forced with no hits
- Zone transfer attempted and rejected
- Cloud storage checked and found properly secured

This matters so the final report shows this area was actually covered, not just skipped silently.

---

## Full Phase Completion Criteria

✅ Tool check done
✅ OSINT/passive recon complete
✅ Live IP list
✅ DNS enumeration via all three methods
✅ Ports/services per host
✅ WAF/CDN known
✅ Cloud assets (if any)
✅ Known vulnerabilities checked
✅ Justified priority order
✅ Negative results logged
✅ Everything in the notes file

---

## ⚠️ Boundaries Here (important)

- No active exploitation, not even a "simple auth test": even something like a PING to Redis counts as an action, not an observation.
- The moment you find something worth actively testing, stop and ask the user first.

---

## Next Step

- If a web interface was found → `redteam-02-web-enum`
- If ready to move toward a clear entry point directly → `redteam-03-initial-access`

Everything found must be logged via `redteam-00-notes` as you go.
