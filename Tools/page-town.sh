#!/bin/zsh
# Draws the town for the website, one picture for each month by day and by night: Tools/page-town.sh <folder> [names, such as 01 01-night]
# No window opens and no settings are read. The art comes from Art/town here. NOBUILD=1 uses what was built last.
set -e
cd "${0:A:h}/.."
[[ $1 ]] || { sed -n '2,3s/^# //p' "$0"; exit 1; }
out="${1:A}"; shift
mkdir -p build/page "$out"
if [[ ! $NOBUILD ]]; then
  cp Tools/page-town.swift build/page/main.swift
  swiftc -Onone -suppress-warnings -swift-version 5 -target $(uname -m)-apple-macos14.0 $(ls Sources/*.swift | grep -v '/main.swift') build/page/main.swift -o build/page/page-town
fi
build/page/page-town "$out" "$@"
