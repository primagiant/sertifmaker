# ─── Stage 1: Build ───────────────────────────────────────────────────────────
FROM node:lts-alpine AS builder

WORKDIR /app

# Install dependencies first (better layer caching)
COPY package.json bun.lock* package-lock.json* yarn.lock* ./
RUN npm install --frozen-lockfile 2>/dev/null || npm install

# Copy source and generate static output
COPY . .
RUN npm run generate

# ─── Stage 2: Serve ───────────────────────────────────────────────────────────
FROM nginx:stable-alpine AS production

# Replace default nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy generated static files from builder
COPY --from=builder /app/.output/public /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
