#!/bin/sh
set -eu

SITE_TITLE="${SITE_TITLE:-sssnto个人技术分享}"
APP_NAME="${APP_NAME:-逐光文件盒}"
SITE_SUBTITLE="${SITE_SUBTITLE:-记录日常移动终端与本地存储开发技术笔记，提供${APP_NAME}等个人本地目录整理实用工具说明、使用帮助与隐私政策。}"
CONTACT_EMAIL="${CONTACT_EMAIL:-133317737@qq.com}"
ICP_NUMBER="${ICP_NUMBER:-}"
APP_ICP_NUMBER="${APP_ICP_NUMBER:-}"
PUBLIC_SECURITY_BEIAN="${PUBLIC_SECURITY_BEIAN:-}"
ENABLE_AUTO_HTTPS="${ENABLE_AUTO_HTTPS:-false}"
DOMAINS="${DOMAINS:-sssnto.cn, www.sssnto.cn}"

escape_html() {
  printf '%s' "$1" | sed \
    -e 's/&/\&amp;/g' \
    -e 's/</\&lt;/g' \
    -e 's/>/\&gt;/g' \
    -e 's/"/\&quot;/g'
}

SAFE_TITLE="$(escape_html "$SITE_TITLE")"
SAFE_APP_NAME="$(escape_html "$APP_NAME")"
SAFE_SUBTITLE="$(escape_html "$SITE_SUBTITLE")"
SAFE_EMAIL="$(escape_html "$CONTACT_EMAIL")"

ICP_HTML=""
if [ -n "$ICP_NUMBER" ]; then
  SAFE_ICP="$(escape_html "$ICP_NUMBER")"
  ICP_HTML="<a href=\"https://beian.miit.gov.cn/\" target=\"_blank\" rel=\"noopener noreferrer\">${SAFE_ICP}</a>"
fi

if [ -n "$APP_ICP_NUMBER" ]; then
  SAFE_APP_ICP="$(escape_html "$APP_ICP_NUMBER")"
  if [ -n "$ICP_HTML" ]; then
    ICP_HTML="${ICP_HTML} <span>·</span> "
  fi
  ICP_HTML="${ICP_HTML}<a href=\"https://beian.miit.gov.cn/\" target=\"_blank\" rel=\"noopener noreferrer\">${SAFE_APP_ICP}</a>"
fi

if [ -n "$PUBLIC_SECURITY_BEIAN" ]; then
  SAFE_PSB="$(escape_html "$PUBLIC_SECURITY_BEIAN")"
  if [ -n "$ICP_HTML" ]; then
    ICP_HTML="${ICP_HTML} <span>·</span> "
  fi
  ICP_HTML="${ICP_HTML}<a href=\"https://beian.mps.gov.cn/\" target=\"_blank\" rel=\"noopener noreferrer\">${SAFE_PSB}</a>"
fi

mkdir -p /srv
cp /app/site/style.css /srv/style.css
if [ -f /app/site/app-icon.jpg ]; then
  cp /app/site/app-icon.jpg /srv/app-icon.jpg
fi

export SAFE_TITLE SAFE_APP_NAME SAFE_SUBTITLE SAFE_EMAIL ICP_HTML

for page in index privacy support; do
  awk '
    function rep(s, pat, val,    out, pos) {
      out = ""
      while ((pos = index(s, pat)) > 0) {
        out = out substr(s, 1, pos - 1) val
        s = substr(s, pos + length(pat))
      }
      return out s
    }
    {
      line = $0
      line = rep(line, "__SITE_TITLE__", ENVIRON["SAFE_TITLE"])
      line = rep(line, "__APP_NAME__", ENVIRON["SAFE_APP_NAME"])
      line = rep(line, "__SITE_SUBTITLE__", ENVIRON["SAFE_SUBTITLE"])
      line = rep(line, "__CONTACT_EMAIL__", ENVIRON["SAFE_EMAIL"])
      line = rep(line, "__ICP_HTML__", ENVIRON["ICP_HTML"])
      print line
    }
  ' "/app/site/${page}.html.tmpl" > "/srv/${page}.html"
done

mkdir -p /etc/caddy
if [ "$ENABLE_AUTO_HTTPS" = "true" ] && [ -n "$DOMAINS" ]; then
  HTTP_HOSTS=""
  HTTPS_HOSTS=""
  OLD_IFS="$IFS"
  IFS=','
  for raw in $DOMAINS; do
    host="$(printf '%s' "$raw" | tr -d ' ')"
    if [ -n "$host" ]; then
      HTTP_HOSTS="${HTTP_HOSTS:+$HTTP_HOSTS, }http://${host}"
      HTTPS_HOSTS="${HTTPS_HOSTS:+$HTTPS_HOSTS, }https://${host}"
    fi
  done
  IFS="$OLD_IFS"

  cat > /etc/caddy/Caddyfile <<EOF
${HTTP_HOSTS}, :80 {
    root * /srv
    encode gzip
    respond /healthz "ok" 200
    file_server
}

${HTTPS_HOSTS} {
    tls ${CONTACT_EMAIL}
    root * /srv
    encode gzip
    respond /healthz "ok" 200
    file_server
}
EOF
else
  cat > /etc/caddy/Caddyfile <<'EOF'
:80 {
    root * /srv
    encode gzip
    respond /healthz "ok" 200
    file_server
}
EOF
fi

exec caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
