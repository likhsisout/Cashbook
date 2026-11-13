# CashBook v2.0.0 (Build 98)

**Release date:** 14 November 2026
**Download:** `CashBook-v2.0.0-build98.apk`

CashBook v2.0.0 is a major milestone release delivering Google sign-in resolution, enterprise-grade AES-256-GCM backup encryption, debt-payment relational restore remapping, and bulletproof CSV import. Updating over an existing install keeps your data intact.

## Fixed

- **Google sign-in works again.** Connecting a Google account for Drive backup failed with a configuration error. If the setup is ever wrong again, the app now says so plainly.
- **Restore keeps debt payments linked.** After restoring a backup, a debt payment could point at the wrong cash entry, so editing or deleting the payment could remove an unrelated transaction.
- **CSV import works.** Every import failed with a database error. Imports also reject impossible dates such as `25/25/2026` instead of silently changing them, and no longer drop the first row of a file that has no header.
- **Deleting a month keeps debt-linked entries.** Cash entries that belong to a debt payment are no longer removed, which used to leave the debt marked as paid with no matching cash entry.
- **Recurring entries on day 29-31** now fall on the last day of shorter months instead of being skipped.
- **PDF reports and the data check** use your chosen currency instead of always showing BDT.

## Safer backups

- **Auto-backup will not replace an existing cloud backup from a new install.** Cloud backup keeps one file, and a fresh install used to overwrite it after the first edit. Auto-backup now pauses until you choose **Restore Cloud** or **Backup Now**.
- **Recurring templates are included in backups** and come back on restore.
- **Device settings stay on the device.** App lock, the connected Google account and sync state are no longer copied into backups or changed by a restore.
- **Stronger password-protected backups.** New encrypted backups use AES-256-GCM, which also detects a damaged or altered file. Encrypted backups from earlier versions still open.
- **Old export files are cleaned up** before each new export.

## Changed

- **Savings are independent of the main cash balance.** You can add to savings without the main balance limiting the amount.
- **Turning off App Lock asks for authentication.**
- **Amounts use fixed-width digits** so columns line up and totals do not shift as they change.
- **Data Health** now reports debt payments whose cash entry is missing.

## Good to know

- Encrypted backups made with this version cannot be opened by older versions of CashBook. Plain backups still can.
- A backup made before this version restores as before, but only this version saves recurring templates.
- If auto-backup shows "Paused", open **Settings → Google Cloud Sync** and choose Restore Cloud or Backup Now once.

## Quality

- 110 automated tests pass, including new tests that run restore, import and delete against a real database.
- Static analysis reports no issues.
