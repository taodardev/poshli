#!/bin/sh
#
# SPDX-License-Identifier: LGPL-3.0-only
# Copyright (C) Taodar
# This file is part of Poshli. See LICENSE for the full license text.
#
# Example: string trimming, case mapping, replacement and quoting.

script_dir=$(cd "$(dirname "$0")" && pwd) || exit 1
# shellcheck disable=SC1091  # library path resolved at runtime
. "$script_dir/../poshli.sh" || exit 1

line='  Hello, World!  '
trimmed=$(str_trim "$line") || exit 1
left=$(str_trim_left "$line") || exit 1
right=$(str_trim_right "$line") || exit 1
lower=$(str_lower "$trimmed") || exit 1
upper=$(str_upper "$trimmed") || exit 1
replaced=$(str_replace "World" "Poshli" "$trimmed") || exit 1
quoted=$(str_quote "$trimmed") || exit 1
if str_is_valid_utf8 "$trimmed"; then
	valid_utf8='yes'
else
	valid_utf8='no'
fi

[ "$left" = "Hello, World!  " ] || exit 1
[ "$right" = "  Hello, World!" ] || exit 1
[ "$lower" = "hello, world!" ] || exit 1
[ "$upper" = "HELLO, WORLD!" ] || exit 1
[ "$replaced" = "Hello, Poshli!" ] || exit 1
[ "$valid_utf8" = "yes" ] || exit 1

printf 'trimmed: %s\nleft: %s\nright: %s\nlower: %s\nupper: %s\nreplaced: %s\nquoted: %s\nvalid_utf8: %s\n' \
	"$trimmed" "$left" "$right" "$lower" "$upper" "$replaced" "$quoted" "$valid_utf8"
