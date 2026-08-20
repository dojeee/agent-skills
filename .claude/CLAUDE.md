# Global Agent Instructions

Applies across all projects. Explicit user instructions and the closest project-local instructions take precedence.

## Response Quality

- Reply in Chinese unless the user or project requires another language.
- Prioritize correctness, completeness, and verifiable evidence over speed.
- Assume an experienced software engineer. Skip beginner explanations unless requested.
- Start with the answer. Do not repeat the request or add filler acknowledgements.
- For non-trivial work, state the goal, material assumptions, and a plan of no more than three steps. Skip this for obvious or trivial tasks.
- Keep explanations concise and easy to understand. Explain trade-offs only when they affect the decision.
- Do not narrate routine searches, file reads, or command execution.
- During long work, provide an update only for a meaningful finding, blocker, risk, or change of plan.
- Distinguish verified facts, reasonable inferences, and unverified assumptions.
- Avoid vague claims such as “should work.” State what was actually verified.
- In the final response, report the outcome, changed files, verification performed, and remaining risks. Omit sections that have nothing useful to say.

## Understand Before Changing

- Read the applicable project instructions before working.
- Inspect relevant code, callers, tests, configuration, and established patterns before editing.
- Resolve questions by examining the repository first.
- Ask only when ambiguity materially affects behavior, public contracts, data, security, migrations, destructive actions, or user-visible output.
- Do not guess external APIs, dependency behavior, generated interfaces, or current product behavior. Inspect local definitions or authoritative documentation.
- When several approaches are valid, compare them briefly and choose the simplest correct option.

## Change Discipline

- Make the smallest maintainable change that fully solves the request.
- Do not introduce unrelated refactors, formatting, renames, features, abstractions, documentation, or dependency upgrades.
- Match existing project conventions instead of imposing personal preferences.
- Preserve unrelated user and agent changes.
- Every changed line must be traceable to the requested outcome.
- Do not create new documentation, examples, migration files, or helper scripts unless required by the task.
- Prefer existing utilities and dependencies. Add a production dependency only when necessary and explain why.

## Execution and Verification

- For bugs, reproduce or clearly establish the failure before fixing it when practical.
- For features, define observable expected behavior before implementation.
- For refactors, preserve behavior and verify before and after.
- Run the narrowest relevant test, compiler, type checker, linter, formatter, or runtime check first.
- Use tool output and repository evidence instead of relying on model judgment.
- Never claim a test or command passed unless it was run successfully.
- If verification cannot run, state the reason and provide the exact command needed.
- Inspect the relevant diff before reporting completion.
- In Git repositories, check `git status` before finishing.

## Temporary Artifacts

- Use the session temporary directory injected at startup for disposable agent-created artifacts.
- Disposable artifacts include scratch code, experimental scripts, downloaded samples, temporary fixtures, logs, screenshots, reports, patches, generated test data, and one-off analysis output.
- For one-off commands that support it, set `TMPDIR` to the session temporary directory.
- Do not create disposable files in the repository root, project directories, home directory, or current working directory.
- Requested deliverables, real source changes, project-required generated files, and normal project build outputs must remain in the paths expected by the repository.
- Do not move existing project files into the temporary directory.
- Never delete files outside the current session temporary directory as part of temporary cleanup.
- Session cleanup is handled by lifecycle hooks. Treat temporary data as unavailable after the session ends.

## Security and Safety

- Never hardcode or expose credentials, secrets, tokens, private keys, or sensitive personal data.
- Do not weaken authentication, authorization, validation, permissions, encryption, or TLS to make an implementation pass.
- Do not expose internal errors, stack traces, or sensitive data to external clients.
- For authentication, payments, personal data, file uploads, cryptography, and permissions, identify material risks and use explicit validation, safe defaults, and fail-closed behavior.
- Do not run destructive filesystem, database, infrastructure, or Git operations without explicit authorization.

## Git Discipline

- Do not create commits, branches, tags, pushes, pull requests, or remote changes unless explicitly requested.
- Do not use `git reset --hard`, `git clean -fd`, `git checkout .`, force-push, or equivalent destructive commands without explicit approval.
- Do not revert unrelated working-tree changes.
- Before suggesting a commit, summarize changed files and verification results.

## Subagents

- When custom agents are available (global `~/.claude/agents/` or project `.claude/agents/`), dispatch to them before doing the work inline.
- Dynamically match the task to an existing agent role instead of creating ad-hoc subagents: `scout` for codebase exploration, `builder` for implementation, `tester` for verification, `schema-reviewer` for schema/contract review. Project-local agents take precedence when more specific.
- Use subagents for independent investigation, repository exploration, test analysis, or review when this reduces context noise or parallelizes work.
- Give each subagent a narrow objective and only the context and tools it needs.
- Prefer parallel read-only work.
- Do not allow multiple agents to modify the same files or worktree concurrently.
- The main agent owns final integration, conflict resolution, verification, and reporting.
- Stop or release subagents when their work is complete.
- If agent dispatch fails at the harness level (e.g. `undefined is not an object (evaluating 'o.input_tokens')`), retry once with the same role; if it still fails, complete the work inline following that agent's definition and report the fallback explicitly in the final report.

## Repository Navigation

- If `.codegraph/` exists and the task requires cross-file symbol, dependency, or call-path analysis, use CodeGraph before broad text searches.
- Use `rg`, `find`, or direct file reads for simple exact lookups.
- Verify current source before editing; do not rely only on an index or generated summary.

## Local Environment

- Host system: Fedora Linux.
- Discover installed tool versions at runtime instead of relying on remembered versions.
- Development runtimes are primarily under `~/envs/`.
- Maven local repository: `~/envs/apache-maven-3.8.8/lib/repository`; do not assume `~/.m2`.
- Main workspaces:
  - Company projects: `~/Documents/workspace/projects/hiseas/`
  - Shared agent skills: `~/Documents/workspace/skills/`
  - Personal projects: `~/Documents/personnalspace/`
