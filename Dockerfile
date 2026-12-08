# Build stage
FROM --platform=$BUILDPLATFORM node:26-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb AS builder

WORKDIR /app

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml tsconfig.json tsconfig.build.json LICENSE ./
RUN npm install --global "$(node -p "require('./package.json').packageManager")"
RUN pnpm install --frozen-lockfile

COPY src ./src
RUN pnpm build

RUN pnpm prune --prod

# Production stage
FROM node:26-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb AS runner

ARG VERSION
WORKDIR /app

LABEL org.opencontainers.image.source="https://github.com/qungtai/discord-mcp"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.description="A community MCP server for the Discord REST API with traceable coverage"
LABEL org.opencontainers.image.version="${VERSION}"

COPY --from=builder /app/package.json ./
COPY --from=builder /app/LICENSE ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist

USER node

ENTRYPOINT ["node", "dist/index.js"]
