---
name: Midnight Precision
colors:
  surface: '#131313'
  surface-dim: '#131313'
  surface-bright: '#3a3939'
  surface-container-lowest: '#0e0e0e'
  surface-container-low: '#1c1b1b'
  surface-container: '#201f1f'
  surface-container-high: '#2a2a2a'
  surface-container-highest: '#353534'
  on-surface: '#e5e2e1'
  on-surface-variant: '#c1c6d7'
  inverse-surface: '#e5e2e1'
  inverse-on-surface: '#313030'
  outline: '#8b90a0'
  outline-variant: '#414755'
  surface-tint: '#adc6ff'
  primary: '#adc6ff'
  on-primary: '#002e69'
  primary-container: '#4b8eff'
  on-primary-container: '#00285c'
  inverse-primary: '#005bc1'
  secondary: '#c8c6c8'
  on-secondary: '#303032'
  secondary-container: '#474649'
  on-secondary-container: '#b6b4b7'
  tertiary: '#c8c6c8'
  on-tertiary: '#303032'
  tertiary-container: '#919092'
  on-tertiary-container: '#29292b'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#d8e2ff'
  primary-fixed-dim: '#adc6ff'
  on-primary-fixed: '#001a41'
  on-primary-fixed-variant: '#004493'
  secondary-fixed: '#e4e2e4'
  secondary-fixed-dim: '#c8c6c8'
  on-secondary-fixed: '#1b1b1d'
  on-secondary-fixed-variant: '#474649'
  tertiary-fixed: '#e4e2e4'
  tertiary-fixed-dim: '#c8c6c8'
  on-tertiary-fixed: '#1b1b1d'
  on-tertiary-fixed-variant: '#474649'
  background: '#131313'
  on-background: '#e5e2e1'
  surface-variant: '#353534'
typography:
  display-hero:
    fontFamily: Hanken Grotesk
    fontSize: 56px
    fontWeight: '700'
    lineHeight: 64px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Hanken Grotesk
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Hanken Grotesk
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  body-lg:
    fontFamily: Hanken Grotesk
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Hanken Grotesk
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Hanken Grotesk
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Hanken Grotesk
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  page-padding: 1.5rem
  gutter: 1rem
  stack-sm: 0.5rem
  stack-md: 1rem
  stack-lg: 2rem
  max-width-desktop: 1200px
---

## Brand & Style

The design system is engineered for **intentionality and focus**. It targets power users who value a high-performance, offline-first experience that feels like a professional tool rather than a cluttered social app. 

The aesthetic is a hybrid of **Minimalism and Corporate Modern**, drawing heavily from the utility of Linear and the refined materiality of Apple Reminders. The UI should evoke a sense of "quiet productivity"—calm through ample negative space, elegant through high-contrast typography, and premium through subtle tonal depth. By utilizing a "Near-Black" foundation, we reduce ocular strain and create a canvas where the dynamic blue accent acts as a purposeful "nudge."

## Colors

The palette is rooted in a **Deep Dark** spectrum to ensure the interface recedes, allowing the user's tasks to take center stage. 

- **Canvas:** The primary background is a rich `#0A0A0A`, providing a deeper black than standard gray modes.
- **Surfaces:** Containers and cards use `#1C1C1E` (Surface) and `#2C2C2E` (Surface-High) to create a clear but subtle hierarchy of information.
- **Accents:** We utilize a dynamic "Material 3 Blue" (`#007AFF`) for interactive states, primary actions, and progress indicators. 
- **Functional Colors:** Use muted versions of semantic colors (Red for overdue, Green for completed) to maintain the calm vibe without being alarmist.

## Typography

This design system uses **Hanken Grotesk** to bridge the gap between technical precision and human-centric design. 

The hierarchy is structured around a **Display Hero** clock for the home view, emphasizing the "now." Headings are tight and bold to provide clear anchors for scanning. Body text maintains a generous line height for readability, while labels use a slightly higher weight and tracking to remain legible at small sizes against dark backgrounds.

## Layout & Spacing

This design system employs an **8-point grid system** to ensure mathematical harmony across all components.

- **Grid Model:** A 12-column fluid grid is used for desktop, collapsing to 1 column for mobile. 
- **Safe Areas:** A mandatory **24px (1.5rem)** page padding is applied globally to prevent content from touching the edges of the display, reinforcing the "spacious" brand value.
- **Rhythm:** Vertical spacing between cards (Stack-LG) is larger than spacing within cards (Stack-MD) to create distinct groupings without needing heavy dividers.

## Elevation & Depth

To avoid the "flat" look while shunning traditional heavy shadows, we use **Tonal Layering** and **Subtle Outlines**:

1.  **Base:** `#0A0A0A` (lowest level).
2.  **Raised:** `#1C1C1E` with a very thin, 1px border of `#2C2C2E` (Inner stroke).
3.  **Overlay:** For modals and menus, use `#2C2C2E` with a subtle **80px blur** ambient shadow (color: `#000000`, opacity: 0.4).
4.  **Glassmorphism:** Use sparingly for fixed navigation bars or floating action buttons, employing a backdrop filter of `blur(20px)` and a semi-transparent background (`#1C1C1E` at 80% opacity).

## Shapes

The shape language is **distinctly rounded** to soften the "technical" feel of the dark theme. 

All primary cards and containers use a **1rem (16px)** corner radius. Small interactive elements like buttons and chips utilize a **full pill shape** to distinguish them from structural layout containers. Avoid sharp corners entirely to maintain the "calm and elegant" vibe.

## Components

### Hero Cards
Large format cards that house the "Hero Clock." Use high-contrast typography for the time and a subtle horizontal separator (`1px` width, `#2C2C2E`) to divide time from the "Next Nudge" sub-section.

### Circular Progress Indicators
Use a stroke width of 4px. The track should be `#2C2C2E`, while the active progress uses the primary blue. Place percentage text in the center using `label-md`.

### Statistic Cards
Smaller, grid-aligned cards for "Today," "Upcoming," etc. Icons should be monochrome blue or tinted versions of semantic colors. Numbers are rendered in `headline-md`.

### Segmented Controls
A pill-shaped container with a sliding background highlight. The container background is `#1C1C1E`, and the active segment "pill" is the primary blue or a slightly lighter gray for neutral filters.

### Buttons
Primary buttons are high-saturation blue with white text. Secondary buttons are ghost-style with a subtle `#2C2C2E` border. All buttons must have a minimum height of 44px for touch accessibility.