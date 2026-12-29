#!/bin/sh

declare -r externalDnsFile="/etc/openclash/collectdns3gsearch.result.txt"
declare -ri threshold=100
if [ ! -f "${externalDnsFile}" ]; then
    echo "File `${externalDnsFile}` must exist."
    exit 1
fi

# 检查当前的 DNS 设置
cat /etc/resolv.conf

# 设置 Google 的公共 DNS
mapfile -t records < <( awk -F',' -v val="$threshold" '$2 < val' "${externalDnsFile}" )
if (( 0 < ${#records[@]} )); then
    fastestDns=$( echo "${records[0]}" | cut -d',' -f1 2>/dev/null )
    echo "nameserver ${fastestDns}" > /etc/resolv.conf
    echo "nameserver 8.8.4.4" >> /etc/resolv.conf
fi

# 再次检查 DNS 设置
cat /etc/resolv.conf