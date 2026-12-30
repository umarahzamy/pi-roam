FROM quay.io/fedora/fedora-minimal:45

RUN microdnf install -y --setopt=install_weak_deps=False \
      gzip \
      libatomic \
      tar \
 && microdnf clean all

ARG PI_ROAM_CHANNEL=stable

RUN curl -fsSL https://pi.dev/roam/install.sh -o /tmp/install-pi-roam.sh \
 && HOME=/tmp/pi-roam-home XDG_DATA_HOME=/opt sh /tmp/install-pi-roam.sh --yes --no-enroll --channel "$PI_ROAM_CHANNEL" \
 && ln -s /opt/pi/install/current/bin/pi-roam /usr/local/bin/pi-roam \
 && ln -s /opt/pi/install/current/node/bin/node /usr/local/bin/node \
 && ln -s /opt/pi/install/current/node/bin/esbuild /usr/local/bin/esbuild \
 && rm -rf /tmp/install-pi-roam.sh /tmp/pi-roam-home \
 && pi-roam --version \
 && node --version \
 && readlink /opt/pi/install/current

RUN groupadd --gid 1000 pi \
 && useradd --uid 1000 --gid 1000 --home-dir /home/pi --shell /bin/bash --create-home pi

USER pi
WORKDIR /home/pi
ENTRYPOINT ["/usr/local/bin/pi-roam"]
CMD ["server"]
