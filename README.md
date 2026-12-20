# sssnto-site

`sssnto.cn` 个人技术笔记与「逐光文件盒」本地实用工具说明站点，支持通过环境变量实时配置网站名称、应用名称、网站 ICP 备案号与 App ICP 备案号，内置 Caddy 自动签发 HTTPS 证书。

## Docker Compose 一键部署

### 1. 云服务器直连部署（自动签发 80 / 443 HTTPS 证书）

```yaml
services:
  sssnto-site:
    image: ghcr.io/sssnto/sssnto-site:latest
    container_name: sssnto-site
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    environment:
      SITE_TITLE: "sssnto个人技术分享"
      APP_NAME: "逐光文件盒"
      ICP_NUMBER: "请填写您的网站ICP备案号"
      APP_ICP_NUMBER: ""
      CONTACT_EMAIL: "133317737@qq.com"
      ENABLE_AUTO_HTTPS: "true"
      DOMAINS: "sssnto.cn, www.sssnto.cn"
    volumes:
      - caddy_data:/data
      - caddy_config:/config

volumes:
  caddy_data:
  caddy_config:
```

### 2. 家用 NAS / 反向代理后方部署（纯 HTTP 模式）

```yaml
services:
  sssnto-site:
    image: ghcr.io/sssnto/sssnto-site:latest
    container_name: sssnto-site
    restart: unless-stopped
    ports:
      - "8080:80"
    environment:
      SITE_TITLE: "sssnto个人技术分享"
      APP_NAME: "逐光文件盒"
      ICP_NUMBER: "请填写您的网站ICP备案号"
      ENABLE_AUTO_HTTPS: "false"
```
