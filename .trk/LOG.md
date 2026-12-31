# LOG

## 2026-07-18T08:38Z log
Migrated from PROJECT_TRACKER.md (see git log -- PROJECT_TRACKER.md). v0.5.3 released and verified; testing-cops Tier 1 opt-in, Tier 2 TestCallsPrivateMethod landed. Full chronology stays in git history.

Parked issue boundaries (for bin/render_issue_comment_summary):
- #25 dogfood CI enforcement is trigger-gated. Reopen only when collaboration expands beyond owner plus Dependabot, when PRs regularly come from multiple people, or when CI-enforced dogfood drift becomes a deliberate policy goal.
- #27 DeepInheritanceTree remains parked. Reopen only with new misleading root-label evidence that is not already covered by current broad-root labels and downranking.
- #28 RepeatedBranching remains parked. Reopen only with new evidence that generic low/context-required branch-subject findings are still confusing or underexplained after the README and metadata improvements.

## 2026-07-20T00:51Z resolve dependabot-gemspec-evaluation
Outcome: Implemented CWD-independent gemspec file discovery with a non-repo-CWD regression test; focused test, dependency-direction check, focused lint, documented builds, and independent review passed. Full rake/rubocop remain blocked by pre-existing local operation-cop registry and tracker-script lint failures; no push.

## 2026-07-20T01:13Z resolve green-gate-regressions
Outcome: Restored green clean-clone gates by registering the two operation cops in RulesTest and splitting the tracker queue regex without changing semantics; full suite, RuboCop, guards, and dogfood pass; no push.

## 2026-07-20T01:34Z resolve docs-goal-backlog-retirement
Outcome: Deleted the stale 0.5.1 autonomous goal backlog and rerouted AGENTS, the operator playbook, and its focused test to trk status and .trk/STATE.md; static authority review and focused verification passed. Pre-existing Demeter documentation links remain for their own slice; no push.

## 2026-07-20T03:34Z log
2026-07-20 handoff: goal-backlog retirement is staged but uncommitted. Deleted .claude/guides/goal-backlog.md; routed AGENTS.md and operator playbook to trk status/.trk/STATE.md; updated agent workspace docs test; appended implementation note. Focused docs test, RuboCop, dependency direction, sample freeze, tracker queue, and dogfood passed. Markdown audit still reports the pre-existing two broken rubocop-metz/docs/demeter-design.md links. bundle exec rake timed out twice at 180s and 240s; hard-stop: diagnose before a third run or commit. main is pushed at 987d887 and CI run 29710718431 passed; do not push this slice.

## 2026-07-20T03:46Z resolve docs-goal-backlog-retirement
Outcome: Deleted the stale goal backlog and rerouted executor guidance to trk status/.trk/STATE.md; focused docs test, full rake (685 runs, 3262 assertions, 0 failures, 0 errors, 2 skips), RuboCop, dogfood, dependency-direction, sample-freeze, read-only, and tracker-queue checks pass. Individual slow-test diagnostics explained the earlier timeout uncertainty; no push.

## 2026-07-20T06:23Z log
2026-07-20 TestCallsPrivateMethod dogfood: Mastodon 13 findings/3 files, OpenFoodNetwork 22/3, Forem 60/5; reviewed calls matched private production declarations and no false-positive category appeared. Keep candidate-only; active calibration lacks a substantial Minitest target, and Discourse/Rails index runs exceeded bounded review windows. Next item remains open for Minitest evidence.

## 2026-07-20T15:21Z log
2026-07-20 TestCallsPrivateMethod dogfood complete: RSpec targets Mastodon 13, OpenFoodNetwork 22, Forem 60; Minitest targets Rails Action Pack 9, Active Record 11, Active Support 0. Source spot checks found no false-positive category. Keep candidate-only; next assess remaining testing-cops rollout and likely drop TestTooManyAssertions.

## 2026-07-20T15:33Z log
2026-07-20 rollout assessment: drop TestTooManyAssertions. RSpec/MultipleExpectations and Minitest/MultipleAssertions already provide configurable assertion-count checks; no Metz duplicate adds novel signal. Next: assess the next product slice before implementation.

## 2026-07-20T15:42Z log
--help

## 2026-07-20T16:15Z log
2026-07-20 assessment: rejected test_depends_on_unowned_return as too semantic for current AST/index surfaces; rejected R3 trivial CRUD and R4 fat operation body as false-positive/overlap risks. Next bounded slice is a fixed-sample precision study for operation directory density.

## 2026-07-20T16:15Z log
Correction: a help probe earlier created an inert '--help' tracker log entry; it changed no goal, next item, dispatch, or backlog state.

## 2026-07-20T16:18Z log
2026-07-20 fixed-sample operation-role study: 48 service files across Forem, Foreman, Chatwoot, Discourse, OpenFoodNetwork, and Mastodon classified as 16 operations, 8 adapters/integrations, 9 queries/readers, 1 presenter/serializer, 11 utilities/value objects, and 3 infrastructure/framework files. app/services is a mixed bucket; path-based OperationDirectoryDensity is not defensible. Defer P2 implementation.

## 2026-07-20T21:59Z log
2026-07-20: Measured a generic operation-role shape classifier on a fixed 42-file sample across nine existing calibration targets. One public entry + side-effect + two receiver roots produced 9 TP, 1 FP, 1 FN, 31 TN (90.0% precision/recall; 95.2% accuracy). AddressGeocoder was the adapter false positive; Discourse UpcomingChanges::Track was the Service::Base DSL false negative. Keep OperationDirectoryDensity deferred; no production code, thresholds, statuses, suppressions, or new targets changed.

## 2026-07-24T13:45Z log
Professionalism sprint: public-surface polish (badges, CONTRIBUTING/SECURITY, issue templates, docs/maintainers relocation, GitHub topics; closed #25/#27/#28 earlier). Uncommitted work landing now.

## 2026-07-24T13:45Z log
Dropped backlog slugs for closed issues #25/#27/#28 (reopen bars live in issue comments + LOG parking notes).

## 2026-08-11T01:17Z log
Reviewed RuboCop 1.89 (metaredux post + gem source): native opt-in rubydex project index via Cop::Base#project_index, experimental. Verified rubocop-metz compatible with 1.89 in sandbox and rubydex 0.2.8 API-compatible. Queued upgrade + README positioning slices; parked cop-migration watch item as rubocop-native-project-index-migration.

## 2026-08-11T01:29Z resolve rubocop-1-89
Outcome: RuboCop 1.89.0 landed: Gemfile.lock + 4 Layout/MultilineMethodCallIndentation fixes; rake/rubocop/dogfood/guards green; no suppressions

## 2026-08-11T01:29Z log
Upgrade RuboCop 1.88.2 → 1.89.0 (lockfile only pin already ~> 1.80). Fixed 4 Layout/MultilineMethodCallIndentation offenses in inheritance_descendants, namespace_leak_pressure, package_dependency_pressure, method_declarations — no suppressions. Verified: bundle exec rake (685 runs), bundle exec rubocop clean, bin/check_dogfood PASS, guards green. Transitive: json 2.20→2.21.2, parser 3.3.11.1→3.3.12.0.

## 2026-08-11T02:44Z log
CI_PARITY_FULL env leak: nested check_ci_parity meta-test failed under full override because child inherited CI_PARITY_FULL. Fixed by unsetting it in CLEAN_BUNDLER_ENV (clone mirrors CI) and test ci_env (fixture isolation).

## 2026-08-24T23:33Z log
Fix #41: Dependabot bundler updater failed gemspec eval because the packaged-files entrypoint raise fired in Dependabot's sparse temp tree (version.rb only). Removed the raise from both gemspecs; kept __dir__+base: packaging; added gemspec_dependabot_eval_test sparse-tree regression.

## 2026-09-03T23:40Z log
Upgrade RuboCop 1.89.0 → 1.90.0 (lockfile only; gemspec pin already ~> 1.80). Confirmed against installed 1.90: only 3 Style/DirectiveScope offenses (disable/enable pairs around one statement). Autocorrected to disable-next in type_inference.rb, views_deep_navigation.rb, and type_inference_test.rb; kept the UselessMethodDefinition justification. No Style/DirectiveScope config disable, no cop behavior change. bundle update rubocop left rubocop-metz (~> 0.5.3) intact (Dependabot #43 rewrote it to =). rubydex 0.4.0 pin unchanged. Not a redesign.

## 2026-09-03T23:40Z resolve rubocop-1-90
Outcome: RuboCop 1.90.0 landed: Gemfile.lock + 3 Style/DirectiveScope disable-next conversions; no suppressions. Supersedes Dependabot #43.

## 2026-09-15T22:38Z log
Bump optional rubydex group ~> 0.4.0 → ~> 0.4.1 (Gemfile + Gemfile.lock DEPENDENCIES pin; lock already at 0.4.1 with x86_64-linux platform). No adapter change — configure_for_workspace unchanged. Supersedes Dependabot #46 (which rewrote rubocop-metz to =). CI still omits BUNDLE_WITH=rubydex.

## 2026-09-16T23:59Z log
Upgrade RuboCop 1.90.0 → 1.91.0 (lockfile only; gemspec pin already ~> 1.80). bundle update rubocop --conservative: only rubocop moved; json 2.21.2 and parallel 2.1.0 left in place (plain bundle update rubocop also pulls json 3.0.2 / parallel 2.2.0, but 1.91 still accepts json >= 2.3 and parallel >= 1.10). rubocop-metz (~> 0.5.3) intact (Dependabot #48 rewrote it to =). Installed 1.91.0 reported 0 offenses; no style edits, no suppressions, no cop behavior change.

## 2026-09-16T23:59Z resolve rubocop-1-91
Outcome: RuboCop 1.91.0 landed lockfile-only; rubocop-metz ~> pin preserved. Supersedes Dependabot #48.

## 2026-10-01T15:32Z log
Agent-facing direction (owner, 2026-10-01): the main use is now a coding agent writes Ruby, then runs metz-scan at END of task (not continuously), scoped to what it changed, fixes its own findings, reruns to confirm. Rewrote skills/metz-scan/SKILL.md from scratch around that loop (Fable draft via planner; claims verified by running the CLI in scratch projects; doc-reviewer pass applied). Owner rule: inline `rubocop:disable Metz/*` and `.rubocop.yml` Excludes need a written justification comment at the site and are reported in the handoff. Verified facts behind the queued slices: (1) usage errors (no PATH, missing path, bad option, bad --format) exit 1 like findings; only RuboCop runner failure exits 2 (lib/metz_scan/commands/scan.rb). (2) A file passed to scan by name bypasses AllCops: Exclude; directory scans honor it; project analyzers only see passed paths (RepeatedBranching is cross-file). (3) Inline disables (with or without `-- reason`) hide findings; default scan ignores `Max` in .rubocop.yml but honors per-cop Exclude. (4) JSON offenses already carry why_it_matters, fix_safety, suggested_next_moves; no Metz cop autocorrects. Tool-side options weighed (Fable): suppression ledger = deterministic, zero false positives, recommended first; --changed-since only if dogfooding shows agents mis-scope; split heuristics parked. Feature and contract slices follow AOP spec-test separation: a separate session on a different model writes spec tests, owner approves, then implement.

## 2026-10-01T15:49Z log
Docs drift slice (Next 1) landed, docs only. Verified in a scratch project outside the repo (RuboCop 1.91.0, 8-line method vs stock Metz/MethodsTooLong Max 5): default scan ignores project Max (raised and lowered), Enabled: false, Enabled: true on opt-in cops, department Metz: Enabled: false, AllCops: DisabledByDefault, a nested-directory Enabled: false, and Severity (JSON stays refactor), all with no stderr warning; it honors AllCops: Exclude, per-cop Exclude (exact path and test/**/* glob), and inline disables. --all-cops and plain rubocop with plugins: [rubocop-metz] honor Max, Enabled, and Severity. Intended design per DDR 2026-07-08, so no code finding; the silent ignore (no warning) is a UX gap, not fixed. Rewrote README Configuration (file scope + TargetRubyVersion read by default; other cop settings only under --all-cops or plain rubocop), docs/faq.md threshold and suppression advice, SKILL.md suppression bullets, and added a current-behavior note to the historical metz_scan_design.md example. README:66 now says nine project analyzers, two in default output. Unverified, code-inferred: AllowedReceivers ignored in default scan (same --force-default-config path); per-cop Include can only narrow stock scope in default mode; under --all-cops a project per-cop Exclude replaces a cop's stock Exclude (doc-reviewer observed it for DemeterTrainWreck spec/**), not documented.

## 2026-10-02T00:32Z log
Fixed default scan ignoring top-level inherit_mode: merge for per-cop Exclude (owner-reported 2026-10-01; queued as Next 1 on spec/suppression-ledger in 9bf0e42, not yet on main, so no Next item is closed here). Root cause: ProjectConfigScope::ConfigLoader#scope_hash and #inherited_scope_hash merged with RuboCop::ConfigLoader.merge(a, b), which calls ConfigLoaderResolver#merge without inherit_mode:, so should_union? never saw the inheriting file's inherit_mode and the local per-cop Exclude replaced the inherited one. Fix calls ConfigLoaderResolver#merge with inherit_mode: set to the inheriting file's top-level inherit_mode, for both local-over-inherited and sibling inherit_from merges, matching resolve_inheritance. Verified parity with rubocop for 1-level, 2-level chain (mode in leaf), siblings, and no-inherit_mode cases. Remaining gaps parked as scope-loader-inherit-mode-gaps.

## 2026-10-01T23:58Z log
Suppression ledger contract approved by owner (Option 1, hidden findings). Supersedes the Next-item sketch. Records = one per finding a suppression hid in this scan; default scan only (JSON key absent under --all-cops/--auto-fix); exit code, offense_count and compliance unaffected. JSON: top-level suppressions array (always present in default mode) sorted by path/line/column/cop_name, fields cop_name, path, line, column, message, suppressed_by (inline_disable|config_exclude), reason, reason_status (present|missing|unchecked), directive {line}, config {path, line, pattern}. Text: 'Suppressed findings: N, M without a reason' section between offense blocks and Summary, omitted when empty. SARIF/gh-annotations unchanged. Inline: only real comment directives (not synthetic opt-in coverage), innermost covering directive's -- reason, empty -- = missing. Exclude: the applied per-cop entry mapped to its source file; reason from entry trailing comment, comment block above entry, Exclude: trailing comment, comment block above Exclude: (first wins); ERB configs read rendered text with config.line null; unlocatable entries (YAML alias) = unchecked. Inline+Exclude = one config_exclude record. MetzProject/* and AllCops Exclude out. Spec tests (red, uncommitted at time of writing): test/metz_scan/commands/scan_suppression_ledger_test.rb on branch spec/suppression-ledger. Spec-session derivations not owner-worded: reason phrases 'reason: X' / 'no reason' / 'reason not checked', config line omitted from text when null, ', 0 without a reason' always printed, unchecked excluded from the without-reason count.

## 2026-10-02T00:00Z log
Owner approved the spec-session text wordings for the suppression ledger: reason phrases 'reason: X' / 'no reason' / 'reason not checked'; config line omitted from text when null; ', N without a reason' always printed (including 0); unchecked entries excluded from that count. RuboCop 1.91 push/pop/todo-next directives are out of scope until dogfooding shows them in use.

## 2026-10-02T04:04Z log
Suppression ledger (Next 1) implemented to the 21 owner-pinned spec tests (unchanged; red 21/21 -> green). Owner decisions this session: design option C (single RuboCop pass with --display-suppressed in default mode only, plus Exclude provenance tracked inside the existing ProjectConfigScope loader by raw-entry object identity) over a second --ignore-disable-comments pass (+1.5s cold on this repo, no Exclude coverage); rubocop pin ~> 1.80 -> ~> 1.90 (--display-suppressed, Offense#justification, DirectiveRange first ship in 1.90; reviewer confirmed against unpacked 1.90.0). SuppressionLedger replaces ProjectCopScope.honor: config Exclude wins over inline, synthetic -Infinity directive ranges credit nothing, suppressed offenses never reach files/offense_count/exit code; invalid project config falls back to no config scoping but still strips inline-suppressed offenses (new red-green test in scan_error_test.rb). Regexp Exclude entries report their /regexp/ text, reason unchecked (red-green test). Reviewer parity probe: hidden-offense sets identical to HEAD on 14 projects. Warm scan time unchanged (~3.2s). Self-scan now lists 114 config_exclude records, all no reason, line null (ERB .rubocop.yml test-tree excludes). Known, documented: per-cop Include narrowing hides findings with no record; inherit_mode merge duplicate pattern credits the base file; ERB configs are re-rendered by the locator.

## 2026-10-02T16:54Z log
docs: design-doc drift pass (2026-10-02 doc review) — testing-cops body matches its deviations header (no runtime de-dup, public_send not flagged, opt-in); rubydex-spike 0.4.x and five index-backed analyzers; calibration doc gains a TestCallsPrivateMethod section with its receiver-resolution scope; DDR notes per-gem missing-gem note; application-operations scopes explain to Metz/* cops.

## 2026-10-03T00:37Z log
Pre-merge Fable review: calibration doc narrowed TestCallsPrivateMethod variable resolution to single assignment from Const.new (scope_facts.rb const_new_owner) and scoped the subset claim to default configuration; spike status list marked as a spike-era snapshot pointing to README's table.
## 2026-10-02T17:00Z log
docs: user-doc drift pass (2026-10-02 doc review) — --auto-fix is a no-op without --all-cops (no Metz cop autocorrects); --dry-run rewrites then restores files; check_ci_parity runs before every push and tests a subset (CI_PARITY_FULL=1 for all); suppression records carry both directive and config keys; default scan also reads TargetRubyVersion and silently skips remote inherit_from; Bundler dropped from consumer requirements. Parked: scan --help still says --dry-run does not modify files; DemeterTrainWreck fix_safety :unsafe with no corrector.
## 2026-10-02T16:58Z log
docs: maintainer-doc drift pass (2026-10-02 doc review) — orient with `trk status` (--json omits goal and Next); CLAUDE.md lists TestCallsPrivateMethod as index-backed, renderers and docs-enforcing tests corrected; land-slice/release push only when authorized, tracker writes are the orchestrator's; release skill drops the stale gemspec line number and version-pin list; playbook commit style is Conventional Commits.

## 2026-10-03T00:37Z log
Pre-merge Fable review: playbook commit style corrected; issue refs go in the body, and the trailing (#NN) on older subjects is the PR number GitHub adds on squash-merge.
## 2026-10-02T16:25Z log
Agent-loop dogfood round 1 (Claude Sonnet, lobsters, current main): agent passed scan-at-end, fixed-not-gamed, handoff; no suppressions. F1: skill step 3 overlap rule and message-based base compare both misattribute pre-existing findings in touched code (method 27/5 -> 18/5, class 1095 -> 1098). F2: JSON size did not reach agent context (filtered with Python); skill text was the largest cost. Owner decisions: fix F1 in skill text, then a Codex round; --changed-since demoted to backlog because it filters by file and does not address F1. Added the agent-loop variant to the dogfood-round skill.

## 2026-10-03T00:37Z log
Pre-merge Fable review: dogfood-round agent variant now says the throwaway target copy lives outside this repo; .rubocop.yml excludes tmp/, so an in-repo copy scans zero files.
## 2026-10-02T17:10Z log
F1 fixed in skills/metz-scan/SKILL.md step 3 (skill text only): for the size cops (MethodsTooLong, ClassesTooLong, MethodsTooManyParameters, DemeterTrainWreck, ViewsDeepNavigation) the base scan decides, matching on path suffix + cop_name + message with numbers removed + the start_line source line; paired findings are pre-existing and reported as grew/shrank/unchanged. Base scan uses step 1's paths; every block using $out defines it; step 5's fixed test uses the same key. Matching design from a Fable advisor consult, checked against the cop message formats. Skill test pins the new wording.

## 2026-10-03T00:37Z log
Pre-merge Fable review of F1 step 3: the parameter and chain cops locate on the line the agent edits, so a whole-line key made a trimmed parameter list or edited chain look new. Key anchor is now the method, class, or constant name for the length and parameter cops (chain cops keep the stripped line), base-scan path prefix stripping is explicit, and the rename/edited-chain gap is stated.
## 2026-10-02T16:16Z log
Usage errors now exit 64 (sysexits EX_USAGE) across the whole CLI (owner chose 64 and whole-CLI scope 2026-10-02): scan, report, explain, rules, bare/unknown subcommand. Exit 1 stays findings, 2 RuboCop failure. Spec tests written first by a Sonnet worker. Also fixes rules --bogus crashing with an uncaught OptionParser::InvalidOption. Report usage-error tests moved to report_validation_test.rb (mirrors scan_validation_test.rb) to keep ReportTest under Metz/ClassesTooLong. Dropped backlog scope-loader-ruby-version-file (could not reproduce).

## 2026-10-02T17:08Z log
Exit-64 contract completed on fix/usage-error-exit-code: explain and project-analyzers now exit 64 on an invalid option (explain previously stack-traced, project-analyzers exited 1), and scan validates --format under --auto-fix instead of silently ignoring it. Gaps found in the 2026-10-02 doc review; spec tests written first by a separate model (Sonnet), fix by Opus; Fable advisor recommended finishing here rather than narrowing the PR claim.

## 2026-10-03T00:26Z log
Pre-merge Fable review follow-up on fix/usage-error-exit-code: removed the unreachable CLI stub_subcommand (the last literal exit 1 outside findings; every listed subcommand has a handler) and listed invalid report JSON among README's exit-64 cases.

## 2026-10-04T00:04Z log
CI scoped to change type (owner request 2026-10-03: full pipeline on docs-only PRs is wasteful). Push runs now fire only on main, so each PR gets one run instead of two. A classify step applies check_ci_parity's docs_path? rule to the PR diff; docs-only PRs run the docs-freshness tests plus dependency/sample-app guards and skip rake, rubocop, and both smokes. The job stays named test so the required check still reports (paths-ignore would block merges under branch protection). Full suite still runs on every push to main. Docs-freshness glob switched to %() quoting so CI and parity share one byte-identical command, pinned by release_checklist_test. Baseline: ~2 min per run, two runs per PR.

## 2026-10-04T00:10Z log
Same branch: CI now uses setup-ruby bundler-cache instead of a bare bundle install. The cache installs gems to vendor/bundle inside the checkout, and .rubocop.yml's AllCops Exclude replaces RuboCop's defaults, so vendor/**/* is now excluded explicitly (verified: a file under vendor/bundle was a RuboCop target before the exclude, not after).

## 2026-10-04T00:52Z log
scan --auto-fix --dry-run now restores only files RuboCop changed. It rewrote every regular file under the target, so one read-only file (e.g. a checked-out .txt with mode 0444) raised Errno::EACCES mid-loop and left later files with their autocorrections applied, the opposite of a dry run. Red test: read-only a_notes.txt sorted before a correctable bad.rb. The change? predicate is shared with the diff printer to keep AutoFix under Metz/ClassesTooLong. Found by the 2026-10-03 README doc review.
## 2026-10-04T00:33Z log
Gemspec Dependabot test now evaluates each gemspec in a fresh Ruby (RUBYOPT/RUBYLIB/BUNDLE_GEMFILE cleared) instead of in-process. In-process loading redefined both VERSION constants (the 'already initialized constant' CI warnings) and masked a gemspec that stopped requiring its version file: with the require deleted and VERSION preloaded, the old test passed and the new one fails.

## 2026-10-04T01:00Z log
Release v0.6.0 prep (owner authorized the release and approved the notes text 2026-10-03): both gems 0.5.3 -> 0.6.0, Gemfile.lock, release-issue dry-run expectations, README install pin ~> 0.6.0, docs/releases/v0.6.0.md. Minor bump: GodServiceClass and OperationsTooManyPublicMethods enabled by default, usage errors exit 64, rubocop ~> 1.90. GitHub Packages only; rubygems.org remains a separate owner decision.

## 2026-10-04T01:22Z log
v0.6.0 published to GitHub Packages (tag v0.6.0 -> d8fd71e, GitHub Release live, rubocop-metz then metz-scan, check_published_gem PASS). rubygems.org not published; awaiting owner decision. Post-release QA dispatched to a qa-engineer subagent; project hygiene review queued after it.

## 2026-10-04T01:30Z log
v0.6.0 also on rubygems.org: owner pushed rubocop-metz then metz-scan from a v0.6.0 worktree; rubygems.org API reports 0.6.0 as latest for both.

## 2026-10-04T04:51Z log
Fixed QA defect: a default scan with an invalid root .rubocop.yml (bad YAML or unsupported TargetRubyVersion) silently fell back to defaults and passed with exit 0. It now exits 2 with a one-line 'RuboCop failed:' message like --all-cops. Reverses the 82bb331-era test that pinned the fallback (written when the default scan ignored project config, before #33). Follow-ups: broken nested .rubocop.yml is still ignored in the default scan; Runner.parse_output ignores RuboCop exit status 2.
## 2026-10-04T04:43Z log
Fixed QA defect: metz-scan report accepted JSON that is not a scan report (array/null crashed, {} and SARIF reported a false clean). It now exits 64 with a one-line message; check is files[] of objects with offenses arrays. Malformed entries inside offenses still crash (left as follow-up).
## 2026-10-04T03:08Z log
Corrected the v0.6.0 release notes (owner approved the sentence 2026-10-03): the 'disable or tune MaxPublicMethods' advice does not work in a default scan, which honors only per-cop Exclude (reproduced: Enabled false and MaxPublicMethods 5 still report both new cops, exit 1). Updated docs/releases/v0.6.0.md and the GitHub Release body.

## 2026-10-04T04:55Z log
Release runbook hygiene: release skill/checklist describe the PR-based prep flow (tag the prep PR's merge commit), make rubygems.org a standing owner-run publish target after GitHub Packages, drop the stale 0.5.3 pin remark; AGENTS.md/CLAUDE.md stop calling it a GitHub Packages-only runbook; v0.6.0 notes gain rubygems.org links; dead links removed from rubocop-metz/docs/demeter-design.md.
## 2026-10-04T04:56Z log
Hygiene cleanup: deleted orphan .grok workflow; debt.md marks full-suite-timeout PAID and hands rubydex-dogfood-runtime to the backlog; release-notes index plus links to orphan docs; Dependabot bundler uses versioning-strategy lockfile-only so it stops rewriting the path-gem pin. Tracker: goal moved to v0.6.0, operation-role classifier demoted to backlog, policy-only backlog items dropped (CLAUDE.md already states them), QA follow-ups recorded.

## 2026-10-04T05:03Z log
CI hygiene: Ruby comes from a new .ruby-version (3.4.1, the version used locally) instead of a hardcoded 3.3; runners pinned to ubuntu-24.04 ahead of the ubuntu-latest move to 26.04 on 2026-10-19; the classify step logs changed files; bin/check_read_only_commands runs in CI. New non-required rubydex job installs the optional group and runs check_dogfood, the full suite (8 index-backed tests that skip in test now run), and check_rubydex_drift on the sample app. The required test job still runs without rubydex.

## 2026-10-04T05:11Z resolve docs-drift-implementation
Outcome: Agenticons advisor and documentation reviewer completed scope/design review; separate spec author derived requirement cases. Implementation awaits owner decision on direct Copilot CLI versus Agentic Workflows. Working files and plan are isolated in /private/tmp/metz-scan-docs-drift-exemption; no workflow implemented yet.

## 2026-10-04T21:34Z resolve docs-drift-implementation
Outcome: Agenticons implementation, documentation scope review, independent design/security review, and spec drafting returned. Implemented files remain isolated and uncommitted in /private/tmp/metz-scan-docs-drift-exemption; parent completing full-suite verification, hosted activation awaits merge and repository PR setting.

## 2026-10-04T21:36Z log
Documentation drift implementation verified in /private/tmp/metz-scan-docs-drift-exemption on docs/drift-job-permission: 755 runs/3631 assertions, zero failures/errors, 10 optional rubydex skips (writable temp Rubocop cache); focused validation/snapshot/publisher specs, lint, docs freshness, shell/YAML, dogfood and guards passed. Agenticons implementation/reviews/spec drafting completed. Main workspace source changes untouched; isolated changes remain uncommitted/unpushed. Hosted Copilot/PR run and committed-HEAD parity remain pending owner-approved commit/merge and Actions PR-creation setting. Operation/effectiveness runbook included in isolated change.

## 2026-10-04T22:59Z log
Default-scan config policy (Next 1) landed for Metz/* only: project Enabled: false on a Metz/* cop or the Metz department hides its findings and records each in the suppression ledger as config_disabled (credited to the Enabled line); a cop's Enabled: true overrides a disabled department, as in RuboCop. Max* stays fixed. Spec tests written first by a separate model; reviewer found department-level disable ignored (fixed red-green), an analyzer finding-count bug, and that MetzProject/* keys make plain rubocop and --all-cops exit 2. Owner chose to split: analyzer config removed from this slice and parked (backlog metzproject-analyzer-config).

## 2026-10-04T23:17Z log
Trimmed skills/metz-scan/SKILL.md for agent context cost (round 1 F2): 14,621 to 10,271 bytes, keeping every docs-freshness-pinned behavior; doc-reviewer confirmed step 3 attribution semantics survive. Fixed the step 3 base-scan recipe to scan from inside the base worktree, so path-scoped cops match there too; the CLI-level cause is backlog scan-path-scoped-include-cwd.

## 2026-10-04T23:54Z log
Agent-loop dogfood round 2 with Codex (codex-cli 0.160.0) on lobsters against the trimmed skill: scanned at the end, attributed both grown size findings as pre-existing (round 1 F1 did not recur), wrote the handoff. Skill cost 10,271 bytes; printed scan output 43,064 bytes, mostly repeated per-finding guidance. Two attempts voided: lobsters' contributor AGENTS.md (hidden in the fixture copy) and an unpinned wrapper Ruby. Note: docs/dogfooding/2026-10-04-agent-loop-lobsters-codex.md.

## 2026-10-05T00:22Z log
Skill: when an edit grows a pre-existing method-level finding, try once to reshape the agent's own addition so it does not grow; class growth is reported only (owner decision 2026-10-04 on grown-preexisting-finding-policy; measure in the next agent-loop round).

## 2026-10-05T01:22Z log
report-per-cop-guidance landed: scan --format json moves why_it_matters/suggested_next_moves/fix_safety into a top-level guidance map keyed by cop_name; offenses keep only per-finding overrides; report reads both shapes. BREAKING JSON shape change: call it out in the next release notes. Sample app JSON 8,185 -> 6,625 bytes. Stock cops under --all-cops get empty-valued entries (spec-bound).

## 2026-10-05T01:46Z log
scan-path-scoped-include-cwd landed: default scan prints one stderr note when target files would match an anchored Metz Include (app/controllers, app/services, app/operations, app/views) only from a deeper root (project scanned from its parent, nested engine, spec/dummy); names every root; stdout, findings, exit status unchanged. Follow-up not taken: --auto-fix also runs --force-default-config and gets no note.

## 2026-10-06T00:28Z log
stock-cop-guidance landed: under scan --all-cops, stock RuboCop cops get guidance entries from the resolved config of the first file reporting them (why_it_matters = Description; fix_safety safe/unsafe/manual from autocorrect support, AutoCorrect, Safe, SafeAutoCorrect; suggested_next_moves empty), and live text prints the description so report text matches. Default Metz-only scan never loads project config for this (Lint/Syntax keeps empty guidance; broken project config cannot crash after RuboCop succeeds). SARIF rule descriptors still lack stock descriptions (not taken).

## 2026-10-06T01:34Z log
metzproject-analyzer-config resolved (owner chose Hybrid 2026-10-05): rubocop-metz ships config-only MetzProject/* entries so .rubocop.yml accepts them; every scan mode honors per-analyzer Enabled: false and Exclude, plus inline '# metz-scan:disable MetzProject/X -- reason' (block closed by naming the rule in metz-scan:enable); suppressions land in the ledger. rubocop:disable and the bare MetzProject department key stay unsupported. DDR 2026-07-08 amended.

## 2026-10-06T23:08Z log
Agent-loop dogfood round 3 (Codex, lobsters, 2026-10-06): printed scan output roughly halved (20.6 KB vs 43.1 KB in round 2); reshape rule held (check_not_brigading 27->29->28); attribution correct; offense_count 551->551. Safety flaw: the agent overwrote working-tree files to scan the base. Owner decisions 2026-10-06: skill saves a base report before the first edit, with a git-archive temp-dir fallback, and forbids touching working-tree files; findings are read via the one-line report text view (JSON stays for matching); future rounds run Codex with a clean CODEX_HOME and user skills disabled. Known gap: a dirty tree at task start makes step 2 (diff vs HEAD) count the user's changes as the agent's. Note: docs/dogfooding/2026-10-06-agent-loop-lobsters-codex-r3.md.

## 2026-10-07T02:15Z log
Issue #78: dev/CI Ruby 3.4.1 -> 4.0.7; required_ruby_version and TargetRubyVersion raised to 4.0 (user decision 2026-10-06; drops Ruby 3.3/3.4 at next release, call out in release notes). Fixed the 15 TargetRubyVersion 4.0 offenses (rfind/rindex, redundant require pathname, anonymous forwarding). Suite passes on 4.0.7 with and without rubydex; dogfood 0 findings; no gem changes.

## 2026-10-07T03:10Z log
Issue #82: agent workspace docs test follows b303f35. AGENTS.md no longer mentions .trk/STATE.md; the test still requires CLAUDE.md, .trk/, .agents/skills, and the operator playbook, and now requires the `trk status` and `trk status --json` commands that file actually names.

## 2026-10-14T01:38Z log
Full-repo review (2026-10-13, read-only, autobots) and owner decisions. Baseline: main green on e3f805a; 810 tests, the guards and dogfood pass. The review found silent false-clean scans: `scan` exits 0 with files unchecked when a directory scan skips ERB views, a cop raises, a file is unreadable, or a nested config is broken (`--all-cops` too), because the runner ignores RuboCop's exit status and errors. Those were backlog notes since 2026-10-04 and never reached Next. It also found four cop-accuracy defects. Owner decisions: false-clean fixes go next, with exit 2 for internal crashes and for zero-file scans; QA-found defects in scan's pass/fail path go straight to Next (CLAUDE.md quality bar, land-slice and dogfood-round skills); cop accuracy follows, Demeter first; MFA on both gemspecs; RuboCop `~> 1.91` with `--diff` behind `--dry-run`; calibration code leaves the gem; retire docs/archive, metz_scan_design.md and implementation-notes.md; parallelize the slow test group; the README pass starts from local branch docs/readme-split; parked/project-analyzer-config is tracked in the backlog. Applied outside the repo: main branch protection now enforces admins and requires the `rubydex` job; local leftovers deleted (err.txt, out.json, raw.sh, a prunable /private/tmp worktree, 13 merged local branches).

## 2026-10-14T04:41Z log
MFA now required for gem pushes (owner decision 2026-10-13): both gemspecs set rubygems_mfa_required, Gemspec/RequireMFA is enabled again, and the release checklist, its issue template and the release skill ask the owner to confirm rubygems.org MFA at the "UI and API" level before pushing.

## 2026-10-14T04:41Z log
Retired docs/archive, docs/maintainers/metz_scan_design.md and docs/maintainers/implementation-notes.md (owner decision 2026-10-13) after moving their live facts into CLAUDE.md, the skills, the operator playbook, docs and code comments. The skills orient from trk status --json; git history keeps the text.

## 2026-10-14T04:41Z log
Calibration pipeline moved to tools/lib/metz_scan/calibration (owner decision 2026-10-13), so the metz-scan gem no longer ships it. The three bin scripts and the Rakefile load tools/lib; release_metadata_test asserts the gem leaves it out.

## 2026-10-14T16:47Z log
False-clean scans fixed (owner decisions 2026-10-13): scan exits 2 whenever it could not check the code: a RuboCop error (a cop that raises, an unreadable file, a broken nested config, a .rubocop.yml whose ERB fails to evaluate, or an infinite autocorrect loop, in default mode and under --all-cops, with or without --auto-fix), a metz-scan crash of any kind (labeled "internal error" with a backtrace), or no files scanned ("no files scanned" on stderr). Errors win over findings, and exit 2 prints the cause on stderr with nothing on stdout. RuboCop errors are detected by the two messages RuboCop 1.91 and 1.92 print for them ("An error occurred while", "Infinite loop detected in"), so a RuboCop upgrade must keep them or extend the match. Default-mode directory scans check ERB, HAML and Slim templates under app/views through Metz::FileClassifier.view?, the wrapper's first call into a rubocop-metz module; --all-cops file discovery is unchanged. Spec tests came first from a different model, including a second round for three gaps the re-review found (the autocorrect loop, crashes outside StandardError, and default-mode --auto-fix ignoring a broken .rubocop.yml); three existing tests now expect exit 2 for zero-file scans. Known consequences: in-place --auto-fix output appears only after RuboCop finishes, corrections in-place --auto-fix already wrote stay on disk when it exits 2 (plain RuboCop behaves the same; --dry-run restores every file), and --all-cops --auto-fix always uses the progress formatter. Work on this slice found three more pass/fail-path defects (per-cop inherit_mode, project RuboCop options, default-mode --auto-fix ignoring AllCops Exclude), queued in Next under rule 7. Two backlog notes describing defects of the same kind moved to Next too: the summary-counts defect from v060-qa-remaining, and scope-loader-inherit-mode-gaps, folded into the per-cop inherit_mode item.

## 2026-10-14T16:47Z log
Rule-7 items queued with the false-clean fix, reproduced on the fixed code. (1) Per-cop inherit_mode: `Metz/OperationsTooManyPublicMethods` with `inherit_mode: merge: [Include]` and `Include: ['lib/**/*']`, plus app/services/billing.rb with two public methods: `scan .` exits 0 with offense_count 0 and no suppression entry, while `scan . --all-cops` and plain `rubocop --only Metz/OperationsTooManyPublicMethods` report the offense. ProjectConfigScope keeps only Include, Exclude and Enabled per cop, so the merged Include reads as a replacement and ConfigExclusions drops the offense. (2) Summary counts: ok.rb plus broken.rb with a syntax error exits 1 with one Lint/Syntax offense, but the summary reports clean_file_count 2, files_with_offenses 0 and "Metz compliance: 100% (2/2 files clean)". (3) Project options: a .rubocop holding --display-only-correctable or --except Metz, or RUBOCOP_OPTS='--except Metz', makes `scan .` exit 0 at 100% for a file with a Metz/MethodsTooLong offense; --fail-level fatal there makes `scan --auto-fix` exit 0 with the offense left; --autocorrect there makes `scan --all-cops` rewrite source files; --format simple there makes every scan exit 2. (4) Default-mode --auto-fix: with `AllCops: Exclude: ['legacy.rb']`, `scan .` exits 0 but `scan . --auto-fix` reports a Metz offense in legacy.rb and exits 1, because auto-fix hands RuboCop the given paths with --force-default-config instead of the files scan checks.

## 2026-10-14T17:27Z log
Metz/ViewsDeepNavigation's AllowedReceivers is now declared in rubocop-metz's default.yml as an empty list. The cop already read it, but whenever a project set it RuboCop warned that the cop does not support the parameter, although the setting worked. Found during the cop accuracy work.

## 2026-10-14T17:27Z log
Cop accuracy fixed (owner decision 2026-10-13; owner questions 26-28, 2026-10-14). Metz/DemeterTrainWreck reports a chain under a binary operator, because an operator now ends the chain, and a unary operator (! -@ +@ ~) adds no link. Metz/ControllersTooManyDirectCollaborators and Metz/ViewsDeepNavigation honor a per-cop Include under plain RuboCop and --all-cops: an Include that still lists the cop's default pattern (directly or through inherit_mode merge) keeps the stock scope, engines and nested apps included, and adds its other paths; an Include without it replaces the scope; Exclude always applies. RuboCop resolves an inherited Include against the directory of the config that sets it, so when a parent directory's config lists the default pattern and RuboCop runs in a subdirectory, the two cops check nothing there; they follow RuboCop on purpose (comment on default_scope_kept?). The default scan keeps both cops on their stock scope: the wrapper's ConfigExclusions calls each cop's new public default_scope_file?(file), which applies the classifier and Exclude and ignores Include (question 28). The view extractors now read ERB <%== and output blocks, HAML and Slim control lines and output blocks, HAML != &= ~ output and attribute hashes, Slim output after a tag and unquoted attribute values, and only `ruby` filter bodies. Metz/ControllersTooManyDirectCollaborators counts a namespaced ALL_CAPS constant as its namespace when it is read as data: bare, or the receiver of include? each map fetch [] keys values first size any? empty? length count last key? to_a dig sample each_with_index, or of == != < <= > >= <=> + - * / % ** (questions 26 and 27). So User::STATUSES.include?(x) counts as User and use(Net::HTTP) as Net, while Net::HTTP.get and Billing::API.charge stay separate collaborators. The README and skill now say the default scan lets a per-cop Include narrow a Metz cop but not widen it, and that the two Rails-aware cops ignore it there. Spec tests came first from a different model. This work found one more pass/fail-path defect, template Ruby the extractors cannot read, queued in Next under rule 7, and two smaller gaps, logged as backlog notes demeter-setter-chain and all-cops-template-artifacts.

## 2026-10-14T17:27Z log
Rule-7 item queued with the cop accuracy fix, reproduced on the fixed code. Each case is a view at app/views/x/show.html.<ext> whose only long chain, user.account.owner.profile.email (five links, written chain below), sits in one form the extractors cannot read, and `scan` exits 0 with "Metz compliance: 100% (1/1 files clean)" both for the file and for `.`: ERB `<% for item in chain.items %>` and `<%= chain.map { |i| %>`; HAML `%p Hello #{chain}`, `%a(href=chain) hi`, `%a(title=")")= chain` (the attribute skip ignores quotes) and an attribute hash split across lines; Slim `li: a href=chain`, `a*{ href: chain } hi` and `a href="#{chain}" hi`. The control `<%= chain %>` exits 1 with two offenses from two cops.

## 2026-10-14T18:44Z log
The test suite now runs as parallel processes (owner decision 2026-10-13). `bundle exec rake` runs the fast group as one process and each slow file as its own process, 4 at a time and never more than the CPU count, slowest files first; TEST_JOBS caps that count, and TEST_JOBS=1 runs serially. `rake test:slow` runs the slow files the same way, and `rake test:fast` is unchanged. Each test process gets its own scratch directory for scan tests. In clean clones on 2026-10-14 the full suite (938 runs) took 119 s, against 431 s serial.

## 2026-11-02T18:30Z log
Issue #102: development and CI Ruby is 4.0.9. `.ruby-version` is the pin, and CI reads that file. ruby/setup-ruby moves from the v1.331.0 commit to the v1.334.0 commit because the older pin's version list rejects 4.0.9 on hosted runners. The gem floor stays `>= 4.0`. No gem or lockfile changes. On Ruby 4.0.9 the suite was 943 runs and 0 failures without rubydex (10 skips) and with rubydex (2 skips). RuboCop was clean. Dogfood reported 0 findings.

## 2026-11-11T22:42Z log
PR description check skips collapsed blocks (owner decision 2026-11-11). bin/check_pr_description blanks a <details>...</details> block before it applies the prose rules and the section check, so reviewer detail can sit in the PR body without tripping them. A block needs a line that starts with <details> and a closing tag after it. An opener with no closing tag, <details open>, and a tag inside fenced code or an HTML comment are not blocks and stay checked. Required sections must still sit outside the block with content of their own. The playbook copy in .cursor/rules/opening-a-pr.mdc now allows one collapsed block after the sections, so its last sentence is no longer verbatim pstack text. Known limits: the <summary> line is skipped though a reader sees it, and a heading on the line right after </details> counts as a section though GitHub shows it as plain text. A different model wrote the 20 spec tests (14 fail without the script change) and a different model reviewed the change in three rounds.

## 2026-11-11T23:13Z log
PR description check, QA fix round 1 on PR #110. A fenced code block now closes only on a fence line of the same character at least as long as the opener, so a shorter fence line inside a longer fence no longer ends it early and lets a later <details> line hide visible text. A closing tag with anything between details and > (</details x>, </details/>) now ends the block. Each pattern matches to the end of the body when unclosed, so the scan stays linear on a hostile 64 KB body (under 0.01 s measured). A different model added 8 tests first; 4 failed before the fix.

## 2026-11-16T20:30Z log
Scan & Scope Engine review tasks queued and prioritized (2026-11-16). Four new engine/contract findings added from review: (F-4, rule 7) Scan#merge_project_analyzers and SuppressionLedger.partition! ignore all_cops and always build ProjectConfigScope.store instead of full RuboCop::ConfigStore, so under `scan . --all-cops` a default-eligible MetzProject/* finding in a file excluded via remote inherit_from exits 1 despite README directing remote-config users to --all-cops, and default scan instantiates up to 5 ConfigStore objects and runs TargetFileDiscovery.for_project_config twice (Runner.perform and ProjectAnalyzerRunner.merge!); (F-1) ProjectAnalyzerRunner#rubocop_target_files (project_analyzer_runner.rb:103-104) still branches on force_default_config: to TargetFileDiscovery.with_forced_defaults, deleted in 5ea1aea, raising NoMethodError for programmatic callers; (F-2) Scan#render dispatches SarifRenderer before JsonGuidance.compact!, omitting stock-cop help/fullDescription in live `--all-cops --format sarif` that `report --format sarif` includes; (F-3) Commands::Report never requires rubocop-metz, so SarifRuleDescriptors#registry_metadata loses Metz/* why_it_matters on raw `rubocop --format json` files in fresh CLI runs (and OffenseExtractor lacks registry fallback for text). F-4 and F-1 touch the same ProjectAnalyzerRunner scope path and are queued together in Next #3 under rule 7; F-2 and F-3 do not affect scan pass/fail and sit in backlog (sarif-all-cops-stock-guidance, report-raw-rubocop-json-guidance) to stay within the 4KB Goal+Next cap until ready-now Rule 7 items land. Next reordered so all 5 ready-now Rule 7 fixes (#1-#5) precede the 2 owner-design-gated scope items (#6-#7), followed by --dry-run/--diff (#8, which also removes AutoFix#capture_files full-tree RAM snapshotting), README narrative (#9), and Codex dogfooding (#10).

## 2026-11-16T20:46Z resolve wave1-specs-and-designs
Dispatched: 2026-11-16T20:40Z to gemini-4-hydrogen subagents
Goal: Write red spec tests for Next #1, #2, #3 (F-4/F-1), and F-2/F-3 in disjoint files; draft owner design proposals for Next #6 and #7
Outcome: 4 red spec-test suites created and verified RuboCop-clean (inherit_mode, auto_fix_scope, all_cops_analyzer_scope, sarif_and_report_guidance); Next #6 and #7 design proposals drafted

## 2026-11-16T20:55Z resolve wave2a-impl
Dispatched: 2026-11-16T20:48Z to gemini-4-hydrogen coding-workers
Goal: Implement Slice 1 (inherit_mode in project_config_scope.rb), Slice 2 (auto_fix scope parity in scan.rb + auto_fix.rb), and F-3 (report raw rubocop JSON guidance in report.rb + offense_extractor.rb + sarif_rule_descriptors.rb)
Outcome: Slice 1 (inherit_mode), Slice 2 (auto_fix scope parity), and F-3 (report raw rubocop JSON guidance) implemented and verified green

## 2026-11-16T21:15Z resolve wave2b-impl-and-review
Dispatched: 2026-11-16T20:56Z to gemini-4-hydrogen coding-worker + reviewer
Goal: Implement Next #3 (all-cops analyzer scope, shared per-scan scope, dead with_forced_defaults removal) + F-2 (SARIF --all-cops stock guidance); review Slices 1, 2, and F-3
Outcome: Next #3 (shared scan scope + --all-cops analyzer scope + F-1) and F-2 (SARIF --all-cops stock guidance) implemented; Wave 2A review returned 4 actionable P2 edge cases

## 2026-11-16T21:24Z resolve wave3-review-and-polish
Dispatched: 2026-11-16T21:16Z to gemini-4-hydrogen reviewer + doc-reviewer + fast-coding-worker
Goal: Review Wave 2B changes, check docs/skill freshness across all slices, and apply Wave 2A P2 review fixes
Outcome: Wave 2B review, docs freshness review, and Wave 2A P2 review fixes completed

## 2026-11-16T21:30Z log
Scan & Scope Engine hardening landed on fix/scan-scope-engine-hardening (2026-11-16, Gemini 4 Hydrogen subagents: spec-test-writer -> coding-worker -> reviewer + doc-reviewer -> fast-coding-worker). Closed Next #1-#3 and backlog items sarif-all-cops-stock-guidance + report-raw-rubocop-json-guidance:
1. Per-cop and inherited inherit_mode (former Next #1): ProjectConfigScope retains inherit_mode in SCOPE_KEYS (for both AllCops and per-cop sections), falls back to inherited top-level inherit_mode when an inheriting config omits it, and integrates rubocop-metz defaults into RuboCop::ConfigLoader.default_configuration before merge_with_default. Updated DDR 2026-07-08 and stale ConfigExclusions comment. Red-green: scan_inherit_mode_test.rb (5 runs).
2. Default-mode scan --auto-fix scope parity (former Next #2, owner decision question 29): AutoFix#resolve_scope reuses TargetFileDiscovery.scan_scope in default mode so --auto-fix and --dry-run honor AllCops: Exclude, include app/views ERB/HAML/Slim templates, apply TargetRubyVersion, fail closed with exit 2 ("no files scanned") before snapshotting when empty, and rescue JSON::ParserError on report read. Red-green: scan_auto_fix_scope_test.rb (10 runs).
3. Shared per-scan scope, --all-cops analyzer scope, and dead parameter removal (former Next #3, F-4 + F-1): Scan#scan resolves TargetFileDiscovery.scan_scope once per default scan (1 discovery pass + 1 ProjectConfigScope::ConfigStore shared across Runner, TargetRubyVersion, SuppressionLedger, and ProjectAnalyzerRunner); under --all-cops, ProjectAnalyzerRunner discovers files via RuboCop::TargetFinder with RuboCop::ConfigStore and ConfigDisables/ConfigExclusions fall back to RuboCop::ConfigStore (recording unchecked line: nil ledger entries for remote inherit_from configs while respecting AllCops: DisabledByDefault); removed dead force_default_config: / with_forced_defaults from ProjectAnalyzerRunner. Red-green: scan_all_cops_analyzer_scope_test.rb (5 runs).
4. SARIF and report guidance parity (F-2 + F-3): Scan#render runs JsonGuidance.compact! before SarifRenderer so live `scan --all-cops --format sarif` emits stock RuboCop Descriptions in rule help/fullDescription matching `report --format sarif`; Commands::Report requires rubocop-metz and OffenseExtractor/SarifRuleDescriptors share O(1) Registry.global fallback when neither the offense nor guidance specifies why_it_matters (preserving explicit nil/empty overrides). Updated README.md guidance and suppression notes. Red-green: scan_sarif_and_report_guidance_test.rb (4 runs).

## 2026-11-16T21:56Z resolve ab-wave1-specs
Dispatched: 2026-11-16T21:51Z to gemini-4-hydrogen spec-test-writers
Goal: Write red spec tests for Proposal A (.rubocop / RUBOCOP_OPTS ignored + stderr note) and Proposal B (widening/replacing per-cop Include in default scan + OperationsTooManyPublicMethods Include parity)
Outcome: Red spec suites created and RuboCop-clean: scan_rubocop_cli_options_test.rb (12 runs, 9 red) and scan_widened_include_test.rb + scan_rails_aware_include_test.rb Req 3 (11 red)

## 2026-11-16T22:02Z resolve ab-wave2-plugin-and-docs
Dispatched: 2026-11-16T21:59Z to gemini-4-hydrogen coding-worker
Goal: Add Metz::FileClassifier.template?, align OperationsTooManyPublicMethods with relevant_file?, update test_file_groups.rb, and update README/SKILL/DDR for Proposal A & B
Outcome: Metz::FileClassifier.template?, OperationsTooManyPublicMethods#relevant_file?, test_file_groups.rb, and README/SKILL/DDR updates completed and verified

## 2026-11-16T22:16Z resolve ab-wave2-scan-engine
Dispatched: 2026-11-16T22:02Z to gemini-4-hydrogen coding-worker
Goal: Implement RuboCopInvocation + IgnoredCliOptionsNote (Proposal A) and ExecutionConfigStore + view_templates + ConfigExclusions + PathScopedIncludeNote (Proposal B)
Outcome: RuboCopInvocation, IgnoredCliOptionsNote, ExecutionConfigStore, InheritedIncludeRewriter, view_templates, ConfigExclusions, and PathScopedIncludeNote implemented; 15 scan suites + rubocop green

## 2026-11-16T22:24Z resolve ab-wave3-review
Dispatched: 2026-11-16T22:16Z to gemini-4-hydrogen reviewer + doc-reviewer
Goal: Independent correctness/edge-case review and docs-freshness review of Proposal A and Proposal B implementation
Outcome: Reviewer caught 2 P1 suppression edge cases + 1 P2 ConfigLoader state leak; doc-reviewer caught stale CLAUDE.md architecture bullet and runner.rb comment

## 2026-11-16T22:31Z resolve ab-wave3-fixes
Dispatched: 2026-11-16T22:24Z to gemini-4-hydrogen coding-worker
Goal: Apply red-green fixes for P1 AutoFix per-cop Exclude/Enabled parity, P1 stock Exclude ledger provenance, P2 ConfigLoader state isolation, view_templates cop caching, and CLAUDE.md/comment updates
Outcome: Red-green fixes applied for AutoFix per-cop Exclude/Enabled parity, stock Exclude ledger provenance, ConfigLoader state isolation, view_templates cop caching, and CLAUDE.md/DDR/comment updates

## 2026-11-16T22:37Z log
Proposals A & B landed on fix/scan-scope-engine-hardening (owner decisions 2026-11-16, Gemini 4 Hydrogen subagents: spec-test-writers -> coding-workers -> reviewer + doc-reviewer -> coding-worker):
1. Isolate scan from .rubocop and RUBOCOP_OPTS with stderr note (former Next #3 / Proposal A): RuboCopInvocation drives RuboCop::Runner directly across all 4 scan modes (scan, scan --all-cops, scan --auto-fix, scan --all-cops --auto-fix) with isolated ConfigLoader and PendingCopsReporter state so .rubocop and RUBOCOP_OPTS never alter findings, exit status, output format, or file contents. IgnoredCliOptionsNote prints one stderr line (`metz-scan: note: ignoring RuboCop CLI options from <sources>; configure settings in .rubocop.yml instead`) when a non-empty .rubocop file and/or RUBOCOP_OPTS is present on non-exit-2 runs. Red-green: scan_rubocop_cli_options_test.rb (12 runs).
2. Honor widening and replacing per-cop Include in default scan (former Next #4 / Proposal B): ExecutionConfigStore replaces --force-default-config with an in-memory execution ConfigStore keeping stock Metz thresholds/Enabled plus project AllCops scope and per-cop Include (clearing stock Exclude when dropped or project-sourced so SuppressionLedger records explicit stock-pattern reasons; honoring per-cop Exclude and Enabled: false in default-mode AutoFix without enabling opt-in cops). InheritedIncludeRewriter rewrites relative non-`/**` Include globs across `.rubocop*` inherit_from chains; OperationsTooManyPublicMethods moves path scoping to relevant_file?; TargetFileDiscovery.view_templates discovers .erb/.haml/.slim templates (Metz::FileClassifier.template?) in ViewsDeepNavigation's effective Include scope (ignoring non-template assets); ConfigExclusions and PathScopedIncludeNote use effective Include scope. Updated README.md, skills/metz-scan/SKILL.md, CLAUDE.md, DDR 2026-07-08, and scan_rails_aware_include_test.rb Requirement 3. Red-green: scan_widened_include_test.rb (10 runs) + scan_auto_fix_scope_test.rb (11 runs).

## 2026-11-19T22:42Z log
Release v0.7.0 prep: both gems 0.6.0 -> 0.7.0, Gemfile.lock, release-issue dry-run expectations, README install pin ~> 0.7.0, docs/releases/v0.7.0.md, docs/releases/README.md. Minor bump: Ruby >= 4.0 floor, scan ignores .rubocop and RUBOCOP_OPTS and exits 2 when unable to check code, default scan honors Enabled: false and widened/replaced per-cop Include, JSON top-level guidance map, calibration tooling excluded from shipped gem.

## 2026-11-20T00:03Z log
v0.7.0 published to GitHub Packages and rubygems.org (tag v0.7.0 -> 5118ffb, GitHub Release live, rubocop-metz then metz-scan, bin/check_published_gem 0.7.0 PASS; owner pushed rubocop-metz 0.7.0 and metz-scan 0.7.0 to rubygems.org with MFA and verified via gem list -r -e).

## 2026-11-24T22:48Z resolve wave1-internal-i1
Dispatched: 2026-11-24T22:43Z to gemini-4-hydrogen
Goal: Remove dead render_issue_comment_summary, deduplicate release_checklist issue template, ignore .claude/worktrees
Outcome: Removed render_issue_comment_summary (+test/fixtures/guard/docs), deduplicated .github/ISSUE_TEMPLATE/release_checklist.md, added .claude/worktrees/ to .gitignore, and verified focused tests green

## 2026-11-24T22:55Z resolve wave1-internal-i2
Dispatched: 2026-11-24T22:43Z to gemini-4-hydrogen
Goal: Add shared per-scan SourceCache, memoize RubydexBackend, delete obsolete 0.2.8 MethodVisibility overlay, unify Finding/USES_INDEX, inline pass-through wrappers
Outcome: Added shared SourceCache, memoized RubydexBackend, deleted obsolete 0.2.8 MethodVisibility overlay, unified Analyzers::Finding and USES_INDEX, inlined 4 pass-through wrappers; rubocop and dogfood clean

## 2026-11-24T22:55Z resolve wave1-internal-i3
Dispatched: 2026-11-24T22:43Z to gemini-4-hydrogen
Goal: Add test/metz_scan and test/support to .rubocop.yml test_excludes and consolidate non-autofix scan_exit_* tests
Outcome: Added test/metz_scan and test/support to .rubocop.yml test_excludes, merged 7 non-autofix scan_exit_* files into 2 (20 in-process fast + 17 shim errors), isolated RuboCop::PathUtil.reset_pwd

## 2026-11-24T23:00Z resolve wave1-contract-specs
Dispatched: 2026-11-24T22:43Z to codex:gpt-6.2-sol
Goal: Write red spec tests in isolated worktree for C1 (--auto-fix removal) and C2 (explain MetzProject/*, 4 named cop messages, scan --baseline)
Outcome: GPT-6.2-sol authored 7 RuboCop-clean contract spec files in /tmp/metz-scan-contract-specs (53 expected red failures, 0 Ruby errors)

## 2026-11-24T23:13Z resolve wave1-internal-review
Dispatched: 2026-11-24T23:00Z to codex:gpt-6.2-sol
Goal: Cross-vendor review of Internal Slices I1-I3
Outcome: GPT-6.2-sol reviewed I1-I3 and re-checked fixes: resolved per-file TargetRubyVersion via config_store, unsupported Ruby ArgumentError propagation, ExceptionDeclaration + calibration SourceCache coverage, TargetFileDiscovery cwd cache reset, and frozen RubydexBackend arrays

## 2026-11-24T23:13Z log
Internal simplicity slices I1-I3 landed (Hydrogen workers + GPT-6.2-sol review): (I1) retired closed-issue bin/render_issue_comment_summary (+test/fixtures/read-only guard/docs), deduplicated .github/ISSUE_TEMPLATE/release_checklist.md to point to RELEASE_CHECKLIST.md + bin/create_release_issue, added .claude/worktrees/ to .gitignore; (I2) added shared per-run Analyzers::SourceCache with per-file TargetRubyVersion resolution across all 7 AST-reading analyzer/triage collectors and calibration FindingRunner, memoized and froze RubydexBackend declarations/documents/method_declarations, deleted obsolete Rubydex 0.2.8 MethodVisibility overlay, unified Analyzers::Finding.define and USES_INDEX/index_backed_analyzers, inlined 4 pass-through wrappers; (I3) added test/metz_scan and test/support to .rubocop.yml test_excludes, merged 7 non-autofix scan_exit_* suites into scan_exit_scope_and_config_test.rb (in-process, 3.1s) and scan_exit_errors_test.rb, and reset RuboCop PathUtil/ConfigFinder cwd caches in TargetFileDiscovery.

## 2026-11-25T22:38Z resolve wave2-cops-and-explain
Dispatched: 2026-11-25T00:18Z to gemini-4-hydrogen
Goal: Implement 4 named Metz/* cop messages and MetzProject/* support in metz-scan explain
Outcome: Implemented named messages for MethodsTooLong, ClassesTooLong, MethodsTooManyParameters, and OperationsTooManyPublicMethods, plus MetzProject/* support in metz-scan explain

## 2026-11-25T22:38Z resolve wave2-scan-baseline-and-autofix
Dispatched: 2026-11-25T00:18Z to gemini-4-hydrogen
Goal: Remove --auto-fix/--unsafe/--dry-run and implement scan --baseline FILE across json/text/sarif/gh-annotations
Outcome: Removed --auto-fix/--unsafe/--dry-run and implemented scan --baseline FILE validation, offense/suppression delta filtering, and summary scorecard output

## 2026-11-25T22:38Z resolve wave2-docs-and-caller-tests
Dispatched: 2026-11-25T00:18Z to gemini-4-hydrogen
Goal: Trim skills/metz-scan/SKILL.md around --baseline, update README/FAQ/RELEASE_CHECKLIST/CLAUDE.md/DDR, and update downstream test fixtures
Outcome: Trimmed skills/metz-scan/SKILL.md (-41 lines/-2181 bytes) around scan --baseline, updated README/FAQ/RELEASE_CHECKLIST/CLAUDE.md/DDR, deleted 5 auto-fix suites, and updated caller snapshots

## 2026-11-25T23:01Z resolve wave2-review
Dispatched: 2026-11-25T22:38Z to codex:gpt-6.2-sol
Goal: Cross-vendor review of Wave 2 feature and cleanup slices against 3050911
Outcome: GPT-6.2-sol reviewed Wave 2 (01a214dc) and re-checked fixes (01a214e8): cop-keyed metric normalization preserving identifier text, strict BaselineLoader location and null-byte validation, exact ProjectAnalyzerMetadata summary recomputation, pre-baseline ComplianceScorecard file counts, ::Const and anonymous Class.new handling, and SKILL/README/FAQ updates

## 2026-11-25T23:01Z log
Dropped Next step: Raise the RuboCop floor to `~> 1.91` and replace `--dry-run`'s write-then-restore with RuboCop's `--diff` (owner decision 2026-10-13). Spec tests come first from a different model: `--dry-run` must never write project files.
Reason: Superseded: --auto-fix, --unsafe, and --dry-run removed pre-1.0 per owner decision

## 2026-11-25T23:01Z log
Wave 2 feature and cleanup slices landed (Hydrogen workers + GPT-6.2-sol contract specs & review): added scan --baseline FILE delta filtering across json/text/sarif/gh-annotations (preserving pre-baseline compliance and recomputing project_analyzers summaries), added method/class names to MethodsTooLong/ClassesTooLong/MethodsTooManyParameters/OperationsTooManyPublicMethods, added MetzProject/* support to metz-scan explain, removed --auto-fix/--unsafe/--dry-run, and trimmed skills/metz-scan/SKILL.md.

## 2026-11-26T00:13Z log
add Release prep v0.8.0: bumped both gems to 0.8.0 for #138 (--baseline, cop target names, --auto-fix removal); release notes in docs/releases/v0.8.0.md.

## 2026-11-26T00:40Z log
v0.8.0 published: tag v0.8.0 at 88af0a8 (PR #139 merge, green main run 45729069941); GitHub Release live; GitHub Packages publish rubocop-metz then metz-scan; bin/check_published_gem 0.8.0 PASS; owner pushed both gems to rubygems.org in the same order (0.8.0 confirmed via rubygems.org API).

## 2026-12-03T19:10Z log
Reworked PR #145 (plain-YAML default config loading): SafeProjectConfig parses .rubocop.yml with Psych.safe_load (Regexp and Symbol permitted, RuboCop duplicate-key warnings, top-level Hash ValidationError, ConfigNotFoundError) and rejects ERB up front (with a gem-specific error for inherit_gem); ExcludeEntryLocator shares the boundary; --all-cops analyzer suppressions fall back to RuboCop's loaded config for ERB configs; ProjectConfigScope/InheritedConfigPaths guards Bundler.load on BUNDLE_GEMFILE; .rubocop.yml drops ERB while keeping Metz/* excludes checked. Spec tests and independent review by Claude Opus 5.5 (Medium).

## 2026-12-03T21:44Z log
Fixed red main CI (run 47202057312 on a926585): ScanExitDefaultConfigLoadingTest referenced Scan:: constants but required only metz_scan/cli, which loads the scan command lazily, so two tests raised NameError when they ran before any in-process scan (reproduced with --seed 30169). Added an explicit require of metz_scan/commands/scan; the file passes under seeds 30169 and 1-4, and no other test file uses Scan:: without requiring it. Unblocks Dependabot PRs #141 and #142 (#143 is superseded by #142, which carries rubocop-ast 1.54.0).

## 2026-12-03T23:58Z log
Release prep for v0.9.0 (minor, owner-approved 2026-12-03): bumped both gem versions, Gemfile.lock, the release-issue dry-run pin and README install examples to 0.9.0, and drafted docs/releases/v0.9.0.md. Minor because #145 changed default behavior: a default scan on a repo whose .rubocop.yml contains ERB now exits 2 instead of evaluating it (confirmed: same ERB-config repo exits 0 under v0.8.0 and 2 on the prep branch). The notes call #145 out as a security fix at the owner's request.

## 2026-12-04T00:42Z log
v0.9.0 published: tag v0.9.0 at d81c0c1 (PR #148 merge, green main run 47235772770); GitHub Release live; GitHub Packages publish rubocop-metz then metz-scan; bin/check_published_gem 0.9.0 PASS, and a fresh consumer of the published gems exits 2 on an ERB .rubocop.yml (the #145 security fix is live); owner pushed both gems to rubygems.org in the same order (0.9.0 confirmed via rubygems.org API).

## 2026-12-16T07:05Z log
Fixed #152, #153, and #154 per owner-approved contracts: narrowed Metz/OperationsTooManyPublicMethods default Include (and FileClassifier.operation?) to app/operations/**/*.rb only; extracted DelegationWrapper and updated PublicApiMethods with source-order Ruby visibility tracking to deduplicate pass-through self.foo -> new(...).foo wrappers (handling parenthesized bodies, rejecting logic-bearing delegation args, ignoring foreign/meta singletons, isolating class-body private/protected from def self.*, and honoring implicit/self private_class_method and public_class_method across def self.* and class << self); defaulted CountAsOne to [array, hash, heredoc, method_call] on Metz/MethodsTooLong and [array, hash, heredoc] on Metz/ClassesTooLong; updated docs/application-operations.md and skills/metz-scan/SKILL.md. Cross-vendor spec tests and regression cases authored by gpt-6.3-astra; full rake (1118 runs, 5706 assertions, 0 failures, 0 errors, 2 skips), rubocop (298 files, 0 offenses), check_dogfood, and pre-commit guards pass.

## 2026-12-22T00:00Z log
Release prep for v0.10.0 (minor): bumped both gem versions, Gemfile.lock, the release-issue dry-run pin and README install examples to 0.10.0, and drafted docs/releases/v0.10.0.md. Minor because #155 changed default behavior on three cops. A v0.9.0-vs-HEAD scan of a small sample app confirmed the notes: length and wrapper findings drop, app/services is out of the operations cop by default, and a def self.x after a bare private is newly counted as public. Project Include is honored in default mode; project CountAsOne only under --all-cops.

## 2026-12-22T00:31Z log
v0.10.0 published: tag v0.10.0 at 27a44a9 (PR #156 merge, green main run 50934588886); GitHub Release live; GitHub Packages publish rubocop-metz then metz-scan; bin/check_published_gem 0.10.0 PASS, and a fresh consumer of the published gems shows the #155 cop changes; owner pushed both gems to rubygems.org in the same order (0.10.0 confirmed via rubygems.org API, checksums match the GitHub Packages builds).

## 2026-12-22T00:37Z log
Scan summary no longer counts unparseable files as clean: a file with a Lint/Syntax offense is left out of clean_file_count and Metz compliance and counted in files_with_offenses, in text, JSON, --baseline, and report on raw RuboCop JSON. Reports saved by earlier versions keep their recorded counts. Exit statuses are unchanged. README and skills/metz-scan/SKILL.md define the metric accordingly.

## 2026-12-22T03:32Z log
View templates no longer scan clean when their only long chains sit in Ruby the extractors dropped. ERB for loops, brace blocks and 'end if' tags, HAML interpolation, attributes and multi-line script, and Slim nested tags, splats, quoted interpolation and continued script are now read; HAML and Slim share a TemplateWalker. All nine recorded reproductions exit 1 (0 before). Against the real compilers: HAML, 980 real templates, missed chains 124 to 0; Slim, the gem's own test templates, no source chain missed. Ruby under HAML/Slim comments and Slim plain text is no longer reported. Known limit: 25 unusual ERB tags across 3,000 real templates are still dropped, mostly several statements ending in an opener, or a block opened inside parentheses. Dropped fragments are still silent; reporting them is an open owner decision.

## 2026-12-22T03:41Z log
Independent review of the template reader found eight issues, all fixed before landing: Slim conditional comments and inline ruby filters are read, text after '%p =' and inline javascript is not, ERB 'when a, b' is read, Windows line endings no longer shift template positions or corrupt autocorrect, and fragments rewritten in order to parse are checked by Metz cops only, so autocorrect cannot touch them.

## 2026-12-22T04:20Z log
Dropped backlog: all-cops-template-artifacts
Added: 2026-10-14T17:27Z
Note: Under --all-cops, stock cops run on the Ruby extracted from a view template passed explicitly and report extraction artifacts, so scan exits 1 on clean templates. On main 9f1f1b1, an ERB view with two output tags gets Style/FrozenStringLiteralComment, Layout/InitialIndentation, Layout/TrailingWhitespace and Layout/TrailingEmptyLines for each tag, a Slim view with nothing extracted gets Lint/EmptyFile, and HAML `:ruby` and Slim `ruby:` filter bodies get the same kinds of artifacts plus Lint/UselessAssignment for a variable the template uses later. The cop accuracy fix extracts more HAML and Slim forms, which now show them too, and sends a filter body that is not valid Ruby through the control-line and do-block reduction (invalid templates only). Found 2026-10-14.
Reason: Fixed: only Metz cops check templates, so stock cops no longer report extraction artifacts

## 2026-12-22T04:20Z log
View templates get Metz findings only (owner decision 2026-12-21): stock and custom cops skip .erb, .haml and .slim files in plain rubocop, its language server and --all-cops, so rubocop -A no longer rewrites tags into broken templates and --all-cops no longer fails clean templates on extraction artifacts. The mechanism is a prepend on RuboCop's private Cop::Team#roundup_relevant_cops that goes by path; if RuboCop renames that method, the template autocorrect tests fail. Rejected: a rubocop:disable all / enable Metz comment on each fragment, because -A then deleted templates' own Metz suppressions, --ignore-disable-comments crashed or wrote into the markup, and a template's own rubocop:enable brought stock cops back. Known limits, both as before: --disable-uncorrectable still adds todo comments for Metz findings, and another gem's extractor that hands RuboCop a different file name bypasses the rule.

## 2026-12-22T05:08Z log
scan now names template Ruby it could not read, in one stderr note per scan (owner approved the wording 2026-12-21; exit status, score and report are unchanged). Extractors expose unread_offsets, and the note re-reads templates because the RuboCop result cache skips extraction on repeat scans. On 3,980 real ERB and HAML templates it named 32 places in 23 files.

## 2026-12-31T21:35Z log
Release prep for v0.11.0 (minor): bumped both gem versions, Gemfile.lock, the release-issue dry-run pin and README install examples to 0.11.0, and drafted docs/releases/v0.11.0.md. Minor because #158-#161 change scan results, the compliance score and which cops check templates. Side-by-side v0.10.0 and HEAD runs on small sample apps confirmed the notes: dropped template chains are now reported, an unparseable file is no longer clean, the unread-Ruby note prints, and rubocop -A leaves an ERB view unchanged.

## 2026-12-31T22:18Z log
v0.11.0 published: tag v0.11.0 at 4f3da62 (PR #162 merge, green main run 53046438111); GitHub Release live; GitHub Packages publish rubocop-metz then metz-scan; bin/check_published_gem 0.11.0 PASS; owner pushed both gems to rubygems.org (0.11.0 confirmed via rubygems.org API, checksums match the GitHub Packages builds).

## 2026-12-31T23:24Z log
scan --baseline output now says what changed: text and GitHub annotations lead each finding with [new] or [grew from 7 to 9], JSON adds baseline_growth {from,to} on grown offenses, SARIF carries baseline_status and baseline_growth in result properties (message and fingerprint unchanged, so hosts keep alert identity), and an empty delta ends 'No new or grown offenses.' Owner approved the output and its spec tests 2026-12-31. FAQ now says keyword arguments count toward the parameter limit. Measured job enqueues in the controller collaborator cop: 48 of 1,942 findings (2.5%), so no exemption; I18n alone causes 217 (11%) and the owner approved allowlisting it as its own slice.

## 2026-12-31T23:27Z log
Dropped Next step: collaborator-i18n-allowlist — Owner decision needed: add I18n to CORE_COLLABORATOR_ALLOWLIST in Metz/ControllersTooManyDirectCollaborators. Measured 2026-12-31 with the cop's own collector on the local calibration checkouts (12 apps with controllers, 11,071 methods, 1,942 over MaxCollaborators): 217 findings (11%, in 8 apps) exist only because I18n counts as a collaborator; it is the most counted constant. Exempting job enqueues (perform_later/perform_async/enqueue receivers) would clear 48 (2.5%, in 8 apps), 20 of which also involve I18n, so enqueues alone are weak evidence for a cop change. Current accounts for 90, 59 of them in one app.
Reason: Reworded: owner approved on 2026-12-31, re-added below
