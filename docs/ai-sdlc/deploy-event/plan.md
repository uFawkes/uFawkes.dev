# Plan: tell Fawkes when the site deploys

**Traces to:** [uFawkes/fawkes#3179](https://github.com/uFawkes/fawkes/issues/3179), AC-CP-03

GitHub Actions deploys this site, not Fawkes. Fawkes 1.0 promises DORA metrics for services like that. After each push
deploy, `deploy.yml` sends one event to Fawkes, and the site appears on the Fawkes DORA dashboard as `ufawkes-dev`.

| Step | What                                                                                                    |
| ---- | ------------------------------------------------------------------------------------------------------- |
| S1   | `scripts/send-deploy-event.sh` sends the outcome and the lead time from the pull request's first commit |
| S2   | A `deploy-event` job in `deploy.yml` runs it after a good or failed deploy, for pushes only             |
| S3   | The owner adds the repo secret `FAWKES_EVENTS_TOKEN`. Until then the job warns and sends nothing        |

`emit-dora-event.sh` is left alone: it sends logs to uFawkesObs, and it must stay identical in every suite repo.

## Verification Strategy

| Check                                 | How                                                                                                                                                |
| ------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| The event is what Fawkes counts       | `bash scripts/test-send-deploy-event.sh`, which reads the request a local server gets                                                              |
| Fawkes being down can't fail a deploy | The same test: a 401, an unreachable server and a missing token each warn and exit 0                                                               |
| The workflow is valid                 | `actionlint`, and the pre-commit hooks in CI                                                                                                       |
| AC-CP-03                              | After merge and a push deploy, `ufawkes-dev` shows deployment frequency, lead time and change failure rate on the DORA dashboard on fawkes-dev-aks |
