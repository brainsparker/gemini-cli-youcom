#!/usr/bin/env bash
# Validates the You.com Gemini CLI extension.
# Usage: ./scripts/validate.sh   (SKIP_NETWORK=1 skips live MCP calls)
set -euo pipefail
cd "$(dirname "$0")/.."

fail() { echo "FAIL: $*" >&2; exit 1; }
ok() { echo "ok: $*"; }

# 1. Manifest checks
node -e '
const fs = require("fs");
const m = JSON.parse(fs.readFileSync("gemini-extension.json", "utf8"));
const assert = (c, msg) => { if (!c) { console.error("FAIL: " + msg); process.exit(1); } };
assert(/^[a-z0-9-]+$/.test(m.name), "name must be lowercase letters, digits, dashes");
assert(/^\d+\.\d+\.\d+$/.test(m.version), "version must be semver");
assert(typeof m.description === "string" && m.description.length > 0, "description missing");
const s = m.mcpServers && m.mcpServers["you-com"];
assert(s, "mcpServers.you-com missing");
assert(s.httpUrl === "https://api.you.com/mcp/free", "you-com must point at https://api.you.com/mcp/free");
assert(!s.headers, "default manifest must not carry auth headers");
assert(!m.settings, "default manifest must not prompt for settings");
console.log("ok: gemini-extension.json is valid and keyless");
'
node -e 'JSON.parse(require("fs").readFileSync("examples/settings-keyed.json","utf8")); console.log("ok: examples/settings-keyed.json parses")'

# 2. No secrets committed
if grep -rEq 'ydc-[A-Za-z0-9_-]{10,}|Bearer [A-Za-z0-9_-]{16,}' --exclude-dir=node_modules --exclude-dir=.git . ; then
  fail "possible API key found in repo files"
fi
ok "no API keys in repo files"

# 3. Official validator, if the Gemini CLI is available
GEMINI_BIN="${GEMINI_BIN:-}"
if [ -z "$GEMINI_BIN" ]; then
  if command -v gemini >/dev/null 2>&1; then GEMINI_BIN="$(command -v gemini)"
  elif [ -x ../.tools/node_modules/.bin/gemini ]; then GEMINI_BIN="$(cd .. && pwd)/.tools/node_modules/.bin/gemini"
  fi
fi
if [ -n "$GEMINI_BIN" ]; then
  echo "using gemini $("$GEMINI_BIN" --version)"
  "$GEMINI_BIN" extensions validate . || fail "gemini extensions validate"
  ok "gemini extensions validate"

  TMP_HOME="$(mktemp -d)"
  trap 'rm -rf "$TMP_HOME"' EXIT
  HOME="$TMP_HOME" GEMINI_CLI_TRUST_WORKSPACE=true "$GEMINI_BIN" extensions install "$PWD" --consent >/dev/null 2>&1 || fail "local install into temp HOME"
  test -f "$TMP_HOME/.gemini/extensions/youcom/gemini-extension.json" || fail "extension not installed as ~/.gemini/extensions/youcom"
  ok "installs locally as ~/.gemini/extensions/youcom"
  HOME="$TMP_HOME" GEMINI_CLI_TRUST_WORKSPACE=true "$GEMINI_BIN" mcp list 2>&1 | sed 's/^/    /' || true
else
  echo "skip: gemini CLI not found, set GEMINI_BIN to run the official validator"
fi

# 4. Live MCP checks
if [ "${SKIP_NETWORK:-0}" = "1" ]; then
  echo "skip: live MCP checks (SKIP_NETWORK=1)"
  exit 0
fi

mcp_call() { # url body [auth header]
  if [ -n "${3:-}" ]; then
    curl -sS -m 30 -X POST "$1" -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' -H "$3" -d "$2"
  else
    curl -sS -m 30 -X POST "$1" -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' -d "$2"
  fi
}
tool_names() {
  node -e '
let t = ""; process.stdin.on("data", d => t += d).on("end", () => {
  const line = t.split("\n").find(l => l.startsWith("data:"));
  const j = JSON.parse(line ? line.slice(5) : t);
  console.log((j.result && j.result.tools || []).map(x => x.name).sort().join(","));
});'
}

TOOLS="$(mcp_call https://api.you.com/mcp/free '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' | tool_names)"
echo "    free tools: $TOOLS"
for t in you-search you-extract you-discover; do
  case ",$TOOLS," in *",$t,"*) ;; *) fail "free endpoint missing $t";; esac
done
ok "free endpoint lists you-search, you-extract, you-discover"

SEARCH="$(mcp_call https://api.you.com/mcp/free '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"you-search","arguments":{"query":"Gemini CLI extensions"}}}')"
node -e '
let t = ""; process.stdin.on("data", d => t += d).on("end", () => {
  const line = t.split("\n").find(l => l.startsWith("data:"));
  const j = JSON.parse(line ? line.slice(5) : t);
  if (j.error || !j.result || j.result.isError) { console.error("FAIL: you-search call failed"); process.exit(1); }
  const text = (j.result.content || []).map(c => c.text || "").join("");
  if (!/https?:\/\//.test(text)) { console.error("FAIL: you-search returned no URLs"); process.exit(1); }
  console.log("ok: you-search returned results with URLs (" + text.length + " chars)");
});' <<<"$SEARCH"

if [ -n "${YDC_API_KEY:-}" ]; then
  KTOOLS="$(mcp_call https://api.you.com/mcp '{"jsonrpc":"2.0","id":3,"method":"tools/list","params":{}}' "Authorization: Bearer $YDC_API_KEY" | tool_names)"
  echo "    keyed tools: $KTOOLS"
  case ",$KTOOLS," in *",you-search,"*) ok "keyed endpoint accepts Authorization: Bearer";; *) fail "keyed endpoint did not list you-search";; esac
else
  echo "skip: keyed endpoint check (YDC_API_KEY not set)"
fi
