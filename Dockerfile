FROM alpine:3.18
RUN apk update && apk add ca-certificates bash
WORKDIR /
COPY ./schema-migrate.sh /
RUN chmod +x /schema-migrate.sh
USER root
ENTRYPOINT ["/schema-migrate.sh"]
