---
name: redteam-05-pivoting
description: Use this after compromising a host that can reach internal networks you cannot reach directly, to build tunnels and enumerate those internal segments. Covers SOCKS proxies, port forwarding, multi-hop chains, and scanning through the tunnel. Generic across any engagement.
---

# Pivoting / Tunneling

## Phase Goal

Use a compromised "foothold" host as a relay to reach internal networks that aren't routable from your attack machine, then discover and enumerate those internal segments. The output is reachable internal hosts/services, fed to the AD and exploitation phases.

---

## 0. Context Check

- Which compromised host will be the pivot? (from `Access Gained` in notes)
- What internal ranges/interfaces does it see that you can't reach directly? (from the privesc situational-awareness / harvest step)
- Confirm those internal ranges are inside the authorized scope. If unclear, STOP and ask — reaching a new network segment can take you outside scope.

---

## 1. Choose a Tunneling Method

Pick based on what access you have on the pivot host:

### SSH dynamic port forward (SOCKS) — preferred when you have SSH
- Open a dynamic SOCKS proxy through your SSH session to the pivot (`ssh -D <localport> user@pivot`).
- Point tools at it via a SOCKS-aware wrapper (proxychains) or native SOCKS support.
- Best general-purpose option: one proxy, reach the whole internal segment.

### SSH local / remote port forwarding — for a single service
- Local forward to expose one internal service on your machine.
- Remote forward to pull a service back when outbound is limited.

### Dedicated tunneling tools — when SSH isn't available
- chisel, ligolo-ng, or sshuttle give a SOCKS/VPN-like tunnel over HTTP/other transports.
- Useful on Windows pivots or when only a web shell / limited shell exists.

---

## 2. Wire Up the Tunnel

- Establish the tunnel and confirm it's live (a simple request to a known internal host).
- Configure proxychains (or the tool's client) to route through it.
- Record the tunnel details in notes (pivot host, local port, which internal range it exposes) so later phases reuse it.

---

## 3. Internal Discovery Through the Tunnel

Repeat the recon idea, now from inside:
- Sweep the internal range for live hosts **through the proxy**.
- For live hosts, identify services — focus on signs of AD (ports 88/389/445/53 on a host = likely Domain Controller), workstations (RDP/SMB), servers.
- Build the internal host table in notes (same `Live Hosts` / `Services` structure).

**Proxy caveats (important):**
- Through a SOCKS proxy you generally get **TCP connect scans only** — no ICMP ping, no UDP, no SYN scan. Use host-discovery methods that work over TCP, and expect it to be **slower**; be patient and scope your scans (targeted ports first, not full-range on everything).
- Keep noise/rate reasonable, especially in a shared lab.

---

## 4. Multi-Hop (deeper networks)

- If an internal host reaches an even deeper segment, chain another tunnel through it (pivot-through-pivot).
- Keep each hop documented so the path back is clear and the chain can be torn down cleanly.

---

## ⚠️ Boundaries Here

- Only tunnel into and scan networks confirmed in scope. A new reachable segment is not automatically authorized — confirm before enumerating it.
- Don't disrupt the pivot host or its services; a dead pivot kills all access behind it.
- Prefer stable, low-noise tunnels over aggressive scanning.
- Record every tunnel and forward you set up, so nothing is left running after the engagement.

---

## Next Step

- **Internal AD environment reachable (DCs, domain members)** → `redteam-06-ad-enum`
- **A specific internal service looks exploitable** → back to `redteam-03-initial-access` (through the tunnel)
- **New credentials needed to go further** → they usually come from the AD enumeration / attacks phases

Keep logging everything (tunnels included) via `redteam-00-notes` as you go.
