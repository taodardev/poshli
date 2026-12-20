#!/bin/sh
#
# SPDX-License-Identifier: LGPL-3.0-only
# Copyright (C) Taodar
# This file is part of POSHLI. See LICENSE for the full license text.
#
# Example: deterministic proleptic Gregorian calendar arithmetic.

script_dir=$(cd "$(dirname "$0")" && pwd) || exit 1
# shellcheck disable=SC1091  # library path resolved at runtime
. "$script_dir/../poshli.sh" || exit 1

day=$(time_civil_to_day 2026 12 18) || exit 1
parsed=$(time_parse_date 2026-12-18) || exit 1
civil=$(time_day_to_civil "$day") || exit 1
weekday=$(time_weekday "$day") || exit 1
seconds=$(time_parse_hhmm 09:30) || exit 1
duration=$(time_format_duration 3661) || exit 1

[ "$parsed" = "$day" ] || exit 1
[ "$civil" = "2026-12-18" ] || exit 1
[ "$weekday" = "5" ] || exit 1
[ "$seconds" = "34200" ] || exit 1
[ "$duration" = "01:01:01" ] || exit 1

printf 'day=%s parsed=%s date=%s weekday=%s seconds=%s duration=%s\n' \
	"$day" "$parsed" "$civil" "$weekday" "$seconds" "$duration"
