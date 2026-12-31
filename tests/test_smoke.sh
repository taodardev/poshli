#!/bin/sh
#
# Poshli - Smoke tests for all public functions under set -eu
#
# SPDX-License-Identifier: LGPL-3.0-only
# Copyright (C) Taodar
# This file is part of Poshli. See LICENSE for the full license text.
#

TEST_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_DIR=$(cd "$TEST_DIR/.." && pwd)
. "$TEST_DIR/test_runner.sh"

SH_BIN="${POSHLI_TEST_SHELL:-/bin/sh}"
if [ -n "${POSHLI_TEST_BUNDLE:-}" ]; then
	smoke_mode=bundle
else
	smoke_mode=src
fi

printf '\n--- Running test_smoke.sh (using %s) ---\n' "$SH_BIN"

SMOKE_DIR=$(_test_tmp_file smoke)
SMOKE_FILE="$SMOKE_DIR/file.txt"
SMOKE_EMPTY="$SMOKE_DIR/empty.txt"
SMOKE_SUBDIR="$SMOKE_DIR/subdir"
SMOKE_SCRIPT=$(_test_tmp_file smoke_child.sh)
SMOKE_OUT=$(_test_tmp_file smoke.out)
SMOKE_ERR=$(_test_tmp_file smoke.err)

mkdir "$SMOKE_DIR" "$SMOKE_SUBDIR" || exit 1
printf 'hello\n' > "$SMOKE_FILE" || exit 1
: > "$SMOKE_EMPTY" || exit 1

cat > "$SMOKE_SCRIPT" <<'SMOKE_EOF'
#!/bin/sh
set -eu

smoke_mode=$1
smoke_repo=$2
smoke_fixture=$3
smoke_inject=${4:-}

if [ -n "$smoke_inject" ]; then
	: "$_poshli_smoke_injected_undefined"
fi

if [ "$smoke_mode" = "bundle" ]; then
	. "$smoke_repo/poshli.sh"
else
	. "$smoke_repo/src/core.sh"
	. "$smoke_repo/src/num.sh"
	. "$smoke_repo/src/fs.sh"
	. "$smoke_repo/src/system.sh"
	. "$smoke_repo/src/case_data.sh"
	. "$smoke_repo/src/str.sh"
	. "$smoke_repo/src/encoding.sh"
	. "$smoke_repo/src/time.sh"
fi

smoke_file="$smoke_fixture/file.txt"
smoke_empty="$smoke_fixture/empty.txt"
smoke_subdir="$smoke_fixture/subdir"
smoke_missing="$smoke_fixture/missing"
# Invalid UTF-8: a lone 0xFF byte. Under set -eu the variable itself is valid.
smoke_bad_utf8=$(printf '\377')
smoke_closed_stdout() {
	( exec 1>&-; "$@" ) 2>/dev/null || :
}

# Success paths: one call for every public function (54 in total).
num_is_integer "42"
num_is_natural "42"
num_is_number "3.14"
num_is_hex "0xFF"
num_is_bin "0b101"
num_is_octal "0o755"
num_is_bool "true"
num_to_decimal "0xFF" >/dev/null
num_randomize "5" >/dev/null
num_scale_decimal "1.23" 2 >/dev/null
num_in_range "5" "1" "10"
num_clamp "5" "1" "10" >/dev/null
num_muldiv "6" "7" "3" trunc >/dev/null

fs_is_file "$smoke_file"
fs_is_dir "$smoke_subdir"
fs_is_readable "$smoke_file"
fs_is_writable "$smoke_file"
fs_is_exec "$smoke_file" || :
fs_is_empty_file "$smoke_empty"
fs_is_nonempty_file "$smoke_file"
fs_is_symlink "$smoke_file" || :
fs_is_plain_text "$smoke_file"
fs_is_world_writable "$smoke_file" || :
fs_is_owned_by_current_user "$smoke_file"
fs_mode_allows "$smoke_file" user r

str_empty ""
str_trim " hi " >/dev/null
str_trim_left " hi " >/dev/null
str_trim_right " hi " >/dev/null
str_lower "ABC" >/dev/null
str_upper "abc" >/dev/null
str_starts_with "abc" "a"
str_ends_with "abc" "c"
str_contains "abc" "b"
str_len "abc" >/dev/null
str_is_valid_utf8 "abc"
str_len_bytes "abc" >/dev/null
str_replace "a" "b" "abc" >/dev/null
str_remove_prefix "abc" "a" >/dev/null
str_remove_suffix "abc" "c" >/dev/null
str_repeat "a" 2 >/dev/null
str_join "," "a" "b" >/dev/null
str_quote "a b" >/dev/null

encoding_base64_encode "abc" >/dev/null
encoding_base64_decode "YWJj" >/dev/null

system_is_root || :
system_has_command sh
TMPDIR=$smoke_fixture
system_tmpdir >/dev/null

time_civil_to_day "2026" "12" "9" >/dev/null
time_day_to_civil "20796" >/dev/null
time_weekday "20796" >/dev/null
time_parse_hhmm "12:34" >/dev/null
time_parse_date "2026-12-09" >/dev/null
time_format_duration "3661" >/dev/null

# Controlled failure paths: one error call for every public function.
num_is_integer "x" || :
num_is_natural "x" || :
num_is_number "x" || :
num_is_hex "x" || :
num_is_bin "x" || :
num_is_octal "x" || :
num_is_bool "x" || :
num_to_decimal "x" >/dev/null 2>&1 || :
num_randomize "0" >/dev/null 2>&1 || :
num_scale_decimal "1.23" "x" >/dev/null 2>&1 || :
num_in_range "x" "1" "2" || :
num_clamp "x" "1" "2" >/dev/null 2>&1 || :
num_muldiv "1" "1" "1" "x" >/dev/null 2>&1 || :

fs_is_file "$smoke_missing" || :
fs_is_dir "$smoke_missing" || :
fs_is_readable "$smoke_missing" || :
fs_is_writable "$smoke_missing" || :
fs_is_exec "$smoke_missing" || :
fs_is_empty_file "$smoke_missing" || :
fs_is_nonempty_file "$smoke_missing" || :
fs_is_symlink "$smoke_missing" || :
fs_is_plain_text "$smoke_missing" >/dev/null 2>&1 || :
fs_is_world_writable "$smoke_missing" >/dev/null 2>&1 || :
fs_is_owned_by_current_user "$smoke_missing" >/dev/null 2>&1 || :
fs_mode_allows "$smoke_file" "bad" "w" >/dev/null 2>&1 || :

str_empty "x" || :
smoke_closed_stdout str_trim "x"
smoke_closed_stdout str_trim_left "x"
smoke_closed_stdout str_trim_right "x"
str_lower "$smoke_bad_utf8" >/dev/null 2>&1 || :
str_upper "$smoke_bad_utf8" >/dev/null 2>&1 || :
str_starts_with "abc" "z" || :
str_ends_with "abc" "z" || :
str_contains "abc" "z" || :
str_len "$smoke_bad_utf8" >/dev/null 2>&1 || :
str_is_valid_utf8 "$smoke_bad_utf8" || :
smoke_closed_stdout str_len_bytes "abc"
str_replace >/dev/null 2>&1 || :
str_remove_prefix >/dev/null 2>&1 || :
str_remove_suffix >/dev/null 2>&1 || :
str_repeat "a" "x" >/dev/null 2>&1 || :
str_join >/dev/null 2>&1 || :
smoke_closed_stdout str_quote "a b"

encoding_base64_encode >/dev/null 2>&1 || :
encoding_base64_decode "!" >/dev/null 2>&1 || :

( PATH=/nonexistent system_is_root ) || :
system_has_command "" || :
( TMPDIR=relative; system_tmpdir ) >/dev/null 2>&1 || :

time_civil_to_day "2026" "12" "32" >/dev/null 2>&1 || :
time_day_to_civil "x" >/dev/null 2>&1 || :
time_weekday "x" >/dev/null 2>&1 || :
time_parse_hhmm "24:00" >/dev/null 2>&1 || :
time_parse_date "bad" >/dev/null 2>&1 || :
time_format_duration "x" >/dev/null 2>&1 || :

# No internal lowercase _poshli_* variable may survive a public call.
if set | LC_ALL=C grep -q '^_poshli_[A-Za-z0-9_]*='; then
	printf 'test_smoke: internal _poshli_* temporaries remain after public calls:\n' >&2
	set | LC_ALL=C grep '^_poshli_[A-Za-z0-9_]*=' >&2
	exit 1
fi
SMOKE_EOF

_run_smoke() {
	_smoke_inject=$1
	# shellcheck disable=SC2086  # POSHLI_TEST_SHELL may contain "busybox sh"
	set -- $SH_BIN "$SMOKE_SCRIPT" "$smoke_mode" "$REPO_DIR" "$SMOKE_DIR" "$_smoke_inject"
	"$@" </dev/null >"$SMOKE_OUT" 2>"$SMOKE_ERR"
	_smoke_status=$?
	if [ "$_smoke_status" -ne 0 ] && [ "$_smoke_inject" != inject ]; then
		cat "$SMOKE_ERR" >&2
	fi
	unset _smoke_inject
}

_run_smoke ""
assert_status 0 "$_smoke_status" "smoke: all public functions run under set -eu and leave no temporaries"

# Negative control: the same child script must fail when an undefined
# variable is expanded under set -eu.
_run_smoke inject
assert_false "$_smoke_status" "smoke: undefined variable under set -eu fails the child script"

unset _smoke_status
test_summary
