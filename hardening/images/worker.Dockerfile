FROM alpine:3.24

USER root

RUN apk upgrade --no-cache

USER 65534:65534
