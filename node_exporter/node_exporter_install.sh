#!/bin/bash

EXPORTER_VERSION="1.9.1"


#create a non-root user
useradd --no-create-home --shell /bin/false node_exporter

#download and install exporter
cd /tmp
wget https://github.com/prometheus/node_exporter/releases/download/v$EXPORTER_VERSION/node_exporter-$EXPORTER_VERSION.linux-amd64.tar.gz
tar xvf node_exporter-$EXPORTER_VERSION.linux-amd64.tar.gz
mv node_exporter-$EXPORTER_VERSION.linux-amd64/node_exporter /usr/local/bin/
rm -rf node_exporter-$EXPORTER_VERSION*

#set permissions
chown node_exporter:node_exporter /usr/local/bin/node_exporter

#systemd_config
cat << 'EOF' > /etc/systemd/system/node_exporter.service
[Unit]
Description=Node Exporter
Documentation=https://github.com/prometheus/node_exporter
Wants=network-online.target
After=network-online.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter \
    --web.listen-address=127.0.0.1:9100 \
    --collector.logind \
    --collector.processes \
    --collector.systemd

Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

#systemd
systemctl daemon-reload
systemctl enable node_exporter
systemctl start node_exporter