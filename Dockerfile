# 1. Build our production bundle
FROM node:24-alpine

WORKDIR /app

COPY package*.json .
RUN npm ci

COPY . .
RUN npm run build

# 2. Serve the bundle with a http server