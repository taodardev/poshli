#!/bin/sh
#
# SPDX-License-Identifier: LGPL-3.0-only
# Copyright (C) Taodar
# This file is part of POSHLI. See LICENSE for the full license text.
#
# Example: select a temporary base with system_tmpdir and create a private
# working directory with restrictive permissions and a cleanup trap.

script_dir=$(cd "$(dirname "$0")" && pwd) || exit 1
# shellcheck disable=SC1091  # library path resolved at runtime
. "$script_dir/../poshli.sh" || exit 1

tmpbase=$(system_tmpdir) || exit 1
printf 'temporary directory base: %s\n' "$tmpbase"

umask 077
workdir="$tmpbase/poshli-tmpdir-example.$$"
mkdir "$workdir" || exit 1
trap 'rm -rf "$workdir"' 0 HUP INT TERM

printf 'private working directory: %s\n' "$workdir"
