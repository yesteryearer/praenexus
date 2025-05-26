FROM node:20-slim AS builder

WORKDIR /app

COPY package*.json ./

RUN apt-get update && \
    apt-get install -y python3 make g++ && \
    npm ci && \
    npm rebuild bcrypt --build-from-source && \
    apt-get remove -y python3 make g++ && \
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

FROM node:20-slim

WORKDIR /app

COPY --from=builder /app/node_modules ./node_modules
COPY package*.json ./
COPY . .

EXPOSE 3001

CMD ["npm", "run", "dev"]