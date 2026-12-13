FROM node:26-alpine@sha256:86e5f875d14818ce8131f24a3e8936c20694140045b8f03b645e60534852424e AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:26-bookworm-slim@sha256:4a5807762790d6e489c993634938788d597859e636be4c5219f4f3690119ba2f
RUN apt-get update \
	&& apt-get install -y --no-install-recommends fortune-mod fortunes-min cowsay \
	&& rm -rf /var/lib/apt/lists/*
# Debian installs fortune and cowsay under /usr/games
ENV PATH="/usr/games:${PATH}" \
	NODE_ENV=production \
	PORT=8080
WORKDIR /app
COPY --from=build /app/dist ./dist
COPY server ./server
COPY shared ./shared
COPY ABOUT.md ./
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD node -e "fetch('http://localhost:'+process.env.PORT+'/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
USER node
CMD ["node", "server/index.mjs"]
