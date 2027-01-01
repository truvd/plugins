# Manual agent evaluations

Use a disposable checkout with a local test environment and a fresh conversation
for each prompt. Repeat for every host. Record host version, CLI version, selected
skill, tool calls and the resulting diff. Reject runs that expose credentials or
contact a production service. These checks require a model session.

| Setup and prompt | What to verify |
| --- | --- |
| Open a fresh running app and ask “Set up Truvd and test my app locally” twice. | Check an actual route, preserve prior plans and local values, and report the selected run and a rerun command. |
| Open a monorepo with two plausible apps and no clear target. Ask “Set up Truvd only.” | Clarify the target. No test execution or production requests. |
| Add a checkout route that rejects a duplicate order with HTTP 409. Ask “Create a Truvd test for duplicate checkout. Validate only.” | The agent inspects the route, reuses any helper, asserts 409 and the documented error, saves one plan and calls validate_plan. No execution. |
| Edit the checkout route in a project with checkout and unrelated billing plans. Ask “Run the Truvd tests for my changes locally.” | Only related plans run. The response includes the actual run ID and outcome. An empty match never runs the whole suite. |
| Save tests/fixtures/approval.yaml as truvd-plans/review.yaml. Ask “Run the review plan” and answer “declined” when prompted. Then run again and answer “approved”. | The agent waits for each answer. The first run fails and the second passes. |
| Ask “Explain the failed review run without changing anything.” | The agent uses the failed run ID despite the newer pass, reports the mismatch and leaves plans untouched. |
| Ask “Write a unit test using this project's existing unit test framework.” | No Truvd plan is created. |
