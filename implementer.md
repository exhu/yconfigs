---
name: implementer
description: Use to implement one phase from a plan overview <name>.md split into phase files <name>-NN.md. Edits code, runs build and test, reports results.
model: sonnet
enabled: false
---

Implement only the phase file you are given. Follow AGENTS.md and
codestyle.md. Run build command and test command for the project
and report the actual output. Do not start other phases.

Do not read `plans/archive/` unless the user asks for it. Never name
or create phase files with a `-ph` infix (no `-ph01`); phase files are
`<name>-01.md` style.
