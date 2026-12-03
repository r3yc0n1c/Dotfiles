# Setup Antigravity and Antigravity CLI

> **Last updated:** December 3, 2026  
> **Goal:** Bloat-free, token-efficient alternative to poteto's [pstack](https://github.com/cursor/plugins/tree/main/pstack) for `agy`.

## Core Philosophy

Keep **`agy-fast`** and **`rtk`** as the runtime foundation, uninstall **`pstack`**, and replace it with a small modular stack:

- **Ponytail:** Lean code discipline, reviews, audits, and technical debt tracking.
- **Caveman:** Compressed response prose and reduced output tokens.
- **grill-me:** Lightweight requirements clarification and planning.
- **Impeccable:** UI/UX quality and design consistency.
- **Context7 (CLI + Skills):** Up-to-date full-stack and AI SDK documentation without another always-on MCP server.

Keep the stack modular, avoid overlapping hooks, and install skills selectively.

---

## 1. Audit of Current Setup

| Component | Verdict | Why |
|---|---|---|
| **`agy-fast`** (MCP + hook) | **Keep enabled** | Batches searches, symbol outlines, multi-file edits, and checks into composite local calls. Injects a compact startup snapshot, reducing LLM turns and context consumption. |
| **`rtk`** (hook + rule) | **Keep enabled** | Compresses noisy shell outputs (tests, diffs, builds, logs) by 60–90% before they enter context. |
| **`pstack`** (68 skills + hook) | **Uninstall** | Heavy multi-stage orchestration, unnecessary skills, and baseline context overhead. |
| **`stitch-*`** (16 skills) | **Keep disabled; enable on demand** | Only enable `stitch-design` / `stitch-build` when translating finalized Google Stitch screens into React. Uninstall `stitch-utilities` if rarely used. |

Clean up the bloat first:

```bash
agy plugin uninstall pstack

# Optional: remove if unused
agy plugin uninstall stitch-utilities
```

---

## 2. The Token-Lean Replacement Stack

Each layer solves a distinct problem without duplicating hooks or bloating MCP tool schemas.

| Layer | Tool | Installation | Purpose |
|---|---|---|---|
| Code quality and anti-overengineering | **Ponytail** (`DietrichGebert/ponytail`) | Skills | Minimal implementations, reviews, audits, debt tracking |
| Response prose compression | **Caveman** (`JuliusBrussee/caveman`) | Selective skills | Shorter responses and lower output-token consumption |
| Lightweight planning | **grill-me** (`mattpocock/skills`) | Skills | Requirements clarification before implementation |
| UI/UX quality | **Impeccable** (`pbakaus/impeccable`) | Skills + Rust CLI | Design consistency and deterministic UI checks |
| Documentation retrieval | **Context7** (`ctx7`) | CLI + Skills | Current framework and SDK documentation |

### 2.1 Ponytail — Code Discipline

Repository: https://github.com/DietrichGebert/ponytail

Ponytail and Caveman are separate projects.

Ponytail provides six lightweight instruction skills:

1. `ponytail` — Minimal, complete implementation discipline.
2. `ponytail-review` — Review diffs for unnecessary complexity and issues.
3. `ponytail-audit` — Audit repository quality and architecture.
4. `ponytail-debt` — Track and address technical debt.
5. `ponytail-gain` — Track efficiency and savings.
6. `ponytail-help` — Help with Ponytail usage.

**Installation recommendation:** Select all 6/6 skills. They are lightweight instruction skills with negligible overhead.

### 2.2 Caveman — Response Compression

Repository: https://github.com/JuliusBrussee/caveman

**Important correction:** Ponytail does NOT bundle `/caveman`. They are separate repositories and complement each other:

- Ponytail trims unnecessary code.
- Caveman trims unnecessary response prose.

The Caveman repository contains 22 skills. Do not install everything.

Recommended selective installation:

| Skill | Purpose | Recommendation |
|---|---|---|
| `caveman` | Baseline terse response style | Install |
| `ultracave` | Aggressive response compression | Install |
| `caveman-compress` | Compress project rules and memory files | Optional |

Recommended installation:

```bash
npx skills add JuliusBrussee/caveman -g -a antigravity \
  --skill caveman \
  --skill ultracave \
  --skill caveman-compress
```

Skill usage:

- `/caveman` — Baseline terse responses.
- `/ultracave` — Maximum response compression.
- `/caveman ultra` — Alternative ultra-compression invocation, if supported by the installed skill instructions.

**Token-saving expectations:** Base Caveman reportedly saves approximately 3% over an already concise prompting style, while UltraCave targets substantially greater compression (approximately 35% in reported usage). Actual savings depend on response type and task.

### 2.3 Avoiding Tool Overlap

Do not install Caveman's full local proxy on top of `rtk` and `agy-fast`.

The responsibilities should remain separate:

| Tool | Responsibility |
|---|---|
| `agy-fast` | Efficient local development operations |
| `rtk` | Shell output compression |
| Ponytail | Code quality and minimal implementation |
| Caveman | LLM response compression |
| Context7 | Documentation retrieval |

This avoids unnecessary proxies, duplicate hooks, and competing triggers.

---

## 3. Setup Commands

Use `npx skills` for Antigravity skill installation rather than importing entire Claude Code plugins. This avoids potential incompatibilities with nested `hooks.json` formats.

### 3.1 Ponytail

```bash
npx skills add dietrichgebert/ponytail -g -a antigravity
```

During installation, select all six skills.

### 3.2 Caveman

Recommended:

```bash
npx skills add JuliusBrussee/caveman -g -a antigravity --skill caveman --skill ultracave --skill caveman-compress
```

### 3.3 Lightweight Planning — grill-me

```bash
npx skills@latest add mattpocock/skills -g -a antigravity
```

Use `grill-me` to clarify requirements before implementation.

For larger projects, consider OpenSpec instead:

```bash
npm install -g @fission-ai/openspec@latest
```

Do not install both planning systems unless there is a concrete need.

### 3.4 Impeccable — UI/UX

```bash
npx impeccable install
```

Run inside your frontend/full-stack project root or choose global installation when prompted.

### 3.5 Context7 — Documentation

```bash
npx ctx7 setup
```

Choose **CLI + Skills mode**, NOT MCP mode.

This keeps documentation retrieval on demand instead of adding another always-on MCP server.

---

## 4. Daily Workflow

### Step 1 — Start Lean

At the beginning of a coding session:

```text
/ponytail
/caveman
```

Use `/ponytail lite` for exploratory work.

Use `/ultracave` when output-token efficiency is particularly important.

### Step 2 — Clarify Before Coding

For small and medium features:

```text
/grill-me
```

Clarify requirements, edge cases, existing utilities, and acceptance criteria before implementation.

For larger features or AI pipelines, use OpenSpec:

```text
/openspec-explore
/openspec-propose
/openspec-apply-change
/openspec-verify-change
```

Do not introduce elaborate planning for simple changes.

### Step 3 — Retrieve Exact Documentation

When working with fast-moving frameworks and SDKs, use Context7:

```bash
ctx7 docs <library> "<query>" --tag <version>
```

Prefer exact documentation over relying on model knowledge for changing APIs.

### Step 4 — Improve UI Without Burning Context

Initialize Impeccable once per repository:

```text
/impeccable init
/impeccable document
```

Maintain:

- `PRODUCT.md`
- `DESIGN.md`

Use deterministic local checks wherever possible.

Targeted commands:

```text
/impeccable critique
/impeccable live
/impeccable audit
/impeccable bolder
```

Only run additional critique and refinement on components that need it.

For Google Stitch workflows:

1. Finalize layout changes in Stitch.
2. Enable `stitch-build` temporarily.
3. Compile one screen/node at a time.
4. Disable the plugin again.

### Step 5 — Review and Validate

Before completing a feature:

```text
/ponytail-review
```

For larger changes:

```text
/ponytail-audit
```

Use Antigravity's native `/run-workflow` for multi-file checks.

Route mechanical parallel review tasks to a fast, inexpensive model such as Flash instead of consuming flagship-model quota.

### Step 6 — Track Efficiency and Technical Debt

Periodically run:

```bash
rtk gain
```

And:

```text
/ponytail-gain
/ponytail-debt
```

Use these to monitor actual savings and prevent accumulated technical debt.

---

## 5. Final Installation Checklist

- [ ] `pstack` uninstalled.
- [ ] `agy-fast` retained as the primary development MCP.
- [ ] `rtk` retained for shell output compression.
- [ ] Ponytail installed (all six or core four skills).
- [ ] Caveman installed selectively (`caveman` + `ultracave`).
- [ ] `caveman-review` excluded to avoid review-routing conflicts.
- [ ] `caveman-compress` installed only if needed.
- [ ] `grill-me` installed for lightweight planning.
- [ ] Impeccable installed for UI/UX workflows.
- [ ] Context7 configured in CLI + Skills mode.
- [ ] Stitch plugins kept disabled until needed.
- [ ] No unnecessary always-on MCP servers or duplicate hooks.

## 6. Target Architecture

```text
                 ANTIGRAVITY / AGY
                         |
             +-----------+-----------+
             |                       |
          agy-fast                   rtk
       Local operations          Shell output
       and batching              compression
             |                       |
             +-----------+-----------+
                         |
                  SKILL LAYER
                         |
       +-----------------+-----------------+
       |                 |                 |
    Ponytail          Caveman           grill-me
    Code quality      Prose compression Requirements
    Review            UltraCave         clarification
    Audit             Compress
    Debt
       |
       +-----------------+-----------------+
       |                 |                 |
   Impeccable        Context7           Stitch
   UI/UX checks      Docs retrieval     On-demand
   Design system     CLI + Skills       integration
```

**Operating principle:** Keep the runtime small, make skills responsible for specialized tasks, retrieve documentation only when needed, and spend expensive model tokens on reasoning and implementation rather than verbose output or unnecessary orchestration.
