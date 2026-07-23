# Design System

## Style

Play Lume uses a modern minimalist game style: dark cinematic surfaces, restrained gradients, intentional game art, and crisp readable controls. It should feel premium and playful, not like a dashboard, tactical terminal, or noisy game menu.

## Color

- Base: `#070713`
- Deep: `#02030A`
- Surface: `#12172B`
- Primary: `#7C5CFF`
- Secondary: `#19D6FF`
- Spark: `#FFD166`
- Text high: white
- Text medium: `#B6BDD7`

Each game owns a palette through `LumeDesign.paletteForGame`, so shared screens pick up the selected game's mood.

## Imagery

Game images should stay inside hero cards and game tiles. Use `LumeFantasyImage` for subtle color grading, but keep the page background clean and dark.

## Components

- `LumePanel`: blurred dark surface for contained controls and rule blocks.
- `LumeButton`: consistent 58dp primary and secondary action button.
- `LumeDesign.background`: clean full-screen dark gradient with an optional subtle blurred image wash near the top.

## Layout

Use 16-22px page padding on phones, max widths around 720-820px for focused flows, and 14-18px spacing between grouped controls. Cards should stay near 16-18px radius; full pills are reserved for small badges.

## Accessibility

Keep body text at 14-16px minimum, avoid low-opacity gray on dark surfaces, keep primary actions full width on phone flows, and provide obvious loading/disabled states for network actions.
