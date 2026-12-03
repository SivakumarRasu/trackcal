---
name: TrackCal
colors:
  surface: '#faf8ff'
  surface-dim: '#d2d9f4'
  surface-bright: '#faf8ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f3ff'
  surface-container: '#eaedff'
  surface-container-high: '#e2e7ff'
  surface-container-highest: '#dae2fd'
  on-surface: '#131b2e'
  on-surface-variant: '#3e4a3d'
  inverse-surface: '#283044'
  inverse-on-surface: '#eef0ff'
  outline: '#6e7b6c'
  outline-variant: '#bdcaba'
  surface-tint: '#006e2d'
  primary: '#006b2c'
  on-primary: '#ffffff'
  primary-container: '#00873a'
  on-primary-container: '#f7fff2'
  inverse-primary: '#62df7d'
  secondary: '#006a61'
  on-secondary: '#ffffff'
  secondary-container: '#86f2e4'
  on-secondary-container: '#006f66'
  tertiary: '#00628d'
  on-tertiary: '#ffffff'
  tertiary-container: '#007cb1'
  on-tertiary-container: '#fcfcff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#7ffc97'
  primary-fixed-dim: '#62df7d'
  on-primary-fixed: '#002109'
  on-primary-fixed-variant: '#005320'
  secondary-fixed: '#89f5e7'
  secondary-fixed-dim: '#6bd8cb'
  on-secondary-fixed: '#00201d'
  on-secondary-fixed-variant: '#005049'
  tertiary-fixed: '#c9e6ff'
  tertiary-fixed-dim: '#89ceff'
  on-tertiary-fixed: '#001e2f'
  on-tertiary-fixed-variant: '#004c6e'
  background: '#faf8ff'
  on-background: '#131b2e'
  surface-variant: '#dae2fd'
typography:
  headline-xl:
    fontFamily: Plus Jakarta Sans
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 44px
  headline-xl-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 22px
    fontWeight: '700'
    lineHeight: 30px
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 10px
    fontWeight: '700'
    lineHeight: 14px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style
The design system is crafted for an AI-native nutrition and calorie management interface that balances clinical accuracy with vibrant, life-affirming daily encouragement. It departs from the dense, advertisement-heavy clutter of legacy trackers in favor of crisp minimalism infused with subtle tactile dimensionality. The user experience evokes clarity, agency, and momentum—turning dietary tracking from a chore into a seamless, motivating ritual.

Visual pillars:
- **Clean Modernity:** High contrast, deliberate white space, and zero unnecessary visual friction ensure high-density meal metrics remain instantly scannable.
- **Micro-Tactility:** Rounded surfaces, soft pill containers, and polished floating controls make logging feel effortless, lightweight, and responsive.
- **Metric Legibility:** Distinct, calibrated functional accents for macronutrients create an immediate visual hierarchy without overwhelming primary calls to action.

## Colors
The color architecture balances a lively botanical primary palette with high-contrast slate neutrals and an unambiguous functional tier for nutrition indexing:

- **Primary (`#16A34A`):** Emerald green, representing vitality and foundational goal progression. Reserved for critical affirmative actions, primary FAB interactions, and key caloric totals.
- **Secondary (`#0D9488`):** Deep teal, supporting AI-assisted insights, camera/voice scanner highlights, and verified database badges.
- **Tertiary (`#0EA5E9`):** Sky blue, powering hydration metrics and ambient telemetry indicators.
- **Neutral Core:** Anchored by `#0F172A` (Slate 900) for authoritative typography, `#1E293B` (Slate 800) for sub-headers and borders, and `#F8FAFC` (Slate 50) for canvas backgrounds, paired with `#FFFFFF` cards.
- **Dedicated Functional Macronutrients:**
  - **Protein (`#3B82F6`):** Vibrant blue.
  - **Carbohydrates (`#F59E0B`):** Warm golden amber.
  - **Fats (`#A855F7`):** Electric purple.
  - **Hydration (`#0EA5E9`):** Bright sky blue.

Macronutrient tokens should strictly serve data visualization (rings, bars, badges, and inline values) and must never compete with primary interface navigation or system states.

## Typography
The system employs a dual-font strategy optimized for mobile scannability:

- **Headings & Key Metrics (`Plus Jakarta Sans`):** Provides a contemporary, friendly, geometric presence. High numerical legibility ensures calorie metrics, weights, and macro readouts feel impactful and premium.
- **Interface Copy & Body Text (`Inter`):** Delivers neutral, tall x-height clarity across meal logs, nutritional ingredient breakdowns, and serving size selectors.
- **Labels & Micro-data (`Plus Jakarta Sans`):** Semibold and bold weights at condensed scales maintain legibility across compact macro badges and pill chips.

## Layout & Spacing
Designed natively around a mobile-first portrait grid (390px to 428px viewport standard):

- **Grid Model:** 4-column fluid layout with an edge margin of `1rem` (16px) and an inner column gutter of `1rem` (16px).
- **Rhythm & Safe Areas:** Strict 4px/8px incremental scale for inner spacing. Vertical content flows dynamically within a scrollable canvas, maintaining a bottom padding offset of at least `5rem` (80px) to clear the floating bottom navigation bar and active center action button.
- **Responsive Adaptations:**
  - **Compact Phone (< 380px):** Margins drop to `0.75rem` (12px), gutters remain `0.75rem` (12px), and large calorie displays shift to mobile typography tokens.
  - **Standard Phone (380px - 480px):** Base scale with `1rem` margin and gutters.
  - **Tablet (481px+):** Max-width bounding box fixed at 540px centered, preserving the focused single-thumb ergonomic ergonomics of a companion logging tool.

## Elevation & Depth
Visual separation is achieved through tonal layering paired with soft, tinted ambient shadows rather than harsh outlines:

- **Base Layer (Level 0):** Pure slate tint (`#F8FAFC`) canvas.
- **Card Surfaces (Level 1):** Solid white (`#FFFFFF`) containers resting with an ultra-diffused drop shadow: `0 4px 16px -2px rgba(15, 23, 42, 0.04), 0 2px 6px -1px rgba(15, 23, 42, 0.02)`. Borders utilize a subtle hairline stroke: `1px solid rgba(226, 232, 240, 0.8)`.
- **Raised & Active Elements (Level 2):** Floating meal cards, context drawers, and sticky date selectors use `0 10px 24px -4px rgba(15, 23, 42, 0.08)`.
- **Floating Action Button & Overlays (Level 3):** The primary center log trigger uses a tinted emerald glow shadow: `0 12px 28px -6px rgba(22, 163, 74, 0.35), 0 4px 12px -2px rgba(22, 163, 74, 0.20)`. Bottom navigation surfaces use high-translucency glass: `background: rgba(255, 255, 255, 0.88)` with `backdrop-filter: blur(16px)` and an upper border stroke of `rgba(226, 232, 240, 0.6)`.

## Shapes
A unified rounded aesthetic delivers a soft, tactile, modern aesthetic:

- **Base Containers & Cards:** `0.75rem` (12px) to `1rem` (16px) corner radii, giving content modules an approachable, structured card look.
- **Tactile Chips, Pills & Tags:** Full rounded capsules (`9999px` radius) used across meal category selectors (Breakfast, Lunch, Dinner, Snacks), barcode scanning filters, and dietary preference chips.
- **Progress Indicators:** Circular gauges and horizontal macro bars feature full capsule ends (`stroke-linecap: round`), maintaining the welcoming, non-clinical tone.
- **Interactive Targets:** Inputs and action buttons use `0.75rem` (12px) rounding, whereas the primary AI quick-add button defaults to a pure circle (`56px` diameter).

## Components

### Buttons
- **Primary Action:** Solid emerald (`#16A34A`) fill, crisp white typography (`label-lg`), height of 48px, corner radius of 12px. Active press scales down slightly (`0.98`) with increased emerald shadow diffusion.
- **Secondary / Ghost:** Soft slate or teal background tint (`rgba(13, 148, 136, 0.08)`), teal text (`#0D9488`), zero outline.
- **Central Floating Action Button (FAB):** Circular 56px button elevated over the bottom navigation bar. Vibrant emerald background, high-contrast white glyph (AI camera/plus hybrid), surrounded by a 4px white ring mask to detach cleanly from the navigation bar.

### Chips & Filter Pills
- Fully capsule-shaped (`rounded-full`), height 32px or 36px.
- **Default State:** Transparent fill, `1px solid #E2E8F0`, slate text (`#475569`).
- **Selected State:** Solid slate (`#0F172A`) or primary emerald (`#16A34A`) with white text and no border.
- **Nutrient Tag:** Tinted pastel background matched to the macro (e.g., Protein chip: `rgba(59, 130, 246, 0.10)` fill, `#2563EB` text, bold `label-sm`).

### Cards & Meal Containers
- Modular white containers (`#FFFFFF`) featuring rounded-2xl (`1rem`) geometry, subtle hairline border, and Level 1 elevation.
- Includes collapsed and expanded meal sections with subtotal calorie summaries on the right and an intuitive swipe-to-delete or tap-to-add action trigger.

### Input Fields & Search
- Generous 48px height with 12px border radius.
- Background set to `#F1F5F9` (Slate 100) in default rest state; shifts to clean white with a 2px emerald focus ring (`#16A34A`) on interaction.
- Dedicated AI prompt search field includes a persistent teal sparkle icon (`#0D9488`) denoting natural language parsing capability.

### Progress Rings & Macro Visualizers
- **Calorie Overview:** Multi-layered concentric or segmented SVG ring. Outer track in muted neutral (`#E2E8F0`), active sweep filled with Emerald primary. Remaining calories highlighted in central `headline-xl` typography.
- **Macro Split Bars:** Tri-color linear stacked bar displaying Protein (`#3B82F6`), Carbs (`#F59E0B`), and Fat (`#A855F7`) proportionally, flanked by compact numerical readouts indicating current grams versus target limit.

### Bottom Navigation Bar
- Fixed mobile navigation dock with frosted glass backplane (`rgba(255, 255, 255, 0.90)`), 4-item balanced distribution with a center cutout/cradle accommodating the prominent circular FAB.
- Inactive items colored `#64748B`, transitioning to `#16A34A` upon selection with an accompanying subtle dot indicator.