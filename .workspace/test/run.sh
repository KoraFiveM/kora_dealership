#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root"
"${LUA:-lua}" .workspace/test/catalog.lua
"${LUA:-lua}" .workspace/test/purchased_event.lua
"${LUA:-lua}" .workspace/test/schema.lua
"${LUA:-lua}" .workspace/test/showroom.lua
"${LUA:-lua}" .workspace/test/test_drive.lua
"${LUA:-lua}" .workspace/test/no_raw_print.lua
