---
name: metz-scan
description: "Run metz-scan as the end-of-task design check on Ruby or Rails projects. Use after changing Ruby code and before handing work back: scan, fix the Sandi-Metz-style design findings you introduced, rerun to confirm, and report what remains. Also covers the CLI commands, output formats, project analyzers, and CI use."
---

# Metz Scan

`metz-scan` reports Sandi-Metz-style design pressure in Ruby code. A finding
means "look here", not "defect". Prefix commands with `bundle exec` when the
project's `Gemfile` includes metz-scan; otherwise run `metz-scan` directly.
When neither works, say so in the handoff and leave the `Gemfile` unchanged.
Run from the project root so report paths match `git` paths.

## End-of-task check

Before your first edit, save a baseline JSON report of the unchanged tree. The
fixed directory survives shells that drop variables.

```bash
out="${TMPDIR:-/tmp}/metz-scan-check"
mkdir -p "$out"
bundle exec metz-scan scan . --format json > "$out/base.json"
```

If you started mid-branch without a baseline, extract `<base>` (`HEAD` while
uncommitted, otherwise the merge base) into a temporary directory and scan
inside it so relative paths match `.`:

```bash
out="${TMPDIR:-/tmp}/metz-scan-check"
mkdir -p "$out"
base_dir="$(mktemp -d)"
git archive <base> | tar -x -C "$base_dir"
(cd "$base_dir" && BUNDLE_GEMFILE="$OLDPWD/Gemfile" \
  bundle exec metz-scan scan . --format json) > "$out/base.json"
```

Never overwrite, stash, or check out working-tree files to scan the base.

Pass directories, not changed files: a file named directly is scanned even
when the project excludes it, and cross-file analyzers see only the paths you
pass. When the root is slow, pass the top-level directories that will hold
your changes, for example `app lib`. Reuse these paths in every scan.

Run the rest once, after your changes are complete, not after every edit.

1. Run a delta scan against `$out/base.json`:

   ```bash
   out="${TMPDIR:-/tmp}/metz-scan-check"
   bundle exec metz-scan scan . --baseline "$out/base.json" --format json > "$out/scan.json"
   ```

   Pass `--format text` for a human summary, or inspect one file from JSON:
   `bundle exec metz-scan report "$out/scan.json" --format text | grep '<file>:'`

   `--baseline` reports only `new` and `grew` findings (`baseline_status`; grown
   ones add `baseline_growth` with `from` and `to`), plus
   newly added or changed `suppressions`. Pre-existing unchanged or shrunk
   findings and unchanged suppressions are hidden, `summary.baseline` records
   `pre_existing_offense_count`, `new_offense_count`, and
   `grown_offense_count`, and `scan` exits `0` when no new or grown findings
   remain.

   When your edit grew a method-level finding (`Metz/MethodsTooLong`,
   `Metz/MethodsTooManyParameters`, or a chain cop), try once to reshape your
   own addition so it does not grow, for example a table entry instead of
   another branch; do not refactor code you did not change. Report a class
   that grew without acting on it.

2. Fix each finding reported by the delta scan. Read `why_it_matters` and
   `suggested_next_moves` on the offense when present, else in
   `guidance[cop_name]`; `bundle exec metz-scan explain <rule>` prints full
   metadata (plus configuration for `Metz/*` cops) for both `Metz/*` cops and
   `MetzProject/*` project analyzers (`bundle exec metz-scan project-analyzers`
   lists the analyzer catalog). Fix the design problem, not the threshold: move
   behavior onto the object that owns the data; introduce a named query,
   presenter, or value object; replace parameters that travel together with one
   object; split a long method around named responsibilities; delegate instead
   of walking collaborators. When every fix makes the code harder to read,
   suppress instead (below).

3. Rerun the delta scan with the same paths and baseline into a new file:

   ```bash
   out="${TMPDIR:-/tmp}/metz-scan-check"
   bundle exec metz-scan scan . --baseline "$out/base.json" --format json > "$out/after.json"
   ```

   Repeat steps 2 and 3 until `summary.offense_count` is `0` (exit `0`) or only
   acknowledged items remain, then run the project's tests; a design fix that
   breaks a test is not done. Suppressed findings move to `suppressions`.

4. Hand off with a metz-scan section: the scan command; `summary.baseline`
   counts; each finding you fixed (`cop_name`, `path:line`, design move); each
   new or changed suppression, with its reason; and any `new` or `grew`
   finding you left, and why.

## Changes that are not fixes

Do not make these, even when a finding disappears:

- Moving code where the scan does not look, or looks less: an excluded
  directory, an ERB, HAML, or Slim template (only the view cops check them),
  or a directory you add to `AllCops: Exclude`.
- Renaming a `*Service` class, or moving an operation out of `app/operations`,
  so a name- or path-scoped cop stops matching.
- Splitting a method into position-named helpers (`step_1`, `build_part_2`,
  `do_build`, `build_impl`) or at an arbitrary line.
- Moving methods into a mixin, concern, or helper module only the original
  class includes, leaving the same collaborators and public surface.
- Making public methods private while callers still reach them with `send`.
- Hiding a Demeter chain behind locals, `tap`, `then`, or `send` while the
  caller still walks the same object graph.
- Raising `Max` or adding `AllowedMethods`: the default scan ignores them.
- Setting `Enabled: false`: the default scan records every hidden finding in
  the suppression ledger, so it is a suppression, not a fix.

## Suppressions

Suppress only after a genuine fix attempt, when the finding is wrong for this
code or every fix reads worse. Write the reason at the site and cover the
smallest span: inline on the reported line, or a block closed with
`# rubocop:enable Metz/<Cop>`.

```ruby
def build(row) # rubocop:disable Metz/MethodsTooLong -- mirrors vendor schema
```

In `.rubocop.yml`, use a per-cop `Exclude` with the reason above the entry:

```yaml
Metz/ClassesTooLong:
  Exclude:
    # Generated from the vendor schema; regenerated on every schema change.
    - "app/models/vendor_schema.rb"
```

Never disable a cop for a whole file, add application code to
`AllCops: Exclude`, or suppress without a reason. The report's
`suppressions` ledger lists each finding an inline directive, a per-cop
`Exclude`, or `Enabled: false` hid, with its `reason` or
`reason_status: missing`. Report every suppression in the handoff; when the
same reason recurs, ask the human whether to add a per-cop `Exclude`.

## Exit status and output

- `0` at least one file checked and no findings; `1` findings reported.
  Exit status `64` is a usage error (missing path, unknown option, invalid
  format): fix the command. `2` means the scan could not check the code: a
  RuboCop error (a cop raised, an unreadable file, or a `.rubocop.yml` at the
  root or in a subdirectory that is unreadable, contains ERB, is not valid
  YAML, or names a missing `inherit_from` file; with
  `--all-cops`, also any config RuboCop rejects, such as an unknown cop name),
  an internal `metz-scan` error, or no files scanned. It wins over findings and leaves stdout without a report:
  read stderr, fix the cause, rerun. Neither is a finding.
- Stdout holds the report; stderr holds `metz-scan: note:` lines and errors.
- A `could not read the Ruby at N places in view templates` note means that
  Ruby went unchecked, even on exit `0`. Put each statement in its own tag or
  on its own line, then rerun.
  A note about `.rubocop` or `RUBOCOP_OPTS` means those RuboCop CLI flags
  were ignored (use `.rubocop.yml`); a note about an uninstalled `inherit_gem`
  means that gem's `Exclude` was skipped (do not install it). If path-scoped
  cops did not check files under a root, rescan from inside it only if it is
  the intended project (nested engines or dummy apps are expected).
- Suppressed findings do not count toward `offense_count` or the exit status.
- `Lint/Syntax` means RuboCop could not parse the file at its detected Ruby
  version, so its rules went unchecked and it does not count as clean; set
  `AllCops: TargetRubyVersion` or fix the syntax.

## Scope

The default scan runs only `Metz/*` cops at stock thresholds. From the
project's `.rubocop.yml` it reads only file scope (`AllCops: Exclude`,
per-cop `Include` and `Exclude`), `Enabled: false` for `Metz/*` cops, the
`Metz` department, and `MetzProject/*` analyzers, and
`AllCops: TargetRubyVersion`. A directory scan checks Ruby files plus `.erb`,
`.haml`, and `.slim` templates in `Metz/ViewsDeepNavigation`'s scope
(`app/views` by default); they count toward the scorecard's `N/M files clean`.
Default mode parses `.rubocop.yml` as plain YAML and rejects ERB before
parsing. `--all-cops` runs the full RuboCop suite under the project config,
with RuboCop's own file discovery (templates still get only `Metz/*` findings),
and needs the project's extension gems; it
evaluates ERB and loads declared plugins, so use it only on repositories whose
configuration you trust.

It also runs the default project analyzers `MetzProject/RepeatedBranching`
and `MetzProject/ServiceSoup`; treat their findings like any cop finding.
Suppress one with `# metz-scan:disable MetzProject/<Rule> -- reason` (block
form closed by `# metz-scan:enable MetzProject/<Rule>`) or a
`MetzProject/<Rule>` `Exclude`; `# rubocop:disable` does not reach analyzers.
`--project-analyzers` adds advisory findings: keep them out of the fix loop
unless the task asks for a broader design review. Some analyzers need the
optional Rubydex bundle group and report nothing without it; do not install
Rubydex unless the human asks.

## Other commands

```bash
bundle exec metz-scan rules --json
bundle exec metz-scan explain Metz/MethodsTooLong
bundle exec metz-scan explain MetzProject/ServiceSoup
bundle exec metz-scan project-analyzers
bundle exec metz-scan scan . --baseline "$out/base.json" --format text
bundle exec metz-scan scan . --project-analyzers --format json
bundle exec metz-scan scan app lib --format text
bundle exec metz-scan scan . --format sarif
bundle exec metz-scan scan . --format gh-annotations
```

`--format sarif` is for code-scanning upload. `--format gh-annotations`
shows findings inline on GitHub pull requests; exit status `1` fails the
step unless the workflow sets `continue-on-error`. `metz-scan` does not
auto-fix design findings; run `bundle exec rubocop -a` directly if the project
uses RuboCop for style.
