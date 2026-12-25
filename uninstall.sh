#!/bin/sh
set -eu
d=$HOME/.pistar-motd
p=$HOME/.profile
[ -f "$d/profile.installed" ] || exit 1
b=$(mktemp -d "$HOME/.pistar-backup.XXXXXX")
cp -p "$p" "$b/profile"
if cmp -s "$p" "$d/profile.installed"; then
 if [ -f "$d/profile.before" ]; then cp -p "$d/profile.before" "$p"; else rm "$p"; fi
else
 sed '/^# BEGIN pistar-motd$/,/^# END pistar-motd$/d' "$p" >"$b/edited"
 cat "$b/edited" >"$p"
fi
if [ -f "$d/created-hush" ] && [ -f "$HOME/.hushlogin" ] && [ ! -s "$HOME/.hushlogin" ]; then
 mv "$HOME/.hushlogin" "$b/hushlogin"
fi
mv "$d" "$b/files"
echo "Restored login. Backup in $b"
