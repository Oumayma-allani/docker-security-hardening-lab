FROM redis:7-alpine

USER root

RUN apk upgrade --no-cache

USER 999:1000
