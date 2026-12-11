FROM node:22-bookworm-slim AS builder
COPY --from=oven/bun:1-slim /usr/local/bin/bun /usr/local/bin/bun
WORKDIR /app
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile
COPY nest-cli.json tsconfig.json tsconfig.build.json ./
COPY src ./src
RUN bun run build \
    && rm -rf node_modules \
    && bun install --production --frozen-lockfile

FROM node:22-alpine AS prod
LABEL org.opencontainers.image.source="https://github.com/DevCommit-Pro/entradasya-auth"
WORKDIR /app
ENV NODE_ENV=production PORT=4001
RUN apk upgrade --no-cache \
    && rm -rf /usr/local/lib/node_modules /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack /opt/yarn* \
    && mkdir -p /nodejs/bin \
    && ln -s /usr/local/bin/node /nodejs/bin/node
COPY --from=builder --chown=node:node /app/package.json ./package.json
COPY --from=builder --chown=node:node /app/node_modules ./node_modules
COPY --from=builder --chown=node:node /app/dist ./dist
USER node
EXPOSE 4001
CMD ["node", "dist/main.js"]
