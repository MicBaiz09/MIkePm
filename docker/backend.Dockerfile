# syntax=docker/dockerfile:1.6
FROM node:20-bullseye-slim AS base

WORKDIR /app

# Install dependencies and build the backend workspace
COPY package.json package-lock.json turbo.json tsconfig.json ./
COPY apps ./apps
COPY packages ./packages

RUN npm ci
RUN npm run build:apps:backend
RUN npm prune --omit=dev

FROM node:20-bullseye-slim AS runner
WORKDIR /app
ENV NODE_ENV=production

COPY --from=base /app/package.json ./
COPY --from=base /app/package-lock.json ./
COPY --from=base /app/node_modules ./node_modules
COPY --from=base /app/apps/backend ./apps/backend
COPY --from=base /app/packages ./packages

CMD ["npm", "run", "start", "--workspace", "backend"]
