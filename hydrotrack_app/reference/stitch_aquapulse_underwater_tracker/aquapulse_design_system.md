---
name: "AquaPulse Underwater Sanctuary"
description: "A serene, playful 2D illustrated underwater design system built exclusively from Ocean Teal, Seafoam, and Pearl Cream tints."
---

## Overview

AquaPulse is a playful, calming hydration companion where daily water tracking lives inside a living, 2D illustrated underwater world. The interface prioritizes atmospheric immersion over conventional dashboard cards: subtle translucent floating pills, soft rounded shapes, and a responsive cartoon aquatic pet bring hydration progress to life. Designed for everyday wellness seekers who enjoy gentle gamification, the system uses a strict three-color aquatic palette—Ocean Teal, Seafoam, and Pearl Cream—with lighter and darker tints to maintain crisp legibility over illustrated water.

## Colors

The palette is strictly limited to three core colors and their lighter and darker tints: **Ocean Teal** (`#167F89`), **Seafoam** (`#A5E9E5`), and **Pearl Cream** (`#FFF0C2`).

- **Ocean Teal (`#167F89`)**: Primary interactive anchor used for the water-logging action button, active navigation indicators, and deep-water accents.
- **Seafoam (`#A5E9E5`)**: Secondary luminous highlight used for water progress fills, floating bubbles, and translucent surface tints.
- **Pearl Cream (`#FFF0C2`)**: Warm sandy highlight used for sunlight rays, streak badges, achievement accents, and goal-achieved celebrations.

```yaml
colors:
  ocean-teal: "#167F89"
  ocean-teal-deep: "#00363B"
  ocean-teal-dark: "#004F56"
  ocean-teal-mid: "#1E838D"
  ocean-teal-light: "#5FB8C3"
  seafoam: "#A5E9E5"
  seafoam-tint: "#ABEFEB"
  seafoam-pale: "#CBF9FF"
  seafoam-mist: "#F2FFFD"
  pearl-cream: "#FFF0C2"
  pearl-cream-warm: "#F1E2B5"
  pearl-cream-deep: "#383011"
  light:
    primary: "#167F89"
    on-primary: "#FFFFFF"
    secondary: "#A5E9E5"
    on-secondary: "#00363B"
    tertiary: "#FFF0C2"
    on-tertiary: "#383011"
    surface: "#F2FFFD"
    on-surface: "#00363B"
    on-surface-variant: "#004F56"
    surface-container-low: "#CBF9FF"
    surface-container: "#ABEFEB"
    surface-container-high: "#FFF0C2"
    outline: "#5FB8C3"
    outline-variant: "#8FD3CF"
```

## Typography

**Fredoka** brings a soft, rounded, friendly cartoon personality to hydration totals, percentages, and celebratory prompts. **Spinnaker** provides clean, open humanist legibility for subtle floating labels, streak counters, and bottom navigation tooltips. **Cousine** handles tabular numeric readouts when needed.

```yaml
typography:
  display-lg:
    fontFamily: "Fredoka"
    fontSize: 40px
    fontWeight: 600
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Fredoka"
    fontSize: 32px
    fontWeight: 600
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Fredoka"
    fontSize: 24px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  title-md:
    fontFamily: "Fredoka"
    fontSize: 18px
    fontWeight: 500
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Spinnaker"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Fredoka"
    fontSize: 15px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0.25px
  label-sm:
    fontFamily: "Spinnaker"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.25px
```

## Layout & Spacing

The layout uses a **Fluid Full-Bleed Canvas** for mobile viewports (`390px` width), keeping the illustrated underwater world unobstructed across 100% of the viewport. Floating UI elements sit within safe `16px`–`20px` horizontal margins, leaving the center viewport open for the aquatic pet. Spacing follows a `4px` base step.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  page-margin: 16px
```

## Elevation & Depth

Depth is achieved through **translucent underwater glass layers** and **soft Seafoam/Ocean Teal-tinted ambient shadows** rather than heavy opaque cards. Floating HUD pills use semi-transparent Seafoam Mist (`#F2FFFD`) or Ocean Teal Deep (`#00363B`) tints with subtle `1px` Seafoam-tinted ghost borders (`outline-variant`), allowing the illustrated water and sunlight rays to breathe behind the UI.

## Shapes

Every UI container—floating intake pills, achievement badges, the circular `+` water-logging button, and the bottom navigation dock—uses **pill (`9999px`)** or **soft organic (`20px`–`24px`)** corner radii to echo water droplets, pebbles, and bubbles.

```yaml
rounded:
  sm: 8px
  DEFAULT: 16px
  md: 20px
  lg: 24px
  xl: 32px
  full: 9999px
```

## Motion & Micro-interaction

Motion mimics gentle underwater buoyancy. Interactive taps respond crisply, while bubbles, pet bobbing, and water-level shifts glide smoothly with soft ease-in-out curves. All animations respect `prefers-reduced-motion` and animate only `transform` and `opacity`.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-out
  buoyancy-float:
    duration: 3200ms
    delay: 0ms
    timingFunction: ease-in-out
  surface-enter:
    duration: 280ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Tone of voice**: Gentle, encouraging, playful without being noisy. Example: *"250 ml added — Pip feels refreshed!"* instead of *"Hydration event logged."*
- **Capitalisation**: Sentence case for all labels, status pills, and achievement names.
- **Numbers & units**: Always show milliliters (`ml`) with `tabular-nums` and clean integer percentages (`65%`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
