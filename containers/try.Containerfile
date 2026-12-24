FROM --platform=linux/amd64 docker.io/gentoo/portage:latest@sha256:219b67a595c5657d3710695443e6bf2ce890573a366f2f3a54174abe92f5c5b5 AS tree

FROM docker.io/gentoo/stage3:latest@sha256:930b63ce3fac2e635f2ca26487b96412555f8a04f3b84c587133220b860de3d6
COPY --from=tree /var/db/repos/gentoo /var/db/repos/gentoo
