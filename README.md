# App Foundation Generator

A meta-prompt for **Claude Code** that turns a one-line app idea into a complete,
execution-ready **build prompt** — engineered so the resulting app ships with a
world-class UI, real security, market parity with the top apps in its category,
and a robust production foundation, right out of the gate. No giant remediation
audit later.

You paste your idea into one slot, run it, and it emits a tailored build prompt
that a coding agent can execute to build the app.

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
