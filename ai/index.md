---
layout: stack
title: uFawkesAI
stack_name: uFawkesAI
stack_color: green
description: "uFawkesAI — an AI-SDLC template for Claude Code, Copilot, Cursor and Codex. One AGENTS.md, DORA AI Capabilities built in."
hero: Make your AI agent work the way DORA research says high performers work.
summary: A GitHub template with one AGENTS.md every agent reads, four agents that split planning, building, checking and shipping, and CI guardrails.
coming_soon: false
repo_url: https://github.com/paruff/uFawkesAI
repo_name: paruff/uFawkesAI
features:
  - One AGENTS.md that Claude Code, Copilot, Cursor, Codex and Gemini CLI all load
  - Four agents, each with its own limits: planner, builder, verifier and operator
  - Six stages from plan to maintain, each ending in a file the next stage reads
  - CI that blocks oversized PRs and flags stale docs
  - A weekly metrics script for rework rate, PR revision rate and CI cycle time
quick_start:
  - gh repo create my-project --template paruff/uFawkesAI --private --clone
  - cd my-project
  - claude # or open it in Copilot, Cursor or Codex; AGENTS.md loads automatically
compose_with:
  - name: uFawkesPipe
    url: /pipe/
    description: Run the agent's changes through CI/CD with security checks built in.
  - name: uFawkesDojo
    url: https://dojo.ufawkes.dev/
    description: Practice the workflow in a hands-on lab.
---

## Where this stands

v3.3.1 is released. See the [v3.3.1 release](https://github.com/uFawkes/uFawkesAI/releases/tag/v3.3.1) and the [suite release plan](https://github.com/paruff/uFawkes.dev/blob/main/docs/ai-sdlc/suite-release/plan.md).
