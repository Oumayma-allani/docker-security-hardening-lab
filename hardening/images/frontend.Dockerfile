FROM nginxinc/nginx-unprivileged:alpine

USER root

RUN apk upgrade --no-cache

USER 101
