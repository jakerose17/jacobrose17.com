#!/usr/bin/env bash
# Collects the site's files into a new folder (_site, or the one given). No build step: every tracked file is published
# except the ones listed here. The folder must not exist yet.
set -euo pipefail
cd "$(dirname "$0")/.."
out="${1:-_site}"
mkdir "$out"
git ls-files -z \
  | python3 -c '
import re, sys
skip = re.compile(rb"(^|/)(\.DS_Store|\.gitignore|\.nojekyll)$|^(\.github|scripts|node_modules)/|^(CNAME|wrangler\.toml|README\.md|CLAUDE\.md)$|^[^/]*\.py$")
sys.stdout.buffer.write(b"".join(f + b"\0" for f in sys.stdin.buffer.read().split(b"\0") if f and not skip.search(f)))' \
  | tar --null -T - -cf - | tar -xf - -C "$out"
echo "$out: $(find "$out" -type f | wc -l | tr -d ' ') files"
