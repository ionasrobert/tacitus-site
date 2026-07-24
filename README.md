# tacitus-site

The website for [tacitus.md](https://tacitus.md) — static pages, no framework.

- `index.html` — landing ("the page is a rendered Markdown note")
- `pricing.html` — tiers as a task list + waitlist form
- `build-docs.sh` — renders `../tacitus-mcp-server/docs/*.md` into `docs/` (needs the sibling checkout; uses `npx marked`)
- `deploy/tacitus.md.conf` — mirror of the production nginx vhost
- `deploy/waitlist/` — the `/api/waitlist` endpoint: stdlib-only Python + hardened systemd unit (`DynamicUser`, state in `/var/lib/tacitus-waitlist/`)

## Deploy (host: h2)

```sh
./build-docs.sh                                            # if docs changed
rsync -a index.html pricing.html favicon.svg assets docs h2:/var/www/tacitus.md/
# config/service changes additionally need:
#   scp deploy/tacitus.md.conf h2:/etc/nginx/sites-enabled/tacitus.md.conf
#   scp deploy/waitlist/* h2:/opt/tacitus-waitlist/ (+ unit to /etc/systemd/system/)
#   ssh h2 'nginx -t && systemctl reload nginx'
```

Waitlist signups: `ssh h2 'cat /var/lib/tacitus-waitlist/waitlist.jsonl'`
