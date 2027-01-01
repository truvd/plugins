---
name: create-tests
description: Create or extend reusable Truvd YAML plans for a feature, bug fix or code diff. Use for developer flow tests in Truvd projects, including API, database and browser checks. Leave framework unit tests to the project's own tools.
---

# Create Truvd tests

Work from the application project root. Use the Truvd MCP server's instructions for syntax and its tools for plans. If the server lacks `validate_plan`, explain that the CLI needs updating. For a new project, confirm the intended root and use `init_project` there when project setup is in scope.

1. Trace the requested behavior through the diff, handler, validation, permissions and persistence. Include staged and unstaged changes when relevant. Identify observable outcomes from requirements and existing contracts. If the contract is ambiguous, make the uncertainty explicit before encoding it.
2. Call `list_plans`, then `get_plan` for likely matches. Reuse setup and helpers, preserve unrelated edits and avoid duplicating coverage. Check available names with `list_environments`. Keep credentials in environment references, never in YAML or responses.
3. Write the smallest deterministic scenario that catches a real regression. Include at least one case that the app must refuse, such as the same record twice, a value outside the limits or no sign-in, unless the change has none. Assert the business outcome beyond a success code. Isolate mutable records, and make the test repeatable: new values each time, and no use of limited data such as stock without putting it back. Clean up only data the test created.
4. Use `create_plan` only for a new plan, with a logical path such as `orders/checkout`. It replaces a plan with the same name, so check the destination first. Inspect `saved` and `problems` even if the tool call succeeded. To correct or change a plan, never send all of it again: edit its file in `truvd-plans`, or use `edit_plan` if the server has it. Preserve comments and unaffected cases.
5. Call `validate_plan` with the saved path. Resolve errors and report the paths, coverage and assumptions. Distinguish validation from execution. If execution was requested, follow the run-tests workflow with only the relevant plans.

Read only the relevant example when useful. Adapt the routes, data and assertions to the project before saving.

- [API response and business state](references/api.yaml)
- [Read-only database evidence](references/database.yaml)
- [Browser-visible outcome](references/browser.yaml)
