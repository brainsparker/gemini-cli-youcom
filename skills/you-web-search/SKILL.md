---
name: you-web-search
description: "Search the live web with You.com. Use for current documentation, changelogs, release notes, issues, prices, news, fact-checking, or any question whose answer may have changed since your training data."
---

# Web search (You.com)

Use the available tool whose name ends with `you-search`. Gemini CLI adds a server prefix, so it usually appears as `mcp_you-com_you-search`. It returns ranked results with a title, URL, description and query-relevant snippets for each page.

## When to use

- Documentation, upgrade guides, changelogs and issues for the libraries and APIs in the project
- Current events, releases, prices and anything with a date attached
- Checking a claim before you state it as fact
- Any question whose answer may have changed since your training data

Use the `you-read-page` skill instead when you already have the URL.

## Parameters

- `query` (required). One intent per search, written as a short natural phrase: "tariff exemptions for semiconductor imports 2026". Not a full question and not a pile of synonyms. The limit is 50 words or 400 characters.
- `freshness`. Set it when recency matters: `day`, `week`, `month`, `year`, or a date range written as `YYYY-MM-DDtoYYYY-MM-DD`. Leave it out for evergreen facts.
- `count`. Results per section, 1 to 100. The default is 30, which is a lot of text. Ask for 5 to 10 unless the task needs a wide sweep.

Filters go inside the query: `site:cdc.gov` for one site, `lang:fr` for a language, `loc:DE` for a country.

Example:

```json
{
  "query": "Gemini CLI extension agent skills site:geminicli.com",
  "freshness": "month",
  "count": 5
}
```

## Writing good searches

- For a question with several parts, run one search per part and merge the results.
- For relative dates such as "last week", work out the exact dates first and pass them as a `freshness` range.
- If the first results miss, change the wording or add a `site:` filter. Do not repeat the same query.

## Reading the results

Snippets are excerpts chosen for the query. They are enough to pick the right pages, not to quote from. Before you answer from a result, read the page with the tool whose name ends with `you-extract`. Two or three well-chosen pages are usually enough.

## Answer format

1. Lead with the direct answer.
2. Support it with specific facts, numbers and dates.
3. Cite the source URL for every fact.
4. Cite only URLs that appear in the results.

## Free limits

The extension connects without an API key, which allows about 100 queries per day. If a call returns a rate-limit error or a result saying the free limit is reached, treat it as a limit, not as source content. Tell the user that a You.com API key raises the limit and that the extension README shows how to add one in `~/.gemini/settings.json`. Never ask the user to paste a key into chat.

## If the tool is missing

Check for a prefixed name before you decide the tool is missing. If no tool ending in `you-search` is in your tool list, say that the You.com MCP server is not connected. Ask the user to run `/mcp list`, and `gemini extensions enable youcom` if the extension is disabled. Do not answer from memory as if you had searched.
