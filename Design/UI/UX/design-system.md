# Copper Finch / Akadi Design System

**Product:** Akadi: Student Hub (code name: Copper Finch)  
**Scope:** Shared UI/UX foundations, CSS design tokens, and base components for `copper-finch-web`.  
**Single source of truth for implementation:** `copper-finch-web/app/assets/css/tokens.css`. All styles, layouts, and components in `copper-finch-web` must consume these CSS custom properties rather than hardcoding colors, spacing, radii, or font sizes.

---

## 1. Design Principles

1. **Calm academic clarity:** Warm paper surfaces and high-contrast ink keep dense grade tables, policies, and checklists easy to read without visual noise.
2. **Privacy-by-design assets:** Use system font stacks (`system-ui`, `ui-monospace`) and inline SVG icons so pages never make third-party CDN or font requests.
3. **Accessible by default:** Every interactive control meets WCAG 2.1 AA contrast (`>= 4.5:1` for normal text, `>= 3:1` for large text and UI boundaries), supports keyboard navigation, and shows a visible focus ring.
4. **Token-driven consistency:** Every color, spacing step, font size, radius, and shadow maps 1-to-1 to a `--cf-*` custom property in `tokens.css`.

---

## 2. Color Tokens

### Brand & Surfaces

| Token | Value | Usage |
| --- | --- | --- |
| `--cf-color-bg` | `#FAF8F5` | Page canvas background (warm paper) |
| `--cf-color-surface` | `#FFFFFF` | Cards, modals, sticky header, tables |
| `--cf-color-surface-subtle` | `#F2EEE8` | Secondary containers, table headers, callout fills |
| `--cf-color-surface-hover` | `#EAE4DB` | Hover state for subtle surfaces |
| `--cf-color-text` | `#182026` | Primary body and heading copy |
| `--cf-color-text-muted` | `#4B5563` | Captions, metadata, helper copy |
| `--cf-color-text-inverse` | `#FFFFFF` | Text on accent/dark buttons and badges |

### Brand Accents

| Token | Value | Usage |
| --- | --- | --- |
| `--cf-color-accent` | `#A84A24` | Primary Copper Finch actions, active highlights, brand mark |
| `--cf-color-accent-hover` | `#8C3B1B` | Primary button hover/active state |
| `--cf-color-accent-soft` | `#F9EBE4` | Soft copper tint for badges and highlighted notices |
| `--cf-color-accent-ink` | `#7C3215` | High-contrast text on `--cf-color-accent-soft` |
| `--cf-color-secondary` | `#1B5E5A` | Secondary academic teal for links and supporting actions |
| `--cf-color-secondary-soft` | `#E6F2F1` | Soft teal tint for informational pills |

### Borders & Focus

| Token | Value | Usage |
| --- | --- | --- |
| `--cf-color-border` | `#DFD8CE` | Default card, divider, and table borders |
| `--cf-color-border-strong` | `#C5BCB0` | Input borders, emphasized dividers |
| `--cf-color-focus` | `#A84A24` | Focus outline color |
| `--cf-shadow-focus` | `0 0 0 3px rgba(168, 74, 36, 0.3)` | Accessible keyboard focus halo |

### Semantic Status

| Token | Value | Usage |
| --- | --- | --- |
| `--cf-color-success` | `#166534` | Passing/verified/active confirmation text |
| `--cf-color-success-soft` | `#ECFDF5` | Success callout/badge background |
| `--cf-color-success-border` | `#BBF7D0` | Success border |
| `--cf-color-warning` | `#92400E` | Pending (`INC`), caution, or review-needed text |
| `--cf-color-warning-soft` | `#FFFBEB` | Warning callout/badge background |
| `--cf-color-warning-border` | `#FDE68A` | Warning border |
| `--cf-color-danger` | `#991B1B` | Destructive actions (data deletion), errors |
| `--cf-color-danger-hover` | `#7F1D1D` | Destructive button hover |
| `--cf-color-danger-soft` | `#FEF2F2` | Danger callout/badge background |
| `--cf-color-danger-border` | `#FECACA` | Danger border |
| `--cf-color-info` | `#1E40AF` | Neutral informational state text |
| `--cf-color-info-soft` | `#EFF6FF` | Info callout/badge background |
| `--cf-color-info-border` | `#BFDBFE` | Info border |

---

## 3. Typography

### Font Families

- `--cf-font-sans`: `system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif`
- `--cf-font-mono`: `ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", "Courier New", monospace`

### Type Scale & Line Heights

| Token | Size | Line Height Token | Ratio | Role |
| --- | --- | --- | --- | --- |
| `--cf-text-xs` | `0.75rem` (12px) | `--cf-leading-tight` | `1.35` | Legal metadata, badges, table tags |
| `--cf-text-sm` | `0.875rem` (14px) | `--cf-leading-normal` | `1.5` | Footer links, captions, table cells |
| `--cf-text-base` | `1rem` (16px) | `--cf-leading-relaxed` | `1.65` | Body copy and policy prose |
| `--cf-text-lg` | `1.125rem` (18px) | `--cf-leading-normal` | `1.5` | Lead paragraphs, card subheadings |
| `--cf-text-xl` | `1.25rem` (20px) | `--cf-leading-snug` | `1.35` | Section subheadings (`h3`) |
| `--cf-text-2xl` | `1.5rem` (24px) | `--cf-leading-snug` | `1.25` | Major policy section headings (`h2`) |
| `--cf-text-3xl` | `2rem` (32px) | `--cf-leading-tight` | `1.2` | Page titles (`h1`) |
| `--cf-text-4xl` | `2.5rem` (40px) | `--cf-leading-tight` | `1.12` | Landing hero headline |

### Font Weights

- `--cf-weight-regular`: `400`
- `--cf-weight-medium`: `500`
- `--cf-weight-semibold`: `600`
- `--cf-weight-bold`: `700`

---

## 4. Spacing, Layout, Radii, and Elevation

### Spacing Scale (`4px` base unit)

| Token | Value | Typical Use |
| --- | --- | --- |
| `--cf-space-1` | `0.25rem` (4px) | Tight inline gaps, badge padding |
| `--cf-space-2` | `0.5rem` (8px) | Icon-to-label gap, compact stack |
| `--cf-space-3` | `0.75rem` (12px) | Table cell vertical padding, small control gaps |
| `--cf-space-4` | `1rem` (16px) | Standard component gap, button horizontal padding |
| `--cf-space-5` | `1.25rem` (20px) | Compact card padding |
| `--cf-space-6` | `1.5rem` (24px) | Standard card padding, section gaps |
| `--cf-space-8` | `2rem` (32px) | Between policy sections |
| `--cf-space-10` | `2.5rem` (40px) | Page header spacing |
| `--cf-space-12` | `3rem` (48px) | Main content top/bottom padding |
| `--cf-space-16` | `4rem` (64px) | Hero section vertical breathing room |

### Layout Widths & Z-Index

| Token | Value | Role |
| --- | --- | --- |
| `--cf-container-max` | `72rem` (1152px) | Global navbar, footer, and grid max width |
| `--cf-prose-max` | `50rem` (800px) | Policy reading column max width |
| `--cf-z-header` | `20` | Sticky navigation bar |
| `--cf-z-banner` | `30` | One-time bottom cookie notice |
| `--cf-z-modal` | `50` | Manage Cookies modal dialog |

### Radii & Shadows

| Token | Value | Role |
| --- | --- | --- |
| `--cf-radius-sm` | `0.375rem` (6px) | Badges, inline code, compact inputs |
| `--cf-radius-md` | `0.625rem` (10px) | Buttons, alerts, table containers |
| `--cf-radius-lg` | `0.875rem` (14px) | Cards, cookie banner, modals |
| `--cf-radius-pill` | `9999px` | Status pills, toggle tracks |
| `--cf-shadow-sm` | `0 1px 2px rgba(24, 32, 38, 0.06)` | Cards and header elevation |
| `--cf-shadow-md` | `0 6px 18px rgba(24, 32, 38, 0.1)` | Floating cookie notice |
| `--cf-shadow-lg` | `0 16px 40px rgba(24, 32, 38, 0.18)` | Modal dialog |

---

## 5. Base Components

All base components live in `copper-finch-web/app/components/` and prefix with `Cf` (Copper Finch) or `Site` for chrome shells.

1. **`CfButton`**: Supports `variant` (`primary`, `secondary`, `outline`, `ghost`, `danger`), `size` (`sm`, `md`, `lg`), and polymorphic rendering (`button`, external/mailto `a`, or `NuxtLink` via `to`/`href`). Minimum hit target height `2.5rem` (`40px`) for `md`.
2. **`CfCard`**: Surface container with `--cf-color-surface` (or `--cf-color-surface-subtle` via `subtle` prop), `--cf-color-border`, `--cf-radius-lg`, and optional header/footer slots.
3. **`CfBadge`**: Compact pill label (`neutral`, `accent`, `success`, `warning`, `danger`, `info`) for indicating implementation status (e.g., `Active now` vs `Planned`) and cookie category lock status (`Always active`).
4. **`CfAlert`**: Semantic callout box (`info`, `warning`, `success`, `danger`) with optional title slot for legal disclaimers, local guest storage notices, and pre-launch review notes.
5. **`CfToggle`**: Accessible switch backed by `<input type="checkbox">` with label, description, and `locked` (disabled + always-on) state for cookie preference categories.
6. **`CfModal`**: Accessible dialog (`role="dialog"`, `aria-modal="true"`, `Escape` to close, backdrop click to close, dedicated close button) for the **Manage Cookies** popup.
7. **`SiteHeader`**: Sticky navigation bar containing the Copper Finch / Akadi SVG mark and product name on the left linking to `/`, plus public navigation links on the right.
8. **`SiteFooter`**: Global footer rendered on every page containing compliance links (`/privacy`, `/terms`, `/cookies`, `/data-deletion`), the **Manage Cookies** popup trigger button, and the copyright statement.
9. **`CookieNotice`**: Non-blocking one-time bottom notice shown until a consent choice is saved, offering **Accept all**, **Essential only**, and **Manage cookies** actions.
