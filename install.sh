#!/bin/sh
set -eu
umask 077
cd "$(dirname "$0")"
test -s station.conf
d=$HOME/.pistar-motd
p=$HOME/.profile
h=$HOME/.hushlogin
for f in "$d" "$p" "$h"; do [ ! -L "$f" ] || exit 1; done
[ ! -e "$d" ] || { echo "Uninstall first"; exit 1; }
mkdir "$d"
if [ -e "$p" ]; then cp -p "$p" "$d/profile.before"; fi
cp welcome screen.awk station.conf uninstall.sh "$d/"
if [ ! -e "$h" ]; then touch "$d/created-hush" "$h"; fi
cat >>"$p" <<'HOOK'

# BEGIN pistar-motd
case $- in
  *i*) if [ -t 0 ] && [ -t 1 ] && [ -n "${SSH_TTY:-}${SSH_CONNECTION:-}${SSH_CLIENT:-}" ]; then
    /bin/sh "$HOME/.pistar-motd/welcome" 2>/dev/null || :
  fi ;;
esac
# END pistar-motd
HOOK
cp -p "$p" "$d/profile.installed"
