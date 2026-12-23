FROM scratch AS ctx
COPY build_files /build_files
COPY system_files /system_files

FROM ghcr.io/ublue-os/bazzite-nvidia:stable
ARG IMAGE_OWNER

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    IMAGE_OWNER="${IMAGE_OWNER}" bash /ctx/build_files/build.sh

RUN bootc container lint
