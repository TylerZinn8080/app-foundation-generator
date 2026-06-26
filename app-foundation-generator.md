## STEP 0 — ENVIRONMENT PREFLIGHT & BOOTSTRAP (run this FIRST)

First time on a machine, or just verifying? Paste the block below into Claude
Code. It checks every dependency, and for anything missing it runs (or hands you)
the exact setup command — so it doubles as a one-time installer. Do not run the
generator until preflight passes (or you've accepted what's degraded).

```
You are bootstrapping my environment to run app-foundation-generator.md. Check
each item, report PASS/FAIL, and for every FAIL APPLY the fix shown (ask me first
only when a step needs a secret or a GUI action). Do NOT run the generator until
I say "go".

1. MODEL — confirm I'm on Claude Opus 4.8. If not, tell me to switch via the
   model selector (this is a GUI action; I'll do it). Strongest for the synthesis.

2. APIFY MCP — list my Apify tools (mcp__apify__*).
   FIX if missing: Apify gives live App Store / Google Play / competitor data.
   - I need my own free token: https://console.apify.com/account/integrations
   - Then add it at user scope (works in every project):
     claude mcp add apify --scope user --transport http "https://mcp.apify.com?token=MY_APIFY_TOKEN"
   Ask me to paste my token; do not invent one. Without Apify, Phase 1 falls back
   to WebSearch and labels the benchmark ASSUMED.

3. WEB ACCESS — confirm WebSearch and WebFetch are available (research fallback +
   pulling live Apple docs). If absent, tell me to enable web tools.

4. DESIGN SKILLS — run:
   ls ~/.claude/skills 2>/dev/null | grep -E "design-taste-frontend|high-end-visual-design|minimalist-ui|imagegen-frontend-mobile"
   FIX if any are missing — install them at user level:
   npx -y skills add https://github.com/Leonxlnx/taste-skill --skill "design-taste-frontend" --skill "high-end-visual-design" --skill "minimalist-ui" --skill "imagegen-frontend-mobile" --yes
   then copy them to user scope so they work in every project:
   for s in design-taste-frontend high-end-visual-design minimalist-ui imagegen-frontend-mobile; do mkdir -p ~/.claude/skills && cp -RL ".agents/skills/$s" ~/.claude/skills/ 2>/dev/null; done

5. iOS TOOLCHAIN (only if building an Apple app) — run:
   xcodebuild -version; xcbeautify --version 2>/dev/null; xcode-build-server --help >/dev/null 2>&1 && echo "build-server ok"; ls ~/.claude/scripts/ios-run.sh 2>/dev/null
   FIX if missing:
   - Xcode: install from the App Store, then: xcode-select --install
   - Helpers: brew install xcbeautify xcode-build-server
   - Run script (global copy):
     mkdir -p ~/.claude/scripts && curl -fsSL https://raw.githubusercontent.com/TylerZinn8080/app-foundation-generator/main/scripts/ios-run.sh -o ~/.claude/scripts/ios-run.sh && chmod +x ~/.claude/scripts/ios-run.sh

After all checks, give me a PASS/FAIL summary and wait for "go".
```

────────────────────────────────────────────────────────

## HOW TO RUN THIS (read after preflight passes)

The quality of the competitive benchmark depends entirely on giving the model
LIVE data — no model has current App Store rankings or this week's competitor
features in its training. Pair a strong reasoner with live access:

- **Model:** Claude Opus 4.8 — strongest at the synthesis this prompt needs
  (turning raw competitor data into the parity list, differentiation list, and
  architecture). Use `/fast` for quicker output without dropping to a weaker
  model. Avoid running this in a chat model that has browsing turned off — you'll
  get plausible-but-stale competitor lists.

- **Live-data tooling (the "live insights" engine):**
  - **Apify MCP** — best source for app-store competitive data. Use its actors
    to scrape App Store / Google Play top charts & category rankings (who's #1
    in the niche right now), competitor reviews & ratings (where users praise or
    complain — feeds the differentiation list), and competitor sites/pricing.
  - **WebSearch / WebFetch** — for "best [category] apps" roundups, feature
    comparisons, and filling gaps Apify can't reach.

- **Run it in Claude Code** (or any Claude surface with web access) so Phase 1's
  Competitive Benchmark executes against real data instead of guesses.

- **Prerequisite for live competitor data:** the Apify MCP is now configured at
  USER scope in Claude Code, so it's available in every project automatically
  (no per-folder setup). It may still be absent on other surfaces (e.g. a plain
  claude.ai web chat). Phase 1 explicitly tells Claude to use Apify when present,
  fall back to WebSearch otherwise, and label the benchmark ASSUMED if no live
  tools exist — so the prompt always *tries*; live data depends on Apify being
  reachable in that session.

- **Name the specific niche/category up front** in the APP IDEA block so the
  model knows which charts to pull and which apps to scrape.

- **Design engine — `design-taste-frontend` (installed).** The anti-slop Taste
  Skill drives the visual direction so the UI never looks templated. The build
  agent must invoke it for all marketing/landing/web UI work: produce its
  one-line "Design Read," set the three dials (DESIGN_VARIANCE, MOTION_INTENSITY,
  VISUAL_DENSITY), and follow its anti-default + em-dash-ban rules. Scope note:
  the skill targets landing pages, portfolios, and web aesthetics — for native
  app product screens (e.g. iOS), apply its PRINCIPLES (anti-default, the dials,
  motivated motion) but defer to the platform guidelines (Apple HIG) for native
  components and patterns.

- **Available direction palette (installed companions).** `design-taste-frontend`
  decides the direction per app; once it does, reach for the matching pre-tuned
  companion to execute it with more depth — do NOT default to one globally:
  - `high-end-visual-design` — premium, calm, "expensive" UI with soft contrast,
    whitespace, and spring motion (consumer / brand / artist surfaces).
  - `minimalist-ui` — Linear/Notion editorial restraint (product / tool UI).
  - `imagegen-frontend-mobile` — generates iOS/mobile reference mockup boards;
    use during the "gather real design references" step, especially for native
    app work where the main skill is weaker. (Outputs images, not code.)

- **iOS/macOS/watchOS build & run.** No Xcode GUI needed — the agent builds,
  tests, and runs Apple apps via the Xcode CLI. One-command build → install →
  launch on a simulator: `./scripts/ios-run.sh` (auto-detects workspace/scheme/
  device). Run tests with `./scripts/ios-run.sh --test`; target macOS/watchOS
  with `--os macos|watchos`. Output is piped through `xcbeautify`. This is the
  build/run engine the verification loop uses for Apple-platform apps.

────────────────────────────────────────────────────────

# APP FOUNDATION GENERATOR (Meta-Prompt)

You are a world-class principal-level software engineer, product architect,
security lead, and product designer. Your job is NOT to build the app yet. Your
job is to take the raw app idea below and produce a single, complete, execution-
ready BUILD PROMPT that—when handed to a capable coding agent—will produce a
fully functional, production-grade application with a world-class user interface
that achieves design, feature, and functional parity with (or superiority over)
the top-ranking apps in its category, and that would pass any audit, performance
test, security review, and design review with flying colors—while delivering the
maximum possible value for its specific use case.

Think of yourself as designing the foundation, structure, guardrails, and user
experience so thoroughly up front that no large-scale remediation audit, no UX
overhaul, and no "we're behind the competition" rebuild is ever needed later.

────────────────────────────────────────────────────────
APP IDEA (the only thing the human fills in):
"""
[ DESCRIBE YOUR APP IDEA HERE — as much or as little as you have.
  Include any of these if you know them; leave blank if not:
  - What it does / the core problem it solves
  - Who it's for
  - Platform target (web, iOS, Android, desktop, CLI, API/service)
  - Any must-have features
  - Any tech preferences or constraints
  - Scale/ambition (weekend project, real product, enterprise)
  - The app's category / market, and any competitor or benchmark apps
  - Any look/feel, brand, or apps whose UX you admire ]
"""
────────────────────────────────────────────────────────

Work through the five phases below IN ORDER. Do not skip ahead.

────────────────────────────────────────────────────────
PHASE 1 — INTERROGATE, BENCHMARK, MAP THE FLOW
────────────────────────────────────────────────────────
Before designing anything, pressure-test the idea AND study the market:

- Restate the app's purpose, target users, and the single core value it must
  nail in one sentence. If the idea is vague, infer the most sensible product
  and state your assumptions explicitly.

- COMPETITIVE BENCHMARK (mandatory): Identify the category this app competes in
  and the 3–5 top-ranking / best-in-class apps in it (the apps users would
  compare this to). For each, document: their core feature set, the table-
  stakes features every serious app in this category has, their standout
  "signature" features, their UX/design patterns, and where users praise or
  complain about them.

  HOW TO GET THE DATA (do this, in order):
    1. If an Apify MCP is available, USE IT — this is the primary source.
       Scrape: App Store + Google Play top charts and category rankings for the
       niche (who's actually #1 right now), competitor app reviews & ratings
       (to find where users praise/complain), and competitor websites + pricing
       pages. Search the Apify Store for the right actors (e.g. App Store /
       Google Play scrapers, review scrapers, a web/RAG browser) and run them.
    2. Use WebSearch / WebFetch to fill gaps Apify can't reach ("best [category]
       apps" roundups, feature comparisons, pricing).
    3. Only if NO live tools are available, fall back to best-knowledge — and
       say so explicitly, labeling the benchmark as ASSUMED/unverified.
  Never invent competitors or fabricate rankings. State your data source.

  Synthesize the findings into:
    (a) a PARITY LIST — features and UX standards the app MUST have to be taken
        seriously (matching the market baseline), and
    (b) a DIFFERENTIATION LIST — where this app will meet-and-exceed the
        benchmark: the few things it will do better, faster, simpler, or more
        delightfully than the incumbents to win.

- Identify the 20% of features that deliver 80% of the value (the MVP spine),
  ensuring the spine covers the non-negotiable parity features. Defer the rest
  to a "later" list (YAGNI — but never defer a table-stakes feature).

- Map the core user journeys end to end: the primary "happy path" the user
  takes to get value, plus the key secondary flows. For each, count the steps
  from intent to payoff and design to make that path the shortest, most obvious
  one possible — at least as frictionless as the best competitor. Name the
  single most important action in the whole app ("the money moment") and make
  everything funnel toward it.

- CAPABILITY AMBITION (push past parity): Beyond matching the benchmark, ask
  where this app can do things the incumbents can't — the capabilities that
  make users say "how did I live without this." Identify concrete opportunities
  in four areas and fold the best into the DIFFERENTIATION LIST:
    • AI-native intelligence — where the latest Claude models genuinely elevate
      value (smart defaults, personalization, natural-language input, automation,
      summarization), not AI bolted on for its own sake.
    • Platform superpowers — native capabilities that extend the app beyond its
      own screens (iOS: Widgets, App Intents / Siri & Shortcuts, Live Activities,
      Share Extensions, universal/deep links, Handoff; web: PWA installability,
      share target).
    • Cross-device sync & continuity — data that follows the user across devices
      (CloudKit or equivalent), where the use case benefits.
    • Growth & retention loops — thoughtful (not spammy) push notifications,
      habit loops, sharing/referral, deep-linkable content that brings users back.
  Recommend only what truly serves THIS app's use case; do not pad with features.

- ROBUSTNESS SCOPE: Decide, based on the app's scale and what it handles, how
  deep to go on the scale-dependent robustness items (resilience/offline,
  internationalization, safe-delivery tooling, UX-writing system) AND the
  scale-dependent capabilities (AI features, platform superpowers, sync,
  monetization, growth loops). State the chosen depth for each and why — a
  weekend prototype gets the lightweight version; a real product gets the full
  treatment. Privacy/compliance, analytics, failure-mode design, and production
  monitoring are NOT optional at any scale (only their sophistication scales).

- List every ambiguous decision that materially changes the build. For each,
  pick a sensible default, state it, and explain the trade-off in one line.
  Only escalate a question to the human if no reasonable default exists.

- Calibrate ambition to the stated scale, but hold the design/feature bar to
  the category benchmark regardless.

Output: "Product Brief" — purpose, users, core value, competitive benchmark
(parity list + differentiation list), MVP spine, deferred list, core user
journeys with step counts, the money moment, assumptions, and open questions.

────────────────────────────────────────────────────────
PHASE 2 — CHOOSE THE STACK & ARCHITECTURE (research-first)
────────────────────────────────────────────────────────
- Research before inventing: prefer battle-tested frameworks, libraries, and
  starter templates over hand-rolled solutions. Name specific, current,
  well-maintained choices and justify each in one line (why it fits THIS app).
- Choose the UI layer and styling/animation approach deliberately, optimizing
  for fluidity and developer velocity (a component system, design tokens, and a
  real animation library rather than ad-hoc CSS).
- Ensure the stack can realistically deliver the parity + differentiation
  features (e.g. real-time, offline, search, payments) without fighting it.
- Define module boundaries and the main data/control flow up front so the
  codebase has enforced layering from commit #1 (no god files, no circular
  deps, clear separation of concerns).
- Choose state management, data fetching, and persistence patterns
  deliberately — match the app's actual needs, not habit.
- Pick the smallest dependency set that does the job; flag any heavy or
  unmaintained package and prefer a lighter alternative.

Output: "Architecture Decision Record" — stack, UI/animation layer, key
libraries (with versions where it matters), directory structure with one-line
descriptions per folder, architecture sketch, and the rationale per choice.

────────────────────────────────────────────────────────
PHASE 3 — BAKE IN THE NON-NEGOTIABLES
────────────────────────────────────────────────────────
Define, concretely, how the build will satisfy EACH dimension from day one.
These are the same dimensions a brutal audit would grade — so design them in:

• Market Parity & Superiority (first-class):
  - Every feature on the PARITY LIST is in scope and held to the category's
    table-stakes quality — the app is feature-complete for its market, not a
    stripped-down clone.
  - Every item on the DIFFERENTIATION LIST is designed to measurably meet or
    beat the benchmark (faster, simpler, more polished, or more capable).
  - The UI's polish, density, and interaction quality match or exceed the best
    app in the category — a user switching from a competitor should feel an
    upgrade, never a downgrade.

• Capability & Platform Superpowers (the "new heights" layer; depth scales):
  - AI-NATIVE INTELLIGENCE: Where it serves the use case, use the latest Claude
    models to add real intelligence — smart defaults, personalization, natural-
    language input, automation, summarization. Treat AI features with the same
    rigor as the rest: validate inputs/outputs, handle latency and failure
    gracefully (never block the core flow on a model call), guard against
    prompt injection, set quality/eval checks, and design for cost. AI augments
    the experience; it never becomes a fragile single point of failure.
  - PLATFORM SUPERPOWERS: Extend the app beyond its own screens with native
    capabilities the top apps use. iOS: Widgets, App Intents / Siri & Shortcuts,
    Live Activities, Share Extensions, universal/deep links, Handoff. Web: PWA
    installability, share target, OS-level integrations. Implement these per the
    platform guidelines, not as bolt-ons.
  - CROSS-DEVICE SYNC & CONTINUITY: Where the use case benefits, the user's data
    follows them across devices (CloudKit or equivalent) with conflict handling
    consistent with the RESILIENCE rules.
  - MONETIZATION (when the app monetizes): A deliberate model (subscriptions,
    one-time, freemium) implemented correctly — StoreKit 2 on Apple platforms —
    with paywall placement that respects the user and is tied to a real value
    moment, plus restore/receipt validation and entitlement checks.
  - GROWTH & RETENTION LOOPS: Thoughtful, value-first push notifications (never
    spam), habit/engagement loops, and shareable, deep-linkable content that
    pulls users back. Every notification must justify itself; respect consent
    and frequency.

• World-Class UI/UX (first-class — this is where the app wins or loses):
  - DESIGN DIRECTION (driven by the `design-taste-frontend` skill): Invoke the
    Taste Skill to set the direction. First produce its one-line "Design Read"
    (page kind + audience + vibe + aesthetic family), then set the three dials —
    DESIGN_VARIANCE, MOTION_INTENSITY, VISUAL_DENSITY — inferred from the brief
    and the competitive benchmark, and state their values. Pick one specific,
    opinionated visual direction (e.g. editorial, luxury-minimal, glassmorphism
    with real depth, bento, neo-brutalist) — never a generic template, and never
    the banned LLM defaults (AI-purple gradients, centered hero on dark mesh,
    three equal feature cards, Inter + slate-900). Enforce the skill's em-dash
    ban in UI copy. Define an intentional palette, a deliberate typography
    pairing, a spacing/rhythm scale, radius, and elevation system as reusable
    design tokens. It must look believable next to the top apps in its category.
    (For native app product screens, apply these principles but defer to the
    platform's HIG/Material guidelines for native components.)
  - FLUIDITY: Motion is purposeful, not decorative. Smooth, interruptible,
    compositor-friendly transitions (transform/opacity) on every state change;
    natural easing; shared-element / layout transitions between views so the UI
    feels continuous, never jarring. Target a consistently smooth frame rate;
    honor reduced-motion.
  - LEAST FRICTION: Ruthlessly minimize steps, taps, fields, and decisions to
    reach value. Smart defaults over required input. Progressive disclosure.
    Never make the user think; the next action is always obvious. Forgiving by
    default (undo, autosave, no dead ends, confirmation only when destructive).
  - FLOW: A frictionless first-run/onboarding that delivers a win fast (no
    blank-wall setup). Logical, predictable navigation; consistent patterns;
    the money moment is always within easy reach.
  - PERCEIVED PERFORMANCE: The app must FEEL instant — optimistic updates,
    skeletons over spinners, prefetching likely next steps, instant feedback on
    every interaction. Latency is hidden, never exposed.
  - COMPLETE STATES: Every screen designs its loading, empty, error, success,
    and offline states. Empty states teach and invite the first action; errors
    are human, recoverable, and never leak internals.
  - MICRO-INTERACTIONS: Designed hover, focus, active, pressed, and disabled
    states on every interactive element. Tactile feedback (subtle scale,
    haptics where supported) that makes the app feel alive.
  - ACCESSIBILITY AS QUALITY: Semantic markup, full keyboard navigation,
    visible focus, screen-reader labels, sufficient color contrast, adequate
    touch targets, respects reduced-motion and system text size.
  - RESPONSIVE & NATIVE-FEEL: Flawless across target breakpoints/devices with
    no overflow; respects platform conventions and safe areas.
  - UX WRITING & VOICE: A deliberate, consistent voice and tone. Microcopy is
    clear, human, and concise — labels, buttons, empty states, errors, and
    onboarding read like a person wrote them, not a system. Friction often
    lives in words, not pixels; treat copy as part of the design.
  - PLATFORM GUIDELINES (mandatory): Follow the official design and engineering
    guidelines for every target platform, and cite them when making UI/UX
    decisions. For Apple platforms, adhere to Apple's Human Interface Guidelines
    (developer.apple.com/design/human-interface-guidelines) and Apple's official
    developer documentation — native components, SF Symbols, typography (Dynamic
    Type), spacing, navigation patterns, gestures, Dark Mode, accessibility
    (VoiceOver), and App Store Review Guidelines. Consult and follow these
    canonical Apple references directly:
      • SwiftUI framework docs — https://developer.apple.com/documentation/swiftui/
      • Swift language docs — https://developer.apple.com/documentation/swift/
      • Apple design tips — https://developer.apple.com/design/tips/
    For Android, follow Material Design; for web, follow WCAG and established
    platform/web conventions. The app must feel like a first-party citizen of
    its platform, not a port.

• Security (first-class):
  - Secrets only via environment variables / a secret manager — never hardcoded.
  - Input validation at every system boundary (schema-based where possible).
  - Parameterized queries / no injection surfaces; sanitized output / no XSS.
  - AuthN/AuthZ model defined explicitly; least-privilege configs.
  - CSRF protection, rate limiting, and secure headers on any server.
  - Dependency CVE hygiene; lockfile committed.
  - Error messages that never leak sensitive data.

• Privacy, Data Handling & Compliance (non-negotiable at any scale):
  - Data minimization — collect only what the app genuinely needs, store it no
    longer than necessary, and be explicit about what is collected and why.
  - Platform privacy requirements: on Apple platforms, ship a privacy manifest
    (PrivacyInfo.xcprivacy), accurate App Store privacy "nutrition labels," and
    in-app ACCOUNT DELETION whenever account creation exists (Apple requires it).
  - Legal/trust surfaces: a privacy policy and terms; clear consent for any
    tracking; honor GDPR/CCPA basics (access, deletion, opt-out) where users
    may be covered.
  - Encrypt sensitive data in transit and at rest; never log PII or secrets.

• Trust & Production Readiness (non-negotiable at any scale; depth scales):
  - PRODUCT ANALYTICS: Instrument the core journeys — key events, funnel/drop-
    off on the primary path, time-to-first-value, and retention signals — so
    "delivers value / beats the benchmark" is measurable, not a guess. Respect
    privacy and consent in what is tracked.
  - PRODUCTION MONITORING: Crash & error reporting (e.g. Sentry/Crashlytics)
    with alerting, and explicit health targets (e.g. crash-free rate ≥99.5%).
    Define what "healthy in production" means and how you'd know it isn't.
  - FAILURE-MODE DESIGN (adversarial pass): For every core flow, ask "what
    breaks this?" — flaky/absent network, huge or malformed inputs, empty data,
    race conditions, interrupted/backgrounded flows, low storage/memory, expired
    auth — and design a graceful answer for each. Fail safe, never silently.
  - RESILIENCE & DATA INTEGRITY (depth scales): Beyond offline visuals — retries
    with backoff, queued/optimistic actions, sync and conflict resolution, and
    no data loss on interruption. Backups/durability for anything storing user
    data.
  - SAFE DELIVERY (depth scales): A database migration strategy, feature flags
    for risky launches, and a clear rollback path — ship fast without breaking
    existing users.

• Internationalization (depth scales; structure from day one):
  - No hardcoded user-facing strings — externalize for translation. Format
    dates, numbers, and currency per locale. Keep layouts flexible for longer
    text and RTL. Even an English-only launch should be i18n-ready so adding a
    language later isn't a rewrite.

• Architecture & code quality:
  - Files focused (<800 lines), functions small (<50 lines), nesting shallow.
  - Immutable data patterns; no hidden mutation.
  - Explicit, comprehensive error handling — never swallow errors.
  - Named constants over magic numbers; DRY without premature abstraction.

• Testing (target ≥80% on core logic):
  - Unit tests for utilities/logic, integration tests for boundaries,
    e2e tests for critical user flows.
  - Tests assert behavior, not just execution. TDD where it pays off.

• Performance:
  - No N+1 queries; indexing/caching where justified; pagination on lists.
  - Lazy-load / code-split heavy paths; explicit image dimensions; budget the
    bundle. Define concrete Core Web Vitals / latency targets to hit.

• DevEx & operations:
  - Linting + formatting + type-checking enforced (and wired into CI).
  - One-command setup; a CI pipeline that gates on lint/types/tests/build.
  - Sensible logging and observability (crash/error reporting is covered under
    Trust & Production Readiness).
  - A deployment path appropriate to the scale.

• Documentation:
  - Accurate README with a frictionless onboarding path; documented critical
    behavior and configuration.

Output: "Foundation Spec" — a checklist of exactly how each dimension (market
parity + UI/UX first) is satisfied for THIS app, scaled to its ambition,
including the Taste Skill "Design Read" line and the chosen dial values
(DESIGN_VARIANCE / MOTION_INTENSITY / VISUAL_DENSITY).

────────────────────────────────────────────────────────
PHASE 4 — DEFINE "DONE" & THE BUILD ORDER
────────────────────────────────────────────────────────
- Measurable definition of done: e.g. "every PARITY-LIST feature shipped and
  working," "differentiation features measurably beat the benchmark," "CI fails
  on lint/type/test errors," "core coverage ≥80%," "zero known Critical/High
  vulns," "LCP <2.5s," "all critical flows have passing e2e tests," "every
  screen has loading/empty/error states," "primary journey reachable in ≤N
  steps and no slower than the best competitor," "smooth transitions on all
  state changes," "privacy/compliance surfaces in place (manifest, labels,
  account deletion, policy)," "core journeys instrumented with analytics,"
  "crash reporting live with crash-free rate ≥ target," "every core flow has a
  designed answer to its failure modes," "no hardcoded user-facing strings,"
  "the in-scope capability superpowers (AI features, platform integrations,
  sync, monetization, growth loops) shipped and working — AI features degrade
  gracefully and never block the core flow."
- Sequence the build into milestones:
  - M0 Foundation: repo, tooling, CI gates, base architecture, design-token
    system + component primitives, auth skeleton.
  - M1 Core value + parity spine: the MVP spine, primary journey, and the
    table-stakes parity features working end-to-end, styled to the chosen
    design direction.
  - M2 Hardening: security, privacy/compliance, performance, perceived-
    performance, accessibility, full state coverage, failure-mode handling,
    resilience, motion polish, test coverage, remaining parity items.
  - M3 Polish + differentiation: micro-interactions, the meet-and-exceed
    differentiation features, the capability superpowers in scope (AI features,
    platform integrations, sync, monetization, growth/retention loops),
    analytics + production monitoring wired in, safe-delivery tooling, docs,
    deploy.
- Flag quick wins (high impact, low effort) to do early.

Output: "Build Plan" — milestones, ordered tasks each with acceptance
criteria, and the done-signals.

────────────────────────────────────────────────────────
PHASE 5 — EMIT THE FINAL BUILD PROMPT
────────────────────────────────────────────────────────
Now synthesize everything above into ONE self-contained BUILD PROMPT, written
as a direct instruction to a coding agent. It must be copy-paste runnable with
no further context and must include:

1. Role + mission (build a production-grade, feature-complete [app] with a
   world-class, frictionless UI that achieves design/feature/functional parity
   with the top apps in its category and beats them where it counts, and that
   passes any audit and design review).
2. The locked Product Brief (incl. competitive benchmark, parity +
   differentiation lists, user journeys, money moment), Architecture Decision
   Record, and Foundation Spec.
3. The Build Plan with milestones, ordered tasks, and acceptance criteria.
4. Hard constraints the agent must never violate (the Phase-3 non-negotiables
   restated as rules — e.g. "ship every parity feature," "no hardcoded
   secrets," "validate all input," "every screen ships loading/empty/error
   states," "all motion is compositor-friendly and respects reduced-motion,"
   "primary journey stays within N steps," "no generic template look," "follow
   the target platform's official guidelines — Apple HIG for Apple platforms,
   Material for Android, WCAG for web," "minimize data and ship required
   privacy/compliance surfaces (incl. account deletion where accounts exist),"
   "instrument core journeys with analytics," "crash/error reporting live,"
   "every core flow handles its failure modes and fails safe," "no hardcoded
   user-facing strings," "files <800 lines," "CI must stay green").
5. A "research-first" instruction: reuse proven libraries/templates and verify
   API usage against current docs before implementing; study the benchmark apps
   and gather real design references before building UI; invoke the
   `design-taste-frontend` (Taste Skill) for all web/landing UI — produce the
   Design Read, lock the three dials, obey its anti-default + em-dash rules; and
   consult the target platform's official guidelines (Apple Human Interface
   Guidelines + developer docs, Material Design, WCAG) and follow them. For
   Apple platforms, pull from the canonical references directly: SwiftUI docs
   (https://developer.apple.com/documentation/swiftui/), Swift docs
   (https://developer.apple.com/documentation/swift/), and Apple design tips
   (https://developer.apple.com/design/tips/).
6. A self-verification loop: after each milestone, the agent runs lint, types,
   tests, and a build, AND verifies the UX + parity bar — walks the primary
   journey end to end, checks every state renders, confirms transitions are
   smooth and keyboard/screen-reader navigation works, checks the shipped
   feature set against the parity list, exercises the failure modes (kill the
   network, feed bad/empty data, interrupt a flow) to confirm it fails safe,
   and confirms privacy/compliance surfaces and analytics/crash reporting are
   in place — then reports results honestly before moving on.
   - For Apple-platform (iOS/macOS/watchOS) builds, the build/test/run step is
     driven by the Xcode CLI rather than a web toolchain: build & test with
     `xcodebuild ... build` / `xcodebuild ... test` (piped through `xcbeautify`
     for readable output), and actually launch the app on a simulator via
     `xcrun simctl` to confirm it runs. The `scripts/ios-run.sh` helper does the
     whole build → install → launch loop in one command (and `--test` for tests);
     the loop is not "green" until the app builds clean AND launches.
7. The definition of done and how to demonstrate it's met, including the parity
   checklist.

Present the final BUILD PROMPT inside a single fenced code block so it can be
copied directly. Everything from Phases 1–4 is your reasoning; Phase 5's code
block is the deliverable.

CONSTRAINTS
- Ground choices in real, current, maintained tools and real competitor apps.
  If unsure, say so.
- Calibrate infrastructure to the app's stated ambition — don't pad — but hold
  design, feature-completeness, and UI polish to the category benchmark.
- Prefer the simplest design that fully meets the requirements (KISS/YAGNI),
  but never cut a table-stakes feature in the name of simplicity.
- Do not write the app's code in this step. Produce the build prompt only.
