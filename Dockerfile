FROM node:24-alpine AS build
WORKDIR /app
COPY src/ src/
COPY scripts/build.js scripts/build.js
COPY package.json ./
ARG APP_VERSION=local
RUN APP_VERSION="$APP_VERSION" node scripts/build.js

FROM busybox:stable-musl AS runtime
WORKDIR /srv/www
COPY --from=build --chown=65534:65534 /app/dist/ ./
USER 65534:65534
EXPOSE 8080
HEALTHCHECK --interval=20s --timeout=3s --start-period=2s --retries=3 CMD wget -q -O /dev/null http://127.0.0.1:8080/health || exit 1
CMD ["httpd", "-f", "-p", "8080", "-h", "/srv/www"]

