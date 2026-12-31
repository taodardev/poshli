#!/bin/sh
#
# Poshli - Master test runner executing all test suites
#
# SPDX-License-Identifier: LGPL-3.0-only
# Copyright (C) Taodar
# This file is part of Poshli. See LICENSE for the full license text.
#

TEST_DIR=$(cd "$(dirname "$0")" && pwd)
SH_CMD="${POSHLI_TEST_SHELL:-/bin/sh}"
export POSHLI_TEST_SHELL="$SH_CMD"

# One suite runs at a time. Its output is captured so the final summary line
# can be verified: a suite that aborts before test_summary (for example on a
# shell that exits on an unexpected condition) must be reported as a hard
# failure with an explicit diagnostic, never look like a skip or a clean run.
# Capturing costs nothing at this suite size and keeps the check portable
# (POSIX pipelines report only the last command's status). The capture lives
# in a private directory created atomically with restrictive permissions.
umask 077
SUITE_DIR="${TMPDIR:-/tmp}/poshli_suite.$$"
_try=0
while ! mkdir "$SUITE_DIR" 2>/dev/null; do
	_try=$((_try + 1))
	[ "$_try" -lt 100 ] || {
		printf 'Poshli run_all: cannot create private suite directory\n' >&2
		exit 1
	}
	SUITE_DIR="${TMPDIR:-/tmp}/poshli_suite.$$.$_try"
done
unset _try
SUITE_LOG="$SUITE_DIR/suite.log"
trap 'rm -rf "$SUITE_DIR"' 0 1 2 3 14 15

run_suite() {
	_suite_file="$1"
	_suite_name=${_suite_file##*/}
	# Parse interpreter command into positional arguments (supports e.g. "busybox sh", "bash --posix")
	# shellcheck disable=SC2086
	set -- $SH_CMD "$_suite_file"
	# A suite must not inherit the caller's stdin: a test shim that reads
	# stdin would consume the input of the surrounding runner.
	"$@" </dev/null > "$SUITE_LOG" 2>&1
	_suite_status=$?
	cat "$SUITE_LOG"
	if ! grep -q 'Tests run:' "$SUITE_LOG"; then
		printf 'SUITE ABORTED BEFORE SUMMARY: %s (exit %d)\n' \
			"$_suite_name" "$_suite_status"
		rm -f "$SUITE_LOG"
		unset _suite_file _suite_name
		return 1
	fi
	rm -f "$SUITE_LOG"
	unset _suite_file _suite_name
	return "$_suite_status"
}

printf '========================================\n'
printf '       Poshli TEST SUITE EXECUTION     \n'
printf '========================================\n'

STATUS=0

run_suite "$TEST_DIR/test_num.sh" || STATUS=1
run_suite "$TEST_DIR/test_fs.sh" || STATUS=1
run_suite "$TEST_DIR/test_system.sh" || STATUS=1
run_suite "$TEST_DIR/test_str.sh" || STATUS=1
run_suite "$TEST_DIR/test_encoding.sh" || STATUS=1
run_suite "$TEST_DIR/test_time.sh" || STATUS=1
run_suite "$TEST_DIR/test_smoke.sh" || STATUS=1
run_suite "$TEST_DIR/test_guards.sh" || STATUS=1

printf '\n========================================\n'
if [ "$STATUS" -eq 0 ]; then
	printf '       ALL TEST SUITES SUCCEEDED        \n'
else
	printf '       ONE OR MORE TEST SUITES FAILED   \n'
fi
printf '========================================\n'

exit "$STATUS"
