#!/bin/sh
#
#  Poshli - source hygiene CI gate
#
#  SPDX-License-Identifier: LGPL-3.0-only
#  Copyright (C) Taodar
#  This file is part of Poshli. See LICENSE for the full license text.
#
#  Checks production shell lines in src/*.sh and poshli.sh:
#
#	- no echo or eval commands;
#	- every stderr write (>&2) uses printf;
#	- diagnostics use the literal "Poshli: <function>:" prefix, with these
#	  exact, justified exceptions:
#	    * _poshli_str_case_map builds "str_$1" so the diagnostic names the
#	      public caller (str_lower or str_upper);
#	    * _poshli_fs_read_mode uses "Poshli: %s:" and receives the public
#	      function name as its first argument (fs_is_world_writable or
#	      fs_mode_allows);
#	- printf formats must not be double-quoted variables, except the exact
#	  machine-generated decode format in encoding_base64_decode: it only
#	  contains three-digit octal escapes and doubled percent signs built
#	  from validated Base64 input (see src/encoding.sh).
#
#  Comment lines are ignored. Any finding fails the gate.
#

set -u

repo_root=$(
	unset CDPATH
	cd "$(dirname "$0")/../.." && pwd
) || exit 1
cd "$repo_root" || exit 1

if ! command -v awk >/dev/null 2>&1; then
	printf 'check_source_hygiene: awk is not installed\n' >&2
	exit 1
fi
if [ ! -f poshli.sh ]; then
	printf 'check_source_hygiene: missing generated bundle poshli.sh\n' >&2
	exit 1
fi

if LC_ALL=C awk '
	BEGIN { bad = 0; sq = sprintf("%c", 39) }
	function report(f, n, msg) {
		printf "%s:%d: %s\n", f, n, msg
		bad++
	}
	function quoted_value(s, q,   rest, i) {
		rest = substr(s, 2)
		i = index(rest, q)
		if (i == 0) {
			qok = 0
			return ""
		}
		qok = 1
		return substr(rest, 1, i - 1)
	}
	FNR == 1 { current_func = "" }
	{
		line = $0
		if (line ~ /^[ \t]*#/)
			next

		if (line ~ /^[a-zA-Z_][a-zA-Z0-9_]*\(\)[ \t]*\{/) {
			current_func = line
			sub(/\(\).*/, "", current_func)
			sub(/^[ \t]*/, "", current_func)
		}

		if (line ~ /(^|[^A-Za-z0-9_])(echo|eval)([^A-Za-z0-9_]|$)/)
			report(FILENAME, FNR, "forbidden command or builtin: echo/eval")

		if (line ~ /printf[ \t]+"[^"]*[$]/) {
			if (!(current_func == "encoding_base64_decode" &&
				line ~ /^[ \t]*printf "[$]_poshli_encoding_base64_decode_esc" \|\| \{/))
				report(FILENAME, FNR, "printf format must not be a double-quoted variable")
		}

		if (line ~ />&2/) {
			if (line !~ /^[ \t]*printf[ \t]/) {
				report(FILENAME, FNR, "stderr write must use printf")
				next
			}
			s = line
			sub(/^[ \t]*printf[ \t]+/, "", s)
			if (substr(s, 1, 1) != sq && substr(s, 1, 1) != "\"") {
				report(FILENAME, FNR, "stderr printf format must be a quoted literal")
				next
			}
			qchar = substr(s, 1, 1)
			qok = 0
			fmt = quoted_value(s, qchar)
			if (!qok) {
				report(FILENAME, FNR, "unterminated stderr printf format")
				next
			}
			if (index(fmt, "$") > 0 || index(fmt, "`") > 0) {
				report(FILENAME, FNR, "stderr printf format contains uncontrolled interpolation")
				next
			}
			if (fmt ~ /^Poshli: /) {
				tmp = fmt
				sub(/^Poshli: /, "", tmp)
				sub(/:.*/, "", tmp)
				if (tmp == "%s") {
					if (current_func != "_poshli_fs_read_mode")
						report(FILENAME, FNR, "printf %s diagnostic prefix is only allowed in _poshli_fs_read_mode")
				} else if (tmp != current_func) {
					report(FILENAME, FNR, "diagnostic prefix function \"" tmp "\" does not match current function \"" current_func "\"")
				}
			} else if (fmt == "%s\\n") {
				i = index(substr(s, 2), qchar)
				rest = substr(s, 2 + i)
				sub(/^[ \t]+/, "", rest)
				if (substr(rest, 1, 1) != sq && substr(rest, 1, 1) != "\"") {
					report(FILENAME, FNR, "printf %s diagnostic message must be a quoted literal")
					next
				}
				mq = substr(rest, 1, 1)
				qok = 0
				msg = quoted_value(rest, mq)
				if (!qok) {
					report(FILENAME, FNR, "unterminated diagnostic message")
					next
				}
				if (msg ~ /^Poshli: str_[$]1: /) {
					if (current_func != "_poshli_str_case_map")
						report(FILENAME, FNR, "dynamic str_$1 diagnostic is only allowed in _poshli_str_case_map")
				} else if (msg ~ /^Poshli: [a-z][a-z0-9_]*: /) {
					tmp = msg
					sub(/^Poshli: /, "", tmp)
					sub(/:.*/, "", tmp)
					if (tmp != current_func)
						report(FILENAME, FNR, "diagnostic prefix function \"" tmp "\" does not match current function \"" current_func "\"")
				} else {
					report(FILENAME, FNR, "diagnostic message does not start with Poshli: <function>:")
				}
			} else {
				report(FILENAME, FNR, "stderr printf format does not start with Poshli: <function>:")
			}
		}
	}
	END { exit (bad > 0 ? 1 : 0) }
' src/*.sh poshli.sh; then
	printf 'Source hygiene checks passed.\n'
	exit 0
fi

printf 'Source hygiene check failed.\n' >&2
exit 1
