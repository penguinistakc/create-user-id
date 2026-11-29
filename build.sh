#!/bin/sh
# Package workflow/ into Create-User-ID.alfredworkflow (double-click to install).
set -eu
cd "$(dirname "$0")"
out="$PWD/Create-User-ID.alfredworkflow"
rm -f "$out"
(cd workflow && zip -q -X "$out" info.plist generate_id.zsh)
echo "Built $out"
