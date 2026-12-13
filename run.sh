#!/bin/bash
# Opens the installed LifeTime.app (from /Applications, or this folder after `bash build.sh --here`).
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -d "/Applications/LifeTime.app" ]; then open "/Applications/LifeTime.app"; else open "$DIR/LifeTime.app"; fi
