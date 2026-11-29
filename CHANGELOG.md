# Changelog

## [Unreleased]

- `mission-loop`: renamed `goal-loop` → `mission-loop` (`/goal-custom` →
  `/mission`, `goal-orch/worker` → `mission-orch/worker`, `.opencode/goal-loop`
  → `.opencode/mission-loop`, branch prefix `goal/` → `mission/`) because
  OpenCode ships a native `/goal` and the `goal-*` names kept colliding
  with it. Installer removes stale `goal-custom`/`goal-orch`/`goal-worker`/
  `goal-loop` copies. Historical records (`.opencode/` goal runs, `docs/`
  surveys, skill Appendix) deleted; full history in git.
- `mission-loop`: harness-native dispatch for the current OpenCode
  harness — primary path is the `subagent` tool with self-contained
  `general`-agent prompts (no custom agent types exist on the tool);
  foreground `opencode run --agent mission-worker` stays the fallback
  (flags verified on opencode v2.26). Noveldream `tools/dispatch` +
  `delegate`-skill references removed.
