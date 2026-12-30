---
layout: page
title: "Compatibility: stack versions"
description: Which release of each uFawkes stack is current, and which versions of the other stacks it has been verified with.
og_title: "Compatibility: stack versions"
og_description: Current release of each uFawkes stack and what it has been verified with.
og_type: website
---

Each uFawkes stack is released on its own. This page lists the current
release of every stack and which versions of the other stacks it has been
verified with. **"Standalone only"** means the stack has been tested by
itself and nothing else.

A stack's first **verified** release is the first version that passes its
release criteria in the suite plan; a tag alone is "released, not yet
verified". A blank or "not yet verified" entry means exactly that. Nothing on this page
is inferred. **Dev image** is the devcontainer image (the uFawkes CDE,
`ghcr.io/paruff/fawkes-space`) the release was built and tested in.

## Current releases

| Stack                                    | Current release                                                      | Status                                                                                                                                                                                                                                                                                                                     | Verified with                                                                                                                                                                                                                                    | Dev image                                                                                       |
| ---------------------------------------- | -------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------- |
| [uFawkesAI](/ai/)                        | [v3.3.0](https://github.com/uFawkes/uFawkesAI/releases/tag/v3.3.0)   | Released                                                                                                                                                                                                                                                                                                                   | Not yet verified at v3.3.0. At v3.2.0: uFawkesObs v1.2.0, a delivery event reaches Loki and the DORA metrics ([evidence](https://github.com/uFawkes/uFawkesDojo/actions/runs/52342336681))                                                       | [`fawkes-space:2.2.0`](https://github.com/users/paruff/packages/container/package/fawkes-space) |
| [uFawkesObs](/obs/)                      | [v1.2.2](https://github.com/uFawkes/uFawkesObs/releases/tag/v1.2.2)  | Released; its install steps pass on a clean Linux host ([evidence](https://github.com/uFawkes/uFawkesObs/actions/runs/52813571631)). It fixes two empty disk panels and a false disk alert on a Mac with Docker Desktop ([fix](https://github.com/uFawkes/uFawkesObs/pull/845)); the whole stack has not been re-run there | Not yet verified at v1.2.2. At v1.2.0: uFawkesDevX v1.5.0 and uFawkesAI v3.2.0: their deployment events are accepted and counted ([evidence](https://github.com/uFawkes/uFawkesDojo/actions/runs/52342336681))                                   | [`fawkes-space:2.2.0`](https://github.com/users/paruff/packages/container/package/fawkes-space) |
| [uFawkesPipe](/pipe/)                    | [v3.1.2](https://github.com/uFawkes/uFawkesPipe/releases/tag/v3.1.2) | Released; the standalone stack passes its tests on a clean Linux host ([evidence](https://github.com/uFawkes/uFawkesPipe/actions/runs/52330767293))                                                                                                                                                                        | Not yet verified at 3.x. At v2.0.0: uFawkesObs v1.0.1, a generated pipeline's `notify-obs` event was accepted with HTTP 201 ([evidence](https://github.com/uFawkes/uFawkesPipe/releases/tag/v2.0.0))                                             | [`fawkes-space:2.2.0`](https://github.com/users/paruff/packages/container/package/fawkes-space) |
| [uFawkesDevX](/devx/)                    | [v1.6.0](https://github.com/uFawkes/uFawkesDevX/releases/tag/v1.6.0) | Released; the stack builds, starts and passes its tests on a clean Linux host ([evidence](https://github.com/uFawkes/uFawkesDevX/actions/runs/52816573968))                                                                                                                                                                | Not yet verified at v1.6.0. At v1.5.0: uFawkesObs v1.2.0, `make deploy` events are accepted, but going back to an older commit isn't counted, which v1.6.0 changes ([evidence](https://github.com/uFawkes/uFawkesDojo/actions/runs/52342336681)) | [`fawkes-space:2.2.0`](https://github.com/users/paruff/packages/container/package/fawkes-space) |
| [uFawkesDojo](https://dojo.ufawkes.dev/) | [v0.3.0](https://github.com/uFawkes/uFawkesDojo/releases/tag/v0.3.0) | Released                                                                                                                                                                                                                                                                                                                   | The labs run on uFawkesObs v1.2.0, uFawkesDevX v1.5.0 and uFawkesPipe v3.1.1 ([evidence](https://github.com/uFawkes/uFawkesDojo/actions/runs/52342336681))                                                                                       | [`fawkes-space:2.2.0`](https://github.com/users/paruff/packages/container/package/fawkes-space) |
| [fawkes](/fawkes/)                       | [v0.4.6](https://github.com/uFawkes/fawkes/releases/tag/v0.4.6)      | Alpha, and still a pre-release. In 0.4, Python, Java and JavaScript services go from commit to staging on verified paths ([release notes](https://github.com/uFawkes/fawkes/releases/tag/v0.4.0)). Next: 0.5, Self-serve delivery                                                                                          | Not yet verified                                                                                                                                                                                                                                 | [`fawkes-space:3.2.0`](https://github.com/users/paruff/packages/container/package/fawkes-space) |

## How this page is kept current

The `release` agent updates this table on each stack release. A "Verified
with" entry is added only after a real run of the two versions together, and
links to the evidence in the release notes.

See the [suite release plan](https://github.com/paruff/uFawkes.dev/blob/main/docs/ai-sdlc/suite-release/plan.md)
for the order stacks are released in.
