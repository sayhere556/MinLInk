FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json /app/
RUN npm ci --omit=dev && node -e "require('cloudflared').install('/usr/local/bin/cloudflared-bin', {})"
ENV CLOUDFLARED_BIN=/usr/local/bin/cloudflared-bin
COPY web/index.html web/logo.png web/start.sh web/server.js web/preview.js /app/
EXPOSE 8080
USER 65534:65534
CMD ["sh", "/app/start.sh"]
