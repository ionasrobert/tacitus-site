#!/usr/bin/env bash
# Render the developer docs from the sibling tacitus-mcp-server checkout into
# static pages that share the site's "rendered Markdown note" look.
set -euo pipefail
cd "$(dirname "$0")"

SRC=../tacitus-mcp-server/docs
OUT=docs
mkdir -p "$OUT"

nav() { # nav <current-slug>
  local here=$1
  cat <<EOF
<nav class="top" aria-label="site">
  <a href="/"><span class="br">[[</span>tacitus.md<span class="br">]]</span></a>
  <a href="/docs/mcp-api.html"$( [ "$here" = mcp-api ] && echo ' class="here"' )><span class="br">[[</span>mcp-api<span class="br">]]</span></a>
  <a href="/docs/plugins.html"$( [ "$here" = plugins ] && echo ' class="here"' )><span class="br">[[</span>plugins<span class="br">]]</span></a>
  <a href="/docs/data-format.html"$( [ "$here" = data-format ] && echo ' class="here"' )><span class="br">[[</span>data-format<span class="br">]]</span></a>
  <a href="/docs/sync.html"$( [ "$here" = sync ] && echo ' class="here"' )><span class="br">[[</span>sync<span class="br">]]</span></a>
  <a href="/pricing.html"><span class="br">[[</span>pricing<span class="br">]]</span></a>
</nav>
EOF
}

page() { # page <slug> <title> <body-html-file>
  local slug=$1 title=$2 body=$3
  cat > "$OUT/$slug.html" <<EOF
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8" />
<!-- Google tag (gtag.js) -->
<script async src="https://www.googletagmanager.com/gtag/js?id=G-E9JWXEP1DN"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());

  gtag('config', 'G-E9JWXEP1DN');
</script>

<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>$title · Tacitus docs</title>
<link rel="icon" href="/favicon.svg" type="image/svg+xml" />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Young+Serif&family=Source+Serif+4:ital,opsz,wght@0,8..60,400;0,8..60,600;1,8..60,400&family=IBM+Plex+Mono:wght@400;500&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="/assets/docs.css" />
</head>
<body>
<div class="page">
$(nav "$slug")
<article class="md">
$(cat "$body")
</article>
<footer class="site">
  <span class="fence">---</span>
  <span>MIT · <a href="https://github.com/ionasrobert/tacitus-mcp-server">github.com/ionasrobert/tacitus-mcp-server</a></span>
</footer>
</div>
</body>
</html>
EOF
  echo "built $OUT/$slug.html"
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

npx -y marked --gfm < "$SRC/MCP_API.md"     > "$tmp/mcp-api.body"
npx -y marked --gfm < "$SRC/PLUGINS.md"     > "$tmp/plugins.body"
npx -y marked --gfm < "$SRC/DATA_FORMAT.md" > "$tmp/data-format.body"
npx -y marked --gfm < "$SRC/SYNC.md"        > "$tmp/sync.body"

page mcp-api     "MCP API reference"        "$tmp/mcp-api.body"
page plugins     "Plugins"                  "$tmp/plugins.body"
page data-format "Data format (.tacitus/)"  "$tmp/data-format.body"
page sync        "Sync (beta)"              "$tmp/sync.body"

# docs landing
cat > "$tmp/index.md" <<'EOF'
# Documentation

Everything an agent — or a plugin author — needs. The MCP tool contract **is**
the public API: the same surface the desktop app builds on.

## Start here

- [**MCP API reference**](/docs/mcp-api.html) — all 25 tools: transport,
  envelope, parameters, structured errors.
- [**Plugins**](/docs/plugins.html) — a plugin is just an MCP client.
  Python / TypeScript / Rust quickstarts and ground rules.
- [**Data format**](/docs/data-format.html) — the `.tacitus/` sidecar spec:
  memory, history, audit log, vectors. Plain files, no lock-in.
- [**Sync (beta)**](/docs/sync.html) — E2E-encrypted CRDT sync between your
  devices, live at `wss://sync.tacitus.md`. Free during beta.

## Elsewhere

- [GitHub](https://github.com/ionasrobert/tacitus-mcp-server) — source, issues, releases.
- [npm](https://www.npmjs.com/package/@dashiro/tacitus-mcp-server) — `npx -y @dashiro/tacitus-mcp-server ./vault`.
- [Runnable examples](https://github.com/ionasrobert/tacitus-mcp-server/tree/main/examples) — two complete zero-dependency plugins.
EOF
npx -y marked --gfm < "$tmp/index.md" > "$tmp/index.body"
page index "Documentation" "$tmp/index.body"
