#!/bin/sh
#
#  Poshli - helper for local portability runs
#
#  Usage: portability_run.sh <label> <command> [arguments...]
#
#  Runs one suite configuration, echoes its output and verifies that the
#  suite printed its final "Tests run:" summary. A configuration that
#  aborts before the summary is a hard failure: an abort must never look
#  like a skip or a clean run.
#
#  SPDX-License-Identifier: LGPL-3.0-only
#  Copyright (C) Taodar
#  This file is part of Poshli. See LICENSE for the full license text.
#

if [ "$#" -lt 2 ]; then
	printf 'usage: %s <label> <command> [arguments...]\n' "$0" >&2
	exit 2
fi

_label=$1
shift
umask 077
_log_dir=${TMPDIR:-/tmp}/poshli_portability_run.$$
_try=0
while ! mkdir "$_log_dir" 2>/dev/null; do
	_try=$((_try + 1))
	[ "$_try" -lt 100 ] || {
		printf 'portability_run: cannot create private temporary directory\n' >&2
		exit 1
	}
	_log_dir="${TMPDIR:-/tmp}/poshli_portability_run.$$.$_try"
done
unset _try
_log="$_log_dir/run.log"
trap 'rm -rf "$_log_dir"' 0 1 2 3 15

# The command's output is captured so the summary line can be checked
# without relying on pipefail (a POSIX pipeline reports only the last
# command's status). The captured text is echoed afterwards, so the log
# still shows every suite and assertion. stdin is isolated so a test
# cannot consume the input of the surrounding runner.
"$@" </dev/null > "$_log" 2>&1
_status=$?
cat "$_log"

_aborted=0
if ! grep -q 'Tests run:' "$_log"; then
	printf 'ABORTED CONFIGURATION: %s (exit %d) produced no "Tests run:" summary\n' \
		"$_label" "$_status" >&2
	_aborted=1
fi

if [ "$_aborted" -eq 1 ]; then
	exit 1
fi
exit "$_status"
