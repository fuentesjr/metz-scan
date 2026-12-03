# Decision: Scope-Only RuboCop Config Loading

**Date:** 2026-07-08
**Author:** Codex
**Status:** Accepted

## Context / The Issue

Default `metz-scan scan` runs only `Metz/*` cops with stock Metz tuning, but it
still needs the target project's file scope so `AllCops: Exclude` and
`Metz/*: Exclude` keep working. RuboCop's normal `ConfigStore` path resolves
that scope by loading the whole project config. In RuboCop 1.88.0, that also
eagerly loads `plugins:`, `require:`, and `inherit_gem:` entries.

That made default mode crash on real targets whose `.rubocop.yml` references
RuboCop extension gems that are not in the bundle used to run `metz-scan`.

## Decision

Default mode will use a scope-only config loader for target-file discovery and
post-scan per-cop scope filtering. The loader reads each config once, rejects
ERB, parses it with `Psych.safe_load`, preserves only Include/Exclude scope data
needed by `RuboCop::TargetFinder` and Metz cops, and skips plugin and require
integration.

`--all-cops` continues to use RuboCop's normal complete project-config loading
as an explicit trusted-config mode.

## Rationale & Justification

The preferred product behavior is to keep honoring target file scope without
requiring users to install every target RuboCop extension just to run the
Metz-only default scan. RuboCop 1.88.0 does not expose a supported API that
resolves file scope while suppressing extension loading, so using the raw YAML
loader is the narrowest internal API exception.

The fallback alternative was to catch the plugin `LoadError`, warn, and scan
without honoring project scope. That would avoid the crash but would quietly
weaken the #33/#37 file-scope contract unless every user noticed the warning.

## Consequences / Impact

- Default scans can run against projects that declare absent RuboCop extension
  gems while still honoring local `AllCops: Exclude` and `Metz/*: Exclude`.
- Missing external config loaded through an absent `inherit_gem` cannot
  contribute scope because its files are unavailable; installed inherited
  configs are parsed scope-only.
- Future RuboCop upgrades must recheck the internal calls used here:
  `ConfigLoader.merge`, `ConfigLoader.merge_with_default`, and
  `YAMLDuplicationChecker.check`.
- Update 2026-10-02: a missing `inherit_gem` is no longer silent. Default scans
  print one `metz-scan: note:` line to stderr per missing gem, saying its
  file-scope `Exclude` is not applied
  (`lib/metz_scan/commands/scan/project_config_scope.rb`).
- Update 2026-10-03: the scope-only loader also preserves per-cop `Enabled`
  (stamped with the config file that wrote it), so the default scan honors a
  project `Enabled: false` for `Metz/*` cops and the `Metz` department and
  credits each hidden finding in the suppression ledger as `config_disabled`.
  `Max*` and other tuning stay at stock values. `MetzProject/*` analyzers read
  no project config: RuboCop rejects `MetzProject/*` keys as unknown cops
  (superseded by the 2026-10-05 update).
- Update 2026-10-05: the owner chose the Hybrid design for analyzer
  suppression. `rubocop-metz/config/default.yml` ships a config-only
  `MetzProject/<Rule>` entry (no cop class) for each project analyzer, so
  RuboCop accepts the keys. Every scan mode honors a per-analyzer
  `Enabled: false` and `Exclude`, credited as `config_disabled` and
  `config_exclude`. Inline suppression is `# metz-scan:disable
  MetzProject/<Rule>` (not `# rubocop:disable`), credited as `inline_disable`.
  The bare `MetzProject` department key is not supported.
- Update 2026-11-16: `ProjectConfigScope` preserves per-cop `inherit_mode`,
  falls back to inherited top-level `inherit_mode` when an inheriting config
  omits it, and integrates `rubocop-metz` defaults into
  `RuboCop::ConfigLoader.default_configuration` before `merge_with_default`
  so stock `Include`/`Exclude` scopes union with project overrides regardless
  of load order.
- Update 2026-11-16 (Proposal A & B): `scan` and `scan --auto-fix` drive
  `RuboCop::Runner` directly (ignoring `.rubocop` and `RUBOCOP_OPTS` with a
  stderr `metz-scan: note:` when non-empty) and pass default mode
  `ExecutionConfigStore` (stock thresholds and stock `Enabled`, plus project
  `AllCops` scope and per-cop `Include`, with `InheritedIncludeRewriter`
  resolving relative `Include` globs across `inherit_from`) instead of
  `--force-default-config`, while `SuppressionLedger` still partitions project
  `Enabled: false` and per-cop `Exclude`.
- Update 2026-11-25: `--auto-fix` was removed from `metz-scan scan`, so
  `RuboCopInvocation` and `ExecutionConfigStore` now serve read-only `scan`
  and `scan --all-cops` runs only.
- Update 2026-12-03: default scans parse target configuration as plain YAML via
  `SafeProjectConfig` (`Psych.safe_load` permitting `Regexp` and `Symbol`,
  preserving RuboCop's duplicate-key warnings, top-level `Hash` check, and
  `ConfigNotFoundError`) and reject ERB tags up front; `ExcludeEntryLocator`
  shares the same read boundary. Under `--all-cops`, analyzer suppression falls
  back to RuboCop's loaded config when a trusted ERB config triggers
  `ExecutableConfigError`, crediting `line: nil` and `reason_status: "unchecked"`.
  `ProjectConfigScope` also guards `Bundler.load` on an active `BUNDLE_GEMFILE`.
  This repo's `.rubocop.yml` drops ERB, using a YAML anchor for non-Metz cops
  and explicit lists with reason comments for `Metz/*` cops.
