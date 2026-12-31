#!/bin/sh
# Language of apps and messages, from the next login on: language.sh de_DE. Asks for the password.
echo "$1" | grep -qxE '[a-z]{2}_[A-Z]{2}' || exit 2
grep -q "^$1.UTF-8 UTF-8" /usr/share/i18n/SUPPORTED 2>/dev/null || [ ! -e /usr/share/i18n/SUPPORTED ] || exit 2
[ "$(id -u)" = 0 ] || exec pkexec sh "$(readlink -f "$0")" "$1"
sed -i "s/^#[[:space:]]*\($1.UTF-8 UTF-8\)/\1/" /etc/locale.gen
locale -a | grep -qix "$1.utf8" || locale-gen >/dev/null || exit 1
touch /etc/locale.conf
if grep -q '^LANG=' /etc/locale.conf; then sed -i "s/^LANG=.*/LANG=$1.UTF-8/" /etc/locale.conf; else echo "LANG=$1.UTF-8" >> /etc/locale.conf; fi
