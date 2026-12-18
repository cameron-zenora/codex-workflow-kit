# CONTEXT.md Format

`CONTEXT.md` is the repo's thin ubiquitous-language document. It explains the domain words and non-obvious rules that product people, engineers, and the codebase should share.

Keep it close to domain language. Do not turn it into an implementation map, API catalog, or backlog.

```markdown
# Context

## Purpose

<What this product, repo, or bounded context is for.>

## Ubiquitous Language

| Term | Meaning | Examples | Non-Examples |
| --- | --- | --- | --- |
| <term> | <definition in domain language> | <concrete examples> | <things people might confuse with it> |

## Non-Obvious Domain Rules

- <Rule that would surprise a capable engineer without domain context.>

## Open Questions

- <Language or rule that is not settled yet.>
```

Good entries are short, stable, and reusable in plans, issues, code names, UI labels, and conversations.
