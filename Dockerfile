FROM node:24-alpine AS build
RUN apk add --no-cache python3 make g++
WORKDIR /app
COPY backend/package*.json ./
RUN npm install --omit=dev

FROM node:24-alpine
RUN apk upgrade --no-cache && apk add --no-cache tzdata && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY backend/ ./
COPY frontend/ ./public/
EXPOSE 3000
USER node
CMD ["node", "server.js"]
