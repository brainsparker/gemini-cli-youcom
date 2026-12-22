# You.com for Gemini CLI

A small Gemini CLI extension that adds You.com web search and page extraction through You.com's hosted MCP server. The default setup needs no API key.

## Install

```bash
gemini extensions install https://github.com/youdotcom-oss/gemini-cli-youcom
```

Restart Gemini CLI, then run `/mcp list`. You should see `you-com` with these tools:

- `you-search`: web search that returns ranked results with URLs and snippets
- `you-extract`: reads a page and returns it as markdown
- `you-discover`: finds agents, MCP servers, and skills in the You.com catalog

To try it from a local checkout instead:

```bash
gemini extensions link /path/to/gemini-cli-youcom
```

## What the extension configures

`gemini-extension.json` registers one remote MCP server:

```json
{
  "mcpServers": {
    "you-com": {
      "httpUrl": "https://api.you.com/mcp/free"
    }
  }
}
```

Gemini CLI uses `httpUrl` for Streamable HTTP servers. Newer Gemini CLI versions also accept `url` with `"type": "http"`, and `httpUrl` still works there (it logs a deprecation warning).

## Optional: use an API key

With a You.com API key, the extension can use the authenticated endpoint (`https://api.you.com/mcp`), which adds `you-balance` and the full set of `you-extract` options. Get a key at [you.com/platform/api-keys](https://you.com/platform/api-keys).

Gemini CLI gives settings in `~/.gemini/settings.json` priority over an extension's server with the same name. To switch to the keyed endpoint, add this to `~/.gemini/settings.json` and keep `YDC_API_KEY` in your shell environment:

```json
{
  "mcpServers": {
    "you-com": {
      "httpUrl": "https://api.you.com/mcp",
      "headers": {
        "Authorization": "Bearer ${YDC_API_KEY}"
      }
    }
  }
}
```

The same file is in [`examples/settings-keyed.json`](examples/settings-keyed.json). Don't commit your key.

## Validate

```bash
./scripts/validate.sh
```

This checks the manifest, runs `gemini extensions validate` when the Gemini CLI is installed, installs the extension into a throwaway home directory, and calls the free MCP endpoint to confirm `you-search`, `you-extract`, and `you-discover` are available. Set `SKIP_NETWORK=1` to skip the live calls.

## Docs

- [You.com for Gemini CLI](https://you.com/docs/agents/agent-harnesses/gemini-cli)
- [You.com MCP server](https://github.com/youdotcom-oss/mcp)

## License

MIT
