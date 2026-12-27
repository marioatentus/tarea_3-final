# Etapa 1: compilar la aplicación (TypeScript -> JavaScript en dist/)
FROM node:24 AS construccion
WORKDIR /usr/app
RUN corepack enable
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile
COPY nest-cli.json tsconfig*.json ./
COPY src ./src
RUN pnpm build

# Etapa 2: instalar solo las dependencias de producción
FROM node:24 AS dependencias-produccion
WORKDIR /usr/app
RUN corepack enable
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --prod --frozen-lockfile

# Etapa 3: imagen final, liviana y sin root
FROM node:24-alpine AS runner
WORKDIR /usr/app
COPY --from=construccion /usr/app/package.json ./
COPY --from=construccion /usr/app/dist ./dist
COPY --from=dependencias-produccion /usr/app/node_modules ./node_modules
USER node
EXPOSE 3000
CMD ["node", "dist/main.js"]