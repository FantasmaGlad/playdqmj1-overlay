FROM --platform=linux/amd64 docker.io/gentoo/portage:latest@sha256:a0e30b22a09abde25207980b19dc4e906934d6a2516c28d20f0faff6b9cb8fab AS tree

FROM docker.io/gentoo/stage3:latest@sha256:b9fdc2fde5005e888c7a1a04bd788c5c92dc542625bd46429e82e83c0ab099e3
COPY --from=tree /var/db/repos/gentoo /var/db/repos/gentoo
