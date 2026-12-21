#!/usr/bin/env bash
set -u
if ps aux | grep -qi '[w]arp'; then
    echo "WARP обнаружен — чистим..."

    sudo systemctl stop warp-svc.service
    sudo systemctl disable warp-svc.service && echo "Stopping..."

    sudo pkill -9 -x warp-svc  || true
    sudo pkill -9 -x warp-cli || true

    sudo sed -i \
      -e 's|^DNS=.*|DNS=192.168.1.69|' \
      -e 's|^#FallbackDNS=.*|#FallbackDNS=192.168.1.69 192.168.1.254|' \
      /etc/systemd/resolved.conf && echo "Reset DNS and reboot services..."
    # Если активной строки DNS= в файле не было — дописываем
    grep -q '^DNS=' /etc/systemd/resolved.conf || \
        echo 'DNS=192.168.1.69' | sudo tee -a /etc/systemd/resolved.conf >/dev/null

    sudo systemctl restart systemd-resolved
    if nmcli connection show | grep -qi '[w]arp'; then
        sudo nmcli connection delete "WARP"           2>/dev/null || true
        sudo nmcli connection delete "CloudflareWARP" 2>/dev/null || true
    fi
else
    echo "Lan норм всё."
fi

echo "EОF"
