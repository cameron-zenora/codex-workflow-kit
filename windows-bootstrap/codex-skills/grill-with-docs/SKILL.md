---
name: grill-with-docs
description: Grilling session that challenges your plan against the existing domain model, sharpens terminology, and updates documentation (CONTEXT.md, ADRs) inline as decisions crystallize. Use when a user wants to stress-test codebase work against the project's language and documented decisions.
---

Interview me relentlessly about every aspect of this plan until we reach a shared understanding. Walk down each branch of the design tree, resolving dependencies between decisions one-by-one. For each question, provide your recommended answer.

Ask the questions one at a time, waiting for feedback on each question before continuing.

If a question can be answered by exploring the codebase, explore the codebase instead.

Prefer questions that expose hidden product, architecture, testing, rollout, data, permission, UX, domain-language, or operational decisions.

## Domain Awareness

During codebase exploration, also look for existing documentation:

- `CONTEXT.md` at the repo root.
- `CONTEXT-MAP.md` at the repo root.
- `CONTEXT.md` inside a bounded context such as `src/billing/CONTEXT.md`.
- ADRs under `docs/adr/` near the repo root or inside a bounded context.
- Lowercase variants such as `context.md` or `docs/adrs/` if the repo already uses them.
- Local agent guidance such as `AGENTS.md`, `CLAUDE.md`, `.cursorrules`, or README files near the affected code.

Use those docs as shared vocabulary. If they conflict with the code, surface the tension before proceeding.

If no `CONTEXT.md` exists, say so briefly and use `CONTEXT.md` at the repo root as the default place to capture shared language once terms settle.

### File Structure

For a single bounded context, prefer this layout:

```text
/
|-- CONTEXT.md
|-- docs/
|   `-- adr/
`-- src/
```

If `CONTEXT-MAP.md` exists at the root, the repo has multiple contexts. The map points to where each one lives:

```text
/
|-- CONTEXT-MAP.md
|-- docs/
|   `-- adr/              system-wide decisions
`-- src/
    |-- ordering/
    |   |-- CONTEXT.md
    |   `-- docs/adr/     context-specific decisions
    `-- billing/
        |-- CONTEXT.md
        `-- docs/adr/
```

Create files lazily, only when you have something to write. If no `CONTEXT.md` exists, create one when the first stable term or rule is agreed. If no `docs/adr/` exists, create it when the first ADR is needed.

## During The Session

### Challenge Against The Glossary

- Challenge fuzzy, overloaded, or inconsistent terms against existing docs and code.
- Ask for concrete scenarios, examples, and non-examples when a term is unclear.
- Prefer domain terms that can become file names, variable names, route names, UI labels, and issue language.
- Cross-reference the codebase before inventing a new term.
- When the user states how something works, check whether the code agrees. If you find a contradiction, surface it directly.

### Update CONTEXT.md Inline

When a term is resolved, update `CONTEXT.md` right there. Do not batch these up. Capture them as they happen.

Use the format in `CONTEXT-FORMAT.md`.

Do not couple `CONTEXT.md` to implementation details. Only include terms and rules that are meaningful to domain experts, product people, and engineers.

### Offer ADRs Sparingly

Only offer to create an ADR when all three are true:

1. Hard to reverse: the cost of changing your mind later is meaningful.
2. Surprising without context: a future reader will wonder why it was done this way.
3. The result of a real trade-off: there were genuine alternatives and one was picked for specific reasons.

If any of the three is missing, skip the ADR. Use the format in `ADR-FORMAT.md`.

## Stop Condition

When the idea is clear enough to proceed, summarize:

- decisions made
- shared language added or changed
- ADRs added or recommended
- negative decisions and non-goals
- unresolved questions
- recommended next step, usually `write-prd`
