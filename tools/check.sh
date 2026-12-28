#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Repository gate. Two modes:
#   tools/check.sh           fast, the default (a branch before review, main after a merge):
#                            version, install contract, LEPIC at the pin, no hosts, workflows,
#                            the plain-Dart core, flutter analyze, and only the Flutter tests of
#                            what really changed (tools/t affected); the bot's tests only when bot/
#                            changed; the smaller release-tool tests (sbom, test order,
#                            check-workflow, tools/t, the incremental publisher, the screens
#                            feedback service) only when tools/ changed; tools/rel's own suite
#                            (tools/rellib/tests) only when a file it runs or reads
#                            changed: tools/rel, tools/env.sh, tools/rellib/, tools/signer/,
#                            tools/releases/, tools/release-files.py, tools/publish-update-json.sh,
#                            tools/push-github.sh, release/, app/assets/config/app-config.toml.
#   tools/check.sh --full    everything: the whole flutter test suite, the integration tests and
#                            the web build and LEPIC's golden-vector replay too. Once per release candidate: tools/rel's source
#                            gate runs it, or the release lead on the candidate.
#                            Green on a clean tree, it records /tmp/epic-build/green/<sha>.json
#                            (tools/rellib/green.py; tools/t full ran both passes, with and
#                            without Tor), which G2 reuses for that content; without one G2 runs
#                            first in the release run.
#   tools/check.sh --full --cached
#                            --full with tools/t's per-file result cache (tools/t full without
#                            --no-cache); the rest runs as in --full. For a fast first look at a
#                            G2 rerun (tools/rellib/steps/source-check.sh). It NEVER writes a green
#                            record: a cached run is not evidence; the uncached --full is.
#   In both full modes the step "release tools (tools/)" is skipped when the newest green record
#   (${WFE_GREEN_DIR:-/tmp/epic-build/green}) whose sha is an ancestor of HEAD has no diff to HEAD
#   under tools/ release/ app/assets/config/app-config.toml .github/workflows/ (what those tests
#   read): the same tools tree passed at that commit, so the green record this run writes stays
#   valid. No such record, or any diff: the step runs.
#   tools/check.sh --level text
#                            a change of translation and docs files only (tools/text-paths.txt):
#                            version, no hosts, doc names, the generated translations matching
#                            their sources (every mode), the translations in step, flutter
#                            analyze on the changed Dart files, and the three translation tests
#                            (tools/tlib/select.py TEXT_TESTS). It fails when another file
#                            changed. No release-tool tests, LEPIC step, other tests or web build.
#                            In a new worktree tools/t first fetches the LEPIC clones and library
#                            (from the prebuilt cache; a miss builds it), without which no test
#                            compiles; ~/wfe-worktrees/batch has them.
#   tools/check.sh --list    print the mode, the rule and the tests the fast mode would run; run
#                            nothing.
# Which Flutter tests the fast mode runs is tools/t's selection (tools/tlib/select.py,
# docs/TESTING.md): the change is every file that differs from the merge base with main
# (committed, staged, unstaged and untracked); the tests that directly import a changed file or
# name a changed string key run, plus a fixed set of sentinels, at most 40 for any change. The
# import closure is not walked (tools/t affected --closure; the full run covers the rest). CHECK_BASE=<ref> compares with another ref.
# Usage: tools/check.sh [--full [--cached] | --level text | --list]   (from anywhere inside the main checkout or a worktree)
set -euo pipefail
started_epoch="$(date +%s)"
root="$(git rev-parse --show-toplevel)"
. "$(cd "$(dirname "$0")" && pwd)/env.sh"

mode=fast cached=0
case "${1:-}" in
  "") ;;
  --full) mode=full
    case "${2:-}" in "") ;; --cached) cached=1 ;; *) mode=bad ;; esac ;;
  --list) mode=list ;;
  --level) mode=text; [[ $# == 2 && $2 == text ]] || mode=bad ;;
  *) mode=bad ;;
esac
[[ $mode == bad || ( $# -gt 1 && $cached == 0 && $mode != text ) ]] && { echo "usage: tools/check.sh [--full [--cached] | --level text | --list]" >&2; exit 64; }

# Each step prints its time when it ends, one line (`== bot: ok 4s`; the name is the title up to
# " ("), so a run's log and the audit have per-step times.
# No failure stops the run (keep-going): a failed command marks its step failed, the step's other
# commands and the later steps still run, the step ends with `== <name>: FAILED (exit N) after Ns`
# and the check fails at the end naming every failed step. One run then shows every failure, to be
# fixed in one pass. A step cut short by the shell itself prints its FAILED line from the exit trap.
step_name="" step_t0=0 step_rc=0
failed=()
step_label() { local n="${step_name%% (*}"; printf '%s' "$n"; }
step_done() {
  [[ -n $step_name ]] || return 0
  if (( step_rc )); then
    printf '== %s: FAILED (exit %s) after %ss\n' "$(step_label)" "$step_rc" $((SECONDS - step_t0))
    failed+=("$(step_label)")
  else
    printf '== %s: ok %ss\n' "$(step_label)" $((SECONDS - step_t0))
  fi
  step_name="" step_rc=0
}
step() { step_done; printf '\n== %s\n' "$1"; step_name="$1"; step_t0=$SECONDS; }
# `<command> || step_failed $?`: the step's first failing exit code is the one it reports.
step_failed() { (( step_rc )) || step_rc="$1"; }
check_end() {
  step_done
  (( ${#failed[@]} )) || return 0
  printf '\ncheck FAILED (%s): %s\n' "$mode" "$(printf '%s; ' "${failed[@]}" | sed 's/; $//')"
  exit 1
}
on_exit() {
  local rc=$?
  [[ $rc != 0 && -n $step_name ]] && printf '== %s: FAILED (exit %s) after %ss\n' "$(step_label)" "$rc" $((SECONDS - step_t0))
  return 0
}
trap on_exit EXIT

# The change: files that differ from the merge base with main, untracked ones included.
base_ref="${CHECK_BASE:-main}"
base="$(git -C "$root" merge-base HEAD "$base_ref" 2>/dev/null || git -C "$root" rev-parse HEAD)"
# The text level judges the change, so it needs the ref it is compared with.
if [[ $mode == text ]] && ! git -C "$root" merge-base HEAD "$base_ref" >/dev/null 2>&1; then
  echo "check.sh --level text: no merge base with $base_ref (CHECK_BASE)" >&2
  exit 1
fi
changed="$( (git -C "$root" diff --name-only --no-renames "$base"; git -C "$root" ls-files --others --exclude-standard) | sort -u)"
bot_changed=0
grep -q '^bot/' <<<"$changed" && bot_changed=1
tools_changed=0
grep -q '^tools/' <<<"$changed" && tools_changed=1
# What tools/rellib/tests runs or reads (checked against the tests): not lepic.rev, the vector
# scripts or the other tools.
rel_changed=0
grep -qE '^(tools/(rel|env\.sh|release-files\.py|publish-update-json\.sh|push-github\.sh)$|tools/(rellib|signer|releases)/|release/|app/assets/config/app-config\.toml$)' <<<"$changed" && rel_changed=1

if [[ $mode == full ]]; then
  echo "check mode: FULL$( ((cached)) && echo ' CACHED') (whole flutter test suite, integration tests, bot, release tools, web build)"
elif [[ $mode == text ]]; then
  echo "check mode: text level (translation and docs files only: tools/text-paths.txt)"
else
  echo "check mode: fast (--full runs everything: once per release candidate, by tools/rel)"
  echo "rule: tools/t affected (the tests that directly import the change or name a changed key, plus the sentinels, at most 40)$([[ $bot_changed == 1 ]] && echo '; bot/ changed: bot tests run')$([[ $tools_changed == 1 ]] && echo '; tools/ changed: small tool tests run (sbom, tlib ...)')$([[ $rel_changed == 1 ]] && echo '; tools/rel inputs changed: tools/rellib/tests run (rule: tools/rel, env.sh, rellib/, signer/, releases/, release-files.py, publish-update-json.sh, push-github.sh, release/, app-config.toml)')"
  "$root/tools/t" affected --list --base "$base_ref"
fi
[[ $mode == list ]] && exit 0

step "version (https://docs.btlabs.uk/developers/releases/)"
"$root/tools/version.sh" check || step_failed $?

if [[ $mode != text ]]; then
  step "install contract (docs/install-contract.md)"
  "$root/tools/check-install-contract.sh" || step_failed $?
fi

step "no hosts in code (docs/settings-file.md)"
"$root/tools/check-no-hosts.sh" || step_failed $?

step "doc names (tools/doc-names.allow)"
names_rc=0
python3 "$root/tools/check-doc-names.py" || names_rc=$?
# The docs site (btlabs-docs) keeps its own allow file; checked when its checkout is here.
docs_site="${BTLABS_DOCS:-$HOME/btlabs-docs}"
if [[ -f "$docs_site/tools/check-doc-names.py" ]]; then
  python3 "$docs_site/tools/check-doc-names.py" || names_rc=$?
else
  echo "docs site: no checkout at $docs_site (BTLABS_DOCS), skipped"
fi
[[ $names_rc == 0 ]] || step_failed "$names_rc"

# A generated file edited by hand, or a source not synced, fails here, before anything (flutter
# pub get among them) could write the generated Dart again.
step "generated translations (tools/l10n generated)"
"$root/tools/l10n" generated || step_failed $?

# The text level stops here, after its own three steps.
if [[ $mode == text ]]; then
  step "text files only (tools/text-paths.txt)"
  other="$(CHANGED="$changed" python3 -c 'import os,sys; sys.path.insert(0, sys.argv[1] + "/tools")
from tlib import select
print("\n".join(select.not_text(sys.argv[1], [p for p in os.environ["CHANGED"].split("\n") if p])))' "$root")" || step_failed $?
  if [[ -n $other ]]; then
    printf '%s\n' "$other"
    echo "not text files: this change needs tools/check.sh, without --level"
    step_failed 1
  fi

  step "translations in step (tools/l10n check)"
  "$root/tools/l10n" check || step_failed $?

  step "flutter analyze (changed files)"
  dart_changed=()
  while IFS= read -r f; do
    [[ $f == app/*.dart && -f $root/$f ]] && dart_changed+=("${f#app/}")
  done <<<"$changed"
  # The app's packages come from app/third_party; a new worktree has none yet.
  [[ -d $root/app/third_party/lepic-flutter ]] || "$root/tools/lepic.sh" sync || step_failed $?
  if (( ${#dart_changed[@]} )); then
    (cd "$root/app" && flutter pub get >/dev/null && flutter analyze --no-pub "${dart_changed[@]}") || step_failed $?
  else
    echo "no Dart file changed"
  fi

  step "translation tests"
  "$root/tools/t" file app/test/l10n_test.dart app/test/l10n_quality_test.dart app/test/l10n_percent_test.dart || step_failed $?

  { check_end; printf '\ncheck passed (text)\n'; exit 0; }
fi

step "workflows (.github/workflows, tools/check-workflow.py)"
python3 "$root/tools/check-workflow.py" || step_failed $?

step "tip finders (app/test/support/tips.dart)"
# find.byTooltip and tester.pageBack do not see the app's material_ui/cupertino_ui tips and Back
# button, so a findsNothing on them passes without checking anything: use byTip and pageBack.
if tip_hits="$(cd "$root/app" && grep -rnE 'find\.byTooltip|tester\.pageBack|\.pageBack\(\)' --include='*.dart' test integration_test tool | grep -v '^test/support/tips\.dart:' | grep -v '^[^:]*:[0-9]*: *//')"; then
  echo "$tip_hits"
  echo "use byTip(...) and pageBack(tester) from test/support/tips.dart"
  step_failed 1
fi

# Everything that takes seconds runs before the minutes: a release run once failed on a lint
# after the full Flutter suite had passed (docs/TESTING.md, "Order of the steps").
if [[ $mode == full || $bot_changed == 1 ]]; then
  step "bot"
  (cd "$root/bot" || exit; uvx ruff check .; r=$?; uv run pytest -q || r=$?; exit $r) || step_failed $?
fi

# Newest green record whose sha is an ancestor of HEAD, if nothing under the paths the release
# tools' tests read differs from it (working tree and untracked files included): prints its short sha.
release_tools_green() {
  local dir="${WFE_GREEN_DIR:-$HOME/epic-build/green}" f sha
  local paths=(tools release app/assets/config/app-config.toml .github/workflows)
  for f in $(ls -t "$dir"/*.json 2>/dev/null); do
    sha="$(sed -n 's/.*"sha": *"\([0-9a-f]\{7,40\}\)".*/\1/p' "$f" | head -1)"
    [[ -n $sha ]] && git -C "$root" merge-base --is-ancestor "$sha" HEAD 2>/dev/null || continue
    # the newest ancestor decides; an older one is not looked at
    git -C "$root" diff --quiet "$sha" -- "${paths[@]}" || return 1
    [[ -z "$(git -C "$root" ls-files --others --exclude-standard -- "${paths[@]}")" ]] || return 1
    git -C "$root" rev-parse --short "$sha"
    return 0
  done
  return 1
}

if [[ $mode == full || $tools_changed == 1 ]]; then
  step "release tools (tools/)"
  if [[ $mode == full ]] && green_sha="$(release_tools_green)"; then
    echo "skip: release tools unchanged since green $green_sha"
  else
  # tools/rel's own tests (docs/RELEASING.md), then the single-file ones, each as its file says.
  if [[ $mode == full || $rel_changed == 1 ]]; then
    (cd "$root" && python3 -m unittest discover -s tools/rellib/tests) || step_failed $?
  fi
  (cd "$root" && python3 -m unittest discover -s tools/tlib/tests) || step_failed $?
  (cd "$root" && python3 -m unittest discover -s tools/signer/tests) || step_failed $?
  (cd "$root" && python3 -m unittest tools/test_sbom.py tools/test_flutter_test_order.py \
    tools/test_check_workflow.py tools/publish/test_buildcheck.py) || step_failed $?
  # Says "skip:" and passes without git-filter-repo, gitleaks or trufflehog.
  "$root/tools/publish/test-incremental.sh" || step_failed $?
  if command -v node >/dev/null; then
    (cd "$root" && node --test tools/screens-feedback/feedback.test.mjs) || step_failed $?
  else
    echo "skip: node is not installed (tools/screens-feedback/feedback.test.mjs)"
  fi
  fi
fi

step "LEPIC at the pin (tools/lepic.rev)"
# From the shared clone of the pin (tools/lepic.sh, docs/TESTING.md); LEPIC_SHARED=0 builds in
# app/third_party/lepic instead.
LEPIC_SHARED="${LEPIC_SHARED:-1}" "$root/tools/lepic.sh" build linux || step_failed $?

if [[ $mode == full ]]; then
  step "LEPIC golden vectors (cargo xtask vectors verify)"
  # LEPIC's own replay of its golden vectors, at the pin, in the shared clone (tools/lepic.sh xtask).
  # tools/rel's source gate runs this through --full.
  "$root/tools/lepic.sh" xtask vectors verify || step_failed $?
fi

step "wallet core under plain Dart (no Flutter on its path)"
(cd "$root/app" && dart run bin/core_check.dart) || step_failed $?

step "flutter analyze"
(cd "$root/app" && flutter pub get >/dev/null && flutter analyze --no-pub) || step_failed $?

if [[ $mode == full ]]; then
  step "flutter test (all)"
  # Every test file, slowest first, never from the result cache (green files still fill it);
  # only --cached reads it.
  if (( cached )); then
    "$root/tools/t" full || step_failed $?
  else
    "$root/tools/t" full --no-cache || step_failed $?
  fi

  step "integration tests on LEPIC (Linux, offline)"
  # One run per file: a second app start in one `flutter test` run fails on Linux now and then.
  # The app keeps its PIN vault in the platform keyring. Run by hand (ssh, an agent's shell) there
  # is no unlocked one and the test waits on it forever, so each file gets its own session bus
  # and an unlocked throwaway keyring, and a hard time limit.
  # A file whose failure is the machine's (docs/TESTING.md, "Infrastructure failures are retried
  # once": a timeout before the app started, xvfb, dbus or the keyring not starting) runs once more;
  # a file with a failing test never does.
  run_integration() {
    local t="$1" kr log rc=0
    kr="$(mktemp -d)"; log="$(mktemp)"
    (cd "$root/app" && timeout --kill-after=30 "${WFE_INTEGRATION_TIMEOUT:-600}" \
      dbus-run-session -- bash -c 'export XDG_DATA_HOME="$1"
        printf "throwaway\n" | gnome-keyring-daemon --unlock --components=secrets >/dev/null
        exec xvfb-run -a flutter test --no-pub -d linux "integration_test/$2.dart"' _ "$kr" "$t") 2>&1 \
      | tee "$log" || rc=${PIPESTATUS[0]}
    INTEGRATION_RESULT="$(python3 "$root/tools/tlib/infra.py" classify "$rc" "$log")"
    rm -rf "$kr" "$log"
    return "$rc"
  }
  for t in simple_test history_test; do
    rc=0
    run_integration "$t" || rc=$?
    if [[ $rc != 0 && $INTEGRATION_RESULT == infra* ]]; then
      echo "retried after an infrastructure failure: integration_test/$t.dart (${INTEGRATION_RESULT#infra: })"
      rc=0
      run_integration "$t" || rc=$?
    fi
    [[ $rc == 0 ]] || { [[ $rc == 124 ]] && echo "integration_test/$t.dart: timed out" >&2; step_failed "$rc"; }
  done
else
  step "flutter test (affected vs $base_ref)"
  "$root/tools/t" affected --base "$base_ref" || step_failed $?
fi

if [[ $mode == full ]]; then
  step "web build (the preview, tool/build_web.sh)"
  (cd "$root/app" && tool/build_web.sh >/dev/null) || step_failed $?
fi

check_end
printf '\ncheck passed (%s)\n' "$mode"
if (( cached )); then
  echo "cached run: no green record written (a cached run is not evidence)"
elif [[ $mode == full ]]; then
  # For tools/rel's G2 (docs/RELEASING.md, "Reused results"); never fails the check.
  python3 "$root/tools/rellib/green.py" record --root "$root" --started "$started_epoch" || true
fi
