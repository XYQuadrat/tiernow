ARG GARAGE_IMAGE=dxflrs/garage:v2.0.0
FROM ${GARAGE_IMAGE} AS garage
FROM alpine:3.23
COPY --from=garage /garage /garage
COPY setup.sh /setup.sh
CMD ["sh", "/setup.sh"]
