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

FROM gcr.io/distroless/nodejs22-debian12:nonroot AS prod
WORKDIR /app
ENV NODE_ENV=production PORT=4001
COPY --from=builder --chown=nonroot:nonroot /app/package.json ./package.json
COPY --from=builder --chown=nonroot:nonroot /app/node_modules ./node_modules
COPY --from=builder --chown=nonroot:nonroot /app/dist ./dist
USER nonroot
EXPOSE 4001
CMD ["dist/main.js"]
