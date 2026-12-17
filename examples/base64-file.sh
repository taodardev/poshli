#!/bin/sh
#
# SPDX-License-Identifier: LGPL-3.0-only
# Copyright (C) Taodar
# This file is part of POSHLI. See LICENSE for the full license text.
#
# Example: Base64 encode and decode to a file (binary-safe, no $(...)).

script_dir=$(cd "$(dirname "$0")" && pwd) || exit 1
# shellcheck disable=SC1091  # library path resolved at runtime
. "$script_dir/../poshli.sh" || exit 1

tmpbase=$(system_tmpdir) || exit 1
umask 077
workdir="$tmpbase/poshli-base64-example.$$"
mkdir "$workdir" || exit 1
trap 'rm -rf "$workdir"' 0 HUP INT TERM

encoded=$(encoding_base64_encode "hello POSHLI") || exit 1
printf 'encoded: %s\n' "$encoded"
encoding_base64_decode "$encoded" > "$workdir/decoded.txt" || exit 1
decoded=$(cat "$workdir/decoded.txt") || exit 1
if [ "$decoded" != "hello POSHLI" ]; then
	printf 'round trip failed\n' >&2
	exit 1
fi
printf 'decoded: %s\n' "$decoded"
