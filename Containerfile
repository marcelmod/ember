FROM scratch AS ctx
COPY build_files /build_files
COPY system_files /system_files

FROM quay.io/fedora/fedora:45 AS monolith
COPY build_files/monolith.sh /monolith.sh
RUN bash /monolith.sh

FROM ghcr.io/ublue-os/bazzite-nvidia:stable
ARG IMAGE_OWNER

COPY --from=monolith /out/usr /usr

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    IMAGE_OWNER="${IMAGE_OWNER}" bash /ctx/build_files/build.sh

RUN bootc container lint
