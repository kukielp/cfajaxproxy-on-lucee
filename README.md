# Lucee 7 + Ajax Extension starter

A tiny, self-contained repo that starts **Lucee 7** in Docker with the **Ajax
Extension** already installed, plus a working `<cfajaxproxy>` demo so you can see
it actually doing something.

## What's the Ajax Extension?

> A lightweight extension that provides built-in Ajax functionality for Lucee
> Server applications. Enables seamless asynchronous communication between
> client-side JavaScript and server-side CFML, featuring easy-to-use tags and
> functions for dynamic content loading, form submissions, and real-time data
> updates without page refreshes. Includes support for JSON serialization, error
> handling, and cross-browser compatibility.

It's what brings back `<cfajaxproxy>` (and friends) on Lucee. **Lucee does not
ship it by default** — you normally install it from the admin's extension store.
This repo installs it for you.

- **id:** `6E2CB28F-98FB-4B51-B6BE6C64ADF35473`
- **version:** `1.0.0.7`

## Requirements

- [Docker](https://docs.docker.com/get-docker/) (with Compose v2)

## Quick start

```bash
cp .env.example .env        # set an admin password
docker compose up           # first run builds the image + installs the extension
```

Then open **http://localhost:8888/** — the demo page calls a CFC method through a
`<cfajaxproxy>`-generated JavaScript class and shows the reply. If you see a
"Hello, World! — answered by Lucee 7…" line, the extension is working.

Stop it with `docker compose down`.

## How the extension gets installed (automatically)

Lucee watches a **`deploy/` folder** at startup and installs any `.lex` extension
file it finds there. This repo ships the Ajax Extension as
`extensions/ajax-extension-1.0.0.7.lex`, and the `Dockerfile` copies it into that
folder:

```dockerfile
FROM lucee/lucee:7.0
COPY extensions/ /opt/lucee/server/lucee-server/deploy/
```

So on first boot Lucee finds the `.lex`, installs it, and you're done — no admin
clicks and no network call to the extension provider (it works fully offline).

## Installing it manually instead (the admin way)

If you'd rather install it by hand — or want to add other extensions — here's the
route through the admin:

1. Start Lucee: `docker compose up`.
2. Open the **Server admin**: <http://localhost:8888/lucee/admin/server.cfm> and
   log in with the password from your `.env` (`LUCEE_ADMIN_PASSWORD`).
   - Lucee 7 won't let you set the *first* password in the browser, which is why
     it's provided via the environment variable.
3. In the left menu go to **Extension → Applications** (the extension store).
4. Find **Ajax Extension** in the list and click **install**. Lucee downloads the
   `.lex` from its provider and installs it.
5. Restart isn't required — `<cfajaxproxy>` is available right away.

To grab the `.lex` for offline/repeatable installs (what this repo does), an
installed extension lives at:

```
/opt/lucee/server/lucee-server/context/extensions/available/6E2CB28F-98FB-4B51-B6BE6C64ADF35473-1.0.0.7.lex
```

Copy it out with `docker compose cp lucee:<that-path> ./extensions/`.

## Lucee admin

- **Server admin:** <http://localhost:8888/lucee/admin/server.cfm>
- **Web admin:** <http://localhost:8888/lucee/admin/web.cfm>
- Password: whatever you set as `LUCEE_ADMIN_PASSWORD` in `.env`.

## The demo

`www/index.cfm` generates a JS proxy for `www/Greeter.cfc`:

```html
<cfajaxproxy cfc="Greeter" jsclassname="GreeterProxy">
...
var proxy = new GreeterProxy();
proxy.setCallbackHandler(r => out.textContent = r);   // async result
proxy.hello("World");                                  // calls Greeter.cfc::hello
```

```cfc
// Greeter.cfc
component {
    remote string function hello( required string name ) returnformat="plain" {
        return "Hello, " & arguments.name & "! — answered by Lucee " & server.lucee.version;
    }
}
```

## Project layout

```
.
├── compose.yaml                         # starts Lucee 7 on :8888
├── Dockerfile                           # bakes the .lex into Lucee's deploy folder
├── .env.example                         # copy to .env, set admin password
├── extensions/
│   └── ajax-extension-1.0.0.7.lex       # the Ajax Extension, auto-installed on boot
└── www/
    ├── index.cfm                        # cfajaxproxy demo page
    └── Greeter.cfc                       # remote CFC the proxy calls
```

## Gotchas worth knowing

- **`bind` isn't supported.** The Ajax Extension's `<cfajaxproxy bind="...">`
  attribute is documented as not supported on Lucee. Method proxies work; the
  auto data-binding form does not.
- **CFC path resolution.** `cfc="Greeter"` resolves from the web root, so a CFC in
  a subfolder needs the dotted path, e.g. `cfc="api.Greeter"` → `/api/Greeter.cfc`.
- **`serializeJSON` upper-cases struct keys** on Lucee by default, so JSON returned
  to the browser may have `MESSAGE` rather than `message`.
