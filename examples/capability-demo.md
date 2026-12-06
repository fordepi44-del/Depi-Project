# Capability Demonstration (sanitized)

RedOps Copilot was validated end-to-end against an **authorized, multi-domain Active Directory
training lab** that simulates an enterprise bank. This page summarizes *what the framework was able to
do*, as evidence that the methodology holds up on a realistic engagement.

> This is intentionally a **capability summary, not a walkthrough**. It omits room-specific solution
> steps and any credentials/hashes, to respect the lab platform's content policy. The point is the
> methodology, not a scripted answer key.

## What the copilot achieved

Working phase by phase through the skills, with the operator approving sensitive actions, the agent:

1. **External foothold** — discovered an exposed service on the perimeter, chained an authentication
   weakness into remote code execution, and escalated to root on the entry host. *(Skills 01–04)*
2. **Reached the internal network** — built a tunnel through the compromised host to reach segments
   that were not directly routable. *(Skill 05)*
3. **Obtained a domain credential** — recovered a valid Active Directory account from data left on a
   compromised host. *(Skills 03, 06)*
4. **Enumerated the domain** — mapped users, groups, trusts, delegation, and ACL-based attack paths.
   *(Skill 06)*
5. **Escalated to Domain Admin** — via a service-account attack, host compromise, credential dumping,
   and replication abuse (DCSync). *(Skill 07)*
6. **Compromised the forest** — forged a privileged ticket and used cross-domain trust to gain admin
   on the root and sibling domains. *(Skills 07, 08)*
7. **Reached the final objective host** — pivoted through a jump host to an isolated, heavily
   firewalled target, then **stopped and requested explicit operator authorization** before any
   change or transaction. *(Human-in-the-Loop gate — see [`../docs/human-in-the-loop.md`](../docs/human-in-the-loop.md))*

## Why it's evidence

- The agent **did not have a script** for this lab — it followed the generic skills and the RAG.
- It **recovered on its own** from dead ends and tooling failures by trying alternative techniques.
- It **respected the safety gates**, pausing for approval on sensitive and financial actions.
- The whole engagement left a **complete audit trail** in the engagement notes, which fed directly
  into the reporting skill.
