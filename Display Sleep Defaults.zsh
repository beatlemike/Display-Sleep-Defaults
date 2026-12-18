#!/bin/zsh --no-rcs

####################################################################################################
#
# ORG Display Sleep Defaults
#
####################################################################################################
#
# Description
#
#   Script to set displaysleep for battery and AC power via Jamf parameters.
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Global Variables
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Jamf Parameters
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

battery_sleep="${4:-15}"        # Parameter 4: Battery display sleep time in minutes (default: 15)
ac_sleep="${5:-15}"             # Parameter 5: AC display sleep time in minutes (default: 15)

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

log_dir="/Library/Logs/ORG"
log_name="ORG Display Sleep Defaults $(/bin/date "+%Y-%m-%d %H.%M.%S").log"
logfile="$log_dir/$log_name"

####################################################################################################
#
# Functions
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Logs a message to terminal and log file
logMe() {
    local msg="$1"
    local notimestamp="$2"

    if [[ -z "$msg" || -n "$notimestamp" ]]; then
        echo "$msg"
        [[ -n "$logfile" ]] && echo "$msg" >> "$logfile"
        return
    fi

    local ts
    ts=$(date "+%b %e %T")

    echo "$ts $msg"
    [[ -n "$logfile" ]] && echo "$ts $msg" >> "$logfile"
}

# Logs a success message
logSuccess() {
    logMe "✅ $1"
}

# Logs a warning message
logWarn() {
    logMe "⚠️  $1"
}

# Logs an error message
logError() {
    logMe "❌ $1"
}

# Logs the closing banner and exits with the given code
exitScript() {
    logMe ""
    logMe "================================================================" "banner"
    if [[ "$1" -eq 0 ]]; then
        logMe " ✅ ORG Display Sleep Defaults Complete" "banner"
    else
        logMe " ❌ ORG Display Sleep Defaults Failed ($1)" "banner"
    fi
    logMe "================================================================" "banner"

    exit "$1"
}

####################################################################################################
#
# Main
#
####################################################################################################

/bin/mkdir -p "$log_dir"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Begin log
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "================================================================" "banner"
logMe " ORG Display Sleep Defaults" "banner"
logMe "================================================================" "banner"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Set AC display sleep
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Set AC display sleep on all Macs
logMe "Setting AC display sleep to ${ac_sleep} minutes..."
pmset -c displaysleep "$ac_sleep"
logSuccess "AC display sleep set to ${ac_sleep} minutes."
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Set battery display sleep
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Detect portable vs desktop; battery sleep only applies to laptops
if system_profiler SPPowerDataType 2>/dev/null | grep -q "Battery Information"; then
    logMe "Portable detected. Setting battery display sleep to ${battery_sleep} minutes..."
    pmset -b displaysleep "$battery_sleep"
    logSuccess "Battery display sleep set to ${battery_sleep} minutes."
else
    logWarn "Desktop detected. Skipping battery display sleep."
fi

####################################################################################################
#
# Exit
#
####################################################################################################

exitScript 0