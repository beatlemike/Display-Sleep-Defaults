<img src="Display%20Sleep%20Defaults%20Icon.png" alt="Display Sleep Defaults" width="128">

# Display Sleep Defaults
![platform][platform-Jamf-shield] ![language][language-zshell-shield]

**macOS** script for use in **Jamf** that sets the display sleep timer for battery and AC power via Jamf parameters.

---

## Overview

| Script | AC Display Sleep | Battery Display Sleep | Jamf Parameters | Portable Detection | Log File |
|--------|------------------|-----------------------|-----------------|--------------------|----------|
| [Display Sleep Defaults.zsh](Display%20Sleep%20Defaults.zsh) | ✅ | ✅ | ✅ | ✅ | ✅ |

---

## Table of Contents

- [What It Does](#what-it-does)
- [Where It Looks](#where-it-looks)
- [How It Works](#how-it-works)
- [Usage](#usage)
- [Notes for Developers](#notes-for-developers)

---

## What It Does

- Sets the AC display sleep timer on all managed Mac computers
- Detects whether the Mac computer is a portable or desktop
- Sets the battery display sleep timer on portables only
- Logs all actions to a log file

---

## Where It Looks

**Power management:**
```
/usr/bin/pmset
```

**System-level paths:**
- `/usr/sbin/system_profiler` — used to detect portable vs desktop

**Log file:**
```
/Library/Logs/ORG/ORG Display Sleep Defaults <date>.log
```

---

## How It Works

1. **Set AC display sleep**
   - Runs `pmset -c displaysleep` with the value from Parameter 5
   - Applies to all Mac computers regardless of form factor

2. **Detect portable vs desktop**
   - Queries `system_profiler SPPowerDataType` for battery information
   - Mac computers with a battery are treated as portables

3. **Set battery display sleep**
   - Runs `pmset -b displaysleep` with the value from Parameter 4
   - Skipped on desktop Mac computers

4. **Log and exit**
   - All actions logged to `/Library/Logs/ORG`
   - Exits 0 on success

---

## Usage

Intended to be deployed as a Jamf policy:

- Must be run as root
- Recurring check-in or enrollment trigger recommended
- No logged-in user required

**Parameters:**

| Parameter | Variable | Description | Default |
|-----------|----------|-------------|---------|
| Parameter 4 | `battery_sleep` | Battery display sleep time in minutes | `15` |
| Parameter 5 | `ac_sleep` | AC display sleep time in minutes | `15` |

---

## Notes for Developers

- A value of `0` passed via parameter will set display sleep to **Never** — validate input in Jamf before deploying
- Changes made by this script can be overridden by an admin using `sudo pmset` — this is intentional
- If a configuration profile enforcing display sleep is also deployed, the profile will take precedence over this script
- Desktop Mac computers will only receive the AC sleep value; the battery parameter is silently skipped

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green