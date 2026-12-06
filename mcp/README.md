# Methodology RAG (htb-methodology-mcp)

RedOps Copilot's skills can query a methodology RAG — an MCP server that exposes a
`search_methodology` tool over 2,100+ technique cards, backed by a local embedding model
(`bge-large-en-v1.5`). It is **optional**: the skills work without it, but the RAG keeps technique
selection grounded and consistent.

Upstream: <https://github.com/Limbo0x01/htb-methodology-mcp>

---

## Install (recommended layout)

Install into a **stable** location (not a temp folder), e.g. next to your Claude config:

```
C:\Users\<you>\.claude\mcp-servers\htb-methodology-mcp\
```

### 1. Clone into the stable location

```powershell
git clone https://github.com/Limbo0x01/htb-methodology-mcp `
  C:\Users\<you>\.claude\mcp-servers\htb-methodology-mcp
```

### 2. Create a Python 3.12 virtual environment

Use **Python 3.12** (newer versions can break the native build):

```powershell
py -3.12 -m venv C:\Users\<you>\.claude\mcp-servers\htb-venv312
C:\Users\<you>\.claude\mcp-servers\htb-venv312\Scripts\pip install -r `
  C:\Users\<you>\.claude\mcp-servers\htb-methodology-mcp\requirements.txt
```

### 3. Register the server with Claude Code

```powershell
claude mcp add htb-methodology -s user -- `
  C:\Users\<you>\.claude\mcp-servers\htb-venv312\Scripts\python.exe `
  C:\Users\<you>\.claude\mcp-servers\htb-methodology-mcp\htb_methodology_mcp\server.py
```

Verify:

```powershell
claude mcp list
```

---

## Windows troubleshooting

| Symptom | Cause | Fix |
|--------|-------|-----|
| `Errno 22` on `cards.json`, or the file vanishes | **Windows Defender quarantine** | Add an exclusion: `Add-MpPreference -ExclusionPath "C:\Users\<you>\.claude\mcp-servers"` (admin PowerShell), then re-download `cards.json`. |
| Build fails on `hatchling` | Newer Python / build step | Use the **venv + direct `python server.py`** invocation above (bypasses the build). |
| `uv` not recognized in a new shell | PATH not loaded | `$env:Path = "C:\Users\<you>\.local\bin;$env:Path"` |
| First run is slow / large download | Embedding model (~1.3 GB) downloads once | Let it finish; subsequent runs are fast. |

> The server downloads the embedding model on first run. After that, `search_methodology` is available
> to the agent automatically whenever a skill calls for a methodology lookup.
