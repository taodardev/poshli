# Poshli

**Poshli** (*POSIX Shell Library*) is a lightweight, general-purpose shell library built around portable POSIX shell syntax and widely available standard utilities. It provides reusable, ergonomic functions for automation, text processing, validation, and everyday scripting on Linux, macOS, BSD, WSL, Cygwin, and other POSIX-compatible Unix-like environments.

---

## Features

- **Portable POSIX shell**: Designed and tested against standard `/bin/sh` interpreters, including `dash` (Debian/Ubuntu default `/bin/sh`), `busybox sh`, and `bash --posix`, without relying on shell-specific extensions.
- **General purpose and portable**: Linux is the primary platform. macOS and FreeBSD are exercised continuously in CI with their default `/bin/sh` and native utilities; MSYS2 is exercised continuously in CI and Cygwin in a scheduled/manual CI workflow, both as POSIX compatibility layers on Windows. Native Windows is not a POSIX environment and is not a supported target. WSL and other shells or BSD variants are supported targets where the required standard utilities behave portably, but they are not all continuously tested, so platform-specific behavior may vary.
- **Module-namespaced API**: Every public function carries its module prefix (`num_is_integer`, `str_trim`, `fs_is_file`, `encoding_base64_encode`), so names are predictable and collisions with user code are unlikely. See [Naming Policy](#naming-policy).
- **Self-contained bundle**: Distributed as a single file (`poshli.sh`) ready for direct inclusion or project vendoring.
- **Predictable return codes**: Boolean predicates return `0` (true) or `1` (false), and never return `2`; an absent, empty, or invalid input is treated as false when the predicate can answer the question (except format-validation predicates such as `str_is_valid_utf8`, where an empty or omitted string is valid UTF-8 and returns `0`). Operational functions return `0` on success, `1` for invalid input or failure, and `2` for invalid usage, such as a missing mandatory argument.
- **Unicode-aware helpers**: `str_len` counts Unicode code points in valid UTF-8 independently of the locale and rejects invalid UTF-8; `str_is_valid_utf8` is a silent predicate over the same validation. `str_lower`/`str_upper` apply Unicode case mapping (Latin, Greek and Cyrillic guaranteed) with data generated into the library itself, so the result is identical in every locale and shell and cannot vary between conforming `awk` implementations; valid code points without a mapping (emoji, CJK, symbols) are preserved unchanged and invalid UTF-8 is rejected with status `1`.
- **Runtime preflight**: `system_is_root`, `system_has_command` and `system_tmpdir` cover effective privilege, command availability and a validated temporary-directory base. They do not report system information, manage services or create temporary files.
- **Deterministic calendar arithmetic**: `time_civil_to_day`, `time_day_to_civil`, `time_weekday`, `time_parse_hhmm`, `time_parse_date` and `time_format_duration` work on the proleptic Gregorian calendar from `0001-01-01` to `9999-12-31`, without `date`, time zones, DST or locale.
- **Minimal dependencies (POSIX-first)**: Built around the POSIX shell and standard POSIX utilities (`od`, `awk`, `wc`, `ls`, `id`) following the [Dependency Policy](#dependency-policy). No non-POSIX tool is needed at runtime: Base64 encoding and decoding are implemented with `od`, `wc`, `awk` and the shell `printf`, without the external `base64` command. Case mapping works over numeric code points with data generated at development time (Python is a development-only tool): the runtime needs no Unicode database, no extra tool, and no Unicode-aware `awk`.

---

## Installation

Copy the generated `poshli.sh` file and the legal notices into your project or install them:

```sh
cp poshli.sh /path/to/your/project/lib/poshli.sh
cp LICENSE NOTICE /path/to/your/project/lib/
cp -R LICENSES /path/to/your/project/lib/
```

Keep `LICENSE`, `NOTICE` and `LICENSES/` next to `poshli.sh`; the bundle header references them.

Or install to the default user location:

```sh
make install
```

For a global system installation:

```sh
sudo make install PREFIX=/usr/local
```

To uninstall:

```sh
make uninstall
```

---

## How to Load Poshli

In any standard POSIX shell script, source the library using the dot (`.`) command:

```sh
#!/bin/sh

# Loading from user installation:
. "$HOME/.local/lib/poshli/poshli.sh"

# Or loading from global installation:
# . "/usr/local/lib/poshli/poshli.sh"

# Or relative loading when vendored:
# . "./lib/poshli.sh"
```

> **Note on Namespaces**: Poshli exports namespaced functions (`str_trim`, `fs_is_file`, `encoding_base64_encode`, ...) into the shell's global function table for maximum ease of use. The module prefixes keep collisions unlikely, but ensure your scripts do not define conflicting function names.

> **Modular sources**: The `src/` directory contains the individual modules (`core.sh`, `num.sh`, `fs.sh`, `system.sh`, `case_data.sh`, `str.sh`, `encoding.sh`, `time.sh`). Each module is self-contained and can be sourced on its own during development (`str.sh` needs `src/case_data.sh` for `str_lower`/`str_upper`), but the supported distribution format is the generated `poshli.sh` bundle.

> **Allexport (`set -a`)**: Loading the bundle or a module under `set -a` is safe: the library temporarily disables allexport while it assigns its load guards, embedded data and version metadata, then restores it. This keeps internal variables out of the exported environment, so a child process that sources the library again still loads all functions.

---

## Keeping Poshli Up to Date

Poshli is distributed as a single generated file (`poshli.sh`). To keep a
project on a known, current version:

- **Pin to a tag.** Copy `poshli.sh` from a specific release tag (for example
  `v0.2.0`) and record that version in your project. Do not edit the generated
  bundle by hand.
- **Verify at load (optional).** Assert the expected version before using the
  library:

  ```sh
  . ./poshli.sh
  [ "${POSHLI_VERSION:-}" = "0.2.0" ] || { echo "unexpected Poshli version" >&2; exit 1; }
  ```

- **Update by replacing the bundle.** To upgrade, replace `poshli.sh` with the
  bundle from the new tag and re-run your tests. Poshli does not self-update
  and performs no network I/O; updating is a build or CI step, not a runtime
  one.
- **Do not mix modules from different releases.** In a given shell, load
  either the bundle from one release or `src/` modules from the same release.
  Loading modules from different releases is unsupported: the first loaded
  `core.sh`/bundle wins and leaves the shell with an old `POSHLI_VERSION`
  alongside newer functions.

---

## Naming Policy

Poshli's public API follows a consistent naming policy.

### General principle

Every public function is named `<module>_<name>`: the prefix of its module followed by a short, descriptive name.

```text
num_is_integer    num_randomize
str_trim          str_len
fs_is_file        fs_is_empty_file
encoding_base64_encode    encoding_base64_decode
```

No public function is exported without its module prefix. Generic unprefixed names (`trim`, `lower`, `is_file`) are not part of the API.

### Public API and internals

The public API is `POSHLI_VERSION` (see [Library Metadata](#library-metadata-coresh)) and every function listed in the [API Reference](#api-reference). Public function names are exactly `<module>_<name>` with one of the module prefixes (`num_`, `str_`, `fs_`, `encoding_`, `system_`, `time_`). Names starting with `_` (for example `_poshli_str_case_map` and the `_poshli_time_*` helpers) and the load-guard variables (`_POSHLI_*_LOADED`) are internal implementation details and are not part of the API contract.

### Responsibility rule

> A function belongs to the module that represents its natural abstraction, not necessarily the module that uses it most.

For example, `str_len` is a string operation and lives in `str.sh` even when another module would consume it. Duplicated variants of the same abstraction under different prefixes (a second "repeat" or "trim" in another module) must be avoided.

### Queries and properties

Properties use direct, short names, without `get_`-style prefixes:

```text
str_len
str_len_bytes
```

### Actions

Actions read as `<module>_<verb>[_<detail>]`:

```text
str_trim
str_replace
str_remove_prefix
str_remove_suffix
str_repeat
str_join
str_quote
num_randomize
encoding_base64_encode
encoding_base64_decode
```

### Predicates

Predicates express their condition and read naturally in conditionals. Classification predicates (type or format checks) keep `is_`; state and relationship predicates use the bare condition:

```text
if num_is_integer "$PORT"; then
if fs_is_file "$CONFIG_FILE"; then
if str_empty "$LINE"; then
if str_is_valid_utf8 "$LINE"; then
if str_contains "$LINE" "host"; then
if str_starts_with "$LINE" "host"; then
```

> **Operational functions with an `is_` prefix**: `fs_is_plain_text`, `fs_is_world_writable` and `fs_is_owned_by_current_user` keep the `is_` prefix for continuity with the filesystem family even though they are **operational** (they rely on external tools and return `2` for a missing argument). They are documented as operational in the [File System Checks](#2-file-system-checks-fssh) section; renaming them is out of scope for a PATCH or MINOR release.

### Symmetric families

Related functions follow a predictable pattern and differ only in a small, regular suffix. New variants of an existing operation extend the family; they never introduce a one-off name.

```text
str_starts_with / str_ends_with
str_remove_prefix / str_remove_suffix
str_trim_left   / str_trim_right
str_len         / str_len_bytes
encoding_base64_encode / encoding_base64_decode
num_is_integer, num_is_natural, num_is_number, num_is_hex, num_is_bin, num_is_octal, num_is_bool
fs_is_file, fs_is_dir, fs_is_readable, fs_is_writable, fs_is_exec, fs_is_empty_file, fs_is_nonempty_file, fs_is_symlink, fs_is_plain_text
```

---

## Versioning Policy

Poshli follows Semantic Versioning using the format:

```text
MAJOR.MINOR.PATCH
```

The current version is exposed as `POSHLI_VERSION` (see [Library Metadata](#library-metadata-coresh)) and is currently `0.2.0`.

### PATCH: compatible fixes

Used for bug fixes, corrections of incorrect behavior, internal improvements that do not break the public API incompatibly, portability fixes, and documentation fixes belonging to a maintenance release.

A PATCH release must not break compatibility with the existing public API.

### MINOR: compatible features

Used for new functionality, new public functions, new compatible modules, and extended capabilities that keep the existing API intact. For example, adding `num_clamp`, `str_repeat` or `str_join` while preserving existing names and behavior.

A MINOR release adds new capabilities without breaking existing public APIs.

### MAJOR: incompatible changes

Used for incompatible changes: removing public functions, renaming public functions without compatibility aliases, changing arguments or public behavior incompatibly, or architectural changes that break the users' code.

If a user must modify existing code to upgrade, it is normally a MAJOR bump.

Expected progression:

```text
0.0.1 → 0.0.2  compatible fixes
      → 0.1.0  compatible features
      → 0.2.0  compatible features; diagnostic prefix `Poshli:`
      → 1.0.0  first stable release
```

From `1.0.0` onward, compatible growth follows the PATCH/MINOR rules and incompatible changes require a MAJOR release. New functional blocks still require explicit maintainer approval.

`0.2.0` adds `str_is_valid_utf8` and changes the diagnostic prefix from `poshli:` to `Poshli:`. Public function names, arguments, return codes and `stdout` formats are unchanged; callers that filter `stderr` by prefix should update that filter.

## Compatibility Guarantees

Poshli follows the [Versioning Policy](#versioning-policy) above for its public API: within a MAJOR version, every public function keeps its name, argument contract, successful `stdout` format, documented return codes, silent/diagnostic distinction on `stderr`, and documented effects and failure behaviour. PATCH releases contain only compatible fixes; MINOR releases add compatible functions or optional capabilities; incompatible changes require a MAJOR release.

In `0.x`, the diagnostic prefix and exact message wording may be adjusted in a MINOR release when documented here; the exact diagnostic text is not a machine-readable interface and is guaranteed stable within a MAJOR version only from `1.0.0` onward.

### Deprecation

A public function is never removed or renamed without a MAJOR release. A deprecated function remains available with its existing contract and is documented here with its replacement for at least one MINOR release before removal in a MAJOR. No public function is currently deprecated.

### Supported environment matrix

| Area | Supported and exercised |
| :--- | :--- |
| Shells | POSIX `/bin/sh`; tested with `dash`, `busybox sh`, `bash --posix` and `ksh93` (Linux CI matrix) |
| Runtime utilities | POSIX `od`, `awk`, `wc`, `ls`, `id` |
| `awk` implementations | `gawk`, `mawk`, `busybox awk` |
| Platforms | Linux (CI matrix), macOS (`macos-26-intel` CI, native utilities), FreeBSD 14.5 (CI VM), Windows with MSYS2 and Windows with Cygwin (POSIX compatibility layers, CI) |
| Not supported | Native Windows (not a POSIX environment); WSL and other BSD variants are supported targets where the POSIX utilities behave portably, but they are not continuously tested |

Some environments cannot represent a documented fixture (for example, MSYS2 does not expose full POSIX mode bits through `chmod`/`ls`, may not create POSIX symlinks with `ln -s`, and Cygwin does not enforce some negative `chmod` permissions; a shell that strips carriage returns from script input cannot round-trip a quoted CR in a script file). The test suite reports those cases as explicit, documented `[SKIP]` entries instead of weakening assertions; Linux, macOS and FreeBSD run the corresponding assertions in full, except for documented root and filesystem-specific cases.

---

## Dependency Policy

Poshli follows a **POSIX-first** dependency policy:

> Poshli prioritizes implementations based on POSIX shell and utilities specified by POSIX. Non-POSIX dependencies must be avoided whenever a reasonable, maintainable POSIX alternative exists.

POSIX-first does **not** mean "pure shell". POSIX utilities such as `awk`, `sed`, `grep`, `tr`, `od`, `printf` or `wc` are part of the allowed model when they provide a clear advantage.

### Dependency levels

1. **POSIX shell / core**: small, clear operations implemented directly with POSIX shell when reasonable. Trivial operations must not spawn unnecessary external processes.
2. **POSIX utilities**: tools specified by POSIX when they add robustness, clarity, or capabilities that would be unnecessarily complex in pure shell. Mature tools are not reinvented merely to avoid running an external process.
3. **Optional improvements**: non-POSIX tools may be used only for a clearly justified improvement (performance, experience, or explicitly additional capabilities). They must never silently change the basic semantics of a function: the same call with the same arguments keeps the same semantics within its documented contract, whatever is installed.
4. **Explicit exceptions**: when no reasonable, maintainable POSIX alternative exists, a non-POSIX dependency is allowed when it is documented, justified, limited in scope, never fails silently, and defines what happens if it is unavailable. An exception for one feature never becomes a global dependency of the library.

### Determinism

> Optional dependencies must not silently change the semantics of an existing function.

An optional improvement may speed up an implementation, but the same input must not produce an incompatible result depending on the machine. If an additional capability requires another tool, it must be exposed or documented explicitly as such.

### Priorities

POSIX is not pursued at any cost. The architectural order of priorities is:

```text
correctness
→ portability
→ determinism
→ maintainability
→ simplicity
```

A huge, fragile, or hard-to-maintain POSIX implementation is not automatically better than a well-justified external exception.

### Current dependency status

- **Required at runtime**: a POSIX shell and the POSIX utilities `od`, `awk`, `wc`, `ls` and `id` (the test suite additionally uses `tr` and other standard tools). `id` is used by `system_is_root` and `fs_is_owned_by_current_user`; `ls` is used by `fs_is_world_writable`, `fs_is_owned_by_current_user` and `fs_mode_allows`; the rest of the library does not invoke them. `od`, `wc`, `ls` and `id` come from `coreutils` (Essential); `awk` is provided by `mawk`, `gawk` or `original-awk`. No Python, Perl or Node.js dependency is introduced at runtime.
- **Non-POSIX exceptions (level 4)**: none at runtime. `encoding_base64_encode`/`encoding_base64_decode` are implemented with `od`, `wc`, `awk` and the shell `printf`; the external `base64` command (not specified by POSIX) is not used; see [Encoding](#4-encoding-encodingsh).
- **Development only**: Python 3 generates the case-mapping data (`tools/gen_case.py`); it is never a runtime dependency. The generated data is derived from the Unicode Character Database, Unicode 15.0.0, under the Unicode License Agreement - Data Files and Software (2016) (`Unicode-DFS-2016`).

### Per-function dependency classification

Every public function is classified with the [dependency levels](#dependency-levels) above. Shell builtins and shell constructs (`test`/`[`, `printf`, `case`, parameter expansion, `unset`) count as **level 1** (POSIX shell / core); every POSIX utility executed as an external process counts as **level 2**. All runtime dependencies are level 1 or 2: there are **no level 3 optional improvements and no level 4 exceptions at runtime**.

| Function | Level | External dependencies | Notes |
| :--- | :--- | :--- | :--- |
| `POSHLI_VERSION` | 1 | none | Constant variable. |
| `num_is_integer`, `num_is_natural`, `num_is_number`, `num_is_hex`, `num_is_bin`, `num_is_octal`, `num_is_bool` | 1 | none | Pure POSIX shell (`case`, `test`). |
| `num_to_decimal <val>` | 2 | `awk` | Converts decimal, hexadecimal, binary and octal input to a canonical decimal integer. Indirect: the `num_is_*` validators (level 1). |
| `num_randomize <limit>` | 2 | `awk` (`srand`, `rand`, `int`), `sh` | Randomness comes from the `awk` implementation's PRNG; the seed mixes the time of day with the PID of a freshly forked `sh`, so successive calls in the same second differ. Indirect: `num_is_natural` (level 1). |
| `num_scale_decimal <val> <places>` | 1 | none | Pure POSIX shell (`case`, parameter expansion). Exact string scaling; no arithmetic and no 32-bit result limit. The value is limited to 4096 characters and the `places` argument to 64 characters (numeric value 0..18). |
| `num_in_range <val> <min> <max>` | 2 | `awk` | Exact string comparison in the C locale; no shell arithmetic. Indirect: `num_is_integer` (level 1). |
| `num_clamp <val> <min> <max>` | 2 | `awk` | Exact string comparison and selection; the output is one of the inputs. Indirect: `num_is_integer` (level 1). |
| `num_muldiv <a> <b> <c> <mode>` | 2 | `awk`, shell `printf` | Exact double-based arithmetic with documented bounds; `printf "%.0f"`. Indirect: `num_is_integer` (level 1). |
| `fs_is_file`, `fs_is_dir`, `fs_is_readable`, `fs_is_writable`, `fs_is_exec`, `fs_is_empty_file`, `fs_is_nonempty_file`, `fs_is_symlink` | 1 | none | Pure POSIX shell (`test`). |
| `fs_is_plain_text` | 2 | `od`, `awk` | Also `test` (level 1). Documented byte heuristic; see [Filesystem](#2-file-system-checks-fssh). |
| `fs_is_world_writable <path>` | 2 | `ls` | Also `test` (level 1). Checks the others-write mode bit from the first field of `ls -ldL`; never reads file contents. |
| `fs_is_owned_by_current_user <path>` | 2 | `ls`, `id` | Also `test` (level 1). Compares the owner from `ls -nldL` with the effective UID from `id -u`. |
| `fs_mode_allows <path> <class> <perm>` | 2 | `ls` | Also `test` (level 1). Checks `r`/`w`/`x` for `user`/`group`/`other` from `ls -ldL`; `fs_is_world_writable` is the `other w` case. |
| `system_is_root` | 2 | `id` | Uses `id -u` (level 2); fails closed when `id` cannot be queried. It does not use `$EUID` or `whoami`. |
| `system_has_command` | 1 | none | Shell builtin `command -v`; resolves external commands, builtins, functions and aliases, without executing them. |
| `system_tmpdir` | 1 | none | `test` (level 1). Validates `TMPDIR` or `/tmp`; it does not create files or directories. |
| `time_civil_to_day`, `time_day_to_civil`, `time_weekday`, `time_parse_hhmm`, `time_parse_date`, `time_format_duration` | 1 | none | Pure POSIX shell (`case`, parameter expansion, `printf`, integer arithmetic). No clock, `date`, time zone, DST or locale. |
| `str_empty`, `str_trim`, `str_trim_left`, `str_trim_right`, `str_starts_with`, `str_ends_with`, `str_contains`, `str_replace`, `str_remove_prefix`, `str_remove_suffix`, `str_repeat`, `str_join`, `str_quote` | 1 | none | Pure POSIX shell (`test`, `case`, parameter expansion, `printf`, `shift`). |
| `str_lower`, `str_upper` | 2 | `od`, `awk`, shell `printf` | Implemented by a private internal helper; the mapping data (`src/case_data.sh`) is embedded in the library, not an external dependency. |
| `str_len` | 2 | `od`, `awk` | UTF-8 validation and code-point counting over byte numbers. |
| `str_is_valid_utf8` | 2 | `od`, `awk` | Silent predicate over `str_len`; reuses the same UTF-8 validation without printing output. |
| `str_len_bytes` | 2 | `wc` | The count comes from `wc -c`; any leading/trailing blanks (some BSD and macOS `wc` implementations pad counts) are trimmed in the POSIX shell without `awk`. |
| `encoding_base64_encode` | 2 | `wc`, `od`, `awk`, shell `printf` | Also `test`, `case`, parameter expansion (level 1). |
| `encoding_base64_decode` | 2 | `awk`, shell `printf` (format operand) | Input validation is pure POSIX shell (`case`, parameter expansion). |

> **`num_randomize` randomness**: POSIX leaves the `awk` random-number generator and its seed implementation-defined. The values are **not cryptographic** and their quality depends on the installed `awk` implementation. POSIX `awk` seeds `srand()` with the time of day (one-second resolution); to keep successive calls distinct within the same second, `num_randomize` mixes the time-of-day seed with the PID of a freshly forked `sh` child. If that `sh` cannot run, it falls back to the time-of-day seed alone, and consecutive calls within the same second may then return the same value. The contract is only "a random integer in `[0, limit)`" for `limit` between `1` and `2147483647`.

---

## API Reference

### Library Metadata (`core.sh`)

| Variable | Description |
| :--- | :--- |
| `POSHLI_VERSION` | Constant string exposed by the loaded library containing the current Poshli release version (e.g. `'0.2.0'`). |

---

## Return Code Conventions

Poshli distinguishes boolean predicates from operational functions:

- **Predicates** answer a yes/no question and return `0` for true and `1` for false. They never return `2`. An absent, empty, or invalid input is treated as false (`1`) when the predicate can answer the question; a separate error state is not used merely because an argument is missing. The exception is format-validation predicates such as `str_is_valid_utf8`: an empty or omitted string is valid UTF-8 and returns `0`, while invalid input or a tool failure returns `1` silently.
- **Operational functions** perform an action or produce output. They return `0` on success, `1` when the input is invalid or the operation cannot be performed correctly (for example, `str_lower`/`str_upper` receiving invalid UTF-8), and `2` when a missing mandatory argument is a genuinely distinct usage error.

| Code | Meaning |
| :--- | :--- |
| `0` | Success / condition met (`true`). |
| `1` | Condition not met (`false`), invalid input, or input the operation cannot handle correctly. |
| `2` | Invalid usage in an operational function (for example, a missing mandatory argument). |

### Operational status `1`: negative result vs. evaluation failure

For operational functions, status `1` covers both a negative answer and a failure to evaluate. The two are distinguished by **stderr**, not by the return code:

- **Status `1` with empty stdout and empty stderr** is a negative result (for example, `fs_is_world_writable` when the others-write bit is clear, `fs_is_plain_text` when the content is not plain text, `fs_is_owned_by_current_user` when the owner differs).
- **Status `1` with a diagnostic on stderr** means the operation could not be evaluated (for example, `ls`/`id` failed, its output was unparsable, or a write error occurred). No stdout is produced in that case.

Callers that only need the boolean result can ignore stderr; callers that must distinguish "no" from "could not evaluate" capture stderr.

The same convention applies to `num_to_decimal` and `num_randomize`: invalid input returns `1` silently, while an out-of-range value or an `awk` failure returns `1` with a diagnostic on stderr. `num_to_decimal` also emits a diagnostic on a write error; `num_randomize` does not.

### Diagnostics (stderr)

- Every diagnostic is written to **stderr**, never to stdout, and begins with `Poshli: <function>:` where `<function>` is the public function name (for example `Poshli: fs_is_plain_text: could not read file`).
- The **presence or absence** of a diagnostic is contractual: a negative result is silent; an evaluation or usage failure emits a diagnostic. The prefix and exact message text are not a machine-readable interface: in `0.x` they may be adjusted in a MINOR release when documented here (for example, `0.2.0` changed the prefix from `poshli:` to `Poshli:`); from `1.0.0` onward the exact message text is stable within a MAJOR version.
- Functions never emit partial **stdout** on failure except where a function's contract explicitly documents streaming output (`encoding_base64_decode` writes decoded bytes directly; `system_tmpdir` writes the path directly and may emit a partial path on a write error).
- Status `2` is reserved for invalid usage in operational functions (a missing mandatory argument); predicates never return `2`.

---

### 1. Numbers and Types (`num.sh`)

| Function | Description |
| :--- | :--- |
| `num_is_integer <val>` | Returns 0 if `<val>` is an integer with optional sign (`42`, `-42`, `+42`, `0012`, `0`). Rejects `+`, `-`, `12-3`, `12+`, `++1`. |
| `num_is_number <val>` | Returns 0 if `<val>` is a decimal number with an optional sign and at most one decimal point (`42`, `3.14`, `-0.05`, `.5`, `3.`). Rejects scientific notation (`1e10`), multiple dots (`1.2.3`) and isolated dots (`.`). |
| `num_is_natural <val>` | Returns 0 if `<val>` is a non-negative integer without sign (`0`, `1`, `42`). Rejects negative or explicit signs (`-1`, `+1`). |
| `num_is_hex <val>` | Returns 0 if `<val>` is hexadecimal (`0xFF`, `1a`, `DEADBEEF`), with optional `0x`/`0X` prefix. |
| `num_is_bin <val>` | Returns 0 if `<val>` is binary (`10110`, `0b1010`), with optional `0b`/`0B` prefix. |
| `num_is_octal <val>` | Returns 0 if `<val>` is octal (`755`, `0o755`), with optional `0o`/`0O` prefix. |
| `num_is_bool <val>` | Returns 0 if `<val>` is a case-insensitive boolean literal: `0`, `1`, `true` or `false`. Rejects any other value. |
| `num_to_decimal <val>` | Prints the decimal value of a non-negative integer in the range `0..2147483647`. Accepts decimal digits (`42`), or hexadecimal (`0xFF`), binary (`0b1010`) and octal (`0o755`) values with an explicit prefix. Digits without a prefix are always decimal, so `0777` is 777, and bare `FF` is rejected as ambiguous. Returns 1 for invalid input (silently), an out-of-range value, an `awk` failure, or a write error (the latter three diagnose on stderr and never produce stdout); returns 2 if no argument is passed. |
| `num_randomize <limit>` | Prints a random integer from `0` to one less than `<limit>` (`num_randomize 5` prints `0`–`4`). Successive calls in the same second are not all identical (the seed mixes the time of day with the PID of a child `sh`; see the note in [Dependency Policy](#dependency-policy)). Returns 1 if `<limit>` is not a natural number in `1..2147483647`, or if `awk` fails (diagnostic on stderr, no stdout); returns 2 if no argument is passed. |
| `num_scale_decimal <val> <places>` | Prints `<val>` multiplied by `10^<places>` as an exact canonical decimal integer. `<val>` must be accepted by `num_is_number` (`.5`, `3.`, `0.00` and leading zeros are accepted); `<places>` is a natural number in `0..18` (leading zeros accepted). Fractional digits beyond `<places>` are accepted only when they are all zero (`1.2300 2` prints `123`; `1.234 2` returns 1). The value is limited to 4096 characters and the places argument to 64 characters; longer inputs return 1 with a `value too long` or `decimal places too long` diagnostic. The result is not limited to 32 bits: using a value above `2147483647` in `$(( ))` on a 32-bit shell is the caller's responsibility. Returns 1 for an invalid value or number of places, a too-long input, an inexact value or a write error (diagnostic on stderr, no stdout); returns 2 if fewer than two arguments are passed. |
| `num_in_range <val> <min> <max>` | Returns 0 if all three are decimal integers and `<min> <= <val> <= <max>`; returns 1 otherwise, including missing or invalid arguments and `<min> > <max>`. Silent predicate. The comparison is exact for integers of any length (awk string comparison in the C locale); a failure of `awk` is reported as 1. |
| `num_clamp <val> <min> <max>` | Prints `<val>` clamped to the inclusive interval `[<min>, <max>]` in canonical form (no leading `+`, no leading zeros; zero is `0`). The three arguments must be decimal integers and the comparison is exact for any length. Returns 1 for an invalid argument or `<min> > <max>` (diagnostic on stderr, no stdout); returns 2 if fewer than three arguments are passed. |
| `num_muldiv <a> <b> <c> <mode>` | Prints the exact integer quotient of `<a> * <b>` divided by `<c>`, rounded by `<mode>`. `<a>` and `<b>` are signed integers in `-2147483647..2147483647`, `<c>` is in `1..2147483647`, `|a*b|` must be at most `2^52`, and the result must fit in `-2147483647..2147483647`. `<mode>` is mandatory: `trunc`, `floor`, `ceil` or `round` (half away from zero). Returns 1 for invalid input, an out-of-range operand, product or result, an `awk` failure or a write error (diagnostic on stderr, no stdout); returns 2 if fewer than four arguments are passed. The result is always safe for `$(( ))` in a 32-bit shell. |

*The numeric predicates return `1` when the argument is missing or invalid. `num_scale_decimal`, `num_clamp` and `num_muldiv` return `2` when their mandatory arguments are missing; `num_to_decimal` and `num_randomize` return `2` when no argument is passed. The randomness of `num_randomize` comes from the `awk` pseudo-random generator (not cryptographic; see the note in [Dependency Policy](#dependency-policy)).*

> **Numeric limits and memory**: `num_muldiv` never overflows silently; its result is limited to the portable 32-bit range. `num_scale_decimal` is exact and its output is a string, so it may exceed 32 bits; its value is limited to 4096 characters and the `places` argument to 64 characters (numeric value 0..18), which also bounds the zero-prefix canonicalization. Neither function amplifies a small input without bound: `num_muldiv` returns at most 11 characters and `num_scale_decimal` adds at most 18 characters (the `places` cap) to the input. `num_in_range` and `num_clamp` compare strings of any length without shell arithmetic and do not create new numeric values; `num_clamp` canonicalizes the selected value in `awk`, so it stays linear in the input. No function uses a fixed-size buffer.

---

### 2. File System Checks (`fs.sh`)

| Function | Description |
| :--- | :--- |
| `fs_is_file <path>` | Returns 0 if `<path>` exists and is a regular file (`[ -f ]`). |
| `fs_is_dir <path>` | Returns 0 if `<path>` exists and is a directory (`[ -d ]`). |
| `fs_is_readable <path>` | Returns 0 if `<path>` exists and has read permissions (`[ -r ]`). |
| `fs_is_writable <path>` | Returns 0 if `<path>` exists and has write permissions (`[ -w ]`). |
| `fs_is_exec <path>` | Returns 0 if `<path>` exists and has execute permissions (`[ -x ]`). |
| `fs_is_empty_file <path>` | Returns 0 if `<path>` exists, is a regular file, and its size is 0 bytes (`[ -f ] && [ ! -s ]`). |
| `fs_is_nonempty_file <path>` | Returns 0 if `<path>` exists, is a regular file, and its size is greater than 0 bytes (`[ -f ] && [ -s ]`). Symlinks are followed. |
| `fs_is_symlink <path>` | Returns 0 if `<path>` is a symbolic link, including a dangling symlink (`[ -L ]`). Returns 1 otherwise. |
| `fs_is_plain_text <path>` | Returns 0 if `<path>` is a regular, readable file (symlinks are followed) and its first 4096 bytes are plain text: valid UTF-8, no NUL bytes, and no control characters other than TAB (`0x09`), LF (`0x0A`) and CR (`0x0D`) (an empty file is plain text). Returns 1 if the inspected content is not plain text (silently), or if the file does not exist, is unreadable, is not a regular file or its content cannot be read or validated (diagnostic on stderr, stdout empty); 2 if no argument is passed. |
| `fs_is_world_writable <path>` | **Operational** (like `fs_is_plain_text`). Returns 0 if `<path>` is a regular file or directory (symlinks are followed) whose mode has the others-write bit set; 1 silently if it does not; 1 with a diagnostic if the mode cannot be read or interpreted; 2 if no argument is passed. It checks mode bits only, not ACLs, read-only mounts, immutable attributes, the sticky bit or the TOCTOU window. It reads only the mode field of `ls -ldL`, never the file contents. |
| `fs_is_owned_by_current_user <path>` | **Operational**. Returns 0 if `<path>` is a regular file or directory (symlinks are followed) whose owner is the current effective UID (`id -u`); 1 silently if it is owned by another user; 1 with a diagnostic if `ls -nldL` or `id` fails or the owner field is not numeric; 2 if no argument is passed. Only ownership is checked: ACLs, mount options and the TOCTOU window are out of scope. |
| `fs_mode_allows <path> <class> <perm>` | **Operational**. Returns 0 if the regular file or directory `<path>` (symlinks are followed) grants permission `<perm>` (`r`, `w` or `x`) to `<class>` (`user`, `group` or `other`) in its mode bits; 1 silently if it does not, or if the path is missing or not a regular file/directory; 1 with a diagnostic if `ls` fails, the mode is unparsable, or `<class>`/`<perm>` is invalid; 2 if fewer than three arguments are passed. For `x`, `x`, `s` and `t` count as executable/searchable; `S` and `T` do not. Mode bits only; `fs_is_world_writable` is the `other w` case. |

*The eight file-system predicates (`fs_is_file`, `fs_is_dir`, `fs_is_readable`, `fs_is_writable`, `fs_is_exec`, `fs_is_empty_file`, `fs_is_nonempty_file` and `fs_is_symlink`) return `1` when the path argument is missing. `fs_is_plain_text`, `fs_is_world_writable`, `fs_is_owned_by_current_user` and `fs_mode_allows` are operational functions, not predicates: they return `2` when their mandatory arguments are missing, and `1` when the content, owner or mode cannot be evaluated.*

> **`fs_is_plain_text` contract**: the file must be regular and readable. At most the first **4096 bytes** are inspected, and they must form a valid UTF-8 sequence (validated explicitly over bytes; overlong forms, surrogates and code points above `U+10FFFF` are rejected) with no NUL bytes and no control characters other than TAB (`0x09`), LF (`0x0A`) and CR (`0x0D`). The only control characters accepted are those three: DEL (`0x7F`) and the C1 controls (`U+0080`–`U+009F`) are rejected as well. An empty file is plain text. The result is deterministic and independent of the locale and of the installed tools: it is a documented byte heuristic implemented with the POSIX utilities `od` and `awk`; `file(1)` is **not** used. Content that is not plain text returns `1` silently; failures to read or validate the content also return `1`, but print a diagnostic on stderr and never write to stdout. Tool failures are therefore distinguishable from a negative result without changing the return-code contract.
>
> **Known limitation (intentional)**: only the first 4096 bytes are inspected. Binary content appearing after that limit can go unnoticed and the file is still classified as plain text. A UTF-8 character cut by the limit is assumed to continue beyond it. Reading whole files just to close this gap is deliberately avoided.
>
> **TOCTOU**: symlinks are followed and there is a window between the regular-file test and `od` opening the path. If another process can modify the directory, the path can be replaced (for example by a FIFO or device) before `od` opens it; callers that need atomic checks must keep the file in a directory only they can modify.

> **`fs_is_world_writable` contract**: the path must be a regular file or a directory; symlinks are followed. A missing path, a dangling symlink or another type returns `1` silently. It answers "does the mode have the others-write bit?", not "can everyone write?": ACLs, read-only mounts and immutable attributes are not detected, and `/tmp` (`1777`) returns `0` because the sticky bit is not interpreted. `fs_is_writable` is a different check (`[ -w ]`, effective access); the two are not interchangeable. If `ls` fails or its output cannot be parsed, the function prints a diagnostic and returns `1`, so an evaluation failure is distinguishable from a negative answer through stderr. Only the first field of one `ls -ldL` line is read; the file contents are never read. `ls` is a POSIX utility and its memory safety is the tool's responsibility.

> **`fs_is_owned_by_current_user` contract**: the owner is the numeric owner field of one `ls -nldL` line; the current user is the effective UID from `id -u`. The function follows symlinks and returns `1` silently for a missing path, a dangling symlink or another type. It is a UID comparison, not an access check; ACLs, mount options and TOCTOU are out of scope. A failure of `ls` or `id` is diagnosed and returns `1`, so it is distinguishable from "not owned" through stderr.

> **`fs_mode_allows` contract**: it reads the mode field of one `ls -ldL` line and checks `r`, `w` or `x` for `user`, `group` or `other`. It is a mode-bit check, not effective access: ACLs, mounts, immutable attributes and TOCTOU are out of scope. `x` counts when the mode shows `x`, `s` or `t`; `S`/`T` (setuid/setgid/sticky without execute) do not. `fs_is_world_writable` is the `other w` case. A missing path or another type returns `1` silently; an `ls` failure or invalid output returns `1` with a diagnostic.

---

### 3. String Manipulation & Checks (`str.sh`)

| Function | Description |
| :--- | :--- |
| `str_empty [str]` | Returns 0 if `[str]` is empty (`""`) or if no argument is given. Returns 1 if `[str]` contains at least one character. |
| `str_trim [str]` | Prints `[str]` with leading and trailing spaces and tabs removed. If no argument is given, treats it as empty string. Preserves internal spacing. Returns 0 on success. |
| `str_trim_left [str]` | Prints `[str]` with leading spaces and tabs removed. Preserves trailing whitespace and internal spacing. If no argument is given, treats it as empty string. Returns 0 on success and 1 on a write error. |
| `str_trim_right [str]` | Prints `[str]` with trailing spaces and tabs removed. Preserves leading whitespace and internal spacing. If no argument is given, treats it as empty string. Returns 0 on success and 1 on a write error. |
| `str_lower [str]` | Prints `[str]` converted to lowercase with Unicode case mapping (guaranteed for ASCII, Latin, Greek and Cyrillic; every other code point with a generated mapping is converted too). Code points without a mapping (emoji, CJK, symbols, punctuation, combining marks) are preserved unchanged. Invalid UTF-8 prints nothing, writes a diagnostic to standard error, and returns `1`; the same happens if `od` cannot read the input bytes. If no argument is given, treats it as empty string and prints ``. See [Unicode Support](#unicode-support). |
| `str_upper [str]` | Prints `[str]` converted to uppercase. Same behavior as `str_lower`, including the unconditional one-to-many mappings (`str_upper "grüße"` prints `GRÜSSE`). |
| `str_starts_with <str> <prefix>` | Returns 0 if `<str>` begins with `<prefix>`, and 1 otherwise. Returns 1 if arguments are missing or insufficient. |
| `str_ends_with <str> <suffix>` | Returns 0 if `<str>` ends with `<suffix>`, and 1 otherwise. Returns 1 if arguments are missing or insufficient. |
| `str_contains <str> <substr>` | Returns 0 if `<str>` contains `<substr>`, and 1 otherwise. Returns 1 if arguments are missing or insufficient. |
| `str_len [str]` | Prints the number of Unicode code points in `[str]` (valid UTF-8). If no argument is given, treats it as empty string and prints `0`. Independent of `${#str}`, the shell, and the active locale. Combining marks and emoji components count separately; grapheme clusters are not counted. For invalid UTF-8, prints nothing, writes a diagnostic to standard error, and returns `1`. If `od` cannot read the input bytes, prints nothing, writes a diagnostic to standard error, and returns `1`. |
| `str_is_valid_utf8 [str]` | Silent predicate over `str_len`: returns `0` if `[str]` is valid UTF-8, including an empty or omitted argument, and `1` if it is invalid UTF-8 or validation cannot run (`od`/`awk` failure). Writes nothing to stdout or stderr, ignores extra arguments, and never returns `2`. See [Unicode Support](#unicode-support). |
| `str_len_bytes [str]` | Prints the exact number of bytes in `[str]` using `wc -c`, with the count normalized in the POSIX shell (some BSD and macOS `wc` implementations pad counts with leading blanks). If no argument is given, treats it as empty string and prints `0`. Always locale-independent. Returns 0 on success. If `wc` cannot count the bytes or its output is not a decimal count after trimming blanks, prints nothing, writes a diagnostic to standard error, and returns `1`. |
| `str_replace <search> <replace> <str>` | Prints `<str>` with all literal occurrences of `<search>` replaced with `<replace>`. Handles special characters safely. Returns `2` when arguments are insufficient. |
| `str_remove_prefix <str> <prefix>` | Prints `<str>` with the leading literal `<prefix>` removed when present, and unchanged otherwise. Matching is literal and case-sensitive (no glob metacharacters). An empty prefix leaves the string unchanged. Returns `0` on success, `1` on a write error, and `2` when fewer than two arguments are passed. |
| `str_remove_suffix <str> <suffix>` | Prints `<str>` with the trailing literal `<suffix>` removed when present, and unchanged otherwise. Same matching, empty-suffix, and return-code behavior as `str_remove_prefix`. |
| `str_repeat <str> <count>` | Prints `<str>` repeated `<count>` times. `<count>` is a decimal natural number with optional leading zeros in `0..100000`, limited to 64 characters in total; zero and an empty string print an empty line. Counts above the limit or longer than 64 characters return `1` with a diagnostic, because larger results are not practical in a POSIX shell; use `awk` or `head(1)` for large generated data. Time and memory grow with the result, not with the square of the count. The result size is `count × length(str)` and, beyond the existing limits (`count` in `0..100000` and the count argument at most 64 characters), there is no additional cap on the product; callers must consider memory and must not pass untrusted input as the first argument. Returns `2` when fewer than two arguments are passed. |
| `str_join <separator> [item...]` | Prints the items joined by the separator on one line. The separator is mandatory; zero items print an empty line. Empty items are preserved (`str_join "," "" ""` prints `,`), and items may contain newlines. Returns `0` on success, `1` on a write error, and `2` when the separator is missing. |
| `str_quote [str]` | Prints `<str>` as a single POSIX shell word: it is wrapped in single quotes and every embedded `'` is encoded as `'\''`. Evaluating the result as one word recovers the original bytes exactly, including spaces, tabs, newlines and shell metacharacters. The encoding is valid but not necessarily minimal (a leading or trailing quote can leave redundant empty quotes). With no argument it prints `''`. Returns `0` on success and `1` on a write error. It quotes data; it does not validate it. |

*The operational functions that require multiple mandatory arguments (`str_replace`, `str_remove_prefix`, `str_remove_suffix`, `str_repeat` and `str_join`) return `2` when arguments are missing. `str_quote` has an optional argument, like `str_trim`, `str_trim_left`, `str_trim_right`, `str_lower`, `str_upper`, `str_len` and `str_len_bytes`. The predicate `str_is_valid_utf8` treats an omitted argument as valid UTF-8.*

---

### 4. Encoding (`encoding.sh`)

The external `base64` command is **not** used: it is not specified by POSIX and its decode flag varies between implementations (`-d` or `-D`). Both functions are implemented with the POSIX utilities `od`, `wc` and `awk` and the shell `printf`, with a single code path and no fallbacks such as `openssl`, Python, or `uudecode`. Because a POSIX pipeline reports the status of its last command only, `encoding_base64_encode` validates what `od` actually produced (the expected byte count from `wc -c` and the field values seen by `awk`); the Base64 result is captured first and only printed on success, so no partial Base64 output is emitted on error.

| Function | Description |
| :--- | :--- |
| `encoding_base64_encode <str>` | Prints `$1` encoded in standard Base64 as a single line with no trailing newline. Extra arguments are ignored. Returns 0 on success; 1 if encoding fails, including `od` or `wc` unavailable or producing inconsistent output (no partial Base64 output is emitted on error), or a write error while printing the result; 2 if no argument is passed. |
| `encoding_base64_decode <str>` | Decodes strict standard Base64 (RFC 4648) from `$1` and writes decoded bytes directly to stdout. The empty string is valid and produces no output. Extra arguments are ignored. Returns 1 if the input is invalid, decoding fails, or a write error occurs while writing the decoded bytes; 2 if no argument is passed. |

`encoding_base64_decode` accepts only the standard alphabet (`A-Z a-z 0-9 + /`), correct `=` padding, and a length multiple of 4. It rejects whitespace, line breaks, base64url (`-`/`_`), missing padding, and malformed padding. When Poshli's validation rejects the input, no output is produced.

> Base64 is an encoding, not an encryption: it provides no confidentiality.
>
> Capturing with `$(...)`: `encoding_base64_encode` returns ASCII text with no trailing newline, so command substitution preserves it exactly. `encoding_base64_decode` writes raw bytes; `$(...)` cannot hold NUL and removes trailing newlines, so redirect or pipe decoded binary output instead.
>
> The decoded bytes are written with `printf` using the escape text as the **format operand** (three-digit octal escapes, with `%` doubled). This is deliberate: the `%b` conversion of the `printf` implementation shared by FreeBSD and macOS renders its argument with `%s` and stops at the first NUL byte, so NUL could not be written through `%b`. The format-operand path writes the converted bytes with a length-aware `fwrite`, so `encoding_base64_decode` writes all 256 byte values, NUL included, on every shell whose `printf` supports the format operand escapes.

---

### 5. Runtime Environment (`system.sh`)

The module provides the small set of preflight primitives an application needs before doing its work: effective privilege, command availability and a usable temporary directory. It is deliberately **not** a system-information module: it does not report the operating system, distribution, architecture, hardware, users, services or arbitrary environment variables.

| Function | Description |
| :--- | :--- |
| `system_is_root` | Returns 0 if the effective user ID is 0 (root), and 1 otherwise, including when `id` cannot be queried. It uses the POSIX utility `id -u`; it does not use `$EUID` or `whoami`. Silent predicate. |
| `system_has_command <name>` | Returns 0 if the command word is resolvable through the POSIX `command -v` interface, and 1 otherwise. A missing argument, an empty argument and an argument starting with `-` are false. It resolves external commands, builtins, functions and aliases, and never executes the command. The status of `command -v` is normalized to exactly 0 or 1 (a missing command may make `command -v` return 127). Reserved words such as `if` or `while` are not a supported use case. Silent predicate. |
| `system_tmpdir` | Prints a usable temporary directory path on one line. A non-empty `TMPDIR` is used only when it is an absolute path to a directory with write and search permissions; an empty or unset `TMPDIR` falls back to `/tmp`, which must also be usable. A non-empty but invalid `TMPDIR` is not silently replaced by `/tmp`. Paths containing LF or CR are rejected. Returns 0 on success; returns 1 with a diagnostic on stderr and no stdout when no usable directory exists. It does not create files or directories, does not install traps and does not clean up; those remain the caller's responsibility. |

*`system_is_root` and `system_has_command` are predicates and return exactly 0 or 1. `system_tmpdir` is operational and returns 0 or 1 (it has no mandatory argument, so it does not use status 2).*

> **`system_tmpdir` limitations**: the function selects and validates a base directory only. There is a TOCTOU window between validation and use, and a `TMPDIR` symlink to a directory is accepted. It does not create a private directory and does not prevent symlink races during later file creation; callers must use a secure creation mechanism. A future temporary-file or temporary-directory creation function would require an explicit `mktemp` dependency decision and is deliberately not provided. On a write error the function returns 1, but because the path is written directly, partial stdout is possible; no atomic write is promised. The path is not canonicalized, and a relative `TMPDIR` is rejected as a security and predictability measure.
>
> **`system_is_root` limitation**: if `id` is missing or fails, the predicate returns 1 (not root). It cannot distinguish "not root" from "could not query the UID"; use `system_has_command id` when that distinction matters.

---

### 6. Time (`time.sh`)

The module provides deterministic proleptic Gregorian calendar arithmetic. It never reads the clock, never calls `date`, and has no time-zone, DST or locale behavior. The civil date range is `0001-01-01..9999-12-31`; the absolute representation is the number of days from `1970-01-01`.

| Function | Description |
| :--- | :--- |
| `time_civil_to_day <year> <month> <day>` | Prints the number of days from `1970-01-01` to the date. The year is `1..9999`, the month `1..12`, and the day must be valid for that month (proleptic Gregorian leap rule). Returns 0 on success; returns 1 for an invalid date or a write failure; returns 2 if fewer than three arguments are passed. Invalid input produces no stdout. Leading zeros and a leading `+` are accepted; each argument is limited to 16 characters. |
| `time_day_to_civil <day>` | Prints the date as `YYYY-MM-DD`. The day must be in `-719162..2932896` (`0001-01-01..9999-12-31`). Returns 0 on success; returns 1 for an invalid or out-of-range day or a write failure; returns 2 if no argument is passed. Invalid input produces no stdout. |
| `time_weekday <day>` | Prints the ISO weekday (`1`=Monday … `7`=Sunday) for the absolute day, which must be in `-719162..2932896`. Days before the epoch are handled with a normalized remainder. Returns 0 on success; returns 1 for an invalid or out-of-range day or a write failure; returns 2 if no argument is passed. Invalid input produces no stdout. |
| `time_parse_hhmm <HH:MM>` | Parses exactly two digits, a colon and two digits (`00:00`..`23:59`) and prints the seconds since midnight, in `0..86340`. It rejects `24:00`, `23:60`, `1:00`, `01:0` and `01:00:00`. Returns 0 on success; returns 1 for a malformed time or a write failure; returns 2 if no argument is passed. Invalid input produces no stdout. |
| `time_parse_date <YYYY-MM-DD>` | Parses a strict `YYYY-MM-DD` date (`0001-01-01..9999-12-31`, exactly four, two and two digits, valid proleptic Gregorian date) and prints the number of days from `1970-01-01`. Returns 0 on success; returns 1 for a malformed or invalid date or a write failure; returns 2 if no argument is passed. Invalid input produces no stdout. |
| `time_format_duration <seconds>` | Prints `[-]HH:MM:SS`. Hours are not limited to 24 and have at least two digits; zero is `00:00:00`; a negative value has a single leading `-`. The input is limited to `-2147483647..2147483647` seconds (about 68 years) so the arithmetic is safe on a 32-bit shell. Returns 0 on success; returns 1 for an invalid or out-of-range number or a write failure; returns 2 if no argument is passed. Invalid input produces no stdout. |

---

## Contract Summary

Compact per-function contract: arguments, successful `stdout`, `stderr` behaviour and return codes. Detailed semantics and limits are in the module sections above; the conventions are in [Return Code Conventions](#return-code-conventions). `silent` means no `stderr` is written; `diagnostic` means `Poshli: <function>: ...` is written on stderr for the failure cases named. Extra arguments are ignored unless stated otherwise. A "line" is one LF-terminated line; the encoding functions are the documented exceptions.

### `num.sh`

| Function | Args | stdout (success) | stderr | Status |
| :--- | :--- | :--- | :--- | :--- |
| `num_is_integer <val>` | 1 | none | silent | `0` true; `1` false/invalid/missing |
| `num_is_natural <val>` | 1 | none | silent | `0` true; `1` false/invalid/missing |
| `num_is_number <val>` | 1 | none | silent | `0` true; `1` false/invalid/missing |
| `num_is_hex <val>` | 1 | none | silent | `0` true; `1` false/invalid/missing |
| `num_is_bin <val>` | 1 | none | silent | `0` true; `1` false/invalid/missing |
| `num_is_octal <val>` | 1 | none | silent | `0` true; `1` false/invalid/missing |
| `num_is_bool <val>` | 1 | none | silent | `0` true; `1` false/invalid/missing |
| `num_to_decimal <val>` | 1 | decimal integer line | diagnostic on out-of-range/awk/write; silent on invalid input | `0` success; `1` invalid/out-of-range/tool/write; `2` missing |
| `num_randomize <limit>` | 1 | integer line in `0..limit-1` | diagnostic on out-of-range/awk failure; silent on invalid limit/write | `0` success; `1` invalid/out-of-range/tool/write; `2` missing |
| `num_scale_decimal <val> <places>` | 2 | exact canonical integer line | diagnostic on invalid/too-long/inexact/write | `0` success; `1` invalid/inexact/write; `2` missing |
| `num_in_range <val> <min> <max>` | 3 | none | silent | `0` in range; `1` otherwise/missing/invalid/tool failure |
| `num_clamp <val> <min> <max>` | 3 | canonical integer line | diagnostic on invalid/bounds/awk/write | `0` success; `1` invalid/out-of-range/tool/write; `2` missing |
| `num_muldiv <a> <b> <c> <mode>` | 4 | integer line | diagnostic on invalid/range/mode/awk/write | `0` success; `1` invalid/out-of-range/tool/write; `2` missing |

### `fs.sh`

| Function | Args | stdout (success) | stderr | Status |
| :--- | :--- | :--- | :--- | :--- |
| `fs_is_file <path>` | 1 | none | silent | `0` true; `1` false/missing |
| `fs_is_dir <path>` | 1 | none | silent | `0` true; `1` false/missing |
| `fs_is_readable <path>` | 1 | none | silent | `0` true; `1` false/missing |
| `fs_is_writable <path>` | 1 | none | silent | `0` true; `1` false/missing |
| `fs_is_exec <path>` | 1 | none | silent | `0` true; `1` false/missing |
| `fs_is_empty_file <path>` | 1 | none | silent | `0` true; `1` false/missing |
| `fs_is_nonempty_file <path>` | 1 | none | silent | `0` true; `1` false/missing |
| `fs_is_symlink <path>` | 1 | none | silent | `0` true; `1` false/missing |
| `fs_is_plain_text <path>` | 1 | none | silent for not-plain-text; diagnostic on unreadable/non-regular/validation failure | `0` plain text; `1` not/failure; `2` missing |
| `fs_is_world_writable <path>` | 1 | none | silent negative/missing/other type; diagnostic on ls/parse failure | `0` set; `1` not set/failure; `2` missing |
| `fs_is_owned_by_current_user <path>` | 1 | none | silent negative/missing/other type; diagnostic on ls/id/parse failure | `0` owned; `1` not/failure; `2` missing |
| `fs_mode_allows <path> <class> <perm>` | 3 | none | silent negative/missing/other type; diagnostic on invalid class/perm or ls/parse failure | `0` allowed; `1` not/failure; `2` missing |

### `str.sh`

| Function | Args | stdout (success) | stderr | Status |
| :--- | :--- | :--- | :--- | :--- |
| `str_empty [str]` | 0–1 | none | silent | `0` empty/missing; `1` non-empty |
| `str_trim [str]` | 0–1 | trimmed line | silent | `0` success; `1` write error |
| `str_trim_left [str]` | 0–1 | left-trimmed line | silent | `0` success; `1` write error |
| `str_trim_right [str]` | 0–1 | right-trimmed line | silent | `0` success; `1` write error |
| `str_lower [str]` | 0–1 | mapped line | diagnostic on invalid UTF-8/od/case-data failure | `0` success; `1` failure |
| `str_upper [str]` | 0–1 | mapped line | diagnostic on invalid UTF-8/od/case-data failure | `0` success; `1` failure |
| `str_starts_with <str> <prefix>` | 2 | none | silent | `0` true; `1` false/missing |
| `str_ends_with <str> <suffix>` | 2 | none | silent | `0` true; `1` false/missing |
| `str_contains <str> <substr>` | 2 | none | silent | `0` true; `1` false/missing |
| `str_len [str]` | 0–1 | integer line | diagnostic on invalid UTF-8/od/awk failure | `0` success; `1` failure |
| `str_is_valid_utf8 [str]` | 0–1 | none | silent | `0` valid (including empty/missing); `1` invalid UTF-8 or od/awk failure |
| `str_len_bytes [str]` | 0–1 | integer line | diagnostic on wc failure/malformed count | `0` success; `1` failure |
| `str_replace <search> <replace> <str>` | 3 | replaced line | silent | `0` success; `1` write error; `2` missing |
| `str_remove_prefix <str> <prefix>` | 2 | result line | silent | `0` success; `1` write error; `2` missing |
| `str_remove_suffix <str> <suffix>` | 2 | result line | silent | `0` success; `1` write error; `2` missing |
| `str_repeat <str> <count>` | 2 | repeated line | diagnostic on out-of-range/too-long count; silent on malformed count/write error | `0` success; `1` invalid/out-of-range/too-long/write; `2` missing |
| `str_join <separator> [item...]` | ≥1 | joined line | silent | `0` success; `1` write error; `2` missing separator |
| `str_quote [str]` | 0–1 | single-quoted word line | silent | `0` success; `1` write error |

### `encoding.sh`

| Function | Args | stdout (success) | stderr | Status |
| :--- | :--- | :--- | :--- | :--- |
| `encoding_base64_encode <str>` | 1 | Base64 text, no trailing LF (empty input prints nothing) | silent | `0` success; `1` failure; `2` missing |
| `encoding_base64_decode <str>` | 1 | raw decoded bytes, no added LF (empty input prints nothing) | silent | `0` success; `1` failure; `2` missing |

### `system.sh`

| Function | Args | stdout (success) | stderr | Status |
| :--- | :--- | :--- | :--- | :--- |
| `system_is_root` | none | none | silent | `0` root; `1` otherwise/id failure |
| `system_has_command <name>` | 1 | none | silent | `0` resolvable; `1` missing/empty/leading-`-`/unresolved |
| `system_tmpdir` | none | path line | diagnostic on invalid/unusable TMPDIR or write error | `0` success; `1` failure |

### `time.sh`

| Function | Args | stdout (success) | stderr | Status |
| :--- | :--- | :--- | :--- | :--- |
| `time_civil_to_day <year> <month> <day>` | 3 | integer line | silent | `0` success; `1` invalid/write error; `2` missing |
| `time_day_to_civil <day>` | 1 | `YYYY-MM-DD` line | silent | `0` success; `1` invalid/write error; `2` missing |
| `time_weekday <day>` | 1 | weekday `1..7` line | silent | `0` success; `1` invalid/write error; `2` missing |
| `time_parse_hhmm <HH:MM>` | 1 | seconds line | silent | `0` success; `1` malformed/write error; `2` missing |
| `time_parse_date <YYYY-MM-DD>` | 1 | integer line | silent | `0` success; `1` invalid/write error; `2` missing |
| `time_format_duration <seconds>` | 1 | `[-]HH:MM:SS` line | silent | `0` success; `1` invalid/write error; `2` missing |

---

## Testing

Poshli includes a self-contained automated test suite that runs under standard POSIX shells and uses only standard utilities. The suite is executed against both the sources in `src/` and the generated bundle `poshli.sh`, and can be run with `make test` and `make test-bundle`. The smoke suite (`tests/test_smoke.sh`) runs every public function under `set -eu`, covering success and controlled-error paths and checking that no internal `_poshli_*` temporaries remain.

The suite uses the POSIX utilities `awk`, `od`, `wc`, `id` and `ls` where the shell honours `PATH`; failure-injection shims under `tests/shims/` simulate tool failures to verify fail-closed behaviour. Binary data is compared through hex (`od`), not through `$(...)`.

Run the suite on every installed shell (`dash`, `busybox sh`, `bash --posix`, `ksh93`) for both sources and bundle. When more than one `awk` implementation is installed (GNU awk, `mawk`, `busybox awk`), repeat at least the tests of the `awk`-based modules with each one, against both sources and bundle.

The GitHub Actions workflow `Poshli - Portability` (`.github/workflows/portability.yml`) runs `make check-bundle`, `make test` and `make test-bundle` on push and pull request on macOS (`macos-26-intel`, GNU Make from Homebrew; `macos-latest` arm64 sufre saturación de runners y se cancela sin ejecutar), FreeBSD 14.5 in a VM (`vmactions/freebsd-vm`) and Windows with MSYS2 (`msys2/setup-msys2`). Windows with Cygwin (`egor-tensin/setup-cygwin`) runs the same checks in the separate `Poshli - Cygwin` workflow (`.github/workflows/cygwin.yml`), scheduled weekly and available on demand and for version tags; its installation takes about ten minutes, which is why it is kept out of the push/PR feedback path. macOS and FreeBSD use their native `/bin/sh` and utilities; MSYS2 and Cygwin validate the POSIX shells and Unix utilities provided by those compatibility layers, not native Windows. The macOS runner runs as a regular user (filesystem-specific `chmod` cases may be skipped); the FreeBSD VM runs as root, so the suite's documented root skips apply there.

Run `shellcheck -s sh` on the source modules and the bundle when available. Keep `# shellcheck shell=sh` in shell files without a shebang. Use only localized, justified suppressions; never use global exclusions or ranges.

The GitHub Actions workflow `Poshli - Portability` installs `checkbashisms` (from the `devscripts` package) and runs `make check-bundle`, `make api-inventory`, `make check-bashisms`, `make check-hygiene` and `tools/ci/shellcheck.sh` on `ubuntu-latest`. The source hygiene gate rejects `echo`/`eval` in production code, non-`printf` stderr writes, diagnostics without the public `Poshli: <function>:` prefix, and uncontrolled `printf` format interpolation, with a short exact list of justified internal exceptions in `tools/ci/check_source_hygiene.sh`. It also runs two separate test matrices: every shell (`dash`, `busybox sh`, `bash --posix` and `ksh93`) against both `make test` and `make test-bundle`, and every `awk` implementation (`gawk`, `mawk` and `busybox awk`) with `dash` for both `make test` and `make test-bundle` (sources and bundle). The `check-bashisms` gate fails if `checkbashisms` is missing; `tools/ci/check_bashisms.sh --optional` is the explicit local opt-out. These checks run on every push and pull request; see `.github/workflows/portability.yml` for the matrix details.

---

## Examples

Runnable POSIX shell examples live in `examples/`; run them all with `make check-examples` (also executed by the Linux CI job):

| Example | Demonstrates |
| :--- | :--- |
| `examples/validate-input.sh` | numeric and boolean validation (`num_is_integer`, `num_is_bool`, `num_in_range`) and `str_trim` |
| `examples/strings.sh` | `str_trim`, `str_trim_left`, `str_trim_right`, `str_lower`, `str_upper`, `str_replace`, `str_quote` and `str_is_valid_utf8` |
| `examples/base64-file.sh` | `encoding_base64_encode` and decoding to a file with `encoding_base64_decode` without capturing binary in a variable |
| `examples/dates.sh` | deterministic calendar helpers (`time_civil_to_day`, `time_day_to_civil`, `time_weekday`, `time_parse_hhmm`, `time_parse_date`, `time_format_duration`) |
| `examples/tmpdir.sh` | selecting a temporary base with `system_tmpdir` and creating a private working directory (`umask 077`, non-recursive `mkdir`, cleanup trap) |

---

## Unicode Support

`str_len` counts Unicode code points in valid UTF-8 independently of the locale and rejects invalid UTF-8. `str_is_valid_utf8` is the silent predicate over the same validation: it returns `0` for valid UTF-8 (including an empty or omitted argument), returns `1` for invalid UTF-8 or an `od`/`awk` failure, and prints nothing. `str_lower`/`str_upper` apply Unicode case mapping with data generated into the library itself. Valid code points without a mapping (emoji, CJK, symbols) are preserved unchanged and invalid UTF-8 is rejected with status `1`.

The case-mapping data embedded in `src/case_data.sh` and in the generated `poshli.sh` bundle is derived from the Unicode Character Database, Unicode 15.0.0, distributed under `Unicode-DFS-2016` (Unicode License Agreement - Data Files and Software, 2016). The full license text is in [LICENSES/Unicode-DFS-2016.txt](LICENSES/Unicode-DFS-2016.txt).

---

## Security Considerations

- **Trust model:** Poshli is a POSIX shell function library, not a sandbox. It executes no user-supplied command and uses no `eval`; it assumes a trusted shell, a trusted `PATH` and trusted POSIX utilities (`od`, `awk`, `wc`, `ls`, `id`, `sh`). It validates tool output where practical, but it cannot defend against a compromised utility on `PATH`.
- **Quoting:** `str_quote` quotes data as one POSIX shell word. It does not validate the data and does not make arbitrary text safe in any context other than a single shell word; never pass untrusted data through `eval`.
- **Randomness:** `num_randomize` is based on the `awk` PRNG seeded with the time of day and a child-shell PID. It is not cryptographic; do not use it for keys, tokens, nonces or other secrets. On systems that provide a cryptographic source, use it instead, for example `openssl rand -hex 16` or `od -An -N16 -tx1 /dev/urandom`, and encode the result for the intended use.
- **Plain-text check:** `fs_is_plain_text` inspects only the first 4096 bytes and is not a complete binary/malware detector. It follows symlinks and has a TOCTOU window between the regular-file test and reading the file; protect the containing directory when atomicity matters.
- **Filesystem checks:** `fs_is_world_writable` and `fs_mode_allows` follow symlinks, read mode bits only (not ACLs, mount options, immutable attributes or the sticky bit) and have TOCTOU windows. `fs_is_owned_by_current_user` follows symlinks and compares the numeric owner UID from `ls -nldL` with the effective UID from `id -u`; it does not inspect mode bits and also has a TOCTOU window.
- **Temporary directories:** `system_tmpdir` only selects and validates a base directory; it does not create a private directory or install cleanup traps. `TMPDIR` is trusted and only paths containing LF or CR are rejected, so other control characters may be present; create private directories with `umask 077`, non-recursive `mkdir` and a cleanup trap (see `examples/tmpdir.sh`).
- **Command lookup:** `system_has_command` resolves functions and aliases as reported by `command -v` and never executes the command; it is not a security whitelist or integrity check.
- **Load guards:** `_POSHLI_LOADED` and the per-module `_POSHLI_*_LOADED` variables are ordinary shell variables. Do not inherit them from an untrusted environment; source the library with a trusted environment and `PATH`.
- **Failure handling:** operational functions validate external tool output and fail closed with a diagnostic on stderr. Status `1` with empty stdout and stderr is a negative result; status `1` with a diagnostic means the operation could not be evaluated.

---

## Known Limits

- `encoding_base64_encode` cannot receive NUL (shell arguments cannot hold it); `encoding_base64_decode` can write all 256 byte values (redirect to a file for binary data).
- `str_repeat` accepts counts in `0..100000` whose argument is at most 64 characters long (including leading zeros); longer arguments are rejected with a `count too long` diagnostic. Larger results are deliberately rejected: a POSIX shell loop is not the right tool for generating large data, and the result size is still `count × length(str)`, so callers must consider memory as well as the count. Beyond those limits there is no additional cap on the product; never pass untrusted input as the first argument.
- `str_replace`, `str_join` and `str_quote` rebuild their result in a loop; in some shells the work can grow quadratically with the number of occurrences, items or embedded single quotes. Avoid passing multi-megabyte untrusted inputs to them.
- `fs_is_plain_text` has a TOCTOU window between the regular-file test and `od` reading the path; see [Security Considerations](#security-considerations).
- `system_tmpdir` only selects and validates a base directory. It does not create files or directories, does not install traps, and has a TOCTOU window between validation and use; a `TMPDIR` symlink to a directory is accepted. Secure creation and cleanup remain the caller's responsibility. `system_is_root` uses the POSIX `id` utility and returns false when it cannot query the UID.
- `num_muldiv` is exact only within its documented bounds: operands `±2147483647`, `|a*b| <= 2^52`, result `±2147483647`. Values outside are rejected with status `1`; it never overflows silently. Its result is always safe for `$(( ))` in a 32-bit shell.
- `num_scale_decimal` returns an exact string without a 32-bit result limit; a result above `2147483647` is not safe in `$(( ))` on a 32-bit shell. `places` is limited to `0..18`, so the output is at most the input plus 18 characters.
- `num_in_range` and `num_clamp` use `awk` string comparison and are exact for any length that the environment can pass as an argument, but fork one `awk` per call. The operands are passed with `awk -v`, so each argument is subject to the operating system's argument-size limit (`ARG_MAX`; typically about 128 KiB per argument on Linux). If an operand exceeds that environment limit it cannot be evaluated: `num_in_range` returns `1` silently and `num_clamp` returns `1` with a diagnostic. This is a runtime-environment limit, not a syntax limit. `num_clamp` returns one of its inputs.
- `fs_is_world_writable` checks the others-write mode bit only, through `command ls -ldL`. It does not detect ACLs, read-only mounts or immutable attributes, has a TOCTOU window, and reports an `ls` failure with a diagnostic and status `1`. `ls` is a POSIX utility; its memory safety is the tool's responsibility.
- `fs_is_owned_by_current_user` compares the numeric owner field of `ls -nldL` with the effective UID from `id -u`. It follows symlinks and returns `1` silently for a missing path, a dangling symlink or another type. ACLs, mount options and TOCTOU are out of scope; an `ls`/`id` failure is diagnosed as `1`.
- `fs_mode_allows` checks mode bits for `user`/`group`/`other` and `r`/`w`/`x`. For `x`, `x`, `s` and `t` count; `S`/`T` do not. ACLs, mounts and TOCTOU are out of scope. `fs_is_world_writable` is the `other w` case.
- The mode checks (`fs_is_world_writable` and `fs_mode_allows`) parse the first field of `ls -ldL`. POSIX warns that the `ls -l` mode field may contain implementation-defined file types and permission extensions, so decisions based on it are not portable in general. Poshli reads only the first 10 mode characters (ignoring the optional alternate-access-method flag such as `+`), accepts only the standard POSIX characters, and fails closed with a diagnostic on any unrecognised output. `fs_is_owned_by_current_user` reads the third field (the numeric owner UID) of `ls -nldL` instead of the mode field.
- `ls` and `id` remain POSIX utilities; their memory safety is the tools' responsibility. BusyBox builds that resolve them as applets may ignore the PATH shims, so those forced test branches are documented `[SKIP]` entries.

---

## License

SPDX-License-Identifier: `LGPL-3.0-only`

Poshli is free software; you can redistribute it and/or modify it under the terms of the GNU Lesser General Public License as published by the Free Software Foundation, version **3 of the License only**. See [LICENSE](LICENSE) for the full license text. LGPL-3.0-only incorporates the terms of GPL-3.0-only; see [LICENSES/GPL-3.0-only.txt](LICENSES/GPL-3.0-only.txt) for the full GPLv3 text.

The third-party notices are collected in [NOTICE](NOTICE).

### Unicode Character Database

The case-mapping data embedded in `src/case_data.sh` and in the generated `poshli.sh` bundle is derived from the Unicode Character Database, Unicode 15.0.0. It is distributed under `Unicode-DFS-2016` (Unicode License Agreement - Data Files and Software, 2016).

The full copyright and permission notice is available in [LICENSES/Unicode-DFS-2016.txt](LICENSES/Unicode-DFS-2016.txt).

### Using Poshli in other programs

Poshli is a shell function library that a script loads with the POSIX dot (`.`) command, effectively combining the caller's script with the library at runtime. The GNU LGPL permits this kind of use in proprietary as well as free programs, provided you comply with the LGPL notice and source-provision requirements for the library itself.

The LGPL's terminology ("Application", "Combined Work", "linking") was written primarily for compiled and dynamically-linked libraries. Loading a shell library with `.` / `source` is not exactly dynamic linking in the technical sense, but it is the idiomatic way to combine a shell script with a reusable library. If you distribute a program that incorporates Poshli in this way, the LGPL requires you to give recipients the means to replace Poshli with a modified version and to provide them with Poshli's source code and license text.

No additional restrictions are imposed on your own code beyond what the LGPL itself requires.
