#!/bin/sh
#
# Poshli - Unit tests for fs.sh
#
# SPDX-License-Identifier: LGPL-3.0-only
# Copyright (C) Taodar
# This file is part of Poshli. See LICENSE for the full license text.
#

TEST_DIR=$(cd "$(dirname "$0")" && pwd)
. "$TEST_DIR/test_runner.sh"

if [ -n "$POSHLI_TEST_BUNDLE" ]; then
	. "$TEST_DIR/../poshli.sh"
else
	. "$TEST_DIR/../src/fs.sh"
fi

printf '\n--- Running fs.sh tests ---\n'

# Argument count validation: predicates treat a missing argument as false (status 1);
# fs_is_plain_text is operational and reports a missing argument as invalid usage (status 2).
fs_is_file; assert_status 1 $? "fs_is_file requires argument (status 1)"
fs_is_dir; assert_status 1 $? "fs_is_dir requires argument (status 1)"
fs_is_readable; assert_status 1 $? "fs_is_readable requires argument (status 1)"
fs_is_writable; assert_status 1 $? "fs_is_writable requires argument (status 1)"
fs_is_exec; assert_status 1 $? "fs_is_exec requires argument (status 1)"
fs_is_empty_file; assert_status 1 $? "fs_is_empty_file requires argument (status 1)"
fs_is_nonempty_file; assert_status 1 $? "fs_is_nonempty_file requires argument (status 1)"
fs_is_symlink; assert_status 1 $? "fs_is_symlink requires argument (status 1)"
fs_is_plain_text; assert_status 2 $? "fs_is_plain_text requires argument (status 2)"

# Setup temporary test fixtures. Use a private directory under /tmp created
# atomically with mkdir (no mktemp on POSIX); retry with a suffix on collision.
TMP_FIXTURE_DIR="/tmp/poshli_test_fs_$$"
_tmp_n=0
while ! mkdir "$TMP_FIXTURE_DIR" 2>/dev/null; do
	_tmp_n=$((_tmp_n + 1))
	if [ "$_tmp_n" -ge 100 ]; then
		printf 'Poshli test_fs: cannot create fixture directory\n' >&2
		exit 1
	fi
	TMP_FIXTURE_DIR="/tmp/poshli_test_fs_$$.$_tmp_n"
done
unset _tmp_n
trap 'rm -rf "$TMP_FIXTURE_DIR"; _test_cleanup_shims' 0 INT TERM HUP

REG_FILE="$TMP_FIXTURE_DIR/regular.txt"
EMPTY_FILE="$TMP_FIXTURE_DIR/empty.txt"
SUB_DIR="$TMP_FIXTURE_DIR/subdir"
EXEC_FILE="$TMP_FIXTURE_DIR/exec.sh"
NO_EXEC_FILE="$TMP_FIXTURE_DIR/no_exec.txt"
RO_FILE="$TMP_FIXTURE_DIR/readonly.txt"
BIN_FILE="$TMP_FIXTURE_DIR/binary.bin"
TRICK_FILE="$TMP_FIXTURE_DIR/text_binary.bin"
UTF8_FILE="$TMP_FIXTURE_DIR/utf8.txt"
UNREADABLE_FILE="$TMP_FIXTURE_DIR/unreadable.txt"
NON_EXISTENT="$TMP_FIXTURE_DIR/non_existent_file_$$"
HYPHEN_FILE="$TMP_FIXTURE_DIR/-n"
LINK_FILE="$TMP_FIXTURE_DIR/link.txt"
UTF8UNI_FILE="$TMP_FIXTURE_DIR/utf8uni.txt"
TABCRLF_FILE="$TMP_FIXTURE_DIR/tabcrlf.txt"
LATIN1_FILE="$TMP_FIXTURE_DIR/latin1.txt"
BADUTF8_FILE="$TMP_FIXTURE_DIR/badutf8.txt"
STRAYUTF8_FILE="$TMP_FIXTURE_DIR/strayutf8.txt"
CTRL01_FILE="$TMP_FIXTURE_DIR/ctrl01.txt"
ESC_FILE="$TMP_FIXTURE_DIR/escape.txt"
VTFF_FILE="$TMP_FIXTURE_DIR/vtff.txt"
DEL_FILE="$TMP_FIXTURE_DIR/del.txt"
C1_FILE="$TMP_FIXTURE_DIR/c1ctrl.txt"
UTF16_FILE="$TMP_FIXTURE_DIR/utf16.txt"
UTF32_FILE="$TMP_FIXTURE_DIR/utf32.txt"
PNG_FILE="$TMP_FIXTURE_DIR/image.png"
SPACE_FILE="$TMP_FIXTURE_DIR/with spaces.txt"
GLOB_FILE="$TMP_FIXTURE_DIR/star*name.txt"
FIFO_FILE="$TMP_FIXTURE_DIR/fifo"
BIN_LINK="$TMP_FIXTURE_DIR/bin_link"
BROKEN_LINK="$TMP_FIXTURE_DIR/broken_link"
B4096_FILE="$TMP_FIXTURE_DIR/size4096.txt"
B4095NUL_FILE="$TMP_FIXTURE_DIR/nul4095.bin"
BPAST_FILE="$TMP_FIXTURE_DIR/binpast.bin"
BCUT_FILE="$TMP_FIXTURE_DIR/cut4096.txt"

printf 'hello world\n' > "$REG_FILE"
: > "$EMPTY_FILE"
mkdir -p "$SUB_DIR"
printf '#!/bin/sh\nexit 0\n' > "$EXEC_FILE"
chmod 755 "$EXEC_FILE"
printf 'not exec\n' > "$NO_EXEC_FILE"
chmod 644 "$NO_EXEC_FILE"
printf 'read only\n' > "$RO_FILE"
chmod 444 "$RO_FILE"
printf 'a\000b\001c' > "$BIN_FILE"
printf 'x\000y' > "$TRICK_FILE"
printf 'España\n' > "$UTF8_FILE"
printf 'secret\n' > "$UNREADABLE_FILE"
chmod 000 "$UNREADABLE_FILE"
printf 'hello world\n' > "$HYPHEN_FILE"
ln -s "$REG_FILE" "$LINK_FILE"
printf 'caf\303\251 \344\270\255\346\226\207 \360\237\230\200\n' > "$UTF8UNI_FILE"
printf 'col1\tcol2\r\nline2\tvalue\n' > "$TABCRLF_FILE"
printf 'caf\351\n' > "$LATIN1_FILE"
printf 'bad\303\n' > "$BADUTF8_FILE"
printf 'a\200b\n' > "$STRAYUTF8_FILE"
printf 'a\001b\n' > "$CTRL01_FILE"
printf 'esc\033[31mred\033[0m\n' > "$ESC_FILE"
printf 'vt\013ff\014\n' > "$VTFF_FILE"
printf 'del\177x\n' > "$DEL_FILE"
printf 'x\302\233y\n' > "$C1_FILE"
printf 'a\000b\000c\000d\000' > "$UTF16_FILE"
printf 'a\000\000\000b\000\000\000' > "$UTF32_FILE"
printf '\211PNG\r\n\032\n\000\000\000\rIHDR\000\000\000' > "$PNG_FILE"
printf 'file with spaces\n' > "$SPACE_FILE"
printf 'glob name\n' > "$GLOB_FILE"
mkfifo "$FIFO_FILE"
ln -s "$BIN_FILE" "$BIN_LINK"
ln -s "$TMP_FIXTURE_DIR/no_such_target" "$BROKEN_LINK"
awk 'BEGIN { for (i = 0; i < 512; i++) printf "12345678" }' > "$B4096_FILE"
{ awk 'BEGIN { for (i = 0; i < 4095; i++) printf "a" }'; printf '\000'; } > "$B4095NUL_FILE"
{ awk 'BEGIN { for (i = 0; i < 4096; i++) printf "a" }'; printf '\000\001\002'; } > "$BPAST_FILE"
{ awk 'BEGIN { for (i = 0; i < 4095; i++) printf "a" }'; printf '\303\251'; } > "$BCUT_FILE"

# fs_is_file
fs_is_file "$REG_FILE"; assert_true $? "fs_is_file: regular file"
fs_is_file "$EMPTY_FILE"; assert_true $? "fs_is_file: empty file is regular"
fs_is_file "$SUB_DIR"; assert_false $? "fs_is_file: directory is not regular file"
fs_is_file "$NON_EXISTENT"; assert_false $? "fs_is_file: non-existent path"

# fs_is_dir
fs_is_dir "$SUB_DIR"; assert_true $? "fs_is_dir: directory"
fs_is_dir "$REG_FILE"; assert_false $? "fs_is_dir: file is not directory"
fs_is_dir "$NON_EXISTENT"; assert_false $? "fs_is_dir: non-existent path"

# fs_is_readable
fs_is_readable "$REG_FILE"; assert_true $? "fs_is_readable: regular file"
fs_is_readable "$SUB_DIR"; assert_true $? "fs_is_readable: directory"
fs_is_readable "$NON_EXISTENT"; assert_false $? "fs_is_readable: non-existent path"

# fs_is_writable
fs_is_writable "$REG_FILE"; assert_true $? "fs_is_writable: regular file"
fs_is_writable "$SUB_DIR"; assert_true $? "fs_is_writable: directory"
fs_is_writable "$NON_EXISTENT"; assert_false $? "fs_is_writable: non-existent path"
# Some environments (notably Cygwin) still report the file writable after
# chmod 444. Probe before asserting so this is a documented skip there.
_fs_ro_writable_ok=0
if [ "$(id -u 2>/dev/null)" != "0" ] && [ ! -w "$RO_FILE" ]; then
	_fs_ro_writable_ok=1
fi
if [ "$_fs_ro_writable_ok" -eq 1 ]; then
	fs_is_writable "$RO_FILE"; assert_false $? "fs_is_writable: read-only file (mode 444)"
else
	printf '  [SKIP] fs_is_writable: read-only file (mode 444) [run as root or filesystem ignores chmod 444]\n'
fi
unset _fs_ro_writable_ok

# fs_is_exec
fs_is_exec "$EXEC_FILE"; assert_true $? "fs_is_exec: executable file (mode 755)"
fs_is_exec "$NO_EXEC_FILE"; assert_false $? "fs_is_exec: non-executable file (mode 644)"
fs_is_exec "$NON_EXISTENT"; assert_false $? "fs_is_exec: non-existent path"

# fs_is_empty_file
fs_is_empty_file "$EMPTY_FILE"; assert_true $? "fs_is_empty_file: 0-byte file"
fs_is_empty_file "$REG_FILE"; assert_false $? "fs_is_empty_file: file with content"
fs_is_empty_file "$SUB_DIR"; assert_false $? "fs_is_empty_file: directory is not empty file"
fs_is_empty_file "$NON_EXISTENT"; assert_false $? "fs_is_empty_file: non-existent path"

# fs_is_nonempty_file
fs_is_nonempty_file "$REG_FILE"; assert_true $? "fs_is_nonempty_file: regular file with content"
fs_is_nonempty_file "$LINK_FILE"; assert_true $? "fs_is_nonempty_file: symlink to non-empty regular file"
fs_is_nonempty_file "$EMPTY_FILE"; assert_false $? "fs_is_nonempty_file: 0-byte file"
fs_is_nonempty_file "$SUB_DIR"; assert_false $? "fs_is_nonempty_file: directory is not a regular file"
fs_is_nonempty_file "$NON_EXISTENT"; assert_false $? "fs_is_nonempty_file: non-existent path"

# fs_is_symlink
# Some environments (notably MSYS2's default emulation) do not create POSIX
# symlinks with ln -s. Probe the fixtures so the positive cases are documented
# skips there instead of false failures.
_fs_symlink_ok=0
if [ -L "$LINK_FILE" ] && [ -L "$BROKEN_LINK" ]; then
	_fs_symlink_ok=1
fi
if [ "$_fs_symlink_ok" -eq 1 ]; then
	fs_is_symlink "$LINK_FILE"; assert_true $? "fs_is_symlink: symlink to regular file"
	fs_is_symlink "$BROKEN_LINK"; assert_true $? "fs_is_symlink: dangling symlink"
else
	printf '  [SKIP] fs_is_symlink: symlink positive cases [filesystem does not represent POSIX symlinks]\n'
fi
fs_is_symlink "$REG_FILE"; assert_false $? "fs_is_symlink: regular file"
fs_is_symlink "$SUB_DIR"; assert_false $? "fs_is_symlink: directory"
fs_is_symlink "$NON_EXISTENT"; assert_false $? "fs_is_symlink: non-existent path"
unset _fs_symlink_ok

# fs_is_plain_text: must be plain text
fs_is_plain_text "$REG_FILE"; assert_true $? "fs_is_plain_text: ASCII text file"
fs_is_plain_text "$UTF8_FILE"; assert_true $? "fs_is_plain_text: UTF-8 text file"
fs_is_plain_text "$UTF8UNI_FILE"; assert_true $? "fs_is_plain_text: valid UTF-8 with Unicode characters"
fs_is_plain_text "$EXEC_FILE"; assert_true $? "fs_is_plain_text: executable script"
fs_is_plain_text "$TABCRLF_FILE"; assert_true $? "fs_is_plain_text: text with TAB and CR/LF line endings"
fs_is_plain_text "$EMPTY_FILE"; assert_true $? "fs_is_plain_text: empty file is plain text"
fs_is_plain_text "$B4096_FILE"; assert_true $? "fs_is_plain_text: text of exactly 4096 bytes"
fs_is_plain_text "$BCUT_FILE"; assert_true $? "fs_is_plain_text: UTF-8 character cut by the 4096-byte limit is tolerated"
fs_is_plain_text "$BPAST_FILE"; assert_true $? "fs_is_plain_text: binary after the 4096-byte limit is not inspected (documented limitation)"
fs_is_plain_text "$SPACE_FILE"; assert_true $? "fs_is_plain_text: filename with spaces"
fs_is_plain_text "$GLOB_FILE"; assert_true $? "fs_is_plain_text: filename with glob characters"

# fs_is_plain_text: must not be plain text
fs_is_plain_text "$BIN_FILE"; assert_status 1 $? "fs_is_plain_text: binary file (NUL + control)"
fs_is_plain_text "$TRICK_FILE"; assert_status 1 $? "fs_is_plain_text: binary file named 'text_*' is not fooled"
fs_is_plain_text "$PNG_FILE"; assert_status 1 $? "fs_is_plain_text: typical binary (PNG header)"
fs_is_plain_text "$CTRL01_FILE"; assert_status 1 $? "fs_is_plain_text: forbidden C0 control (0x01)"
fs_is_plain_text "$ESC_FILE"; assert_status 1 $? "fs_is_plain_text: forbidden C0 control (ESC)"
fs_is_plain_text "$VTFF_FILE"; assert_status 1 $? "fs_is_plain_text: forbidden C0 controls (VT, FF)"
fs_is_plain_text "$DEL_FILE"; assert_status 1 $? "fs_is_plain_text: DEL control (0x7F) is not plain text"
fs_is_plain_text "$C1_FILE"; assert_status 1 $? "fs_is_plain_text: C1 control character (U+009B) is not plain text"
fs_is_plain_text "$LATIN1_FILE"; assert_status 1 $? "fs_is_plain_text: Latin-1 bytes are invalid UTF-8"
fs_is_plain_text "$BADUTF8_FILE"; assert_status 1 $? "fs_is_plain_text: truncated UTF-8 sequence"
fs_is_plain_text "$STRAYUTF8_FILE"; assert_status 1 $? "fs_is_plain_text: stray UTF-8 continuation byte"
fs_is_plain_text "$UTF16_FILE"; assert_status 1 $? "fs_is_plain_text: UTF-16 file (NUL bytes)"
fs_is_plain_text "$UTF32_FILE"; assert_status 1 $? "fs_is_plain_text: UTF-32 file (NUL bytes)"
fs_is_plain_text "$B4095NUL_FILE"; assert_status 1 $? "fs_is_plain_text: NUL inside the 4096-byte window"

# Shared UTF-8 vectors (see _test_utf8_vectors in test_runner.sh): the
# plain-text validator accepts valid UTF-8 without forbidden controls and
# rejects invalid UTF-8 and control characters silently.
_fs_utf8_vector() {
	_fs_utf8_name=$1
	_fs_utf8_plain=$3
	_fs_utf8_value=$5
	_fs_utf8_file="$TMP_FIXTURE_DIR/utf8-vector.txt"
	printf '%s' "$_fs_utf8_value" > "$_fs_utf8_file" || exit 1
	_out=$(fs_is_plain_text "$_fs_utf8_file" 2>/dev/null)
	_st=$?
	if [ "$_fs_utf8_plain" -eq 0 ]; then
		assert_status 0 "$_st" "shared UTF-8 vector '$_fs_utf8_name': fs_is_plain_text accepts"
	else
		_err=$(fs_is_plain_text "$_fs_utf8_file" 2>&1 >/dev/null)
		_fs_utf8_ok=1
		[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ -z "$_err" ] && _fs_utf8_ok=0
		assert_true "$_fs_utf8_ok" "shared UTF-8 vector '$_fs_utf8_name': fs_is_plain_text rejects silently"
	fi
}
_test_utf8_vectors _fs_utf8_vector

# fs_is_plain_text: error cases
fs_is_plain_text "$SUB_DIR" 2>/dev/null; assert_status 1 $? "fs_is_plain_text: directory"
fs_is_plain_text "$FIFO_FILE" 2>/dev/null; assert_status 1 $? "fs_is_plain_text: fifo is not a regular file"
fs_is_plain_text "$BIN_LINK"; assert_status 1 $? "fs_is_plain_text: symlink to binary file"
fs_is_plain_text "$BROKEN_LINK" 2>/dev/null; assert_status 1 $? "fs_is_plain_text: broken symlink"
fs_is_plain_text "$NON_EXISTENT" 2>/dev/null; assert_status 1 $? "fs_is_plain_text: non-existent path (status 1)"
# Some filesystems (notably MSYS2's emulation) do not deny read access with
# chmod 000. Probe before asserting, so the case is a documented skip rather
# than a false failure on a fixture the platform cannot create.
_fs_unreadable_ok=0
if [ "$(id -u 2>/dev/null)" != "0" ] && [ ! -r "$UNREADABLE_FILE" ]; then
	_fs_unreadable_ok=1
fi
if [ "$_fs_unreadable_ok" -eq 1 ]; then
	fs_is_plain_text "$UNREADABLE_FILE" 2>/dev/null; assert_status 1 $? "fs_is_plain_text: unreadable file (status 1)"
else
	printf '  [SKIP] fs_is_plain_text: unreadable file (mode 000) [run as root or filesystem ignores chmod 000]\n'
fi

# Paths that cannot be read as a regular file report a diagnostic and no stdout.
for _plain_bad in "$SUB_DIR" "$FIFO_FILE" "$BROKEN_LINK" "$NON_EXISTENT"; do
	_out=$(fs_is_plain_text "$_plain_bad" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$_plain_bad" 2>&1 >/dev/null)
	_fs_assert_st=0
	if ! { [ "$_st" -eq 1 ] && [ -z "$_out" ] &&
		[ "$_err" = "Poshli: fs_is_plain_text: could not read file" ]; }; then
		_fs_assert_st=1
	fi
	assert_true "$_fs_assert_st" "fs_is_plain_text: unreadable path reports read diagnostic and no stdout"
done
if [ "$_fs_unreadable_ok" -eq 1 ]; then
	_out=$(fs_is_plain_text "$UNREADABLE_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$UNREADABLE_FILE" 2>&1 >/dev/null)
	_fs_assert_st=0
	if ! { [ "$_st" -eq 1 ] && [ -z "$_out" ] &&
		[ "$_err" = "Poshli: fs_is_plain_text: could not read file" ]; }; then
		_fs_assert_st=1
	fi
	assert_true "$_fs_assert_st" "fs_is_plain_text: unreadable file reports read diagnostic and no stdout"
else
	printf '  [SKIP] fs_is_plain_text: unreadable file read diagnostic [run as root or filesystem ignores chmod 000]\n'
fi
unset _plain_bad _out _st _err _fs_assert_st _fs_unreadable_ok
( cd "$TMP_FIXTURE_DIR" && fs_is_plain_text -n ); assert_true $? "fs_is_plain_text: leading hyphen filename"
fs_is_plain_text "$LINK_FILE"; assert_true $? "fs_is_plain_text: symlink to text file"

# External awk shims avoid ksh93's function-in-pipeline status quirk.
# BusyBox resolves awk as an applet even when PATH is overridden, so
# test_runner.sh defines a function shim instead in that case.
_fs_shim_env() {
	_test_shim_awk "$1"
}

# Failure injection: od is replaced by a shell function inside a subshell;
# awk uses an external executable so its success status is portable.
(
	_test_shim_od fail
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not read file" ]
)
assert_true $? "fs_is_plain_text: od failure returns 1 with read diagnostic and no stdout"

(
	_test_shim_od missing
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not read file" ]
)
assert_true $? "fs_is_plain_text: missing od (127) returns 1 with read diagnostic and no stdout"

(
	_test_shim_od partial
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not read file" ]
)
assert_true $? "fs_is_plain_text: failing od leaks no partial stdout and uses the read diagnostic"

(
	_test_shim_od empty
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not read file" ]
)
assert_true $? "fs_is_plain_text: successful od with no output on a non-empty file fails closed"

(
	_test_shim_od empty
	_out=$(fs_is_plain_text "$EMPTY_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$EMPTY_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 0 ] && [ -z "$_out" ] && [ -z "$_err" ]
)
assert_true $? "fs_is_plain_text: successful od with no output on an empty file is plain text"

(
	_test_shim_od nonnumeric
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not validate content" ]
)
assert_true $? "fs_is_plain_text: od with non-numeric output fails validation with diagnostic"

(
	_fs_shim_env fail
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not validate content" ]
)
assert_true $? "fs_is_plain_text: awk failure returns 1 with validation diagnostic and no stdout"

(
	_fs_shim_env missing
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not validate content" ]
)
assert_true $? "fs_is_plain_text: missing awk (127) returns 1 with validation diagnostic and no stdout"

(
	_fs_shim_env partial
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not validate content" ]
)
assert_true $? "fs_is_plain_text: failing awk leaks no partial stdout and uses the validation diagnostic"

(
	_fs_shim_env empty
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not validate content" ]
)
assert_true $? "fs_is_plain_text: awk without output fails validation"

(
	_fs_shim_env garbage
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not validate content" ]
)
assert_true $? "fs_is_plain_text: unexpected awk output fails validation"

(
	_fs_shim_env valid-extra
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_plain_text: could not validate content" ]
)
assert_true $? "fs_is_plain_text: extra output after VALID fails validation"

(
	_fs_shim_env invalid
	_out=$(fs_is_plain_text "$REG_FILE" 2>/dev/null)
	_st=$?
	_err=$(fs_is_plain_text "$REG_FILE" 2>&1 >/dev/null)
	[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ -z "$_err" ]
)
assert_true $? "fs_is_plain_text: exact INVALID sentinel returns 1 silently"

# Not plain text must stay silent and must not write anything to stdout.
_out=$(fs_is_plain_text "$BIN_FILE" 2>/dev/null)
_st=$?
_err=$(fs_is_plain_text "$BIN_FILE" 2>&1 >/dev/null)
[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ -z "$_err" ]
assert_true $? "fs_is_plain_text: not plain text returns 1 silently with empty stdout"

unset _out _st _err

# --- fs_is_world_writable ------------------------------------------------
# Operational function: 0 means the others-write bit is set; 1 is either
# "not set" (silent) or "cannot evaluate" (diagnostic); 2 is a missing
# argument. The mode-bit check is deliberately different from fs_is_writable.
WW_DIR="$TMP_FIXTURE_DIR/world-writable"
mkdir -p "$WW_DIR" || exit 1
WW_FILE_0666="$WW_DIR/file-0666"
WW_FILE_0644="$WW_DIR/file-0644"
WW_FILE_0002="$WW_DIR/file-0002"
WW_FILE_0020="$WW_DIR/file-0020"
WW_FILE_0200="$WW_DIR/file-0200"
WW_FILE_0000="$WW_DIR/file-0000"
WW_DIR_0777="$WW_DIR/dir-0777"
WW_DIR_0755="$WW_DIR/dir-0755"
WW_DIR_1777="$WW_DIR/dir-1777"
WW_LINK_0666="$WW_DIR/link-0666"
WW_LINK_0644="$WW_DIR/link-0644"
WW_DANGLING="$WW_DIR/dangling"
WW_LF="$WW_DIR/line
break"
WW_HYPHEN="$WW_DIR/-n"

: > "$WW_FILE_0666"; chmod 0666 "$WW_FILE_0666"
: > "$WW_FILE_0644"; chmod 0644 "$WW_FILE_0644"
: > "$WW_FILE_0002"; chmod 0002 "$WW_FILE_0002"
: > "$WW_FILE_0020"; chmod 0020 "$WW_FILE_0020"
: > "$WW_FILE_0200"; chmod 0200 "$WW_FILE_0200"
: > "$WW_FILE_0000"; chmod 0000 "$WW_FILE_0000"
mkdir -p "$WW_DIR_0777" "$WW_DIR_0755" "$WW_DIR_1777"
chmod 0777 "$WW_DIR_0777"
chmod 0755 "$WW_DIR_0755"
chmod 1777 "$WW_DIR_1777"
ln -s "$WW_FILE_0666" "$WW_LINK_0666"
ln -s "$WW_FILE_0644" "$WW_LINK_0644"
ln -s "$WW_DIR/does-not-exist" "$WW_DANGLING"
: > "$WW_LF"; chmod 0666 "$WW_LF"
: > "$WW_HYPHEN"; chmod 0666 "$WW_HYPHEN"

# Some filesystems (notably MSYS2's POSIX emulation) do not reflect the
# group/other mode bits set by chmod in ls output. Probe once so the mode-bit
# assertions can be documented skips instead of false failures on fixtures the
# platform cannot create.
_fs_modebits_ok=0
_fs_mode_probe="$TMP_FIXTURE_DIR/mode-probe"
mkdir -p "$_fs_mode_probe" || exit 1
: > "$_fs_mode_probe/file"
chmod 0666 "$_fs_mode_probe/file"
case "$(LC_ALL=C ls -ldL "$_fs_mode_probe/file" 2>/dev/null)" in
	-rw-rw-rw-*) _fs_modebits_ok=1 ;;
esac
rm -rf "$_fs_mode_probe"
unset _fs_mode_probe

if [ "$_fs_modebits_ok" -eq 1 ]; then
	fs_is_world_writable "$WW_FILE_0666"; assert_status 0 $? "fs_is_world_writable: 0666 is world-writable"
	fs_is_world_writable "$WW_FILE_0644"; assert_status 1 $? "fs_is_world_writable: 0644 is not world-writable"
	fs_is_world_writable "$WW_FILE_0002"; assert_status 0 $? "fs_is_world_writable: 0002 is world-writable"
	fs_is_world_writable "$WW_FILE_0020"; assert_status 1 $? "fs_is_world_writable: 0020 is not world-writable"
	fs_is_world_writable "$WW_FILE_0200"; assert_status 1 $? "fs_is_world_writable: 0200 is not world-writable"
	fs_is_world_writable "$WW_FILE_0000"; assert_status 1 $? "fs_is_world_writable: 0000 is not world-writable"
	fs_is_world_writable "$WW_DIR_0777"; assert_status 0 $? "fs_is_world_writable: 0777 directory is world-writable"
	fs_is_world_writable "$WW_DIR_0755"; assert_status 1 $? "fs_is_world_writable: 0755 directory is not world-writable"
	fs_is_world_writable "$WW_DIR_1777"; assert_status 0 $? "fs_is_world_writable: 1777 directory is world-writable"
	fs_is_world_writable "$WW_LINK_0666"; assert_status 0 $? "fs_is_world_writable: follows a symlink to 0666"
	fs_is_world_writable "$WW_LINK_0644"; assert_status 1 $? "fs_is_world_writable: follows a symlink to 0644"
	fs_is_world_writable "$WW_LF"; assert_status 0 $? "fs_is_world_writable: path with LF"
	( cd "$WW_DIR" && fs_is_world_writable -n ); assert_status 0 $? "fs_is_world_writable: leading-hyphen path"
	fs_is_world_writable "$WW_FILE_0666" extra; assert_status 0 $? "fs_is_world_writable: extra arguments ignored"
else
	printf '  [SKIP] fs_is_world_writable mode-bit cases [chmod/ls do not reflect POSIX mode bits on this filesystem]\n'
fi
fs_is_world_writable "$WW_DANGLING"; assert_status 1 $? "fs_is_world_writable: dangling symlink (status 1)"
fs_is_world_writable "$WW_DIR/missing"; assert_status 1 $? "fs_is_world_writable: missing path (status 1)"
fs_is_world_writable; assert_status 2 $? "fs_is_world_writable: no argument (status 2)"

# False results are silent; evaluation failures diagnose.
(
	_out=$(fs_is_world_writable "$WW_FILE_0644" 2>&1)
	_st=$?
	[ "$_st" -eq 1 ] && [ -z "$_out" ]
)
assert_true $? "fs_is_world_writable: not world-writable is silent"
(
	_out=$(fs_is_world_writable "$WW_DIR/missing" 2>&1)
	_st=$?
	[ "$_st" -eq 1 ] && [ -z "$_out" ]
)
assert_true $? "fs_is_world_writable: missing path is silent"

if [ "$_fs_modebits_ok" -eq 1 ]; then
	(
		set -u
		fs_is_world_writable "$WW_FILE_0666"
	)
	assert_status 0 $? "fs_is_world_writable works under set -u"
else
	printf '  [SKIP] fs_is_world_writable works under set -u [chmod/ls do not reflect POSIX mode bits]\n'
fi
(
	set -u
	fs_is_world_writable
)
assert_status 2 $? "fs_is_world_writable: no argument under set -u (status 2)"

# The mode-bit check must not be confused with effective writability.
if [ "$(id -u 2>/dev/null)" = "0" ]; then
	printf '  [SKIP] fs_is_world_writable vs fs_is_writable [root can write any file]\n'
elif [ "$_fs_modebits_ok" -ne 1 ]; then
	printf '  [SKIP] fs_is_world_writable vs fs_is_writable [chmod/ls do not reflect POSIX mode bits]\n'
else
	fs_is_writable "$WW_FILE_0644"; _ww_w=$?
	fs_is_world_writable "$WW_FILE_0644"; _ww_ww=$?
	_fs_assert_st=0
	if ! { [ "$_ww_w" -eq 0 ] && [ "$_ww_ww" -eq 1 ]; }; then
		_fs_assert_st=1
	fi
	assert_true "$_fs_assert_st" "fs_is_world_writable: 0644 is writable by the user but not world-writable"
	if [ ! -w "$WW_FILE_0002" ]; then
		fs_is_writable "$WW_FILE_0002"; _ww_w=$?
		fs_is_world_writable "$WW_FILE_0002"; _ww_ww=$?
		_fs_assert_st=0
		if ! { [ "$_ww_w" -eq 1 ] && [ "$_ww_ww" -eq 0 ]; }; then
			_fs_assert_st=1
		fi
		assert_true "$_fs_assert_st" "fs_is_world_writable: 0002 is world-writable but not writable by the user"
	else
		printf '  [SKIP] fs_is_world_writable: 0002 world-writable but not user-writable [filesystem ignores chmod 0002]\n'
	fi
	unset _ww_w _ww_ww _fs_assert_st
fi

# Failure injection for the external ls. "command ls" bypasses functions, so
# only the executable shim can be used; BusyBox may ignore it and then the
# branch is a documented skip.
_fs_ls_shim_ok=0
if ( _test_shim_ls fail ); then
	_fs_ls_shim_ok=1
fi
if [ "$_fs_ls_shim_ok" -eq 1 ]; then
	(
		_test_shim_ls fail || exit 1
		_out=$(fs_is_world_writable "$WW_FILE_0666" 2>/dev/null)
		_st=$?
		_err=$(fs_is_world_writable "$WW_FILE_0666" 2>&1 >/dev/null)
		[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_world_writable: could not read file mode" ]
	)
	assert_true $? "fs_is_world_writable: ls failure returns 1 with mode diagnostic"
	(
		_test_shim_ls garbage || exit 1
		_out=$(fs_is_world_writable "$WW_FILE_0666" 2>/dev/null)
		_st=$?
		_err=$(fs_is_world_writable "$WW_FILE_0666" 2>&1 >/dev/null)
		[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_world_writable: could not read file mode" ]
	)
	assert_true $? "fs_is_world_writable: unparsable ls output returns 1 with mode diagnostic"
else
	printf '  [SKIP] fs_is_world_writable ls failure branches [ls shim is not honoured by this shell]\n'
fi
unset _fs_ls_shim_ok

(
	fs_is_world_writable "$WW_FILE_0644" >/dev/null 2>&1
	[ -z "${_poshli_fs_read_mode_value+x}${_poshli_fs_read_mode_path+x}${_poshli_fs_read_mode_line+x}${_poshli_fs_read_mode_status+x}" ]
)
assert_true $? "fs_is_world_writable: cleans shared mode temporaries"
(
	fs_is_world_writable "$WW_DIR/missing" >/dev/null 2>&1
	[ -z "${_poshli_fs_read_mode_value+x}${_poshli_fs_read_mode_path+x}${_poshli_fs_read_mode_line+x}${_poshli_fs_read_mode_status+x}" ]
)
assert_true $? "fs_is_world_writable: cleans shared mode temporaries on error"

rm -rf "$WW_DIR"

# --- fs_is_owned_by_current_user -----------------------------------------
PERM_DIR="$TMP_FIXTURE_DIR/ownership-mode"
mkdir -p "$PERM_DIR" || exit 1
OWN_FILE="$PERM_DIR/own"
OWN_LINK="$PERM_DIR/own-link"
OWN_DANGLING="$PERM_DIR/dangling"
OWN_LF="$PERM_DIR/line
break"
OWN_HYPHEN="$PERM_DIR/-n"
: > "$OWN_FILE"; chmod 0644 "$OWN_FILE"
ln -s "$OWN_FILE" "$OWN_LINK"
ln -s "$PERM_DIR/does-not-exist" "$OWN_DANGLING"
: > "$OWN_LF"
: > "$OWN_HYPHEN"; chmod 0666 "$OWN_HYPHEN"

fs_is_owned_by_current_user "$OWN_FILE"; assert_status 0 $? "fs_is_owned_by_current_user: own file"
fs_is_owned_by_current_user "$OWN_LINK"; assert_status 0 $? "fs_is_owned_by_current_user: symlink to own file"
fs_is_owned_by_current_user "$OWN_DANGLING"; assert_status 1 $? "fs_is_owned_by_current_user: dangling symlink (status 1)"
fs_is_owned_by_current_user "$PERM_DIR/missing"; assert_status 1 $? "fs_is_owned_by_current_user: missing path (status 1)"
fs_is_owned_by_current_user "$OWN_LF"; assert_status 0 $? "fs_is_owned_by_current_user: path with LF"
( cd "$PERM_DIR" && fs_is_owned_by_current_user -n ); assert_status 0 $? "fs_is_owned_by_current_user: leading-hyphen path"
fs_is_owned_by_current_user "$OWN_FILE" extra; assert_status 0 $? "fs_is_owned_by_current_user: extra arguments ignored"
fs_is_owned_by_current_user "" 2>/dev/null; assert_status 1 $? "fs_is_owned_by_current_user: empty path (status 1)"
fs_is_owned_by_current_user; assert_status 2 $? "fs_is_owned_by_current_user: no argument (status 2)"
for _awk_mode in fail missing; do
	(
		_test_shim_awk "$_awk_mode"
		fs_is_owned_by_current_user "$OWN_FILE"
	)
	assert_status 0 $? "fs_is_owned_by_current_user: does not depend on awk ($_awk_mode)"
done
unset _awk_mode
(
	set -u
	fs_is_owned_by_current_user "$OWN_FILE"
)
assert_status 0 $? "fs_is_owned_by_current_user works under set -u"
(
	set -u
	fs_is_owned_by_current_user
)
assert_status 2 $? "fs_is_owned_by_current_user: no argument under set -u (status 2)"

# A root-owned file is not owned by a non-root user.
if [ "$(id -u 2>/dev/null)" = "0" ]; then
	printf '  [SKIP] fs_is_owned_by_current_user: root-owned mismatch [test runs as root]\n'
else
	fs_is_owned_by_current_user /etc/passwd; assert_status 1 $? "fs_is_owned_by_current_user: /etc/passwd is not owned by a non-root user"
	(
		_out=$(fs_is_owned_by_current_user /etc/passwd 2>&1)
		_st=$?
		[ "$_st" -eq 1 ] && [ -z "$_out" ]
	)
	assert_true $? "fs_is_owned_by_current_user: negative answer is silent"
fi

_fs_id_shim_ok=0
if ( _test_shim_id fail ); then
	_fs_id_shim_ok=1
fi
_fs_ls_shim_ok=0
if ( _test_shim_ls fail ); then
	_fs_ls_shim_ok=1
fi
# The ownership comparison is only deterministic when BOTH inputs are
# controlled: the effective UID (id -u) and the numeric owner field of
# ls -nldL. Shim only id and the result depends on who owns the real probe
# file (/etc/passwd is root-owned on Debian but not everywhere), which made
# the old test environment-dependent. With both shims, OWN_FILE only has to
# exist; its real owner is never read.
if [ "$_fs_id_shim_ok" -eq 1 ] && [ "$_fs_ls_shim_ok" -eq 1 ]; then
	(
		_test_shim_id root || exit 1
		_test_shim_ls owner0 || exit 1
		fs_is_owned_by_current_user "$OWN_FILE"
	)
	assert_status 0 $? "fs_is_owned_by_current_user: forced uid 0 matches the forced owner"
	(
		_test_shim_id root || exit 1
		_test_shim_ls spacing0 || exit 1
		fs_is_owned_by_current_user "$OWN_FILE"
	)
	assert_status 0 $? "fs_is_owned_by_current_user: parses multiple spaces and tabs in ls -nldL"
	(
		_test_shim_id user || exit 1
		_test_shim_ls owner0 || exit 1
		fs_is_owned_by_current_user "$OWN_FILE"
	)
	assert_status 1 $? "fs_is_owned_by_current_user: forced uid 1000 does not match the forced owner"
else
	printf '  [SKIP] fs_is_owned_by_current_user deterministic ownership branches [id/ls shim is not honoured by this shell]\n'
fi
if [ "$_fs_id_shim_ok" -eq 1 ]; then
	(
		_test_shim_id fail || exit 1
		_out=$(fs_is_owned_by_current_user "$OWN_FILE" 2>/dev/null)
		_st=$?
		_err=$(fs_is_owned_by_current_user "$OWN_FILE" 2>&1 >/dev/null)
		[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_owned_by_current_user: could not read user id" ]
	)
	assert_true $? "fs_is_owned_by_current_user: id failure returns 1 with user-id diagnostic"
else
	printf '  [SKIP] fs_is_owned_by_current_user id-failure branch [id shim is not honoured by this shell]\n'
fi
unset _fs_id_shim_ok _fs_ls_shim_ok

_fs_ls_shim_ok=0
if ( _test_shim_ls fail ); then
	_fs_ls_shim_ok=1
fi
if [ "$_fs_ls_shim_ok" -eq 1 ]; then
	(
		_test_shim_ls fail || exit 1
		_out=$(fs_is_owned_by_current_user "$OWN_FILE" 2>/dev/null)
		_st=$?
		_err=$(fs_is_owned_by_current_user "$OWN_FILE" 2>&1 >/dev/null)
		[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_owned_by_current_user: could not read file owner" ]
	)
	assert_true $? "fs_is_owned_by_current_user: ls failure returns 1 with owner diagnostic"
	(
		_test_shim_ls garbage || exit 1
		_out=$(fs_is_owned_by_current_user "$OWN_FILE" 2>/dev/null)
		_st=$?
		_err=$(fs_is_owned_by_current_user "$OWN_FILE" 2>&1 >/dev/null)
		[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_is_owned_by_current_user: could not read file owner" ]
	)
	assert_true $? "fs_is_owned_by_current_user: unparsable ls output returns 1 with owner diagnostic"
	(
		_test_shim_ls garbage || exit 1
		fs_is_owned_by_current_user "$OWN_FILE" >/dev/null 2>&1
		[ -z "${_poshli_fs_is_owned_by_current_user_uid+x}${_poshli_fs_is_owned_by_current_user_status+x}${_poshli_fs_is_owned_by_current_user_line+x}${_poshli_fs_is_owned_by_current_user_owner+x}" ]
	)
	assert_true $? "fs_is_owned_by_current_user: cleans temporaries on ls parse failure"
else
	printf '  [SKIP] fs_is_owned_by_current_user ls-failure branches [ls shim is not honoured by this shell]\n'
fi

# --- fs_mode_allows ------------------------------------------------------
MODE_FILE="$PERM_DIR/mode"
MODE_DIR="$PERM_DIR/mode-dir"
MODE_LINK="$PERM_DIR/mode-link"
: > "$MODE_FILE"
mkdir -p "$MODE_DIR"
ln -s "$MODE_FILE" "$MODE_LINK"

if [ "$_fs_modebits_ok" -eq 1 ]; then
	for _spec in \
		"0644 user r 0" "0644 user w 0" "0644 user x 1" \
		"0644 group r 0" "0644 group w 1" "0644 group x 1" \
		"0644 other r 0" "0644 other w 1" "0644 other x 1" \
		"0666 other w 0" "0777 other x 0" "0000 user r 1" \
		"0002 other w 0" "0002 user w 1" "0020 group w 0" \
		"0020 other w 1" "0200 user w 0" "0200 group w 1"; do
		# shellcheck disable=SC2086  # deliberate field splitting of the test spec
		set -- $_spec
		chmod "$1" "$MODE_FILE"
		fs_mode_allows "$MODE_FILE" "$2" "$3"
		assert_status "$4" $? "fs_mode_allows: mode $1 $2 $3"
	done
else
	printf '  [SKIP] fs_mode_allows mode-bit cases [chmod/ls do not reflect POSIX mode bits on this filesystem]\n'
fi

# setuid/setgid bits may be refused by chmod on some filesystems (notably
# macOS for a non-root user). Probe first and skip those cases if the bit
# cannot be set; the x/s/t semantics are covered by the sticky-bit cases
# below and by the Linux matrix when the probe succeeds.
_fs_setuid_ok=0
chmod 4755 "$MODE_FILE" 2>/dev/null
case "$(LC_ALL=C ls -ld "$MODE_FILE")" in ???s*) _fs_setuid_ok=1 ;; esac
if [ "$_fs_setuid_ok" -eq 1 ]; then
	chmod 4755 "$MODE_FILE"
	fs_mode_allows "$MODE_FILE" user x; assert_status 0 $? "fs_mode_allows: mode 4755 user x"
	chmod 4644 "$MODE_FILE"
	fs_mode_allows "$MODE_FILE" user x; assert_status 1 $? "fs_mode_allows: mode 4644 user x"
else
	printf '  [SKIP] fs_mode_allows setuid x [chmod cannot set setuid on this filesystem]\n'
fi
_fs_setgid_ok=0
chmod 2755 "$MODE_FILE" 2>/dev/null
case "$(LC_ALL=C ls -ld "$MODE_FILE")" in ??????s*) _fs_setgid_ok=1 ;; esac
if [ "$_fs_setgid_ok" -eq 1 ]; then
	chmod 2755 "$MODE_FILE"
	fs_mode_allows "$MODE_FILE" group x; assert_status 0 $? "fs_mode_allows: mode 2755 group x"
	chmod 2644 "$MODE_FILE"
	fs_mode_allows "$MODE_FILE" group x; assert_status 1 $? "fs_mode_allows: mode 2644 group x"
else
	printf '  [SKIP] fs_mode_allows setgid x [chmod cannot set setgid on this filesystem]\n'
fi
unset _fs_setuid_ok _fs_setgid_ok
if [ "$_fs_modebits_ok" -eq 1 ]; then
	chmod 1777 "$MODE_DIR"
	fs_mode_allows "$MODE_DIR" other x; assert_status 0 $? "fs_mode_allows: 1777 directory other x"
	fs_mode_allows "$MODE_DIR" other w; assert_status 0 $? "fs_mode_allows: 1777 directory other w"
	chmod 1776 "$MODE_DIR"
	fs_mode_allows "$MODE_DIR" other x; assert_status 1 $? "fs_mode_allows: 1776 directory other x"
	fs_mode_allows "$MODE_DIR" other w; assert_status 0 $? "fs_mode_allows: 1776 directory other w"
	chmod 0666 "$MODE_FILE"
	fs_mode_allows "$MODE_LINK" other w; assert_status 0 $? "fs_mode_allows: follows a symlink"
	( cd "$PERM_DIR" && fs_mode_allows -n other w ); assert_status 0 $? "fs_mode_allows: leading-hyphen path"
	fs_mode_allows "$MODE_FILE" other w extra; assert_status 0 $? "fs_mode_allows: extra arguments ignored"
else
	printf '  [SKIP] fs_mode_allows sticky/symlink/extra mode-bit cases [chmod/ls do not reflect POSIX mode bits]\n'
fi
fs_mode_allows "$PERM_DIR/missing" other w; assert_status 1 $? "fs_mode_allows: missing path (status 1)"
fs_mode_allows "" other w; assert_status 1 $? "fs_mode_allows: empty path (status 1)"
fs_mode_allows "$MODE_FILE" other; assert_status 2 $? "fs_mode_allows: missing argument (status 2)"
fs_mode_allows; assert_status 2 $? "fs_mode_allows: no arguments (status 2)"
fs_mode_allows "$MODE_FILE" bad w 2>/dev/null; assert_status 1 $? "fs_mode_allows: invalid class (status 1)"
fs_mode_allows "$MODE_FILE" other z 2>/dev/null; assert_status 1 $? "fs_mode_allows: invalid permission (status 1)"
_err=$(fs_mode_allows "$MODE_FILE" bad w 2>&1 >/dev/null)
assert_eq "Poshli: fs_mode_allows: invalid class" "$_err" "fs_mode_allows: invalid class diagnostic"
_err=$(fs_mode_allows "$MODE_FILE" other z 2>&1 >/dev/null)
assert_eq "Poshli: fs_mode_allows: invalid permission" "$_err" "fs_mode_allows: invalid permission diagnostic"
unset _err
if [ "$_fs_modebits_ok" -eq 1 ]; then
	(
		set -u
		fs_mode_allows "$MODE_FILE" other w
	)
	assert_status 0 $? "fs_mode_allows works under set -u"
else
	printf '  [SKIP] fs_mode_allows works under set -u [chmod/ls do not reflect POSIX mode bits]\n'
fi
(
	set -u
	fs_mode_allows
)
assert_status 2 $? "fs_mode_allows: no arguments under set -u (status 2)"

(
	fs_mode_allows "$MODE_FILE" user r >/dev/null 2>&1
	[ -z "${_poshli_fs_read_mode_value+x}${_poshli_fs_read_mode_path+x}${_poshli_fs_read_mode_line+x}${_poshli_fs_read_mode_status+x}" ]
)
assert_true $? "fs_mode_allows: cleans shared mode temporaries"
(
	fs_mode_allows "$PERM_DIR/missing" other w >/dev/null 2>&1
	[ -z "${_poshli_fs_read_mode_value+x}${_poshli_fs_read_mode_path+x}${_poshli_fs_read_mode_line+x}${_poshli_fs_read_mode_status+x}" ]
)
assert_true $? "fs_mode_allows: cleans shared mode temporaries on error"

# fs_mode_allows "other w" is the same question as fs_is_world_writable.
if [ "$_fs_modebits_ok" -eq 1 ]; then
	for _m in 0644 0666 0002 0000; do
		chmod "$_m" "$MODE_FILE"
		fs_mode_allows "$MODE_FILE" other w; _mode_st=$?
		fs_is_world_writable "$MODE_FILE"; _ww_st=$?
		[ "$_mode_st" -eq "$_ww_st" ]
		assert_true $? "fs_mode_allows and fs_is_world_writable agree on mode $_m"
	done
	unset _m _mode_st _ww_st
else
	printf '  [SKIP] fs_mode_allows vs fs_is_world_writable consistency [chmod/ls do not reflect POSIX mode bits]\n'
fi
unset _fs_modebits_ok _spec

if [ "$_fs_ls_shim_ok" -eq 1 ]; then
	(
		_test_shim_ls fail || exit 1
		_out=$(fs_mode_allows "$MODE_FILE" other w 2>/dev/null)
		_st=$?
		_err=$(fs_mode_allows "$MODE_FILE" other w 2>&1 >/dev/null)
		[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_mode_allows: could not read file mode" ]
	)
	assert_true $? "fs_mode_allows: ls failure returns 1 with mode diagnostic"
	(
		_test_shim_ls garbage || exit 1
		_out=$(fs_mode_allows "$MODE_FILE" other w 2>/dev/null)
		_st=$?
		_err=$(fs_mode_allows "$MODE_FILE" other w 2>&1 >/dev/null)
		[ "$_st" -eq 1 ] && [ -z "$_out" ] && [ "$_err" = "Poshli: fs_mode_allows: could not read file mode" ]
	)
	assert_true $? "fs_mode_allows: unparsable ls output returns 1 with mode diagnostic"
else
	printf '  [SKIP] fs_mode_allows ls-failure branches [ls shim is not honoured by this shell]\n'
fi
unset _fs_ls_shim_ok

rm -rf "$PERM_DIR"

# Cleanup fixtures
rm -rf "$TMP_FIXTURE_DIR"

test_summary
