# vim: expandtab:shiftwidth=4:ft=sieve

#
#
# ~chewygumxx/email-sieve.git
# ::: :/ephemeral.pm.sieve
#
#

#
# Proton Mail sieve filter for automatic label and decay of received email
# https://proton.me/support/sieve-advanced-custom-filters
#
# NON-PORTABLE:	
# - Requires proprietary Proton Mail extension "vnd.proton.expire"
#
# Configuration :
# - Labels and Folders
#
# The following variables must be set to an existing folder or label.
# They can also be set to "Inbox"
#


require ["vnd.proton.expire", "fileinto", "variables", "regex"];

set "conf_fileinto_1hour"  "Ephemeral: 1 hr";
set "conf_fileinto_1day"   "Ephemeral: 1 day";
set "conf_fileinto_1week"  "Ephemeral: 1 week";
set "conf_fileinto_1month" "Ephemeral: 1 mon";

# ----------
# Functions
# ----------

# Delete after 1 hour
if header :contains "subject" [
    "security code",
    "single-use code",
    "verification code",
    "authentication code",
    "login code",
    "sign in to",
    "sign-in code",
    "one-time code",
    "secure link to log in",

    "verify email",
    "confirm your",
    "verify it's you",
    "verify your email",
    "email verification",
    "verify your new email",

    "__dummy_array_end"
] {
    expire   "hour" "1";
    fileinto "${conf_fileinto_1hour}";
}

# Delete after 1 day
if header :contains "subject" [
    "privacy policy",
    "user agreement",

    "mentioned you in",
    "you received a new message",

    "coinspot deposit confirmed",
    "coinspot confirm withdrawal",

    "__dummy_array_end"
] {
    expire   "day" "1";
    fileinto "${conf_fileinto_1day}";
}

# Delete after 1 week
if header :contains "subject" [
    "account registration",
    "registration is completed",
    "completed your registration",

    "email changed",
    "password reset",
    "reset password",
    "email address changed",
    "password successfully changed",

    "new login",
    "new log in",
    "new sign-in",
    "security alert for",
    "new device logged in",
    "login from new location",
    "new device is using your account",

    "sent you a message",

    "__dummy_array_end"
] {
    expire   "day" "7";
    fileinto "${conf_fileinto_1week}";
}

# Delete after 1 month
if header :contains "subject" [
    "__template_item",

    "__dummy_array_end"
] {
    expire   "day" "30";
    fileinto "${conf_fileinto_1month}";
}

# Archive npm publish receipts unread for 30 days.
# Omit the Archive action if conf_fileinto_1month names a folder.
if allof (
    address :is "from" "support@npmjs.com",
    header :regex "subject"
        "^Successfully published @chewygumxx/[a-z0-9._-]+@[0-9]+[.][0-9]+[.][0-9]+(-[a-z0-9.-]+)?([+][a-z0-9.-]+)?$"
) {
    expire   "day" "30";
    fileinto "${conf_fileinto_1month}";
    fileinto "Archive";
}
