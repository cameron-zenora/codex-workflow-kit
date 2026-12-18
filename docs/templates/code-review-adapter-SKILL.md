---
name: code-review
description: Project adapter for review-work. Use for this project's language, framework, build commands, hard stops, and release-safety checks.
---

# Code Review Adapter

Use the generic `review-work` skill for the review method. This adapter adds project-specific commands, hard stops, and target awareness.

## Quick Commands

```bash
# Focused tests
<test command>

# Typecheck
<typecheck command>

# Lint
<lint command>

# Build
<build command>
```

## Project-Specific Checks

- <Framework or language risk, such as threading, async, data integrity, lifecycle, caching, file I/O, or security.>
- <Permission, auth, or tenant boundary that must not regress.>
- <Generated files, migrations, schema files, or version sync rules.>
- <UI, accessibility, browser, or device checks that matter for this project.>
- <Deployment or release-safety concern.>

## Hard Stops

- Do not approve changes that expose secrets, tokens, private paths, or customer data.
- Do not approve generated artifact edits unless the source and regeneration command are included.
- Do not approve release, migration, or destructive data changes without explicit task scope.

## Review Output

Follow `review-work`: findings first, ordered by severity, with tight file and line references. Keep summaries brief.

## Safety Rules

1. Prepare feedback for user review before posting comments externally.
2. Use the PR author's language when drafting PR responses.
3. Separate must-fix findings from taste, polish, and follow-up suggestions.
