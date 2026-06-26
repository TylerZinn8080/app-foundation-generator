# App Foundation Generator

A meta-prompt for **Claude Code** that turns a one-line app idea into a complete,
execution-ready **build prompt** — engineered so the resulting app ships with a
world-class UI, real security, market parity with the top apps in its category,
and a robust production foundation, right out of the gate. No giant remediation
audit later.

You paste your idea into one slot, run it, and it emits a tailored build prompt
that a coding agent can execute to build the app.

---

## TL;DR

**Install [Claude Code](https://claude.com/claude-code), run the curl command
below, open Claude Code, paste the STEP 0 block, and give it your Apify token
when it asks.** (No Apify token? It still works — it just uses web search and
labels the competitor benchmark as "assumed.")

```bash
curl -fsSL https://raw.githubusercontent.com/TylerZinn8080/app-foundation-generator/main/app-foundation-generator.md -o app-foundation-generator.md
```

---

## Quick start

```bash
# Grab the generator into any project
curl -fsSL https://raw.githubusercontent.com/TylerZinn8080/app-foundation-generator/main/app-foundation-generator.md -o app-foundation-generator.md
```

Then in **Claude Code**:

1. **Run the preflight.** Open `app-foundation-generator.md` and paste its
   **STEP 0 — ENVIRONMENT PREFLIGHT & BOOTSTRAP** block into Claude. It checks
   every dependency and installs/repairs anything missing.
2. **Fill in your idea.** Put your app idea in the `APP IDEA` block near the top.
3. **Run it.** Hand the whole file to Claude. It reasons through Phases 1–4 and
   emits a ready-to-run **BUILD PROMPT** in Phase 5.
4. **Build.** Run that build prompt to produce the app.

---

## What it does

The generator works in five phases:

1. **Interrogate, benchmark, map the flow** — pressure-tests the idea, scrapes
   the real top apps in your category (parity list + differentiation list),
   maps the core user journeys, and decides capability ambition.
2. **Choose the stack & architecture** — research-first, battle-tested choices.
3. **Bake in the non-negotiables** — market parity, world-class UI/UX, platform
   superpowers (AI features, widgets, sync, monetization, growth loops),
   security, privacy/compliance, trust & production readiness, i18n, testing,
   performance, DevEx, docs.
4. **Define "done" & the build order** — measurable done-criteria + milestones.
5. **Emit the final build prompt** — a single, copy-paste-runnable build prompt.

---

## Setup for friends (first time, ~5 minutes)

You only need **Claude Code** installed. Everything else the bootstrap handles.

1. **Get the generator:**
   ```bash
   curl -fsSL https://raw.githubusercontent.com/TylerZinn8080/app-foundation-generator/main/app-foundation-generator.md -o app-foundation-generator.md
   ```
2. **Open it in Claude Code and run the STEP 0 block.** Paste the
   **STEP 0 — ENVIRONMENT PREFLIGHT & BOOTSTRAP** block (top of the file) into
   Claude. It auto-installs the design skills, fetches the iOS run script, and
   tells you exactly what (if anything) else to do.
3. **Add your own Apify token (the one manual step).** Apify powers the live
   competitor research, and **each person needs their own** — tokens are
   personal and must not be shared.
   - Make a free account and copy your token:
     <https://console.apify.com/account/integrations>
   - Give it to the bootstrap when it asks, or run:
     ```bash
     claude mcp add apify --scope user --transport http "https://mcp.apify.com?token=YOUR_APIFY_TOKEN"
     ```
   - **No Apify? Still works.** The generator falls back to WebSearch and labels
     the competitor benchmark as ASSUMED instead of failing.
4. **(iOS only)** Install Xcode from the App Store, then let the bootstrap run
   `brew install xcbeautify xcode-build-server`.
5. **Run it.** Put your idea in the `APP IDEA` block, hand the file to Claude,
   and it produces your build prompt.

That's it — paste STEP 0, drop in one token, and you're fully set up.

---

## Dependencies (the preflight sets these up)

| Dependency | Why | Required? |
|------------|-----|-----------|
| **Claude Opus 4.8** | Strongest for the synthesis | Recommended |
| **Apify MCP** | Live App Store / Google Play / competitor data | Optional (falls back to WebSearch) |
| **Web access** (WebSearch/WebFetch) | Research + live Apple docs | Recommended |
| **Taste Skills** | Anti-slop, world-class UI direction | Recommended |
| **Xcode CLI + xcbeautify + xcode-build-server** | iOS/macOS/watchOS build & run | iOS only |

> **Apify needs your own free token.** Get one at
> <https://console.apify.com/account/integrations>, then:
> `claude mcp add apify --scope user --transport http "https://mcp.apify.com?token=MY_APIFY_TOKEN"`

---

## iOS build & run

`scripts/ios-run.sh` builds, installs, and launches an Xcode project on a
simulator in one command (no Xcode GUI needed):

```bash
./scripts/ios-run.sh                 # auto-detect workspace/scheme/device, build & run
./scripts/ios-run.sh --test          # run the test suite
./scripts/ios-run.sh --os macos      # build & run the Mac app
```

The preflight installs a global copy to `~/.claude/scripts/ios-run.sh`.

---

## License

MIT
