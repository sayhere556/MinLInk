FROM node:22-alpine
WORKDIR /app
COPY web/index.html web/logo.png web/start.sh web/server.js /app/
EXPOSE 8080
USER 65534:65534
CMD ["sh", "/app/start.sh"]
