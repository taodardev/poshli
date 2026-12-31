# Security Policy

## Supported Versions

Only the latest release line receives security fixes.

| Version | Supported          |
| ------- | ------------------ |
| 0.2.x   | :white_check_mark: |
| < 0.2.0 | :x:                |

## Reporting a Vulnerability

Please do not open a public issue.

Report it privately through GitHub:
https://github.com/taodardev/poshli/security/advisories/new

If you cannot use GitHub, email security@taodar.com

Include the affected version, the shell, awk implementation and
operating system, and steps to reproduce.

## Scope

Poshli is a POSIX shell function library. It executes no user-supplied
commands and performs no network I/O. The relevant attack surface is input
validation and the external POSIX utilities it invokes (`od`, `awk`, `wc`,
`ls`, `id`, `sh`). Reports about those utilities themselves are out of scope.
