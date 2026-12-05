# CashBook v2.1.0 (Build 100)

**Release date:** 6 December 2026
**Download:** `CashBook-v2.1.0-build100.apk`

CashBook v2.1.0 introduces a refreshed atmospheric UI/UX—featuring selectable gradient backgrounds, a floating pill navigation dock, smooth horizontal tab swiping, scalloped icon badges, a redesigned Appearance experience, and a Clear All action on the Debt screen. Updating over an existing install keeps your data and Google Sign-In intact.

## What's New in v2.1.0

### UI/UX Redesign
- **Atmospheric Gradient Backgrounds:** Choose between **Plain**, **Mist** (default), **Sky Mist**, **Lavender**, and **Ocean Dusk** with dedicated light and dark gradients and automatic status-bar contrast.
- **Floating Pill Dock & Smooth Tab Swiping:** Replaced the edge-to-edge bottom bar with a floating rounded capsule dock and added smooth horizontal swiping between **Home**, **Transactions**, **Reports**, and **Settings** with preserved scroll positions.
- **Animated `+ Add` Pill:** Replaced the round Home FAB with an extended `+ Add` pill above the dock that smoothly fades/scales when switching tabs and keeps list items clear when scrolled.
- **Scalloped Badges & `View all ›` Headers:** Updated icons across Home, Transactions, Quick Add, and Settings with 8-lobe scalloped badges, equal-height Savings/Debt cards, and pill-style `View all ›` section headers.
- **Redesigned Appearance (`Settings → Appearance`):** Added 3-way Theme Mode pills (**System**, **Light**, **Dark**), **Dynamic Color** toggle, **9** theme color swatches, and horizontal background gradient preview cards.
- **Settings Shortcut Tiles:** Added gradient quick-access tiles at the top of Settings for **Savings**, **Debts**, and **Recurring**.

### Improvements & Fixes
- **Clear All Debts:** Added a **Clear all debts** action on the Debt screen (`AppBar`) with confirmation to atomically remove all debts, payment histories, and due-date extensions while keeping existing main cash and savings entries intact.
- **Clearer `+` Buttons & Scrolling Subtitles:** Switched the top-right `+` buttons on **Transactions** and **Debt** to high-contrast tonal circles and made header subtitles scroll horizontally instead of cropping with `...`.

## Quality & Verification
- **116 automated tests pass** across all 7 pre-flight audit gates (`flutter analyze --no-fatal-infos` clean).
- Signed locally with the permanent release keystore (`SHA-1: 01:D1:FE:DE:79:81:2C:DA:86:24:16:40:77:41:FD:9C:8F:D3:7E:A8`).
