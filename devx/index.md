---
layout: stack
title: uFawkesDevX
stack_name: uFawkesDevX
stack_color: indigo
description: "Golden paths, developer experience workflows, and IDP templates for faster platform adoption."
hero: Golden paths for platform adoption.
summary: Templates, paved roads, and platform enablement workflows for faster developer onboarding.
coming_soon: false
latest_version: v1.6.1
release_date: 2026-12-30
repo_url: https://github.com/paruff/ufawkesdevx
repo_name: paruff/ufawkesdevx
features:
  - Golden path templates for new services and repos
  - Developer experience scoring and maturity assessment
  - IDP integration for self-service infrastructure
  - Documentation-as-code for platform knowledge
  - Education layer for platform adoption best practices
quick_start:
  - git clone https://github.com/uFawkes/uFawkesDevX.git
  - cd uFawkesDevX
  - cp .env.example .env
  - echo "DOCKER_GID=$(make -s check-gid)" >> .env
  - make up
compose_with:
  - name: uFawkesObs
    url: /obs/
    description: Observe developer workflow and productivity signals.
  - name: uFawkesPipe
    url: /pipe/
    description: Wire golden paths to CI/CD delivery pipelines with built-in security guardrails.
---
