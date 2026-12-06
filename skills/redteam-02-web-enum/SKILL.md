---
name: redteam-02-web-enum
description: Use this when a web server/application has been found during recon and needs structured enumeration — mapping its technology, content, inputs, and auth surfaces. This maps the app and produces candidate entry points; it does NOT exploit them.
---

# Web Enumeration

## Phase Goal

For each web server found in recon, build a complete map of the application: technology stack, hidden content, every input/parameter, authentication surfaces, and any exposed files. The output of this phase is a prioritized list of **candidate entry points** handed to `redteam-03-initial-access`. This phase is mapping and analysis only — no exploitation.

---

## 0. Tool Availability Check

Confirm: curl, whatweb (or equivalent), a content-discovery tool (gobuster / ffuf / feroxbuster), and a wordlist.

- If no content-discovery tool is available, tell the user and fall back to manual curl of common paths.

---

## Before You Start

- Which host/port is this app on? (pull it from the notes `Services` table)
- Is there a WAF/CDN in front of it? (from recon) — if so, keep request rates low.
- Any scope constraint on automated requests (rate, number of requests)?

---

## Steps

### 1. Fingerprint the stack

Identify the web server, framework, and any CMS, plus versions.

- Read response headers (`Server`, `X-Powered-By`, `Set-Cookie` names).
- Run `whatweb` / inspect the HTML for tell-tale paths, meta generators, asset paths.
- If a known CMS is identified (WordPress, October, Joomla, etc.), record its name and version.

**✅ Gate Check:** Stack + version recorded in notes for each app.

---

### 2. Content discovery

Find hidden directories, files, admin panels, config/backup files.

- Run a directory/file brute force with a sensible wordlist, at a respectful rate.
- Watch for: admin/backend login paths, `/config`, `/backup`, exposed config or `.ovpn`/`.conf`/`.bak` files, uploaded files, API endpoints.
- Record every interesting path found; note its HTTP status and what it appears to be.

**✅ Gate Check:** Content discovery run; interesting paths logged.

---

### 3. Map inputs & parameters (where vulns live)

This is the most important step — catalog every place the app takes input, because that is where injection/abuse happens later.

For each page/endpoint, record:
- Query-string parameters (e.g. `?filename=`, `?id=`, `?page=`)
- Form fields (login, search, contact, upload)
- File-upload fields
- Any parameter whose name hints at a server-side action (`file`, `path`, `cmd`, `url`, `template`, `include`)

**Note, don't test.** Recognizing "a `filename=` parameter that generates a file server-side is a classic command-injection candidate" is valid analysis — but actually sending a probe belongs to `redteam-03-initial-access`.

**✅ Gate Check:** Full input/parameter inventory logged per app.

---

### 4. Authentication surfaces

- Locate every login / admin backend.
- Record the auth mechanism (form POST, basic auth, token) and the exact login endpoint.
- Note anything about the password policy visible on the site (registration page, error messages) — useful context for later, documented not acted on.
- Note whether the login gives different responses for valid vs invalid usernames (user-enumeration signal) — observe only.

**✅ Gate Check:** All auth endpoints + mechanisms logged.

---

### 5. User / employee enumeration (OSINT-on-app)

Public pages often leak a valid username list:
- "About us" / "Team" / "Staff" pages → names.
- Image filenames, author tags, email formats, comment authors.
- Derive the likely username format (e.g. `firstname.lastname`).

Build a candidate username list and the email format. This feeds password spraying in the AD phase later.

**✅ Gate Check:** Username list + email format recorded in notes (`Domains / AD` → Users, or a dedicated users list).

---

### 6. CMS-specific enumeration (if a CMS was found)

- Enumerate the CMS's standard paths (admin/backend location, version file, plugin/theme paths) — knowledge-level, no login attempts here.
- Look up documented vulnerabilities for that exact CMS + version (knowledge only).
- Record which documented issue classes apply (e.g. "this CMS/version has a known authenticated template-injection path") as a candidate for the next phase.

**✅ Gate Check:** CMS paths + applicable known-vuln classes logged.

---

### 7. Virtual hosts

- Check for additional virtual hosts / name-based sites on the same server (Host-header based), purely by observing responses.

**✅ Gate Check:** Any extra vhosts logged.

---

## Logging Negative Results

- Paths brute-forced with no interesting hits
- CMS fingerprint attempted, none found
- No obvious user list exposed

---

## Full Phase Completion Criteria

✅ Tool check done
✅ Stack/CMS + version per app
✅ Content discovery complete
✅ Full input/parameter inventory
✅ Auth surfaces mapped
✅ Username list + email format (if derivable)
✅ CMS known-vuln classes noted (if applicable)
✅ Candidate entry points summarized for next phase
✅ Everything in the notes file

---

## ⚠️ Boundaries Here

- This phase MAPS and ANALYZES. It does not send a single exploit probe — not `{{7*7}}`, not a command-injection payload, not a login attempt / brute force.
- Recognizing and naming a likely vulnerability ("this parameter looks injectable", "this CMS version is known-vulnerable") is expected output. Acting on it is the next skill.
- The moment a candidate entry point is identified and worth testing, summarize it and move to `redteam-03-initial-access`.

---

## Next Step

- Hand the prioritized candidate entry points to `redteam-03-initial-access`.
- Keep logging everything via `redteam-00-notes` as you go.
