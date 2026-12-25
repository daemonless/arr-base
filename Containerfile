ARG BASE_VERSION=15
FROM ghcr.io/daemonless/base-exec:${BASE_VERSION}

ARG FREEBSD_ARCH=amd64
ARG PACKAGES="sqlite3 icu libunwind libinotify libiconv krb5 ca_root_nss compat13x-amd64 openssl"

LABEL org.opencontainers.image.title="arr-base" \
    org.opencontainers.image.description="Common base image for *arr applications on FreeBSD" \
    org.opencontainers.image.source="https://github.com/daemonless/arr-base" \
    org.opencontainers.image.vendor="daemonless" \
    org.opencontainers.image.authors="daemonless" \
    io.daemonless.type="base" \
    io.daemonless.category="Base" \
    io.daemonless.packages="${PACKAGES}" \
    org.freebsd.jail.allow.mlock="required"

# Install common .NET dependencies required by Servarr apps
RUN pkg update && \
    pkg upgrade -y && \
    pkg install -y ${PACKAGES} && \
    pkg clean -ay && \
    rm -rf /var/cache/pkg/* /var/db/pkg/repos/* /var/db/pkg/repo-*.sqlite \
      /etc/hosts.pkgnew /etc/resolv.conf.pkgnew

# Create SQLite symlink for .NET interop and update linker cache
RUN ln -sf libsqlite3.so /usr/local/lib/libe_sqlite3.so && ldconfig

COPY scripts/install-arr.sh /usr/local/bin/install-arr.sh
