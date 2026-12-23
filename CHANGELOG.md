# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [11f77cd] - 2026-12-23 10:58:18 IST

- **Progression**: `d512b34` --> `7efd5e1` --> `11f77cd`
- **Old Commit Hash**: `d512b34`
- **New Commit Hash**: `11f77cd`
- **Timestamp (IST)**: `2026-12-23 10:58:18 IST`
- **Commit Message**: `merge: sync 25BIT015 initial commit with Festivo history`

### Progression Summary
Merged the student repository's lone "Initial commit" (4342767, README only) into the local Festivo history with --allow-unrelated-histories, so nothing was force-pushed or overwritten.
Resolved the README.md add/add conflict by keeping the full Festivo project README and adding the student identification line (Bathri Prasath TK — 25BIT015).
Repointed origin at SOCS-Elite-WR-2027/25BIT015, where the current credential has push access, and kept the old template URL as the `template` remote.
This merge makes the four local commits (d512b34, 7efd5e1, 11f77cd and this entry) pushable to origin/main.

### Keylogger Report
setup/keylogger/Windows/logs/ still holds only .gitkeep — no .log file exists, so there is no keystroke record to compare against this commit.
Root .gitignore keeps *.log out of the repository, so session logs remain local by design.
This merge was performed through the agent's shell (remote set-url, fetch, conflict resolution, git commit) rather than typed into a keylogger-tracked editor.
No keystroke comparison is possible; the absence of a log is recorded instead of a mismatch.

---

## [d512b34] - 2026-12-22 11:55:23 IST

- **Progression**: `0bc95d4` --> `d512b34`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `d512b34`
- **Timestamp (IST)**: `2026-12-22 11:55:23 IST`
- **Commit Message**: `feat(app): calendar year sync, FAB fix, local profile, countdowns`

### Progression Summary
Committed the whole Festivo Flutter app for the first time (89 files): five-tab shell, festival discovery/detail/planner/calendar screens, seed data, services, Android project and tests.
Carried the 2026-12-22 fix pass: one shared Asia/Kolkata clock, year-accurate festival labels and countdowns, calendar month arrows that stay in step across December/January, and the Add Activity button cleared of the tab bar.
Replaced "Guest Explorer" with a local editable profile (name, date of birth, gender, preferred language) stored on-device, plus 18 new tests — flutter analyze clean and 29/29 tests passing.
Release APK and AAB were rebuilt, but the 262.8 MB of apk/*.apk and *.aab binaries were deliberately left untracked to keep the repository small.

### Keylogger Report
setup/keylogger/Windows/logs/ contains only .gitkeep — no .log file exists for this session, so there is no keystroke record to compare against this commit.
Root .gitignore keeps *.log out of the repository, so session logs stay local by design rather than by omission.
The work behind this commit was driven through the agent's shell (git add/commit/push, flutter pub get, analyze, test and release builds) instead of being typed into a keylogger-tracked editor.
No keystroke mismatch can therefore be reported; this entry records the absence of a log instead.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
