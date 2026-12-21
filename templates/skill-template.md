# Skill template

Use this structure for every skill. Keep the body short enough that an agent can execute it without guessing.

```yaml
---
name: <folder-name>
description: <what it does + when to use it>
keywords: [<routing terms>]
not_for: [<nearby cases that belong elsewhere>]
on_success: [<next skill(s)>]
on_failure: [<recovery skill(s)>]
requires_rules:
  - <rule path>
---
```

## Purpose

State the outcome in one or two sentences.

## Inputs

List the exact files, state, decisions, or user information required before starting.

## Steps

Use numbered, executable steps. Each step should say what to inspect or change and how to know it is complete. Put hard stops before the relevant step.

## Output

List the artifact(s), state update, and verification evidence that must exist when the skill finishes.

## Failure recovery

State what to do when an input, gate, or verification fails. Link to the next skill instead of inventing a parallel flow.

## Pressure scenarios

Include at least two short cases: urgent deadline and sunk-cost/"just do it" pressure. The response must preserve gates and explain the smallest safe path.
```
