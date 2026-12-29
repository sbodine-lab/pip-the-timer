#!/bin/zsh
# Runs some parts of the checks and says whether anything of them came up on the screen: Tools/quiet.sh 50 use feel
cd "${0:A:h}/.."
secs=$1; shift
[[ build/seen -nt Tools/seen.swift ]] || swiftc Tools/seen.swift -o build/seen
build/seen $secs > build/seen.log & w=$!
for n in $@; do ( cp build/tests build/test-$n; nice ./build/test-$n $n > build/$n.log 2>&1; echo "$n: $? $(tail -1 build/$n.log)" ) & done
wait; cat build/seen.log
