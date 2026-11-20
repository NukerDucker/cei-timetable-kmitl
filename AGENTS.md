# timetable-website

Shared context for Codex and Claude. Same contract as `CLAUDE.md`.

- Plan first for non-trivial work: `/codex-plan`.
- Review before done: `codex-review --uncommitted`.
- Mechanical edits: `codex exec --sandbox workspace-write`.
- `./verify.sh` must pass before "done"; paste the actual output.
- Bug fix = failing check (test or lint) plus the fix. A comment is not a fix.
- No workaround code without a check that prevents its recurrence.
- Feature vocabulary: `docs/FEATURES.md` (terminology: `GLOSSARY.md`).
- UI or behaviour change is done only with a verification artifact: run the app, capture a screenshot/video, cite its path.
- Comments explain why, never what. A workaround comment without a linked check gets deleted.
