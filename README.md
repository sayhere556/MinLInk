# MinLink

## Configuration

Edit the supplied `.env` file next to `docker-compose.yml`, then recreate the container to apply changes. The values are explicit: update the description, image URL, image alt text, and copyright alongside the site name or URL when appropriate. The page template remains `web/index.html`; startup renders its metadata into HTML so social crawlers can read it.

- `SITE_NAME`: site name and page title.
- `SITE_URL`: public absolute URL, including `https://`.
- `SITE_DESCRIPTION`: description (defaults to the site name).
- `SITE_AUTHOR`: optional author name.
- `ROBOTS`: robots directive (default `index,follow`).
- `THEME_COLOR`: browser theme color (default `#000000`).
- `IMAGE_URL`: absolute social-preview image URL (defaults to `SITE_URL` + `/logo.png`).
- `IMAGE_ALT`: social-preview image description (defaults to the site name plus `logo`).
- `IMAGE_SECURE_URL`: optional HTTPS URL for the social-preview image.
- `IMAGE_WIDTH` and `IMAGE_HEIGHT`: optional social-preview image dimensions in pixels.
- `OG_TYPE`: Open Graph type (default `website`).
- `TWITTER_CARD`: Twitter card type (default `summary`; use `summary_large_image` for a large image).
- `TWITTER_SITE` and `TWITTER_CREATOR`: optional account handles, including `@`.
- `FOOTER_MODE`: `socials` (default) or `copyright`.
- `COPYRIGHT`: footer text in copyright mode (defaults to © and the site name).
- `FOOTER_LINKS`: JSON array in socials mode. Each item has `text` and `href`; optional `label` and `icon`. Built-in icons are `instagram`, `email`, and `soundcloud`; other services display their text, so any social platform can be linked.
- `CONTENT`: JSON array of links with `text` and absolute HTTP(S) `href` strings; optional `label` supplies an accessible name. Each title becomes a lowercase URL path, with non-alphanumeric runs replaced by hyphens: `About Us` maps `/about-us` to its external URL. Titles must yield unique, non-empty paths. Defaults to six example links; set it to `[]` for no links. Unknown paths serve the index page.
- `LOGO_MODE`: `reactive` (default) for a white transparent logo that turns black in light mode, or `color` to leave a colored logo unchanged.

- `APP_THEME`: `browser` (default), `light`, or `dark`. Browser mode follows the user's system preference.
- `COLOR_LIGHT` and `COLOR_DARK`: CSS colors for the light and dark palette (default white and black). Light mode uses the light color for the background and dark color for text; dark mode reverses them. These work with any theme mode.

Example `.env`:

```dotenv
SITE_NAME=Example
SITE_URL=https://example.com/
SITE_DESCRIPTION=Example links
FOOTER_MODE=socials
FOOTER_LINKS='[{"text":"Instagram","href":"https://instagram.com/example/","icon":"instagram"},{"text":"YouTube","href":"https://youtube.com/@example"}]'
CONTENT='[{"text":"About","href":"https://example.com/about"},{"text":"Contact","href":"https://example.com/contact"}]'
```

For a copyright footer, set `FOOTER_MODE=copyright` and `COPYRIGHT=© 2026 Example`. The only bind mount is the read-only logo: replace `web/logo.png` with a transparent PNG, or change the source path in Compose. Recreate the container after changing the logo. The page generates an opaque Apple touch icon in the browser. Directly opening the HTML template does not interpolate environment variables; run the container to see the rendered page.
