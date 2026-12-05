# 🔗 MinLink

MinLink is a lightweight, self-hosted link page. Configure your links, appearance, and social-preview metadata with environment variables and run it in a container.

## 👇 What is MinLink?

MinLink serves a simple page of links and optional social icons or copyright text. Link titles also create short paths on your own domain: for example, `/about-us` redirects to the destination configured for `About Us`.

## ⭐ Features

- A minimal, responsive link page with a customizable logo
- Browser, inverse-browser, light, dark, and random theme modes with configurable backgrounds
- Short redirect paths generated from link titles
- Social links or a copyright footer
- Configurable Open Graph and Twitter metadata rendered at startup for social crawlers
- Docker Compose configuration with a read-only filesystem and dropped capabilities

## 🚀 Getting Started

### Using Docker Compose

1. Clone this repository and enter its directory.
2. Edit [`.env`](./.env) to set your site details and links.
3. Replace [`web/logo.png`](./web/logo.png) with your own transparent PNG, or change the logo mount in [`docker-compose.yml`](./docker-compose.yml).
4. Pull the published image and start the container:

   ```bash
   docker compose pull
   docker compose up -d
   ```

Visit <http://localhost:8080>. Recreate the container after changing the environment file or logo:

```bash
docker compose up -d --force-recreate
```

To update to the latest published image, run `docker compose pull` followed by `docker compose up -d`.

### Using Docker

Build the image from the repository root and start it with the environment file:

```bash
docker build -t minlink .
docker run -d --name minlink --restart unless-stopped \
  -p 8080:8080 --env-file .env \
  --mount type=bind,source="$(pwd)/web/logo.png",target=/app/logo.png,readonly \
  minlink
```

## 🔧 Configuration

### Automatic dependency updates

Dependabot checks npm packages, the Docker base image, and GitHub Actions weekly. After the Docker check succeeds, the dependency workflow merges the update and publishes a new image. To allow updates that modify workflow files, create a fine-grained personal access token with access to this repository and **Contents**, **Pull requests**, and **Workflows** read/write permissions. Add it as the repository Actions secret `DEPENDENCY_UPDATE_TOKEN`. The token owner must be allowed to merge into `main`; branch protection can impose additional requirements. Without the secret, the default Actions token can merge ordinary updates but GitHub rejects updates to workflow files.

Every supported option is shown below. The examples are placeholders; replace them with your own values. The tables later in this section describe application defaults, which can differ from the explicit values in the supplied file.

```dotenv
# Site metadata
SITE_NAME=MinLink
SITE_URL=https://example.com/
SITE_DESCRIPTION=MinLink
SITE_AUTHOR=MinLink
ROBOTS=index,follow
THEME_COLOR='#000000'
IMAGE_ALT=MinLink logo
IMAGE_WIDTH=
IMAGE_HEIGHT=
OG_TYPE=website
TWITTER_CARD=summary
TWITTER_SITE=
TWITTER_CREATOR=

# Footer: socials or copyright
FOOTER_MODE=copyright
FOOTER_LINKS='[{"text":"Instagram","href":"https://instagram.com/example/","icon":"instagram"},{"text":"Email","href":"mailto:hello@example.com","icon":"email"},{"text":"SoundCloud","href":"https://soundcloud.com/example","icon":"soundcloud"}]'
COPYRIGHT=© MinLink
COPYRIGHT_URL=

# Page links
CONTENT='[{"text":"About","href":"https://example.com/about"},{"text":"Contact","href":"https://example.com/contact"}]'

# Appearance
LOGO_MODE=reactive
APP_THEME=dark
# Background colors for custom-light and custom-dark
COLOR_LIGHT='#ffffff'
COLOR_DARK='#000000'

# Cloudflare named tunnel
CLOUDFLARE_TUNNEL_ENABLED=false
TUNNEL_TOKEN=
```

### Cloudflare Tunnel

To expose MinLink through a named Cloudflare Tunnel, create a remotely managed tunnel in Cloudflare Zero Trust and configure its public hostname to route to `http://localhost:8080`. Set the toggle and tunnel token (not an API key) in `.env`:

```dotenv
CLOUDFLARE_TUNNEL_ENABLED=true
TUNNEL_TOKEN=your-cloudflare-tunnel-token
```

Keep this token private: `.env` is tracked in this repository, so do not commit or push it with a real token. Recreate the container to connect. Set `SITE_URL` to your public hostname separately; the tunnel does not change site metadata. Disabling the toggle leaves the normal local server available.

Edit [`.env`](./.env) next to the Compose file. Values in the supplied file are explicit: update the description, image alt text, and copyright alongside your site name or URL. Recreate the container to apply changes.

### Site and metadata

| Variable | Description | Default |
| --- | --- | --- |
| `SITE_NAME` | Site name and page title | `MinLink` |
| `SITE_URL` | Public absolute URL, including `https://` | `https://example.com/` |
| `SITE_DESCRIPTION` | Page and social-preview description | Site name |
| `SITE_AUTHOR` | Optional author name | Empty |
| `ROBOTS` | Robots directive | `index,follow` |
| `THEME_COLOR` | Browser theme color | `#000000` |
| `IMAGE_ALT` | Social-preview image description | Site name + ` logo` |
| `IMAGE_WIDTH`, `IMAGE_HEIGHT` | Optional image dimensions in pixels | Empty |
| `OG_TYPE` | Open Graph type | `website` |
| `TWITTER_CARD` | Twitter card type; use `summary_large_image` for a large image | `summary` |
| `TWITTER_SITE`, `TWITTER_CREATOR` | Optional account handles, including `@` | Empty |

### Links

Set `CONTENT` to a JSON array of links. Each entry needs `text` and an absolute HTTP(S) or `mailto:` `href`; an optional `label` provides an accessible name. Titles must produce unique, non-empty paths. Non-alphanumeric runs become hyphens, so `About Us` maps `/about-us` to its destination. Unknown paths serve the index page.

```dotenv
CONTENT='[{"text":"About Us","href":"https://example.com/about"},{"text":"Contact","href":"mailto:hello@example.com","label":"Contact us"}]'
```

The application defaults to six example links when `CONTENT` is unset or empty. Use `CONTENT='[]'` for no links.

### Footer

Set `FOOTER_MODE` to `socials` (default) or `copyright`. In socials mode, `FOOTER_LINKS` is a JSON array containing `text` and `href`, with optional `label` and `icon` fields. Built-in icons are `instagram`, `email`, and `soundcloud`; other services display their text.

```dotenv
FOOTER_MODE=socials
FOOTER_LINKS='[{"text":"Instagram","href":"https://instagram.com/example/","icon":"instagram"},{"text":"Email","href":"mailto:hello@example.com","icon":"email"}]'
```

For a copyright footer:

```dotenv
FOOTER_MODE=copyright
COPYRIGHT=© 2026 Example
COPYRIGHT_URL=https://example.com/
```

When unset, `COPYRIGHT` defaults to © followed by the site name. `COPYRIGHT_URL` is optional; set it to an absolute HTTP(S) URL to make the copyright text a link.

### Appearance

| Variable | Description | Default |
| --- | --- | --- |
| `LOGO_MODE` | `reactive` turns a white transparent logo black in light mode; `color` leaves it unchanged | `reactive` |
| `APP_THEME` | `browser`, `inverse-browser`, `light`, `dark`, **`custom-light`**, **`custom-dark`**, `random`, or `fully-random`. Browser modes follow or invert system preference; `random` rotates the four fixed themes on the server every 30–90 seconds; `fully-random` also includes both browser modes. | `browser` |
| `COLOR_LIGHT` | Background for the `custom-light` theme | `#ffffff` |
| `COLOR_DARK` | Background for the `custom-dark` theme | `#000000` |

**`COLOR_LIGHT` and `COLOR_DARK` are the backgrounds for the independently selectable `custom-light` and `custom-dark` themes.** Standard `light` and `dark` use white and black; browser modes follow or invert the system preference using those standard colors. Custom colors affect the background only: text, links, and icons stay black in light themes and white in dark themes. In random modes, everyone loading the page receives the server's current selection; an already-open page keeps its theme until reloaded. Browser-based selections can look different depending on the visitor's preference. At startup, MinLink generates an opaque `/logo.jpg` for social previews and the Apple touch icon. The preview uses the selected fixed theme; browser, inverse-browser, random, and fully-random modes use standard light because a static image cannot follow the visitor or a rotating selection. Recreate the container after changing the logo or colors.

The page template is [`web/index.html`](./web/index.html). Opening it directly does not interpolate environment variables; run the container to see the rendered page.
