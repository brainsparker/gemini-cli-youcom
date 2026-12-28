# You.com for Gemini CLI

A small Gemini CLI extension that adds You.com web search and page extraction through You.com's hosted MCP server. It also ships the guidance Gemini needs to use those tools well: a short context file, two agent skills, and three `/you` commands. The default setup needs no API key.

## Install

```bash
gemini extensions install https://github.com/brainsparker/gemini-cli-youcom
```

Restart Gemini CLI, then run `/mcp list`. You should see `you-com` with these tools:

- `you-search`: web search that returns ranked results with URLs and snippets
- `you-extract`: reads a page and returns it as markdown
- `you-discover`: finds agents, MCP servers, and skills in the You.com catalog

To try it from a local checkout instead:

```bash
gemini extensions link /path/to/gemini-cli-youcom
```

## Commands

| Command | What it does |
| --- | --- |
| `/you:search <request>` | Searches the web and answers with cited sources. |
| `/you:read <url> [question]` | Reads one page and summarizes it, or answers your question from it. |
| `/you:research <topic>` | Runs two or three searches, reads the best pages in full, and writes a short cited brief. |

```text
/you:search what changed in the latest Gemini CLI release
/you:read https://geminicli.com/docs/extensions/reference/ how do extension settings work?
/you:research MCP elicitation support across coding agents
```

The commands only write a prompt. They run no shell commands, and each one names the You.com tool to call, so you see the usual tool confirmation before anything goes out.

## Search guidance

You don't have to use the commands. The extension also loads guidance so that plain requests ("check the current docs for this", "is this still true?") reach You.com:

- **`GEMINI.md`** is loaded into every session. It is about 1,000 characters: when to search, what each tool is for, to cite sources, and to stop when the free limit is reached.
- **`you-web-search`** is an agent skill Gemini activates when a task needs live web data. It covers how to write a query, the `site:`, `lang:` and `loc:` filters, `freshness`, and keeping `count` low. The default of 30 results is over 40,000 characters of text.
- **`you-read-page`** is an agent skill for reading a known URL with `you-extract`.

Run `/skills list` to see both skills. To turn one off, run `gemini skills disable you-web-search`. Gemini CLI still has its built-in `google_web_search` and `web_fetch` tools. Those return a generated summary, while `you-search` returns the ranked results and `you-extract` returns the page itself as markdown.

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

This checks the manifest, the context file, the skill frontmatter and the command files. When the Gemini CLI is installed it also runs `gemini extensions validate`, installs the extension into a throwaway home directory, and confirms `gemini skills list` shows both skills. Last, it calls the free MCP endpoint to confirm `you-search`, `you-extract`, and `you-discover` are available and that a search and a page read both work. Set `SKIP_NETWORK=1` to skip the live calls.

## Docs

- [You.com for Gemini CLI](https://you.com/docs/agents/agent-harnesses/gemini-cli)
- [You.com MCP server](https://github.com/youdotcom-oss/mcp)

## License

MIT
