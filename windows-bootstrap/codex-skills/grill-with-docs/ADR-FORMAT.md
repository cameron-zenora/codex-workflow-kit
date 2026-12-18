# ADR Format

Create ADRs only for decisions that are hard to reverse, surprising without context, and the result of a real trade-off.

Use the repo's existing ADR style if it has one. Otherwise use:

```markdown
# <Decision Title>

## Status

Proposed | Accepted | Superseded

## Context

<Forces, constraints, alternatives, and why this decision matters.>

## Decision

<The decision we are making.>

## Consequences

- <Positive outcome.>
- <Trade-off or cost.>
- <Follow-up needed, if any.>
```

Skip the ADR if the choice is reversible, obvious from the code, or not the result of a meaningful trade-off.
