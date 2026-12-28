# You.com web search

The libraries, APIs and facts a task depends on change after your training data ends. When a task needs information from outside this repository, use the You.com tools instead of answering from memory.

- `you-search` finds pages. It returns ranked results with URLs and snippets. Snippets are short excerpts, not page content.
- `you-extract` reads one public URL and returns the page as markdown. Use it on a link the user shares, and on the best search results before you rely on them.
- `you-discover` finds agents, MCP servers and skills. It only searches. It never installs or connects anything.

Gemini CLI prefixes MCP tool names with the server name (for example `mcp_you-com_you-search`). Use the available tool whose name ends with `you-search`, `you-extract` or `you-discover`.

Cite the URL of every source you use, and cite only URLs that a tool returned.

The default connection is keyless and limited to about 100 queries per day. If a call reports that the limit is reached, say so and stop. Do not retry in a loop.
