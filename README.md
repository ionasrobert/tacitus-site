# tacitus-site (retired)

**Do not deploy from this repo.** It holds the July 2026 version of
[tacitus.md](https://tacitus.md); uploading it would overwrite the current site.

The site now lives in
[tacitus-mcp-server](https://github.com/ionasrobert/tacitus-mcp-server):

- `site/` — the pages
- `scripts/build-site.mjs` — builds docs, guides and the sitemap
- `scripts/deploy-site.sh` — previews and deploys
- `deploy/tacitus.md.conf` — nginx vhosts

One piece exists only here: `deploy/waitlist/`, the source of the old
`/api/waitlist` endpoint. The current site no longer uses it, but it was still
running in production on 2026-12-26. Signups are in
`/var/lib/tacitus-waitlist/waitlist.jsonl` on the server; export what is needed
before stopping the service.
