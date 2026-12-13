FROM python:3.12-alpine3.24

USER root

RUN apk upgrade --no-cache

USER 65534:65534
