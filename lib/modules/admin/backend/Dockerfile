# Multi-stage Dockerfile for VBR NestJS Backend
FROM node:20-slim AS builder

WORKDIR /app

# Install OpenSSL required by Prisma query engine
RUN apt-get update && apt-get install -y --no-install-recommends openssl ca-certificates && rm -rf /var/lib/apt/lists/*

COPY package*.json ./
RUN npm ci

COPY prisma ./prisma
RUN npx prisma generate

COPY tsconfig*.json nest-cli.json ./
COPY src ./src
RUN npm run build

# Prune devDependencies for production runtime
RUN npm prune --omit=dev

# Production stage
FROM node:20-slim AS runner

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends openssl ca-certificates && rm -rf /var/lib/apt/lists/*

ENV NODE_ENV=production
ENV PORT=4000
ENV API_PREFIX=api/v1

COPY --from=builder /app/package*.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/prisma ./prisma

# Install the pinned Prisma CLI so `npx prisma migrate deploy` works on boot after pruning devDependencies.
RUN PRISMA_VERSION=$(node -p "require('./package.json').devDependencies.prisma") \
  && npm install --no-save --no-audit --no-fund "prisma@$PRISMA_VERSION" \
  && npm cache clean --force

RUN mkdir -p /app/uploads && chown -R node:node /app

USER node

EXPOSE 4000

HEALTHCHECK --interval=15s --timeout=5s --start-period=60s --retries=5 \
  CMD node -e "fetch('http://localhost:4000/health').then(r=>{if(!r.ok)process.exit(1)}).catch(()=>process.exit(1))"

CMD ["sh", "-c", "npx prisma migrate deploy && node dist/main"]
