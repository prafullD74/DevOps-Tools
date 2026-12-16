FROM node:22-alpine AS builder

WORKDIR /app

COPY package.json /app/

RUN npm install --omit=dev

COPY index.js ./

FROM node:22-alpine

WORKDIR /app

COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./
COPY --from=builder /app/index.js ./

# Security Hardening

USER node

EXPOSE 8082

CMD ["node", "index.js"]