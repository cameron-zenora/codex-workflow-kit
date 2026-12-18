---
name: tired-user-ui-pass
description: Use when creating a PRD for a UI or UX pass, polish pass, redesign pass, frontend clarity review, or product improvement plan focused on tired, distracted, low-energy users aged roughly 15 through 70 who need clear screens, obvious next actions, readable content, forgiving flows, and accessible controls across mobile and desktop.
---

# Tired User UI Pass

## Purpose

Create a practical PRD for making an interface usable by someone who is tired, distracted, impatient, or worried about making a mistake.

This does not mean the user is unintelligent. It means the product is being used in real life, where attention is limited and the screen must carry more of the burden.

The core standard:

> In three seconds, a tired user should know what this screen is for and what to do next.

## Default Output

Output a PRD, not implementation changes.

If the workspace has `docs/prds/`, save the PRD there as `YYYY-MM-DD-tired-user-ui-pass.md` or a more specific descriptive filename. If there is no obvious docs location, write the PRD inline and say where it should be saved.

Do not create issue files, edit app code, or redesign screens unless the user explicitly asks for that after the PRD.

## Workflow

1. Identify the UI surface
   - Determine the page, flow, component, app area, screenshot, or prototype being assessed.
   - Inspect relevant code, screenshots, routes, or existing product docs when available.
   - Ask one question only if the target workflow cannot be inferred. Otherwise, state assumptions in the PRD.

2. Define the tired-user context
   - Capture who is using the UI, what they are trying to complete, and what conditions reduce attention.
   - Account for users aged roughly 15 through 70 without relying on age-coded language or interaction patterns.
   - Include device context when known: mobile, desktop, tablet, one-handed use, poor lighting, keyboard use, or assistive tech.

3. Audit the current experience
   - Run the three-second test: can the user tell what the screen is for and what to do next?
   - Check next-action hierarchy, readability, state clarity, error recovery, form friction, responsive behavior, and accessibility basics.
   - Identify where the user must infer, compare, decode, remember, or worry.

4. Turn findings into requirements
   - Convert each meaningful friction point into a product requirement with acceptance criteria.
   - Prefer requirements that are specific enough for an implementation agent to build and test.
   - Keep recommendations aligned with the existing product style, component system, and workflow language.

5. Prepare the handoff
   - Include a test plan that covers desktop, mobile, keyboard, basic screen-reader labeling, loading, empty, error, disabled, and success states.
   - Include open questions only when they materially affect product behavior.
   - Make the PRD ready to feed into `break-prd-to-issues`.

## Tired User Lens

Write the PRD as if the user is thinking:

- "I do not have much energy."
- "Tell me what matters now."
- "Do not make me compare five options."
- "Do not make me decode internal wording."
- "Do not hide the thing I need."
- "Let me recover if I tap the wrong thing."
- "Make this readable without perfect eyesight."

The age range of 15 through 70 means the UI should avoid age-coded assumptions:

- Avoid slang, tiny type, subtle contrast, icon-only meaning, and hover-only affordances.
- Support touch, mouse, keyboard, and screen-reader use where relevant.
- Prefer plain language over internal product, database, or business-process terms.
- Use stable layouts and predictable controls that do not shift while the user acts.

## PRD Structure

Use this structure unless the repository already has a stronger PRD template:

```markdown
# Tired User UI Pass: <surface or feature>

status: draft
date: YYYY-MM-DD
owner: TBD

## Context

## Problem

## Target Users And Conditions

## Goals

## Non-Goals

## Current UI Findings

| Severity | Surface | Tired-user failure | Recommended requirement |
| --- | --- | --- | --- |

## Product Requirements

### REQ-1: <requirement name>

Description:

Acceptance criteria:

## Copy And Content Requirements

## Accessibility And Responsive Requirements

## Analytics Or Success Signals

## Test Plan

## Risks

## Open Questions

## Suggested Issue Breakdown
```

## Severity Guide

Use this severity model for current UI findings:

- `P0`: The user can easily complete the wrong action, lose work, or get stuck.
- `P1`: The correct next action is not obvious within three seconds.
- `P2`: The UI is readable but too dense, ambiguous, inconsistent, or tiring.
- `P3`: Polish that improves confidence, rhythm, or accessibility but does not block the task.

## Requirement Quality Bar

Good requirements for this skill:

- Name the user-facing behavior, not only the visual treatment.
- Make the next action obvious for each major state.
- Use literal action labels where consequences matter.
- Explain blockers in user language and place recovery actions nearby.
- Preserve user work through validation errors, navigation, and refresh where practical.
- Cover empty, loading, error, disabled, success, and partially complete states.
- Avoid long explanatory copy where a better label, state, layout, or control would solve the problem.

## Output Rules

The PRD should be actionable, concise, and specific to the observed UI. Avoid generic UX advice unless it is tied to a requirement.

Separate observed problems from proposed requirements. Include screen, route, component, or file references when known.

When there is an unresolved tradeoff, include the recommended default and why it best serves a tired user.
