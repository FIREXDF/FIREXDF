#!/bin/sh
set -eu

SERVER="${1:-100.124.167.68}"
CONF=/etc/zabbix/zabbix_agent2.conf
. /etc/os-release

case "$ID" in
  alpine)
    apk add --no-cache zabbix-agent2 ;;
  debian)
    apt-get update
    apt-get install -y zabbix-agent2 ;;
  ubuntu)
    apt-get update
    apt-get install -y wget ca-certificates
    wget -O /tmp/zabbix-release.deb "https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest_7.0+ubuntu${VERSION_ID}_all.deb"
    dpkg -i /tmp/zabbix-release.deb
    apt-get update
    apt-get install -y zabbix-agent2 ;;
  *)
    echo "Système non géré : $ID"; exit 1 ;;
esac

rm -f /etc/zabbix/zabbix_agent2.d/metadata.conf
sed -i '/^Server=/d; /^ServerActive=/d; /^Hostname=/d; /^HostMetadata=/d' "$CONF"
printf '\nServer=%s\nServerActive=%s\nHostname=%s\nHostMetadata=linux\n' "$SERVER" "$SERVER" "$(hostname)" >> "$CONF"

if [ "$ID" = "alpine" ]; then
  rc-update add zabbix-agent2 default
  rc-service zabbix-agent2 restart
else
  systemctl enable zabbix-agent2
  systemctl restart zabbix-agent2
fi

echo "Terminé : $(hostname) -> $SERVER"
