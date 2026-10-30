#!/bin/bash
# 构建引擎 JS bundle → PurpleStar/Resources/ziwei-engine.js
# 用法: bash build.sh（先 npm install）
set -euo pipefail
cd "$(dirname "$0")"

npx esbuild src/entry.ts \
  --bundle \
  --format=iife \
  --target=es2020 \
  --minify \
  --alias:server-only=./src/server-only-stub.js \
  --outfile=../PurpleStar/Resources/ziwei-engine.js

echo "built: ../PurpleStar/Resources/ziwei-engine.js"
