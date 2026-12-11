ARG RUNTIME_VERSION=20
FROM node:${RUNTIME_VERSION}-alpine

WORKDIR /app

COPY app.js ./

EXPOSE 3000

CMD ["node", "app.js"]
