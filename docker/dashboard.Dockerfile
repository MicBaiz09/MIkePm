# syntax=docker/dockerfile:1.6
FROM node:20-bullseye-slim AS base

WORKDIR /app

COPY package.json package-lock.json turbo.json tsconfig.json ./
COPY apps ./apps
COPY packages ./packages

RUN npm ci
RUN npm run build:apps:dashboard
RUN npm prune --omit=dev

FROM node:20-bullseye-slim AS runner
WORKDIR /app
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1

COPY --from=base /app/package.json ./
COPY --from=base /app/package-lock.json ./
COPY --from=base /app/node_modules ./node_modules
COPY --from=base /app/apps/dashboard ./apps/dashboard
COPY --from=base /app/packages ./packages

EXPOSE 3000
CMD ["npm", "run", "start", "--workspace", "dashboard"]
