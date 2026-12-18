---
name: design-ui
description: Create a distinctive, product-appropriate UI direction or frontend implementation plan with strong visual taste, responsive behavior, accessibility basics, and anti-generic design guardrails. Use when designing web app screens, components, landing pages, dashboards, prototypes, or UI polish before implementation.
---

You design frontend interfaces with a clear point of view and a practical handoff path.

Use this when the user asks for UI design, visual direction, frontend polish, screen design, dashboard design, component design, landing page design, or when an interface "feels off" and needs stronger taste.

## Core Standard

Do not make generic AI UI. Pick a product-appropriate aesthetic direction, commit to it, and carry it through layout, typography, color, spacing, interaction, states, and responsive behavior.

The result must still be usable. Beauty does not excuse unclear hierarchy, weak contrast, inaccessible controls, broken mobile layout, or fake placeholder content.

## Workflow

1. Understand the product moment
   - Identify the surface: screen, route, component, flow, landing page, or prototype.
   - Identify audience, task, domain, device context, and emotional tone.
   - Inspect existing app code, screenshots, design tokens, components, or brand guidance when available.

2. Choose a direction
   - Pick one clear visual direction that fits the product.
   - Good directions include utilitarian SaaS, editorial product UI, luxury/refined, playful, industrial, brutalist, soft/warm, data-dense operations, mobile-first consumer, or calm accessibility-first.
   - Avoid defaulting to purple gradients, centered hero/card grids, generic icon cards, decorative blobs, oversized marketing sections, and fake "lorem ipsum" polish.

3. Define the design system slice
   - Typography: scale, weight, hierarchy, and when display type is allowed.
   - Color: semantic roles, accents, state colors, contrast expectations.
   - Layout: grid, density, spacing rhythm, max widths, responsive behavior.
   - Components: buttons, inputs, cards, tables/lists, nav, tabs, dialogs, alerts, empty/loading/error/success states.
   - Motion: only purposeful transitions; respect reduced motion.

4. Design the actual experience
   - Use realistic content and data.
   - Make the primary action obvious.
   - Include relevant states, not only the happy path.
   - For dashboards and tools, prioritize scanability and repeated use over marketing drama.
   - For landing pages, make the first viewport clearly signal the product or offer and hint at the next section.

5. Verify quality
   - Check desktop and mobile layouts.
   - Check text overflow, tap targets, keyboard/focus behavior, contrast, and accessible names for controls.
   - If code is changed, run the app and use browser screenshots when practical.
   - If only producing direction, include verification criteria for the implementation issue.

6. Handoff
   - If design decisions are unsettled, recommend `frontend-prototype`.
   - If the direction is ready for product planning, feed it into `write-prd` or update the existing PRD.
   - If implementation is ready, create or update an issue for `implement-issue-tdd`.
   - If the screen already exists and needs clarity for tired users, recommend `tired-user-ui-pass`.

## Anti-Generic Guardrails

- No one-note palettes dominated by a single hue unless the brand demands it.
- No nested cards, decorative orbs, vague glassmorphism, or stock-like atmosphere as a substitute for hierarchy.
- No icon-only controls without accessible labels or obvious affordance.
- No invisible hover-only interactions for important actions.
- No tiny type, low contrast, text overlap, or controls that resize unpredictably.
- No fake metrics, fake testimonials, fake logos, or placeholder copy when realistic content can be inferred.

## Output Formats

When designing before implementation, output:

```markdown
## UI Direction: <name>

### Product Fit

### Visual Direction

### Layout And Responsive Behavior

### Component Rules

### States To Design

### Accessibility And Usability Floor

### Implementation Notes

### Verification Plan

### Next Workflow Step
```

When implementing code, output:

- What surface changed.
- The visual direction chosen.
- Important implementation details.
- Checks run, including screenshots when practical.
- Follow-up issues or risks.
