#!/bin/bash

###############################################################################
###############################################################################
###############################################################################
if ! opkg list-installed | grep coreutils-sort &>/dev/null; then
    echo You must install `coreutils-sort` before running this script.
    exit 0
fi

declare -r targetSortedDatfile="$1"

###############################################################################
## 置函数于脚本文件的末尾 #####################################################
###############################################################################
# 《Is there a way to put helper functions at the end of a script file?》
# https://unix.stackexchange.com/questions/724122/is-there-a-way-to-put-helper-functions-at-the-end-of-a-script-file#:~:text=Another%20way%20to%20do%20this,entire%20bash%20script%20in%20functions?
#   #!/bin/bash
#   source <(sed '1,/^# HELPER FUNCTIONS #$/d' "$0")
#   fun ABC
#   exit
#   # HELPER FUNCTIONS #
#   fun () {
#     echo "$@"
#   }
#
# 《OpenWrt bash 在文件的开始 插入 100个空行》
# https://www.google.com/search?q=openwrr+bash+sed+%E5%9C%A8%E6%96%87%E4%BB%B6%E7%9A%84%E5%BC%80%E5%A7%8B+%E6%8F%92%E5%85%A5+100%E4%B8%AA%E7%A9%BA%E8%A1%8C&num=10&sca_esv=209bf6921af5efc1&pws=0&gl=us&sxsrf=AKL5yDi6K8rHu1ezIxHGInmdjQIyXBwlsA%3A1797669262933&ei=jkEma7nFOL7-yckP2627uAU&biw=2560&bih=1305&uact=5&oq=openwrr+bash+sed+%E5%9C%A8%E6%96%87%E4%BB%B6%E7%9A%84%E5%BC%80%E5%A7%8B+%E6%8F%92%E5%85%A5+100%E4%B8%AA%E7%A9%BA%E8%A1%8C&gs_lp=Egxnd3Mtd2l6LXNlcnAiN29wZW53cnIgYmFzaCBzZWQg5Zyo5paH5Lu255qE5byA5aeLIOaPkuWFpSAxMDDkuKrnqbrooYxIwjhQ8RhYkTVwAngAkAEAmAGUB6ABlhuqAQsyLTYuMS4wLjEuMbgBA8gBAPgBAZgCAKACAJgDAIgGAZIHAKAHqgWyBwC4BwDCBwDIBwCACAE&sclient=gws-wiz-serp&mstk=AUtExfCgBx5bxTQg5svHcsqkezdJ8ZcIvG_cdgclDN7gM1u_oGNSEq_9ld-p-efdrWqV2HjXDurZqCV1xrxvP_Qk4PecOrHN42W2WnChB_auwIby3p5z_K9KeMaDbYYQweytsM7BAwts605ZaHs_orz6v08l0FIT9b56gIs&csuir=1&udm=50&aioh=3&aep=154&atvm=2&mtid=oUEma97NEdDtyckP6NawgQ0#aof=1
#   方法一：用 awk（最推荐，无视空文件、无视 BusyBox 语法坑）
#       awk 'BEGIN{for(i=0;i<100;i++)print ""}1' 目标文件名 > tmp && mv tmp 目标文件名
#
# 《bash 找出 某个字符串 在 某个文件中 以行首出现 的行号》
# https://www.google.com/search?q=bash+%E6%89%BE%E5%87%BA+%E6%9F%90%E4%B8%AA%E5%AD%97%E7%AC%A6%E4%B8%B2+%E5%9C%A8+%E6%9F%90%E4%B8%AA%E6%96%87%E4%BB%B6%E4%B8%AD+%E4%BB%A5%E8%A1%8C%E9%A6%96%E5%87%BA%E7%8E%B0+%E7%9A%84%E8%A1%8C%E5%8F%B7&num=10&sca_esv=0d5ce44cf5509646&pws=0&gl=us&sxsrf=AKL5yDixziJuYXEYeKYgpUeBjINOv7aJUg%3A1797675807172&ei=H1sma5WRCo34yckPisHU2Ak&biw=2560&bih=1305&uact=5&oq=bash+%E6%89%BE%E5%87%BA+%E6%9F%90%E4%B8%AA%E5%AD%97%E7%AC%A6%E4%B8%B2+%E5%9C%A8+%E6%9F%90%E4%B8%AA%E6%96%87%E4%BB%B6%E4%B8%AD+%E4%BB%A5%E8%A1%8C%E9%A6%96%E5%87%BA%E7%8E%B0+%E7%9A%84%E8%A1%8C%E5%8F%B7&gs_lp=Egxnd3Mtd2l6LXNlcnAiSWJhc2gg5om-5Ye6IOafkOS4quWtl-espuS4siDlnKgg5p-Q5Liq5paH5Lu25LitIOS7peihjOmmluWHuueOsCDnmoTooYzlj7cyCBAhGKABGMMESOvzAVCxuwFY8OYBcAR4AZABAZgB2QagAbc3qgEMMi0xNy4wLjEuMS4yuAEDyAEA-AEBmAIFoALTAsICChAAGEcY1gQYsAOYAwCIBgGQBgqSBwU0LjAuMaAHlBSyBwMyLTG4B5ECwgcFMi0xLjTIByiACAE&sclient=gws-wiz-serp
#   最直接的方法是用 grep 配合 ^（行首锚点）和 -n（显示行号），再切出冒号前的行号：
#       grep -n "^字符串" 文件名 | cut -d: -f1
#   常见变体
#       • 只看行号 + 整行内容：去掉 | cut -d: -f1，直接用 grep -n "^字符串" 文件名。
#       • 只找首次出现的行号：加上 -m1（或 | head -n 1）：
#           grep -n -m1 "^字符串" 文件名 | cut -d: -f1
#       • 字符串里包含正则特殊字符（如 .、[、$、/）：用 awk 做纯字面量前缀匹配更省心，不容易踩转义坑：
#           awk -v s="字符串" 'index($0, s) == 1 { print NR }' 文件名
#       • 允许行首有空格或 Tab：把 ^ 改成 ^[[:space:]]*。
#
# 《How do I use shell variables in an awk script?》
# https://stackoverflow.com/questions/19075671/how-do-i-use-shell-variables-in-an-awk-script
#   variable="line one\nline two"
#   awk -v var="$variable" 'BEGIN {print var}'
#   line one
#   line two

# shellcheck disable=SC1090
source <(sed '1,/^# HELPER FUNCTIONS #$/d' "$0" | awk -v var="$(grep -n "^# HELPER FUNCTIONS #" "$0" | cut -d: -f1 | head -1)" 'BEGIN{for(i=0;i<var;i++)print ""}1')

###############################################################################
###############################################################################
###############################################################################
declare -r fptmp1=$(mktemp "${TMPDIR:-/tmp/}$(basename "$0").${FUNCNAME[0]}.1.XXXXXXXXXXXX")
declare -r fptmp2=$(mktemp "${TMPDIR:-/tmp/}$(basename "$0").${FUNCNAME[0]}.2.XXXXXXXXXXXX")
declare -r fptmp3=$(mktemp "${TMPDIR:-/tmp/}$(basename "$0").${FUNCNAME[0]}.3.XXXXXXXXXXXX")
declare -r fptmp4=$(mktemp "${TMPDIR:-/tmp/}$(basename "$0").${FUNCNAME[0]}.4.XXXXXXXXXXXX")
# 以下的链接是从『google search』里找出来的
# https://www.google.com/search?q=%E5%85%A8%E4%B8%AD%E5%9B%BD+%E6%89%80%E6%9C%89%E7%9A%84+dns
declare -r -a urls=(
    "https://blog.csdn.net/Hum0rp/article/details/143855718"
    "https://blog.lindexi.com/post/%E5%9B%BD%E5%86%85%E5%A5%BD%E7%94%A8%E7%9A%84-DNS-%E5%88%97%E8%A1%A8.html"
    "https://cloud.tencent.com/developer/article/1352604"
    "https://cloud.tencent.com/developer/article/2509955"
    "https://developer.aliyun.com/article/1659725"
    "https://developer.aliyun.com/article/416004"
    "https://github.com/easonjim/dns-server-list"
    "https://juejin.cn/post/7488537470364106789"
    "https://juejin.cn/post/6844903428167041032"
    "https://public-dns.info/nameserver/cn.html"
    "https://public-dns.tech.blog/zh-cn/"
    "https://t.bt.cn/public-dns/"
    "https://toolb.cn/publicdns"
    "https://www.365jz.com/article/24600"
    "https://www.51dns.com/tool/public-dns"
    "https://www.8a.hk/article/show.asp?id=3683"
    "https://www.cnblogs.com/yanzi2020/p/14962060.html"
    "https://www.dnsdizhi.com/94.html"
    "https://www.dnsdizhi.com/97.html"
    "https://www.gcore.icu/knowledge/national-dns-list.html"
    "https://www.i658.com/newscontent/159.html"
    "https://www.ip.cn/dns.html"
    "https://www.sec314.cn/archives/1012"
    "https://www.tcping.cn/public-dns"
    "https://www.cnblogs.com/7qin/p/13614785.html"
)

for url in "${urls[@]}"; do
    # https://www.google.com/search?q=bash+%E5%A6%82%E4%BD%95+%E4%BB%8E+%E5%BD%93%E5%89%8D%E7%BD%91%E9%A1%B5%E9%87%8C+%E8%90%83%E5%8F%96+%E6%89%80%E6%9C%89+%E7%9A%84+ip+%E5%9C%B0%E5%9D%80
    curl -sL "${url}" | grep -oE '\b((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\b' >> "${fptmp1}"
done

readarray -t ips < <(cat "${fptmp1}" | sed -e 's/[[:space:]]*#.*//' -e '/^[[:space:]]*$/d')
for ip in "${ips[@]}"; do
    echo $( remove_ip_leading_zero $ip ) >> "${fptmp2}"
done

readarray -t ips2 < <(cat "${fptmp2}" | sed -e 's/[[:space:]]*#.*//' -e '/^[[:space:]]*$/d')
for ip2 in "${ips2[@]}"; do
    if is_ipv4 ${ip2}; then
        echo ${ip2} >> "${fptmp3}"
    fi
done

readarray -t dnsServers < <(cat "${fptmp3}" | sort -u)

result=$( seleFastestDns2 yahoo.com dnsServers "${fptmp4}" )
if [ -z "${targetSortedDatfile}" ]; then
    cat "${fptmp4}" | sort -t',' -k2,2n -k1,1n
else
    if [ -f "${targetSortedDatfile}" ]; then
        mv -f "${targetSortedDatfile}" "${targetSortedDatfile}".$(date "+%Y%m%d_%H%M%S")
    fi
    cat "${fptmp4}" | sort -t',' -k2,2n -k1,1n > "${targetSortedDatfile}"
fi

rm -f "${fptmp1}" &>/dev/null
rm -f "${fptmp2}" &>/dev/null
rm -f "${fptmp3}" &>/dev/null
rm -f "${fptmp4}" &>/dev/null

exit 0
# HELPER FUNCTIONS #

###############################################################################
################### function: is_wan_ip #######################################
###############################################################################
function is_wan_ip() {
    local ip="$1" o1 o2 o3 o4
    [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1
    IFS=. read -r o1 o2 o3 o4 <<< "$ip"
    for o in "$o1" "$o2" "$o3" "$o4"; do
        (( o >= 0 && o <= 255 )) || return 1
    done

    # Reject non-WAN / special-use IPv4 ranges
    (( o1 == 0 )) && return 1
    (( o1 == 10 )) && return 1
    (( o1 == 100 && o2 >= 64 && o2 <= 127 )) && return 1   # CGNAT (RFC 6598)
    (( o1 == 127 )) && return 1                          # Loopback
    (( o1 == 169 && o2 == 254 )) && return 1             # Link-local
    (( o1 == 172 && o2 >= 16 && o2 <= 31 )) && return 1  # RFC 1918
    (( o1 == 192 && o2 == 0 && o3 == 0 )) && return 1    # IETF protocol assignments
    (( o1 == 192 && o2 == 168 )) && return 1             # RFC 1918
    (( o1 == 198 && (o2 == 18 || o2 == 19) )) && return 1# Benchmark
    (( o1 >= 224 )) && return 1                          # Multicast / reserved

    return 0
}

###############################################################################
################### function: remove_ip_leading_zero ##########################
###############################################################################
# https://stackoverflow.com/questions/12169759/using-bash-how-can-i-seperate-an-ip-address-into-4-octet-variables-if-i-might-no
# https://stackoverflow.com/questions/12821715/convert-string-into-integer-in-bash-script-leading-zero-number-errorinput=168.01.1
function remove_ip_leading_zero() {
    local -r input=$1
    IFS=. read -a o <<< "...$input"
    declare -a ip=( ${o[-4]:-192}
                    ${o[-3]:-168}
                    ${o[-2]:-1}
                    ${o[-1]:-1} )
    #output=$( IFS=.; echo "${ip[*]#0}" )
    # https://www.google.com/search?q=bash+%E9%99%A4%E5%8E%BBIP%E5%9C%B0%E5%9D%80%E6%AF%8F%E4%B8%80%E6%AE%B5%E6%95%B0%E5%AD%97%E4%B8%AD%E5%A4%9A%E4%BD%99%E7%9A%840%EF%BC%8C%E8%AD%AC%E5%A6%82+127.000.000.001+to+127.0.0.1
    output=$( echo "${ip[0]}.${ip[1]}.${ip[2]}.${ip[3]}" | sed -E 's/\b0+([0-9])/\1/g' )
    echo $output
}

###############################################################################
######################### function: seleFastestDns ############################
###############################################################################
# https://www.google.com/search?q=bash+%E6%B5%8B%E8%AF%95+%E4%B8%80%E7%BB%84+%E5%9F%9F%E5%90%8D%E6%9C%8D%E5%8A%A1%E5%99%A8+%E5%B9%B6%E8%BF%94%E5%9B%9E+%E6%9C%80%E5%BF%AB%E7%9A%84%E4%B8%80%E4%B8%AA
# https://www.google.com/search?q=bash+%E6%8A%8A+%E4%BB%8E%E7%AC%AC%E4%BA%8C%E4%B8%AA%E5%BC%80%E5%A7%8B%E7%9A%84%E5%8F%82%E6%95%B0+%E5%AD%98%E5%85%A5+%E6%95%B0%E7%BB%84
function seleFastestDns() {
    DNS_SERVERS=("${@:2}")
    declare -r TEST_DOMAIN="$1"
    fastest_dns=""
    min_time=999999
    for dns in "${DNS_SERVERS[@]}"; do
        query_time=$(dig @"$dns" "$TEST_DOMAIN" +time=2 +tries=1 +stats 2>/dev/null | grep "Query time:" | awk '{print $4}')
        if [[ "$query_time" =~ ^[0-9]+$ ]]; then
            if [ "$query_time" -lt "$min_time" ]; then
                min_time=$query_time
                fastest_dns=$dns
            fi
        fi
    done
    echo "$fastest_dns"
}
# -----------------------------------------------------------------------------
function seleFastestDns2() {
    local -r TEST_DOMAIN="$1"
    local -nr DNS_SERVERS=$2
    local sSortedSpeedDns_=$3

    local -a arrReturn

    fastest_dns=""
    min_time=999999
    local -i i=0
    for dns in "${DNS_SERVERS[@]}"; do
        query_time=$(dig @"$dns" "$TEST_DOMAIN" +time=2 +tries=1 +stats 2>/dev/null | grep "Query time:" | awk '{print $4}')
        query_time2=999999
        if [[ "$query_time" =~ ^[0-9]+$ ]] && is_wan_ip "$dns"; then
            query_time2=$query_time
            if [ "$query_time" -lt "$min_time" ]; then
                min_time=$query_time
                fastest_dns=$dns
            fi
        fi
        arrReturn[i]="${dns},${query_time2}"
        ((i++))
    done
    printf "%s\n" "${arrReturn[@]}" > ${sSortedSpeedDns_}
    echo "$fastest_dns"
}

###############################################################################
######################### function: is_ipv4 ###################################
###############################################################################
# https://www.google.com/search?q=bash+%E5%88%A4%E6%96%AD+%E4%B8%80%E4%B8%AA+%E5%AD%97%E7%AC%A6%E4%B8%B2+%E6%98%AF%E4%B8%8D%E6%98%AF+ip4+%E5%9C%B0%E5%9D%80
function is_ipv4() {
  local ip=$1
  local IFS=.
  local -a parts

  [[ $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1
  read -ra parts <<< "$ip"

  for p in "${parts[@]}"; do
    # 拒绝 01 这种前导零（在算术比较里会被当八进制或引发报错）
    [[ $p =~ ^0[0-9]+$ ]] && return 1
    (( 0 <= 10#$p && 10#$p <= 255 )) || return 1
  done
  return 0
}

################################## END ########################################