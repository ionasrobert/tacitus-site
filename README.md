# tacitus-site

The landing page for [tacitus.md](https://tacitus.md) — a static one-pager, no build step.

## Deploy

Hosted on `h2` (nginx, `/var/www/tacitus.md`, TLS via certbot):

```sh
rsync -a index.html favicon.svg h2:/var/www/tacitus.md/
```

`deploy/tacitus.md.conf` mirrors the production vhost
(`/etc/nginx/sites-enabled/tacitus.md.conf`, certbot-managed TLS blocks included).
A mirror also builds on GitHub Pages: <https://ionasrobert.github.io/tacitus-site/>.
