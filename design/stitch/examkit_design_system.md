---
name: "ExamKit Design System"
description: "Trustworthy, high-clarity mobile utility design system for ExamKit, pairing deep civic navy with warm amber highlights on clean ice-tinted surfaces."
---

## Overview

ExamKit is a mobile-first utility application built for Indian students applying to government exams and entrance tests directly from their phones. The interface evokes **civic trust, calm focus, and practical clarity**—replacing intimidating, cluttered web portals and cyber-café workflows with a dependable, structured mobile companion.

The visual language blends **Corporate / Modern** structure with **high-clarity mobile utility**: a deep navy brand header anchors the top of the screen, crisp white cards sit on a cool ice-tinted canvas, and warm amber is reserved for primary form-preparation actions, active navigation pills, and section markers.

## Colors

The palette pairs **Deep Civic Navy** (`#0A2658`) for authority and primary navigation with **Warm Amber** (`#FEA619`) for high-priority form actions and status highlights, grounded on cool **Ice White** (`#F8F9FF`) and pure white card surfaces.

- **Primary & Primary Container:** Deep navy (`#0A2658` / `#001236`) anchors the rounded top header, primary buttons, and active tab icons.
- **Secondary & Amber Accent:** Warm amber (`#FEA619`) highlights the primary "Prepare an exam form" action banner, progress bars, and vertical section markers.
- **Surfaces & Cards:** Cool off-white (`#F8F9FF`) separates pure white (`#FFFFFF`) cards without heavy shadows.
- **Semantic Status:** Green (`#15803D`) indicates verified or ready items; red (`#BA1A1A`) signals urgent expiry or closing deadlines.

```yaml
colors:
  amber-soft: "#FEF3C7"
  on-amber-soft: "#92400E"
  blue-soft: "#EAF1FF"
  on-blue-soft: "#0A2658"
  teal-soft: "#CCFBF1"
  on-teal-soft: "#115E59"
  violet-soft: "#EDE9FE"
  on-violet-soft: "#5B21B6"
  rose-soft: "#FFE4E6"
  on-rose-soft: "#9F1239"
  indigo-soft: "#E0E7FF"
  on-indigo-soft: "#3730A3"
  navy-card: "#152E60"
  on-navy-card: "#FFFFFF"
  success: "#15803D"
  on-success: "#FFFFFF"
  success-container: "#DCFCE7"
  on-success-container: "#14532D"
  light:
    primary: "#0A2658"
    on-primary: "#FFFFFF"
    primary-container: "#0A2658"
    on-primary-container: "#FFFFFF"
    on-primary-muted: "#D9E2FF"
    secondary: "#855300"
    on-secondary: "#FFFFFF"
    secondary-container: "#FEA619"
    on-secondary-container: "#0B1C30"
    tertiary: "#280B00"
    on-tertiary: "#FFFFFF"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F8F9FF"
    on-background: "#0B1C30"
    surface: "#F8F9FF"
    surface-dim: "#CBDBF5"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#EFF4FF"
    surface-container: "#E5EEFF"
    surface-container-high: "#DCE9FF"
    surface-container-highest: "#D3E4FE"
    on-surface: "#0B1C30"
    surface-variant: "#E1E2ED"
    on-surface-variant: "#44464F"
    outline: "#757780"
    outline-variant: "#C5C6D1"
    inverse-surface: "#213145"
    inverse-on-surface: "#EAF1FF"
  dark:
    primary: "#B0C6FF"
    on-primary: "#152E60"
    primary-container: "#0A2658"
    on-primary-container: "#FFFFFF"
    on-primary-muted: "#B0C6FF"
    secondary: "#FFB95F"
    on-secondary: "#472A00"
    secondary-container: "#EE9800"
    on-secondary-container: "#0B1C30"
    tertiary: "#FFB692"
    on-tertiary: "#532204"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#031427"
    on-background: "#D3E4FE"
    surface: "#031427"
    surface-dim: "#031427"
    surface-bright: "#2A3A4F"
    surface-container-lowest: "#000F21"
    surface-container-low: "#0B1C30"
    surface-container: "#102034"
    surface-container-high: "#1B2B3F"
    surface-container-highest: "#26364A"
    on-surface: "#D3E4FE"
    surface-variant: "#44464F"
    on-surface-variant: "#C5C6D1"
    outline: "#8E909A"
    outline-variant: "#44464F"
    inverse-surface: "#D3E4FE"
    inverse-on-surface: "#213145"
```

## Typography

ExamKit uses **Mulish** for clear, approachable geometric headings and metric figures, **Instrument Sans** for crisp, legible mobile body copy and form labels, and **Source Code Pro** for tabular exam codes, pixel dimensions, and KB limits.

```yaml
typography:
  display-lg:
    fontFamily: "Mulish"
    fontSize: 36px
    fontWeight: 800
    lineHeight: 42px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Mulish"
    fontSize: 28px
    fontWeight: 800
    lineHeight: 34px
    letterSpacing: -0.3px
  headline-lg:
    fontFamily: "Mulish"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Mulish"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 26px
    letterSpacing: -0.1px
  title-lg:
    fontFamily: "Mulish"
    fontSize: 17px
    fontWeight: 700
    lineHeight: 22px
    letterSpacing: 0px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Instrument Sans"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 19px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-sm:
    fontFamily: "Source Code Pro"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

ExamKit uses a **mobile-first fluid single-column layout** (390px target viewport) with a 2-column grid for Quick Tools and readiness metric cards. A strict **4px / 8px spacing scale** keeps card padding, section gaps, and bottom navigation height predictable and thumb-friendly.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 20px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy relies on **tonal surface separation and subtle 1px hairline borders** (`outline-variant` at low opacity) rather than heavy drop shadows. The deep navy top header uses a `rounded-b-xl` (24px) bottom edge to anchor the screen, while white content cards sit cleanly above the `#F8F9FF` canvas with minimal ambient elevation.

## Shapes

Cards and action banners use generous, friendly **16px (`lg`)** corners, while inner icon badges and chips use **12px (`md`)** or **full pill (`9999px`)** radii. The top navy header curves gently at the bottom (`24px`).

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions are **crisp, immediate, and restrained**—built for utility speed on mid-range Android devices. Tap states respond within 100ms, while sheets and progress bars ease smoothly without decorative looping.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Brand Mark, Progress & Trust Patterns

- **App Logo:** Uses the **Kinetic Ribbon** mark (`images/examkit_logo_funky_4.jpg`) in a compact rounded badge (`rounded-md`) on Welcome Sign-In, Cloud Backup Passphrase, and the Home Dashboard header.
- **On-Phone Encryption & Privacy:** Core trust surfaces (Welcome Sign-In, Cloud Backup, Profile, Vault, My files) display an `Encrypted on phone` pill (`bg-navy-card` with amber `encrypted` icon) or `bg-success-container` reassurance banner stating that documents stay encrypted on the device and are never auto-uploaded to any server without explicit backup.
- **Circular Progress Rings:** Readiness metrics (`Profile`, `For exam forms`, `Certificates & IDs`) on Home Dashboard, Profile, and Document Vault use round `48×48` SVG progress rings with a warm amber (`secondary-container`) active arc and `tabular-nums` center ratio/percentage.
- **Navigation Dock & Sub-Screens:** Top-level destinations (`Home`, `Exams`, `Tools`, `Vault`, `Profile`) share a floating 5-tab bottom navigation dock with an amber active pill. Focused utility and detail screens (`My files`, `Exam Detail`, `Form Autofill`, `Photo Resizer`) use a contextual deep-navy header with a `bg-navy-card` back button.

## Voice & Content Strategy

- **Tone of voice:** Clear, reassuring, and practical—written in plain English that translates cleanly into Hindi, Marathi, Bengali, Tamil, and Telugu. Avoid bureaucratic jargon or marketing fluff.
- **Capitalisation:** Sentence case for headings, buttons, and labels (e.g., `"Prepare an exam form"`, `"Jobs open now: 3"`).
- **Terminology:** Use `"Vault"` for untouched original certificates and IDs, `"My files"` for generated/exported tool outputs (resized photos, A4 print sheets, compressed/merged PDFs), `"Profile"` for saved personal/education details, `"Exam kit"` for exam-ready bundled files, and `"Official notice"` for recruiting-body links.
- **Action labels:** Direct verb phrases (`"Fill forms"`, `"Resize photo"`, `"Open official website"`).
- **Numbers & dates:** Use `tabular-nums` for percentages (`65%`), counts (`2/4`), KB/px specs (`20–50 KB`), and short Indian date format (`18 Jan 2027`).

## Do's and Don'ts

- **Do** use soft-tinted semantic icon tiles (`bg-teal-soft`, `bg-blue-soft`, `bg-amber-soft`, `bg-indigo-soft`, `bg-violet-soft`, `bg-rose-soft`) to differentiate tools, exam categories, and file types.
- **Do** use `card-interactive-2` for white interactive cards; reserve `card-interactive` strictly for warm amber action banners.
- **Do** reassure users before destructive actions in `My files` that deleting an exported file leaves the original document untouched in `Vault`.
- **Don't** use generic Tailwind palette classes (`bg-blue-500`, `text-2xl`) or arbitrary hex values; always reference `DESIGN.md` / `tailwind.config.js` tokens.
- **Don't** use yellow/amber selection states for multi-select goal cards where deep navy/blue (`border-light-primary` on `bg-light-surface-container-low`) is established.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
