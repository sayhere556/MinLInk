FROM node:22-alpine
WORKDIR /app
COPY index.html logo.png start.sh server.js /app/
EXPOSE 8080
USER 65534:65534
CMD ["sh", "/app/start.sh"]
