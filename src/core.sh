# shellcheck shell=sh
#
#  Poshli - POSIX Shell Library
#  Core module & version metadata
#
#  SPDX-License-Identifier: LGPL-3.0-only
#  Copyright (C) Taodar
#  This file is part of Poshli. See LICENSE for the full license text.
#

#	Guard for direct sourcing under set -a: in the bundle the global
#	preamble already disables allexport, so this is a no-op there.
case $- in
	*a*) set +a; _poshli_allexport_mod=1 ;;
	*) unset _poshli_allexport_mod ;;
esac
if [ -z "${_POSHLI_CORE_LOADED+x}" ]; then
_POSHLI_CORE_LOADED=1

POSHLI_VERSION='0.1.0'
fi
if [ -n "${_poshli_allexport_mod+x}" ]; then
	unset _poshli_allexport_mod
	set -a
fi
