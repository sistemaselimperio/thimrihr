# Self-hosted build (e.g. Dokploy). Lovable ignores this file and keeps its own Cloudflare build.

# --- Build stage ---
FROM oven/bun:1 AS build
WORKDIR /app

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

COPY . .

# Target a plain Node server instead of the default Cloudflare preset.
ENV NITRO_PRESET=node-server
RUN bun run build

# --- Runtime stage ---
FROM node:22-slim AS runtime
WORKDIR /app

ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=3000

# Nitro bundles the server dependencies inside .output.
COPY --from=build /app/.output ./.output

EXPOSE 3000
USER node
CMD ["node", ".output/server/index.mjs"]
