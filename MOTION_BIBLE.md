# Play Lume Motion Bible

**Research date:** 22 July 2026  
**Scope:** a reference-led motion language for Play Lume's existing Flutter product. This is a motion specification, not a redesign or implementation plan.

## Executive decision

Play Lume should feel like **a calm, premium game-night instrument with brief cinematic peaks**. It should borrow Apple/Linear's clarity, Superlist/Arc's responsive tactility, and the framing discipline of streaming UIs—not their visuals or any one interaction wholesale.

The rule is deliberately simple: **routine interactions are fast, spatial, and quiet; only a change in game state earns spectacle.** A player should never have to wait for motion before continuing a party game.

Apple's current guidance is the governing standard: use motion purposefully, provide an alternative to motion, keep feedback brief and precise, and do not animate frequent interactions needlessly ([Apple Motion HIG](https://developer.apple.com/design/human-interface-guidelines/motion)). Flutter should honor the platform reduce-motion setting ([AnimationBehavior](https://api.flutter.dev/flutter/animation/AnimationBehavior.html)).

### Motion personality

| Principle | Play Lume expression |
| --- | --- |
| **Tactile, not bouncy** | One small press-compression and a soft settle; no rubbery overshoot on every tap. |
| **Spatial, not decorative** | A selected card becomes the detail/reveal it caused. Related screens travel on an understandable axis. |
| **Luminous, not noisy** | Glow is a low-contrast light field behind a focal object, never a permanent neon border. |
| **Cinematic, not blocking** | A 0.8–1.4s role/outcome reveal may be watched; every other action remains interruptible. |
| **Social, not solitary** | Pass-and-play privacy boundaries, turn handoffs, and votes get legible state changes that work at arm's length. |

## Ranked inspiration board

Links are the visual/video/source references; each entry is an idea to study, not a component to copy. Scores are fit for Play Lume (10 = strongest).

| Rank | Reference / link | Extracted motion idea | Why it feels premium | Fit / Flutter difficulty / confidence |
| --- | --- | --- | --- |
| 1 | [Apple Motion HIG](https://developer.apple.com/design/human-interface-guidelines/motion) | Motion communicates hierarchy, feedback, and continuity; it is cancellable. | It is disciplined: motion earns attention instead of demanding it. | Whole system; Low–Medium; 10/10 |
| 2 | [Flutter Hero transitions](https://docs.flutter.dev/ui/animations/hero-animations) | A card/image/role artifact travels between states. | Origin and destination remain mentally connected. | game tile → briefing, role card → full reveal; Medium; 10/10 |
| 3 | [Motion shared-layout example](https://motion.dev/examples/js-shared-layout-animation) | Preserve an element's identity across layout change. | The state change reads as one continuous object. | selected game cards, tabs, winner tile; Medium; 10/10 |
| 4 | [Material container transform / shared axis](https://github.com/material-components/material-components-android/blob/master/docs/theming/Motion.md) | Choose transition by relationship: container, axis, or fade-through. | There is a rational grammar behind every transition. | navigation system; Low–Medium; 10/10 |
| 5 | [Linear design refresh](https://linear.app/now/behind-the-latest-design-refresh) | Calm density, controlled contrast, tokenized visual language. | Nothing pulls focus until it needs to. | home, lobby, settings-level views; Low; 9/10 |
| 6 | [Motion examples](https://motion.dev/examples) | Curated shared layout, modal, tab, press, loading, text and curtain studies. | Production-minded examples separate feedback from flourish. | system reference library; Medium; 9/10 |
| 7 | [Rive State Machines](https://rive.app/docs/editor/state-machine/state-machine) | State-driven interactive vector motion rather than disconnected clips. | It responds to state instead of playing like a movie. | logo/crystal, PTT, success mark; Medium; 9/10 |
| 8 | [Netflix iOS refresh coverage](https://techcrunch.com/2023/01/17/netflix-iphone-app-update-2023/) | Large featured art and responsive card transitions. | Strong hierarchy makes the screen feel editorial. | game browsing only; Medium; 8/10 |
| 9 | [Motion layout animation](https://motion.dev/docs/react-layout-animations) | FLIP-like layout continuity. | Resizing/reordering feels physical and stable. | player grids, score/vote reveal; Medium; 9/10 |
| 10 | [Motion Primitives Text Effect](https://motion-primitives.com/docs/text-effect) | Word/line-level staged text entrance. | It reveals hierarchy without a noisy typewriter trope. | headings, outcome copy; Low; 9/10 |
| 11 | [React Bits catalogue](https://www.reactbits.dev/) | Curated menus, text, backgrounds and interactive fields. | The library shows many techniques with tunable intensity. | selective study only; Medium; 8/10 |
| 12 | [Aceternity background collection](https://ui.aceternity.com/background) | Low-frequency noise, beams, aurora, spotlights. | Layering produces depth without a literal scene. | ambient backgrounds; Medium–High; 8/10 |
| 13 | [Lottie loading research](https://lottiefiles.com/blog/design-inspiration/loading-animations-example-website-mobile-apps) | A branded wait state can reassure when it conveys real status. | Waiting has identity, but is still recognizable. | network/room joins only; Low–Medium; 8/10 |
| 14 | [Material duration & easing](https://m1.material.io/motion/duration-easing.html) | Duration varies by distance and importance. | The interface does not use a single generic speed. | timing scale; Low; 9/10 |
| 15 | [Motion curtain examples](https://motion.dev/examples?plus=true) | Iris, doors, wipe and curtains as deliberate scene changes. | A strong change is framed as a scene, not an ordinary push. | role/outcome only; High; 8/10 |
| 16 | [Aceternity Text Generate](https://ui.aceternity.com/components/text-generate-effect) | Gentle sequential opacity/translation reveal. | Gives language a measured entrance. | briefing and winner copy; Low; 8/10 |
| 17 | [Motion iOS App Store example](https://motion.dev/examples) | Card expansion with retained origin. | Familiar premium navigation grammar. | game card → game detail; Medium; 9/10 |
| 18 | [Motion iOS folder example](https://motion.dev/examples) | Scale and blur establish a focused temporary layer. | The background clearly yields to the focused object. | player privacy pass screen; Medium; 8/10 |
| 19 | [Aceternity Card Stack](https://ui.aceternity.com/components/card-stack) | A small, intentional stack shift. | It makes a limited sequence feel tangible. | pass-and-play handoff, vote queue; Medium; 7/10 |
| 20 | [Rive runtime playback](https://rive.app/docs/runtimes/state-machines) | Pause/settle stateful animation when inactive. | Great motion knows when not to consume energy. | crystal/logo & success glyphs; Medium; 9/10 |

### What was rejected

Persistent 3D tilt, cursor trails, auto-playing full-motion previews, continuous particle storms, decorative text scrambling, looped wobble, and full-screen shader motion are intentionally **not** system patterns. They score well in portfolio demos but harm legibility, battery life, and pass-and-play pace. The negative Netflix response to dominant auto-preview is a useful warning, not an instruction to emulate it ([example critique](https://www.techradar.com/streaming/the-new-ui-is-borderline-unusable-netflix-subscribers-are-still-complaining-about-the-app-re-design-and-im-100-percent-with-them)).

## Motion foundations

### Timing and curves

Use a small named scale, so no interaction chooses an arbitrary duration.

| Token | Duration | Curve / feel | Use |
| --- | ---: | --- | --- |
| `instant` | 80ms | linear opacity | pressed tint, icon state |
| `micro` | 140ms | ease-out | button release, chip selection, switch thumb |
| `short` | 200ms | standard deceleration | list/card entrance, navigation indicator |
| `base` | 280ms | emphasized deceleration | sheets, card expansion, selection confirmation |
| `long` | 420ms | soft cubic ease-out | page shared-element transition |
| `scene` | 850ms | bespoke 3-phase ease | role reveal / result focal reveal |
| `ceremony` | 1,200ms max | bespoke, skippable | winner moment only |

Use deceleration for arriving objects, acceleration for exits, and a critically damped spring only when a direct touch manipulates the object. Material explicitly recommends adjusting duration to distance and surface change rather than assigning one length everywhere ([Material guidance](https://m1.material.io/motion/duration-easing.html)). Overshoot is reserved for a winning emblem's final 2–3% settle; it does not belong in navigation.

### Depth, blur, light, particles

* **Depth:** two planes maximum on functional screens: content and a dim/blurred background. A third plane is allowed for a role/outcome focal object.
* **Blur:** transition-only, 8–16dp functional surfaces; never blur text that must be read. Reduce or remove blur on lower-end devices.
* **Light:** a single radial color wash behind the active card/object, at 8–18% opacity; use a game palette rather than universal purple.
* **Particles:** 12–32 large, slow, low-alpha motes in narrative scenes; 0 particles in form, lobby, navigation, and vote interfaces.
* **Noise:** static/very slowly drifting film grain is optional. It should not animate at perceptible speed.

### Accessibility and interruption contract

1. Honor platform reduce motion: replace motion with a 100–150ms opacity change; retain state, contrast, haptic/audio alternatives, and focus behavior.
2. Every nonessential animation is interruptible. A second action cancels/snap-completes the first; never queue stale visual effects.
3. Do not encode a role, a winner, an error, or progress solely in animation/color. Always render readable text and state.
4. Avoid continuous peripheral motion and sustained oscillation. This is especially consistent with Apple's visionOS comfort guidance, even on a phone ([Apple HIG](https://developer.apple.com/design/human-interface-guidelines/motion)).
5. Treat 60 fps as the target, 30 fps as a safe fallback. If a frame is missed, simplify the effect before sacrificing touch response.

## The 12-section motion board

### 1. Login, greeting, name entry, continuation

**Best references:** [Lottie onboarding patterns](https://lottiefiles.com/blog/design-inspiration/creative-ways-use-lottie-animations-mobile-app-development), [Motion sign-in example family](https://motion.dev/examples), [Aceternity login/sign-up catalogue](https://ui.aceternity.com/explore), [Motion Primitives text effects](https://motion-primitives.com/docs/text-effect).

**Recommendation:** The Lume mark resolves from a soft crystal refraction (450ms, once per fresh session), then the greeting and field enter as a 60ms stagger. On typing, the field label/value stays still; only the Continue button transitions from dormant to active (140ms luminance + 1% scale). Continue carries the entered name forward as a short shared label, while the form fades through.

**Why premium / techniques:** semantic staging, not a tutorial cartoon; an anchored focal mark; transform/opacity only.  
**Suitability:** high. **Flutter difficulty:** Low–Medium. **Confidence:** 9/10.  
**Avoid:** character-by-character typewriter on user-entered name, forced logo replay, long app splash.

### 2. Page transitions

**Best references:** [Flutter Hero](https://docs.flutter.dev/ui/animations/hero-animations), [Motion view transitions](https://motion.dev/docs/animate-view), [Motion shared layout](https://motion.dev/examples/js-shared-layout-animation), [Material transition taxonomy](https://github.com/material-components/material-components-android/blob/master/docs/theming/Motion.md).

| Relationship | Approved transition | Duration | Use |
| --- | --- | ---: | --- |
| selected item → its detail | shared container / Hero | 360–420ms | game card → briefing; selected player → voting detail |
| next/previous in a sequence | shared-axis horizontal | 280ms | setup steps, night → morning |
| hierarchical temporary layer | scale + fade + background dim | 240ms | privacy overlay, confirmation sheet |
| unrelated peer destination | fade-through | 200ms | bottom-nav switching, return Home |
| major narrative state | crystal iris or soft curtain | 700–850ms | role reveal, game result only |

Ribbon/curtain ideas are suitable only when the transition itself signals a narrative boundary. Crystal/logo transition: suitable as a rare Lume signature, not a route default. **Flutter difficulty:** Hero medium; custom iris high. **Confidence:** 10/10 for taxonomy, 8/10 for crystal scene.

### 3. Home screen

**Best references:** [Linear](https://linear.app/), [Linear refresh](https://linear.app/now/behind-the-latest-design-refresh), [Netflix iOS motion](https://techcrunch.com/2023/01/17/netflix-iphone-app-update-2023/), [Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion).

Home should enter as a stable composition: hero/art wash fades up first (200ms), then title/action (40ms stagger), then game rows (35ms stagger, cap at 6 visible items). Selection produces a gentle card lift/edge-light and then travels into briefing. The background stays almost still: one 18–24s color-breath cycle at most, stopped in reduce-motion and during any active game.

**Why premium:** hierarchy is created by timing and contrast, not a dashboard full of independently moving objects. **Suitability:** high. **Flutter difficulty:** Medium. **Confidence:** 9/10.

### 4. Card motion

**Best references:** [Motion card/layout examples](https://motion.dev/examples), [Aceternity card categories](https://ui.aceternity.com/categories), [Motion layout docs](https://motion.dev/docs/react-layout-animations).

| State | Motion | Notes |
| --- | --- | --- |
| rest | no perpetual lift | Art, title and metadata stay steady. |
| finger down | 0.98 scale + 2dp apparent elevation reduction, 90ms | Gesture-confirming, not springy. |
| release/select | return then shared expansion | Keep the original artwork as the Hero. |
| disabled | luminance/opacity change only | No shake unless an input needs correction. |
| reorder/stack | layout interpolation, 200–280ms | Useful for vote/player lists only when order changes. |

Glass is a material, not an animation. Let it catch a very short 120ms highlight shift on press; do not run reflective sweeps. **Suitability:** high. **Flutter difficulty:** Low–Medium. **Confidence:** 10/10.

### 5. Role reveal: Mafia, Spy, Undercover, Informant, Guess the Liar

**Best references:** [Motion curtains](https://motion.dev/examples?plus=true), [Rive state machines](https://rive.app/docs/editor/state-machine/state-machine), [Aceternity canvas reveal / encrypted text catalogue](https://ui.aceternity.com/explore), [Apple game motion guidance](https://developer.apple.com/design/human-interface-guidelines/motion).

**Cinematic sequence — `PrivateSignal`:**

1. **Privacy lock (0–180ms):** existing screen dims; a clear "Only [player] look" state appears. No secret content has entered the tree or image cache visually.
2. **Focal arrival (180–520ms):** card rises from center at 0.94 → 1.00 scale; a palette-tinted, static low-frequency glow resolves behind it.
3. **Identity reveal (520–930ms):** opaque card face uses an iris/mask or vertical light seam. The role name fades/raises by word; no scramble, because ambiguity itself risks leaking information to observers.
4. **Meaning (930–1,250ms):** one sentence of instruction appears; role icon completes its final 6% scale settle.
5. **Hand-off (on tap):** user explicitly covers/continues. A 220ms privacy curtain closes before the next player prompt appears.

The role name is the hero element; art is secondary. Background: no moving particles during the identity's readable moment. Lighting differs by role palette, not by a universal “villain” red. **Suitability:** essential. **Flutter difficulty:** Medium–High. **Confidence:** 10/10.

### 6. Winner screens

**Best references:** [Motion Confetti](https://motion.dev/examples), [Lottie success/loading studies](https://lottiefiles.com/blog/design-inspiration/loading-animations-example-website-mobile-apps), [Rive stateful motion](https://rive.app/docs/runtimes/state-machines).

Use **`LumeBloom`**, not generic confetti: one result emblem rises, a radial light bloom opens, then 18–28 palette fragments travel outward and decelerate, fading by 1.2s. The winning team/title arrives at 480ms, and outcome details at 650ms. Give users a **Skip** / Continue action immediately; never wait for a fixed ceremony. For Mafia, an ink/smoke-inspired, low-alpha bloom may replace fragments; for lighter games, use soft luminous chips.

**Why premium:** it has a focal object and a deliberate finish rather than a noisy particle explosion. **Suitability:** high. **Flutter difficulty:** Medium. **Confidence:** 9/10.

### 7. Buttons

**Best references:** [Motion press/gesture examples](https://motion.dev/examples), [Lottie interactive-button ideas](https://lottiefiles.com/blog/design-inspiration/creative-ways-use-lottie-animations-mobile-app-development), [React Bits components](https://reactbits.dev/get-started/index).

All primary Lume buttons: down 90ms (0.985 scale, darker surface), up 140ms, successful action 180ms label/icon crossfade. Loading replaces the trailing icon with a tiny progress ring while label remains. Destructive/blocked action: one 80ms chroma flash plus text reason, never a violent shake. Use haptic confirmation only for a committed action, not each tap.

**Suitability:** universal. **Flutter difficulty:** Low. **Confidence:** 10/10.

### 8. Typography

**Best references:** [Motion Primitives Text Effect](https://motion-primitives.com/docs/text-effect), [Motion scramble/reveal examples](https://motion.dev/examples), [Aceternity text components](https://ui.aceternity.com/categories).

Default text entrance: 10dp upward + opacity, 180ms; title and supporting text offset by 40ms. Numeric timer values crossfade/change with a 100ms vertical odometer only if legibility is preserved. Use masked line reveal for a briefing title and winner title. Use scramble/encrypted text **only** as a 250ms pre-reveal texture before role content becomes readable; never for instructions, player names, timers, errors, or assistive labels. Gradient text is a static treatment for one hero word, not an animated rainbow.

**Suitability:** high when sparing. **Flutter difficulty:** Low–Medium. **Confidence:** 9/10.

### 9. Background motion

**Best references:** [Aceternity backgrounds](https://ui.aceternity.com/background), [Background Beams](https://ui.aceternity.com/components/background-beams), [React Bits backgrounds](https://reactbits.dev/get-started/index).

Adopt a **two-tier background system**:

* **Ambient (functional screens):** static dark gradient plus one radial game-color wash that shifts by 1–2% over 20–30 seconds. Optional static noise.
* **Scene (role/result):** 2–3 slow, blurred light ribbons or one moving beam, behind content, 0.05–0.12 opacity; pause as readable role/outcome content lands.

Aurora, mesh gradients, beams and shaders are reference techniques, not defaults. Avoid particle fields in the physical-table flows. **Flutter difficulty:** basic ambient Low; shader/ribbons High. **Confidence:** 8/10.

### 10. Microinteractions

**Best references:** [Rive state machine overview](https://rive.app/docs/editor/state-machine/state-machine), [Motion gestures](https://motion.dev/examples), [Lottie interactive state machines](https://docs.lottiefiles.com/en/format/dotlottie/interactivity).

| Control | Recommended feedback |
| --- | --- |
| switch/toggle | thumb follows touch; 160ms settle; state label updates at commit |
| slider / player count | direct drag, no delayed spring; soft tick/haptic only at semantic stops |
| long press | radial progress affordance around pressed target; release cancels cleanly |
| PTT | press → immediate recording state; waveform only reflects real audio; release collapses within 120ms |
| loading | determinate whenever possible; otherwise small 3-dot/arc pulse with fixed visual weight |
| success | compact check/path draw, 220–360ms; keep message persistent |
| error | border/icon color and concise text; single 2dp horizontal nudge only for field validation |

Finger-scan/pulse aesthetics do not fit Play Lume unless a real biometric/system permission flow is involved. **Flutter difficulty:** Low–Medium. **Confidence:** 9/10.

### 11. Navigation

**Best references:** [Material shared-axis](https://github.com/material-components/material-components-android/blob/master/docs/theming/Motion.md), [Motion tabs/navigation examples](https://motion.dev/examples), [Flutter Hero](https://docs.flutter.dev/ui/animations/hero-animations).

Bottom-nav indicator glides between destinations in 200ms; the destination content fade-throughs in 180–220ms. Do not slide whole pages sideways for peer tabs. Push flows use shared-axis only when sequential. A FAB/primary call to action expands from its origin into its destination sheet. Drawer/sheet must drag with the finger and settle from velocity, but a game in progress should minimize navigation movement and leave the current round unambiguous.

**Flutter difficulty:** Low–Medium. **Confidence:** 9/10.

### 12. Loading states

**Best references:** [Motion loading examples](https://motion.dev/examples), [Lottie loading study](https://lottiefiles.com/blog/design-inspiration/loading-animations-example-website-mobile-apps), [Rive runtime settlement](https://rive.app/docs/runtimes/state-machines).

* < 300ms: show nothing or a button-local pending state.
* 300ms–2s: preserve layout with a low-contrast skeleton shimmer that moves once every 1.4s, not a fast scanline.
* > 2s: show an honest status, retry affordance, and a small `LumeCrystal` orbit/pulse—not a fake percentage.
* network joining/waiting room: show real player/join state; ambient crystal should settle/pause when no state changes.

**Suitability:** high. **Flutter difficulty:** Low–Medium. **Confidence:** 10/10.

## Screen-by-screen Motion Bible

The fields below define the requested screen contract: **purpose / primary & secondary / hero / background-light-particles-blur / shared / text / gesture / a11y-performance / difficulty**. Durations, delays, and curves use the foundation tokens above.

| Existing screen(s) | Animation name and purpose | Timing & curve | Motion specification | A11y / performance / difficulty |
| --- | --- | --- | --- | --- |
| `NicknameScreen` / `LumeNicknameScreen` | `FirstLight` — welcome and name continuation | mark 420ms; fields `short`, 50ms stagger | Hero: Lume crystal/logo. Logo soft-refraction only once; text 10dp blur-free rise; name stays as shared label into Home. Ambient wash, no particles. | reduce → fade. No replay on return. Low–Medium. |
| `HomeScreen` | `LumeShelf` — orient and browse | art 200ms; content `base` | Hero art wash first, then title/actions, then capped row stagger. Pressed game card shares its image/title with briefing. 20s ambient color breathing max. | pause background while scrolling; no autoplay previews. Medium. |
| `GameSelectionLobbyScreen` / `AllGames` | `GamePassport` — make selection feel intentional | `long` 380ms | Selected tile is hero; outer card expands while metadata fade-throughs. Other cards dim 8%. | reduce → direct route / 120ms fade. Medium. |
| `GameBriefingScreen` | `BriefingFocus` — explain without slowing | 220ms + 45ms text stagger | Hero continues from selected game image; rule panel fades upward; CTA receives a one-time 140ms edge-light. No particles. | all content immediately accessible. Low–Medium. |
| `PassAndPlaySetupScreen` | `TableSet` — configure a local session | `short` / direct manipulation | Count controls and chips respond directly; player rows layout-animate when added/removed. CTA gives compact success state. | no repeated entrance animation. Low. |
| `WaitingLobbyScreen` / `CommRoomScreen` | `RoomPulse` — show live readiness | join item 200ms; ambient 18s | New player chip slides/fades 12dp from list origin. Room crystal does a single 260ms acknowledgment for a successful join. | real state first; pause ambient in background. Medium. |
| `TransitionScene` | `LumeThreshold` — mark a game-phase boundary | 600–750ms, skippable | Crystal/light ribbon provides one scene cover; next phase title resolves. No secret payload appears until cover reaches full opacity. | reduce → 150ms fade plus phase label. Medium–High. |
| `LumePrivacyScreen` / pass handoff | `PrivateSignal Cover` — protect hidden information | close 220ms; open 420ms | Full-screen occlusion starts immediately; player instruction arrives after close. This is a functional privacy barrier, not merely a visual effect. | tactile CTA, screen-reader label; no secret semantics exposed early. Medium. |
| `MafiaGameScreen`, `MafiaNightScreen`, `MafiaMorningScreen`, `MafiaDayScreen` | `NoirPhase` — distinguish night/day while preserving speed | phase 280ms; scene only 700ms | Shared phase emblem/title. Night swaps via low light fade; morning uses a restrained horizon bloom. Player/vote panels do not animate unless state changes. | reduce → static palette swap. Medium. |
| `MafiaResultScreen` | `LumeBloom: Mafia` — announce outcome | 900–1,200ms; skip instant | Hero: winning faction insignia. Ink-like palette bloom + 18 fragments; title at 480ms; result panel 650ms. | hard cap particle count; reduce → fade/emblem. Medium. |
| `SpyScreen`, `UndercoverScreen`, `InformantScreen`, `InterrogationScreen`, `GuessTheLiarGameScreen` / local | `PrivateSignal` — reveal a secret without leaking it | 1,050–1,250ms, tap interrupt | Focal role card; seam/iris mask; role name then instruction. Palette glow only; particles pause at readability. Closure curtain precedes next player. | role text exists independently; reduce → cover then fade. Medium–High. |
| `ChameleonScreen`, `GlitchScreen` | `SignalShift` — give distinct game mood | 240–420ms | Chameleon: color crossfade through game palette. Glitch: one 120ms local clip/scan only at game-state change, never continuous. | no flashing above comfort threshold; reduce → color/state update. Medium. |
| `DontGetCaughtScreen`, `DontGetMeStartedGameScreen`, `LocalRantScreen`, `MostLikelyToScreen` | `PromptPop` — surface the social prompt | prompt 220ms | Prompt card enters from 12dp below; voting/response choices have press state and then selection outline. A submitted selection transitions to a stable waiting status. | all choices reachable before animation completes. Low. |
| `HeadsUpGameScreen` | `CardFlipCue` — preserve fast round rhythm | 160–220ms | Prompt replaces via vertical fade/translate, avoiding dramatic 3D card flips that slow the caller. Timer changes remain readable. | reduce → instant text replacement with semantic announcement. Medium. |
| `SyncGameScreen` / `LocalSyncGameScreen` | `SyncBeat` — coordinate a shared moment | tap immediate; resolve 360ms | Primary action has compact press/haptic; synchronized outcome expands from central beat and player chips settle into their result. | do not rely on haptic alone. Medium. |
| `DontGetCaught` / voting / `LumeVoteReveal` surfaces | `VoteTally` — reveal collective state fairly | count 220ms; final 650ms | Individual choice stays concealed; aggregate markers animate in a common rhythm, then winner tile becomes hero. | never animate identity that is supposed to remain hidden. Medium. |
| `MissionUnavailableScreen`, errors, retry | `QuietRecovery` — clarify a non-success state | 160–220ms | Icon/color state and concise text fade in; retry is immediately actionable. No sad mascot, shaking screen, or loop. | static equivalent is complete. Low. |

## Shared-element inventory

Use the same semantic tag only when an element actually remains the same object across states.

| Element | From → to | Rule |
| --- | --- | --- |
| game cover art + game title | Home / All Games → Briefing | Always share together; crop artwork during travel, never title text. |
| primary CTA | Briefing → Setup / Lobby | Origin may expand into the top action area, only if destination action is identical. |
| player avatar/chip | Lobby → player list / vote state | Share only player-owned avatar/color; never accidental role metadata. |
| role card | privacy cover → role reveal → privacy cover | The card remains inside a protected screen; no cross-route thumbnail or capture preview. |
| team emblem / winner card | final vote → result | One result focal object; do not fly every player tile. |
| bottom-nav indicator | peer tab → peer tab | Indicator moves; full destination fades through. |

## Flutter implementation strategy (architecture, not code)

1. **Tokenize first.** Establish one `LumeMotion` spec for named durations, curves, stagger, reduce-motion behavior, haptic intent, and a per-screen motion budget. Existing animation widgets should migrate to that language rather than adding independent controllers.
2. **Use Flutter-native motion for 90%.** Implicit animations, `AnimatedSwitcher`, `AnimatedList`, route transitions, `Hero`, `TweenAnimationBuilder`, and `CustomPainter` are sufficient for press, layout, text, route, skeleton, light wash, and controlled particles. Flutter's Hero model is explicitly a shared-element transition ([Flutter docs](https://docs.flutter.dev/ui/animations/hero-animations)).
3. **Reserve Rive for small stateful assets.** Suitable candidates are the Lume crystal, PTT/record state, compact success glyph, and perhaps a role sigil. Rive state machines are appropriate because their states/transitions can be runtime-driven and can settle when inactive ([Rive docs](https://rive.app/docs/runtimes/state-machines)). Do not ship an entire screen as a Rive file.
4. **Use Lottie only for bounded, noninteractive decorative sequences** where its timeline is genuinely authored: a one-shot result flourish or fallback loading illustration. Do not use unrelated marketplace animations; a mismatched set makes a product feel assembled.
5. **Build `PrivateSignal` and `LumeBloom` as the two bespoke moments.** They are the only animations worth custom compositor/shader effort in the first motion release.
6. **Test motion as behavior.** Verify first-load versus revisit, rapid taps, back/navigation during flight, low-end device, background/foreground resumption, landscape/tablet, large text, screen reader, and reduce-motion. Measure frame timing in release/profile mode before adding blur or fragment effects.

### Performance guardrails

* Animate `opacity`, `transform`, clipping, and cached/rasterized layers where possible; avoid rebuilding large image trees every tick.
* Avoid nested opacity/blur layers and animated `BackdropFilter` over scrolling lists.
* Cap visible simultaneous controllers; dispose route-scoped controllers; pause ambient loops offstage.
* Make scene particles deterministic/pooled and short-lived; no physics simulation for a small celebratory flourish.
* Never start a complex scene until data and the critical interaction target are ready.

## Things to avoid and common mistakes

| Avoid | Why it fails | Better choice |
| --- | --- | --- |
| A unique curve/duration on every widget | Motion has no recognizable voice. | Named scale and curve families. |
| Full-screen motion on all navigation | It makes party play feel slow and can cause discomfort. | Fade-through/shared axis; reserve scenes for game boundaries. |
| Role animation that reveals art/text before privacy cover completes | A bystander can infer hidden identity. | Functional cover first, then protected reveal. |
| Animated text used as the only status | Screen reader/reduce-motion users lose information. | Persistent plain language plus optional motion. |
| 3D flips, shakes, flashing glitches for normal actions | Portfolio drama destroys speed and comfort. | Spatial/opacity feedback with a clear cause. |
| Autoplay video or card expansion while browsing | It steals attention and makes choices harder. | User-initiated selection and stable card rows. |
| Random third-party Lotties | Style, weight, timing, and semantics do not match. | A small authored Lume asset family or native effects. |
| Endless aurora/particles in the background | Competes with game content and consumes battery. | Static gradient + occasional scene-only light. |
| Waiting spinner unrelated to work | It obscures whether a game/room is actually progressing. | Real progress/join states and an honest retry. |

## Prioritized release plan

### Must have

1. Reduce-motion/accessibility and interruption contract.
2. Standard button/chip/selection feedback and loading/error states.
3. Page-transition taxonomy: Hero for game cards, shared-axis for setup, fade-through for peers.
4. Privacy handoff that is functionally safe.
5. `PrivateSignal` role reveal and `LumeBloom` winner moment.
6. Calm Home/briefing entrance and selected-card continuity.

### Should have

1. Player/vote list layout transitions and aggregate tally reveal.
2. Phase-specific Mafia night/morning transition.
3. PTT and comm-room live-state microinteractions.
4. Ambient game-palette wash with robust pause/reduce-motion behavior.
5. A small stateful Rive crystal/success asset family.

### Nice to have

1. Custom crystal iris/curtain transition for the most important phase boundary.
2. Game-specific outcome fragment systems (ink, luminous chips, mist) sharing one physics/timing core.
3. A refined shader/ribbon scene background on capable devices only.
4. Advanced text mask reveal variants for special events.

## Research ledger — 126 distinct reference patterns reviewed

This ledger documents breadth without treating every trend as a recommendation. Duplicates were removed; a pattern is counted once even when it appears in multiple libraries. The 20 ranked references above were selected after the broader review.

| Source family | Patterns reviewed | Count | Shortlist retained |
| --- | --- | ---: | --- |
| [Motion examples](https://motion.dev/examples) | shared layout, modal shared layout, view crossfade, tabs, press, gestures, layout reorder, iOS app folder, iOS App Store, Apple Watch home, sheet, FAB, command palette, curtains (blinds/clip/doors/fade/iris/pixels/shutter/stagger/wipe), carousel, notification list, scroll image/text reveal, skeleton shimmer, loading (circle/jumping dots/overlay/progress/ripple/pulse), text reveal/scramble/typewriter/split, path draw/morph, conic pointer, accordion, drag springs | 39 | shared layout, press, curtain/iris, modal, skeleton, loading, text reveal |
| [Motion documentation](https://motion.dev/docs) | layout, shared elements, view transitions, crossfade, crop/grouping, spring interruption, gesture, easing, stagger, reduced motion, scroll, animate presence, transform values | 13 | layout/view transition, interruption, reduced motion |
| [Motion Primitives](https://motion-primitives.com/docs/text-effect) | per-character/word/line text reveal, preset/custom variants, delay/speed, exit animation, accordion, number ticker, animated list, cursor-follow | 8 | per-line/word reveal, bounded stagger |
| [React Bits](https://reactbits.dev/get-started/index) | Aurora, ColorBends, DotField, LineWaves, BlobCursor, MagnetLines, Ballpit, PixelTrail, MagicRings, ScrollReveal, ScrollStack, ShapeBlur, Shiny/Shuffle/Split text, Dock, SpotlightCard, Stack, Stepper, tilt card | 20 | Aurora/color bend as ambient study; split text; dock/stepper behavior |
| [Aceternity catalogue](https://ui.aceternity.com/explore) | aurora, beams, beams collision, ripple, boxes, gradient, wavy/vortex, spotlight/lamp, sparkles, shooting stars, tracing beam, noise, card stack/hover/spotlight/glare, expandable card, carousel, animated modal/tabs, text generate/reveal/typewriter/flip/encrypted/layout flip, multi-step loader | 24 | beams, subtle noise/aurora, card stack, text generate, encrypted pre-reveal |
| [Apple HIG / platform animations](https://developer.apple.com/design/human-interface-guidelines/motion) | purposeful motion, optional motion, haptic/audio alternatives, brief feedback, cancellation, SF Symbol animation, Liquid Glass tactile response, visionOS depth/peripheral comfort, game frame-rate guidance | 9 | all governing principles |
| [Material motion](https://github.com/material-components/material-components-android/blob/master/docs/theming/Motion.md) | standard/decelerate/accelerate/sharp, dynamic duration, container transform, fade-through, shared axis X/Y/Z, elevation scale | 7 | container, fade-through, shared axis |
| [Flutter animation docs](https://docs.flutter.dev/ui/animations/hero-animations) | Hero/shared element, radial hero, implicit animation, route transition, reduce-animation behavior, performance semantics | 6 | Hero and reduce-motion |

**Total reviewed:** 126. The research included official system guidance, production motion/tooling documentation, product references, and component catalogues. It excludes duplicated variants and intentionally rejects gimmick-only patterns noted earlier.

## Primary source set

* [Apple — Motion HIG](https://developer.apple.com/design/human-interface-guidelines/motion)
* [Flutter — Hero animations](https://docs.flutter.dev/ui/animations/hero-animations)
* [Flutter — AnimationBehavior accessibility](https://api.flutter.dev/flutter/animation/AnimationBehavior.html)
* [Material — duration and easing](https://m1.material.io/motion/duration-easing.html)
* [Material — transition patterns](https://github.com/material-components/material-components-android/blob/master/docs/theming/Motion.md)
* [Motion — example library](https://motion.dev/examples)
* [Motion — view transitions](https://motion.dev/docs/animate-view)
* [Motion — layout animation](https://motion.dev/docs/react-layout-animations)
* [Motion — shared-layout example](https://motion.dev/examples/js-shared-layout-animation)
* [Motion Primitives — text effect](https://motion-primitives.com/docs/text-effect)
* [React Bits](https://www.reactbits.dev/)
* [Aceternity — backgrounds](https://ui.aceternity.com/background)
* [Aceternity — components catalogue](https://ui.aceternity.com/explore)
* [Rive — State Machines](https://rive.app/docs/editor/state-machine/state-machine)
* [Rive — playback and settlement](https://rive.app/docs/runtimes/state-machines)
* [LottieFiles — mobile animation ideas](https://lottiefiles.com/blog/design-inspiration/creative-ways-use-lottie-animations-mobile-app-development)
* [LottieFiles — loading design study](https://lottiefiles.com/blog/design-inspiration/loading-animations-example-website-mobile-apps)
* [Linear — latest design refresh](https://linear.app/now/behind-the-latest-design-refresh)
* [Netflix iOS refresh reporting](https://techcrunch.com/2023/01/17/netflix-iphone-app-update-2023/)

---

# Definitive inspiration-board expansion

This expansion adds the requested source-specific study and makes the selection process explicit. **Links are the visual/video reference** where an embeddable GIF or video is available on the source; they should be viewed there rather than copied into Play Lume. Product and web-showcase material is used as an interaction reference, never as a visual template.

## How the sources were weighted

| Source | What it contributes | Weight in final system | Explicit filter |
| --- | --- | --- | --- |
| [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/motion), [WWDC24 transitions](https://developer.apple.com/videos/play/wwdc2024/10145/), [WWDC25 Liquid Glass](https://developer.apple.com/videos/play/wwdc2025/219/) | platform behavior, continuity, adaptive material, accessibility | Governing | Favor clarity and direct manipulation over imitation of Apple styling. |
| [Flutter Hero](https://docs.flutter.dev/ui/animations/hero-animations), [route transition](https://docs.flutter.dev/cookbook/animation/page-route-animation), [Rive](https://rive.app/docs/editor/state-machine/state-machine) | Flutter-native feasibility and stateful assets | Governing implementation reality | A beautiful reference is rejected if it cannot remain smooth and interruptible in Flutter. |
| [Material Motion codelab](https://developer.android.com/codelabs/material-motion-android) | relationship-based transition taxonomy | Governing grammar | Container, shared-axis, fade-through and fade are chosen by meaning—not brand. |
| [Motion](https://motion.dev/examples), [Motion Primitives](https://motion-primitives.com/docs/text-effect) | high-quality continuity, gestures, staged text and route studies | Strong technique reference | Extract timing/sequence only; no web-specific flourish as default. |
| [60fps.design](https://60fps.design/shots/filter) | observed app animations with videos | Strong observation reference | Prefer real iOS/Android interactions over generic portfolio shots. |
| [Linear](https://linear.app/now/behind-the-latest-design-refresh), [Superlist app studies](https://60fps.design/apps/superlist), [Arc research](https://www.reddit.com/r/iOSProgramming/comments/1dpasr3) | pace, tactile details, gesture-first flow | Tone reference | Borrow restraint and directness, never product visual identity. |
| [Magic UI](https://magicui.design/), [Aceternity](https://ui.aceternity.com/explore), [React Bits](https://reactbits.dev/get-started/index) | a broad index of visual techniques | Limited ingredient reference | Reject persistent web-hero effects, cursor interactions, and decorative loops. |
| [Awwwards performance notes](https://www.awwwards.com/brainfood-mobile-performance-vol3.pdf), [Godly](https://godly.website/), [Dribbble onboarding](https://dribbble.com/shots/25827430-Onboarding-Screen-Animations), [Behance onboarding](https://www.behance.net/gallery/132247981/Animated-Onboarding-Design) | exploratory art direction and pacing | Low | Inspiration only; must pass mobile clarity, battery, and accessibility tests. |
| [Nothing OS](https://es.nothing.tech/products/phone-4a) | calm, intentional and visibly fast motion | Tone reference | Use its restraint; do not bring dot-matrix/Glyph branding into Lume. |

## Motion Board — best references by Play Lume moment

Scores reflect **production fit for Play Lume**, not generic visual spectacle. `L`, `M`, and `H` mean low, medium, and high Flutter difficulty.

### Navigation

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [WWDC24: Enhance UI animations and transitions](https://developer.apple.com/videos/play/wwdc2024/10145/) | Zooming a tapped cell into its destination maintains continuity; the interaction remains direct and interruptible. | Game cover → briefing, winner tile → result. | 10/10 · M |
| [Material Motion: four transition patterns](https://developer.android.com/codelabs/material-motion-android) | A reliable semantic rule: container for same object, shared axis for sequence, fade-through for peers, fade for bounded enter/exit. | All routes, with fewer arbitrary custom transitions. | 10/10 · L–M |
| [60fps: Eimi card from sheet to page](https://60fps.design/shots/filter/bottom-sheet) | A focused card changes context without losing its origin. | Setup/lobby action sheet → full setup step. | 9/10 · M |
| [Motion shared layout](https://motion.dev/examples/js-shared-layout-animation) | One persistent element interpolates rather than disappearing and reappearing. | Card expansion, selected tab underline, ordered player chips. | 9/10 · M |

**Reject:** broad “slide every page” navigation, spinning icons, and full-screen curtains on peer destinations.

### Login

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [60fps: I am intro swipe-up](https://60fps.design/shots/i-am-intro-swipe-up-interaction) | Calm copy replacement plus a staggered functional UI entrance—no long product tour. | First Lume greeting, then nickname entry. | 9/10 · L |
| [Superlist splash/tagline study](https://60fps.design/apps/superlist) | A small branded signal has a clear finish before action begins. | One-time Lume crystal/wordmark appearance. | 8/10 · L–M |
| [Motion Primitives text effect](https://motion-primitives.com/docs/text-effect) | Controlled line/word staging gives hierarchy without noisy typing. | Greeting and supporting copy. | 9/10 · L |

**Reject:** multi-scene onboarding movie, looping logo, or a typewriter applied to a player’s own name.

### Home

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [Linear refresh](https://linear.app/now/behind-the-latest-design-refresh) | The surface remains quiet, with contrast and pacing doing the work. | Stable home composition; avoid dashboard-like independent motion. | 10/10 · L |
| [Netflix iOS refresh](https://techcrunch.com/2023/01/17/netflix-iphone-app-update-2023/) | Large editorial art and responsive card transitions establish a clear browsing hierarchy. | Game-row art and selected-card expansion only. | 8/10 · M |
| [WWDC25 Liquid Glass](https://developer.apple.com/videos/play/wwdc2025/219/) | Resting controls are quiet and respond through a local light/material change on touch. | Short edge-light/press response on contained controls. | 8/10 · M |
| [React Bits background index](https://reactbits.dev/get-started/index) | Shows tunable soft aurora/color-bend approaches. | A nearly-static palette wash behind hero art. | 7/10 · M |

**Reject:** Netflix-style auto-preview, horizontal parallax that moves the entire browse surface, or permanent animated aurora.

### Game Launch

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [Flutter Hero](https://docs.flutter.dev/ui/animations/hero-animations) | A card/image meaningfully flies between screens. | Selected game art and title travel to briefing. | 10/10 · M |
| [MaterialContainerTransform](https://developer.android.com/reference/com/google/android/material/transition/MaterialContainerTransform) | Shape, size, and content swap inside a shared mask form one visible connection. | Briefing CTA or game cover expands into launch/setup. | 9/10 · M |
| [60fps setup collection](https://60fps.design/shots/filter/setup) | Real setup flows use small state changes, sheets, and clear check states. | Local/online configuration, player count. | 9/10 · L–M |
| [Superlist get-started reveal](https://60fps.design/apps/superlist) | Action arrives after orientation instead of competing with it. | Game start CTA after briefing. | 8/10 · L |

**Reject:** an animated “launch tunnel” every time a game starts; it makes the room wait.

### Role Reveal

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [Motion curtain collection](https://motion.dev/examples?plus=true) | Iris, door, and clip-wipe studies provide controlled visual occlusion. | A protected cover opens to reveal Mafia/Spy/Undercover role. | 9/10 · H |
| [60fps Pokémon TCG pack → card reveal](https://60fps.design/shots/filter/new) | A handoff/reveal sequence creates anticipation around one focal card. | Inspiration for rhythm only; role card must remain private. | 8/10 · H |
| [Magic UI Animated Beam](https://v3.magicui.design/docs/components/animated-beam) | A directional light path makes a relationship/transfer visible. | A one-shot energy seam before a role card opens; not a permanent beam. | 7/10 · M–H |
| [Rive state-machine model](https://rive.app/docs/runtimes/state-machines) | A reveal can have explicit idle, obscured, reveal, readable and close states. | Reusable Lume role-sigil or crystal state asset. | 9/10 · M |

**Reject:** scrambling the actual role name, strobing glitches, sound-only reveal, or art that appears before the privacy cover has fully closed.

### Pass-and-Play

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [Material shared axis](https://developer.android.com/reference/com/google/android/material/transition/MaterialSharedAxis) | Forward/back direction communicates a related sequence. | Next player / next private turn. | 10/10 · L |
| [60fps: Family sequence of sheets](https://60fps.design/shots/filter/setup) | Sheet height/context changes are paced rather than abruptly jumping. | Player handoff/options where a sheet is appropriate. | 8/10 · M |
| [Apple Motion HIG](https://developer.apple.com/design/human-interface-guidelines/motion) | Precise, brief feedback and cancellation are vital in repeated actions. | Cover/continue interaction between physical players. | 10/10 · L |

**Reject:** card-stack theatrics for every player; privacy cover must be a functional barrier first.

### Voting

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [Motion layout animation](https://motion.dev/docs/react-layout-animations) | Reordering reflects a true layout change without visual jump-cut. | Vote tally / player order only when the data changes. | 9/10 · M |
| [60fps: reaction and counter filters](https://60fps.design/shots/filter) | Compact counter/reaction feedback gives immediate acknowledgement. | Single private vote confirmation and aggregate count increment. | 8/10 · L–M |
| [Apple: Bring widgets to life](https://developer.apple.com/videos/play/wwdc2023/10028/) | Motion shows the result of a direct action, rather than decorating it. | Tapped choice’s state confirmation. | 9/10 · L |

**Reject:** bouncing every avatar, revealing individual vote ownership, roulette-style randomization, and fireworks before a result exists.

### Winner

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [Magic UI Confetti](https://v3.magicui.design/docs/components/confetti) | Parameters expose the decision points: count, velocity, spread, shape, reduced-motion and worker use. | A small palette-specific `LumeBloom` burst after a real win. | 8/10 · M |
| [60fps: Duolingo streak reveal](https://60fps.design/shots/filter/new) | A focal achievement appears before celebratory secondary detail. | Winning faction emblem → title → recap. | 9/10 · M |
| [Motion Confetti examples](https://motion.dev/examples) | Offers a reference for a bounded one-shot celebratory effect. | Timing study for a 0.9–1.2s finish. | 8/10 · M |
| [Nothing Glyph Interface](https://support.nothing.tech/hc/en-us/articles/43227904206097-What-is-the-Glyph-Interface) | Light can act as concise status language, coordinated with sound. | A restrained luminous result pulse, with optional haptic/audio. | 7/10 · M |

**Reject:** 50+ default rainbow particles, emoji confetti, looping victory animation, and a ceremony that blocks “Play again.”

### Results

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [Material fade-through](https://developer.android.com/codelabs/material-motion-android) | A sequential fade prevents unrelated content from visually colliding. | Winner scene → result recap / Home. | 10/10 · L |
| [60fps recap filter](https://60fps.design/shots/filter) | Recap is a recognized motion category; the strongest examples establish a calm post-event state. | Reveal result panels one group at a time. | 8/10 · L–M |
| [Motion number/counter examples](https://motion.dev/examples) | Change values with a brief, legible transition. | Scores/tallies where count change is meaningful. | 8/10 · L |

**Reject:** looping count-up, every statistic entering separately, or visual ambiguity between winning result and next-round CTA.

### Settings

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [WWDC25 Liquid Glass principles](https://developer.apple.com/videos/play/wwdc2025/219/) | Put material behavior in the control/navigation layer; maintain legibility and avoid glass-on-glass. | Quiet settings surfaces and local toggle response—not a glass showcase. | 9/10 · L–M |
| [Rive state machine](https://rive.app/docs/editor/state-machine/state-machine) | Explicit control states are more maintainable than unrelated timeline clips. | Only if a branded setting needs an expressive state icon. | 7/10 · M |
| [Nothing OS](https://es.nothing.tech/products/phone-4a) | Intentional, quick transitions reinforce clarity and focus. | Toggle, theme/palette and game-preference changes. | 8/10 · L |

**Reject:** animated decorative settings background, wobbling toggles, long theme transition, or surprise colour cycling.

### Loading

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [Awwwards: Need for Speed](https://www.awwwards.com/brainfood-mobile-performance-vol3.pdf) | Uses a spinner only for very short waits and determinate progress for longer waits. | Button-local pending, room join, asset/network status. | 10/10 · L |
| [60fps Push Setup sheet](https://60fps.design/shots/push-setup-to-pricing-sheet) | Loading resolves cleanly into success before the next surface begins. | Join-room / game-start success path. | 9/10 · L–M |
| [LottieFiles loading research](https://lottiefiles.com/blog/design-inspiration/loading-animations-example-website-mobile-apps) | Branded waits help only when they still communicate recognizable progress/status. | A bounded LumeCrystal idle while room state is factual. | 8/10 · L–M |
| [Rive runtime settlement](https://rive.app/docs/runtimes/state-machines) | Motion can settle rather than consuming frames forever. | Pause logo/loader after it reaches idle. | 9/10 · M |

**Reject:** false percentage, fast shimmer on every screen, full-screen loader for a 200ms action, or an infinite animation that suggests work without state.

### Empty States

| Reference | What it is / why premium | Play Lume use | Score / difficulty |
| --- | --- | --- | --- |
| [60fps empty-state filter](https://60fps.design/shots/filter/empty) | A gallery of real examples establishes empty states as a specific moment, not a dead end. | No rooms, no compatible players, unavailable mission. | 8/10 · L |
| [LottieFiles mobile UX ideas](https://lottiefiles.com/blog/design-inspiration/creative-ways-use-lottie-animations-mobile-app-development) | A small contextual illustration can give an empty state personality. | One custom Lume illustration only where explanation benefits. | 7/10 · L–M |
| [Apple Motion HIG](https://developer.apple.com/design/human-interface-guidelines/motion) | Meaning must not be dependent on the motion itself. | Clear copy + CTA remains the empty-state core. | 10/10 · L |

**Reject:** sad character loops, idle animations that imply loading when there is nothing to load, and unrelated stock Lotties.

## Additional Motion Bible rules

### Animation vocabulary

Use only these verbs in specs: **appear, settle, connect, focus, disclose, confirm, hand off, tally, resolve, celebrate, recover.** Terms such as *bounce*, *glitch*, *orbit*, *flip*, *scramble*, and *shimmer* are techniques, not default interaction intentions. Any proposal must name the user-visible state it communicates.

### Shared-element rules

1. Use a shared element only where origin and destination are the same semantic object. A game card can become its briefing hero; a player chip can become a selected player; a role must not leave its privacy context.
2. One transition gets one focal shared element. Secondary metadata generally fades through so it never stretches/distorts.
3. Keep travel on-screen, short (280–420ms), and cancellable. No decorative path arcs unless the path itself communicates a physical transfer.
4. Never use a shared-element snapshot that may display secret role/vote information during a route animation.

### Ribbon rules

* A ribbon is a rare **scene divider**, used only for phase change, role cover/open, or final result. It lasts 600–850ms, has one directional sweep, and is immediately skippable.
* Use at most one ribbon-like effect in a single game cycle. It must not sit behind text during its readable state.
* A ribbon is an occluder, not ambient decoration. If it does not shield or stage a state change, use a fade instead.

### Lighting, particles, blur

* Light comes from the active game palette and sits behind the focal object. It establishes emphasis, never makes text glow.
* Particle ceiling: 32 scene particles; 0 persistent particles. Use 12–20 on small phones and remove in reduced motion.
* Blur is a depth cue for an active sheet/privacy layer; use it briefly and never animate expensive backdrop blur underneath a scrolling list.
* Borrow the **principle**, not the literal Liquid Glass effect: controls can energize locally on touch, but Play Lume must remain a dark, readable game companion—not a refractive material demo.

### Text rules

* Standard: opacity + 8–12dp translate; 160–220ms; 35–60ms hierarchy stagger.
* Masked line reveal: headings in briefing, role scene, and winner scene only.
* Scramble/encrypted texture: maximum 250ms before a role-reveal mask opens; never alter the final readable role, instruction, timer, name, error, or accessibility label.
* Typewriter: only to portray a real input/generation process; not for static exposition.

### Accessibility and performance rules

* Reduced motion substitutes a fast fade and preserves every state, label, and action.
* Reduced transparency/increased contrast remove blur and boost surface separation.
* Direct manipulation wins over a fixed-duration animation: sheets, sliders, PTT, long-press rings and navigation gestures track the finger.
* 60 fps is target; 30 fps is acceptable only when gameplay never loses responsiveness. Profile on lower-end hardware; pause ambient controllers offstage.
* Use a hard “motion budget”: one scene animation, one background layer, and one primary action feedback may run at once. Avoid nested blurs, uncontrolled particle physics, and more than one long loop per visible screen.

### Do / don't

| Do | Don’t |
| --- | --- |
| Make state changes feel causally connected. | Add motion because a component library offers it. |
| Let controls respond immediately, then resolve gracefully. | Delay touch acknowledgement until an effect finishes. |
| Use a single color-light field to focus a role/winner. | Add animated neon borders and glow to every card. |
| Test privacy, rapid tap, back gesture, reduce-motion and low-power states. | Treat an animation as complete when it only works in a clean prototype. |
| Give every loading state an honest status and an exit/retry path. | Use a decorative loop to disguise a missing progress model. |
| Make the result/reveal memorable once. | Make every ordinary action cinematic. |
