FROM node:24-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --chown=node:node package*.json ./
RUN npm ci --omit=dev
COPY --chown=node:node server.js handler.js places.js ./
USER node
EXPOSE 8080
CMD ["node", "server.js"]
