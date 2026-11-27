FROM --platform=$BUILDPLATFORM node:22-alpine AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build

FROM nginx:alpine
ARG COMMIT_SHA=unknown
LABEL org.opencontainers.image.revision=$COMMIT_SHA

RUN apk update && apk upgrade --no-cache
RUN printf '{"app":{"revision":"%s"}}\n' "$COMMIT_SHA" > /etc/nginx/actuator-info.json

COPY --from=build /app/dist /usr/share/nginx/html
COPY site.conf.template /etc/nginx/site.conf.template
COPY docker-entrypoint-backend.sh /docker-entrypoint.d/40-configure-backend.sh
RUN sed -i 's/\r$//' /docker-entrypoint.d/40-configure-backend.sh && chmod +x /docker-entrypoint.d/40-configure-backend.sh

EXPOSE 8080
