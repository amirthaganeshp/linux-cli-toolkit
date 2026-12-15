# 01 · Filesystem Backups, Permissions & `find -print0` Audits

Safe filesystem administration: `chmod` octal math, `tar` retention backups without partial failures, and `find -print0` handling filenames with spaces cleanly.

## Guides & Scripts
- **[01_permissions_backups_and_find.md](01_permissions_backups_and_find.md)** — Visual `rwx` bit table, why `find -print0 | xargs -0` prevents space bugs, and `tar` retention rotation.
- Scripts: [safe_backup.sh](safe_backup.sh) · [audit_perms.sh](audit_perms.sh)
