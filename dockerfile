FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    network-manager \
    systemd \
    iproute2 \
    iputils-ping \
    vim \
    ansible \ 
    && apt-get clean

CMD ["/lib/systemd/systemd"]
