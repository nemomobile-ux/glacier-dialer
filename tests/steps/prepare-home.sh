#!/bin/bash
# Makes a new home folder for the UI test: seven contacts of contacts.vcf, one with three numbers and one without a
# number, and four calls, one of them from a number that is not in the address book. The ctest environment points HOME
# and the XDG folders into the new folder.
# Usage: prepare-home.sh HOME
set -e
ring=/org/freedesktop/Telepathy/Account/ring/tel/account0
rm -rf "$1"
mkdir -p "$1"
vcardconverter "$(dirname "$0")/contacts.vcf"
# The call log icons where the package installs them, under the names the app asks the theme for
icons="$1/.local/share/icons/hicolor/scalable/status"
mkdir -p "$icons"
for icon in phone-in phone-out phone-missed; do
    cp "$(dirname "$0")/../../images/$icon.svg" "$icons/glacier-dialer-$icon.svg"
done
commhistory-tool addcall $ring +353877179542 missed
commhistory-tool addcall $ring +2547129913596 dialed
commhistory-tool addcall $ring +4477009304498 received
commhistory-tool addcall $ring +420987654321 received
