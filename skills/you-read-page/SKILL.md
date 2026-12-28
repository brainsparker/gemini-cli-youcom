---
name: you-read-page
description: "Read a web page as clean markdown with You.com. Use when the user shares a link, asks what a page says, or when a search snippet is not enough to answer from."
---

# Read a web page (You.com)

Use the available tool whose name ends with `you-extract`. Gemini CLI adds a server prefix, so it usually appears as `mcp_you-com_you-extract`. It returns the page title and the page content as markdown.

## When to use

- The user shares a URL or asks what a page says
- Reading documentation, a changelog, an issue or a blog post
- Following up on a search result before you quote or rely on it

Use the `you-web-search` skill instead when you need to find pages first.

## Parameters

- `url` (required). One public HTTP or HTTPS URL per call.

Example:

```json
{
  "url": "https://geminicli.com/docs/extensions/reference/"
}
```

On the default keyless connection `url` is the only parameter, and PDFs are not supported. To read several pages, make one call per page. With a You.com API key the same tool accepts more options. Follow the schema of the connected tool.

## Answer format

1. Present the key information from the page.
2. If the user asked a question, answer it from the page content.
3. Include the source URL.
4. If the page came back empty or is a PDF on the keyless connection, say so. Do not fill the gap from memory.

## Free limits

The extension connects without an API key, which allows about 100 queries per day. If a call returns a rate-limit error or a result saying the free limit is reached, treat it as a limit, not as page content. Tell the user that a You.com API key raises the limit and that the extension README shows how to add one in `~/.gemini/settings.json`. Never ask the user to paste a key into chat.

## If the tool is missing

Check for a prefixed name before you decide the tool is missing. If no tool ending in `you-extract` is in your tool list, say that the You.com MCP server is not connected. Ask the user to run `/mcp list`, and `gemini extensions enable youcom` if the extension is disabled.
