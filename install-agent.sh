#!/usr/bin/env bash
set -e

apt-get update
apt-get install -y zabbix-agent2
sed -i "s/^Server=.*/Server=100.124.167.68/; s/^ServerActive=.*/ServerActive=100.124.167.68/; s/^Hostname=.*/Hostname=$(hostname)/" /etc/zabbix/zabbix_agent2.conf
echo "HostMetadata=linux" > /etc/zabbix/zabbix_agent2.d/metadata.conf
systemctl enable zabbix-agent2
systemctl restart zabbix-agent2
echo "Terminé : $(hostname)"
