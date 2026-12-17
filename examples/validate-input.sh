#!/bin/sh
#
# SPDX-License-Identifier: LGPL-3.0-only
# Copyright (C) Taodar
# This file is part of POSHLI. See LICENSE for the full license text.
#
# Example: validate configuration values with POSHLI.

script_dir=$(cd "$(dirname "$0")" && pwd) || exit 1
# shellcheck disable=SC1091  # library path resolved at runtime
. "$script_dir/../poshli.sh" || exit 1

PORT=8080
HOST='  example.com  '
MODE='true'

trimmed=$(str_trim "$HOST") || exit 1
if ! num_is_integer "$PORT" || ! num_in_range "$PORT" 1 65535; then
	printf 'invalid port: %s\n' "$PORT" >&2
	exit 1
fi
if ! num_is_bool "$MODE"; then
	printf 'invalid boolean: %s\n' "$MODE" >&2
	exit 1
fi

printf 'valid configuration: host=%s port=%s mode=%s\n' \
	"$trimmed" "$PORT" "$MODE"
