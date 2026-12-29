#!/bin/zsh
# Runs one heavy job at a time per kind, so several people can work on a 16 GB Mac.
#   Tools/one.sh blender blender -b -P Art/make-icons.py -- wear-cape
#   Tools/one.sh swift ./test.sh
# "swift" has two places, "blender" and "windows" one each.
kind=$1; shift
dir=/private/tmp/claude-501/pip-locks; mkdir -p $dir
if [[ $kind == swift ]]; then kind=swift$((RANDOM % 2)); fi
exec /usr/bin/lockf -k -t 1500 $dir/$kind "$@"
