---
name: setup-github-actions
description: Add or update a GitHub Actions workflow to run Truvd plans on pull requests. Use for Truvd CI setup on GitHub, including app readiness, monorepos and environment variables.
---

# Run Truvd on pull requests

1. Read existing workflows, manifests, lockfiles, documented test commands and Truvd plans. Determine the intended app, runtime, install/build steps, services, test ports and a read-only readiness URL. Reuse the repository's setup. Ask only about unresolved choices that affect the workflow. Never read secret values.
2. Use `list_plans` and `validate_plan` or `truvd plan list` and `truvd plan validate <path>`. If coverage is missing, explain what is needed and use get-started when in scope. Check for shell, database, external and destructive steps. Use disposable fixtures. Avoid running against production. Do not enable unsafe plans.
3. Extend an appropriate pull_request job or create .github/workflows/truvd.yml. Preserve existing jobs and triggers. Avoid duplicate runs. Adapt this example to the project. Omit start for an existing server. Use browser: none for API-only tests. Use working-directory relative to checkout for monorepos and set the install step directory too. Select plans with one path per line in the plans input. Omit plans only when the entire suite is suitable for CI.

```yaml
name: Truvd
on: pull_request
permissions:
  contents: read
jobs:
  truvd:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v7
        with:
          persist-credentials: false
      - run: npm ci
      - uses: truvd/action@v1
        with:
          start: npm run dev
          wait-on: http://localhost:3000
        env:
          APP_URL: http://localhost:3000
```

4. Pass only referenced environment names via step env. Prefer local test fixtures. For trusted runs use GitHub secrets expressions, never literals. Secret-dependent plans need a separate trusted job because forks lack secrets. Never use pull_request_target for PR code or interpolate event text into a command. Keep screenshots off unless requested and safe. Follow the repo's action pinning policy.
5. Check workflow syntax with actionlint if available, otherwise parse YAML and inspect expressions. Report the workflow path, selected plans, required secret names, prerequisites, validation performed and how to find the job summary and JUnit artifact. Distinguish local validation from a hosted run. Do not push, change secrets or enable branch protection unless requested.
