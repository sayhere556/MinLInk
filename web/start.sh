#!/bin/sh
set -eu
: "${SITE_NAME:=MinLink}"
: "${SITE_URL:=https://example.com/}"
: "${SITE_DESCRIPTION:=$SITE_NAME}"
: "${SITE_AUTHOR:=}"
: "${ROBOTS:=index,follow}"
: "${THEME_COLOR:=#000000}"
IMAGE_URL="${SITE_URL%/}/logo.jpg"
: "${IMAGE_ALT:=$SITE_NAME logo}"
IMAGE_SECURE_URL=
case "$IMAGE_URL" in https://*) IMAGE_SECURE_URL="$IMAGE_URL" ;; esac
: "${IMAGE_WIDTH:=}"
: "${IMAGE_HEIGHT:=}"
: "${OG_TYPE:=website}"
: "${TWITTER_CARD:=summary}"
: "${TWITTER_SITE:=}"
: "${TWITTER_CREATOR:=}"
: "${FOOTER_MODE:=socials}"
: "${FOOTER_LINKS:=[]}"
: "${COPYRIGHT:=© $SITE_NAME}"
: "${COPYRIGHT_URL:=}"
: "${LOGO_MODE:=reactive}"
: "${APP_THEME:=browser}"
: "${COLOR_LIGHT:=#ffffff}"
: "${COLOR_DARK:=#000000}"
if [ -z "${CONTENT:-}" ]; then
  CONTENT='[{"text":"About","href":"https://example.com/about"},{"text":"Projects","href":"https://example.com/projects"},{"text":"Updates","href":"https://example.com/updates"},{"text":"Gallery","href":"https://example.com/gallery"},{"text":"Resources","href":"https://example.com/resources"},{"text":"Contact","href":"https://example.com/contact"}]'
fi
export SITE_NAME SITE_URL SITE_DESCRIPTION ROBOTS THEME_COLOR IMAGE_URL IMAGE_ALT FOOTER_MODE FOOTER_LINKS COPYRIGHT CONTENT LOGO_MODE APP_THEME COLOR_LIGHT COLOR_DARK
export SITE_AUTHOR IMAGE_SECURE_URL IMAGE_WIDTH IMAGE_HEIGHT OG_TYPE TWITTER_CARD TWITTER_SITE TWITTER_CREATOR
export COPYRIGHT_URL
mkdir -p /tmp/www
cp /app/logo.png /tmp/www/logo.png
node /app/preview.js
awk '
function escape(s, out, i, c) {
  out=""
  for (i=1; i<=length(s); i++) {
    c=substr(s,i,1)
    if (c=="&") out=out "&amp;"
    else if (c=="<") out=out "&lt;"
    else if (c==">") out=out "&gt;"
    else if (c=="\"") out=out "&quot;"
    else if (c==sprintf("%c",39)) out=out "&#39;"
    else if (c=="\n") out=out "&#10;"
    else if (c=="\r") out=out "&#13;"
    else out=out c
  }
  return out
}
function replace(s, token, value, p, result) {
  result=""
  while ((p=index(s,token)) != 0) {
    result=result substr(s,1,p-1) value
    s=substr(s,p+length(token))
  }
  return result s
}
{
  line=$0
  if (line ~ /@@SITE_AUTHOR@@/ && ENVIRON["SITE_AUTHOR"] == "") next
  if (line ~ /@@IMAGE_SECURE_URL@@/ && ENVIRON["IMAGE_SECURE_URL"] == "") next
  if (line ~ /@@IMAGE_WIDTH@@/ && ENVIRON["IMAGE_WIDTH"] == "") next
  if (line ~ /@@IMAGE_HEIGHT@@/ && ENVIRON["IMAGE_HEIGHT"] == "") next
  if (line ~ /@@TWITTER_SITE@@/ && ENVIRON["TWITTER_SITE"] == "") next
  if (line ~ /@@TWITTER_CREATOR@@/ && ENVIRON["TWITTER_CREATOR"] == "") next
  line=replace(line,"@@NAME@@",escape(ENVIRON["SITE_NAME"]))
  line=replace(line,"@@DESCRIPTION@@",escape(ENVIRON["SITE_DESCRIPTION"]))
  line=replace(line,"@@SITE_AUTHOR@@",escape(ENVIRON["SITE_AUTHOR"]))
  line=replace(line,"@@OG_TYPE@@",escape(ENVIRON["OG_TYPE"]))
  line=replace(line,"@@IMAGE_SECURE_URL@@",escape(ENVIRON["IMAGE_SECURE_URL"]))
  line=replace(line,"@@IMAGE_WIDTH@@",escape(ENVIRON["IMAGE_WIDTH"]))
  line=replace(line,"@@IMAGE_HEIGHT@@",escape(ENVIRON["IMAGE_HEIGHT"]))
  line=replace(line,"@@TWITTER_CARD@@",escape(ENVIRON["TWITTER_CARD"]))
  line=replace(line,"@@TWITTER_SITE@@",escape(ENVIRON["TWITTER_SITE"]))
  line=replace(line,"@@TWITTER_CREATOR@@",escape(ENVIRON["TWITTER_CREATOR"]))
  line=replace(line,"@@SITE_URL@@",escape(ENVIRON["SITE_URL"]))
  line=replace(line,"@@ROBOTS@@",escape(ENVIRON["ROBOTS"]))
  line=replace(line,"@@THEME_COLOR@@",escape(ENVIRON["THEME_COLOR"]))
  line=replace(line,"@@IMAGE_URL@@",escape(ENVIRON["IMAGE_URL"]))
  line=replace(line,"@@IMAGE_ALT@@",escape(ENVIRON["IMAGE_ALT"]))
  line=replace(line,"@@FOOTER_MODE@@",escape(ENVIRON["FOOTER_MODE"]))
  line=replace(line,"@@FOOTER_LINKS@@",escape(ENVIRON["FOOTER_LINKS"]))
  line=replace(line,"@@COPYRIGHT@@",escape(ENVIRON["COPYRIGHT"]))
  line=replace(line,"@@COPYRIGHT_URL@@",escape(ENVIRON["COPYRIGHT_URL"]))
  line=replace(line,"@@CONTENT@@",escape(ENVIRON["CONTENT"]))
  line=replace(line,"@@LOGO_MODE@@",escape(ENVIRON["LOGO_MODE"]))
  line=replace(line,"@@APP_THEME@@",escape(ENVIRON["APP_THEME"]))
  line=replace(line,"@@COLOR_LIGHT@@",escape(ENVIRON["COLOR_LIGHT"]))
  line=replace(line,"@@COLOR_DARK@@",escape(ENVIRON["COLOR_DARK"]))
  print line
}' /app/index.html > /tmp/www/index.html
exec node /app/server.js
