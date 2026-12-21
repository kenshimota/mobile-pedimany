# AGENTS.md

## Current state

- Initial Flutter mobile scaffold for Android and iOS: application ID `com.kenshimota.mobile_pedimany`.
- Entry point: `lib/main.dart`.
- Consumes the REST API from the separate repository `kenshimota/api-pedimany`.
- Commands: `flutter pub get`, `flutter run`, `flutter test`, `flutter analyze`, `dart format lib test`, `dart format --output=none --set-exit-if-changed lib test`.

## Project conventions

- Stack: Flutter and Dart for the Android/iOS mobile app.
- No file may exceed 300 lines.
- No function may exceed 100 lines; split its responsibilities if it does.
- Every function must have Dart doc comments (`///`), except closures.
- Format every edited `*.dart` file with `dart format`. Only `*.dart` files are formatted; do not apply formatting to other file types.
- Document functions reused across multiple project sections in the repository wiki, in addition to their inline doc comments.
- Keep secrets out of the repository; never hardcode tokens or credentials. Validate and sanitize input before calling the API.

## Domain

- Mobile app for manicure appointments: schedule appointments, track clients, and track whether a rendered service has been fully paid.
- Multi-store business: each manicurist belongs to one store, one store has many manicurists, and a client user can be a client of multiple stores. Scope operational screens by store; do not assume a single store per user.
- A service that was issued but not fully paid blocks starting an issue until the user confirms it is OK to start.
- The user must read the issues to be implemented before work begins.

## Agents and skills

- Primary agent `product-manager`; subagents `developer`, `refactor`, `security-auditor` (defined in `.opencode/agents/`).
- Skills in `.opencode/skills/`: `create-issue` (local issue history), `upload-issue` (publish with `gh`), `development-flow` (labels and PR lifecycle), `document-reusable-functions` (document widely reused functions in the repository wiki).

## Issue and development flow

- Create issues in status `to-do`; keep local drafts in `docs/issues/` as mobile app change history and publish them to GitHub with `gh` so the user can read them.
- Do not delegate an issue to the development flow (do not invoke `developer`, `refactor`, or `security-auditor`, change labels, create branches, or open PRs) until the user confirms they read the issue and explicitly authorize starting. `developer` then moves it to `doing`.
- After `developer`, `refactor` cleans up; then `security-auditor` gives approval or rejection.
- After security approval, open a PR targeting the protected `dev` branch, leave the PR unapproved, and move the issue to `reviewer`.
- Only the user can approve changes and move the issue to `completed`.
