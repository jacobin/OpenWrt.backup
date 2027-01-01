#!/bin/bash

declare -p > phaseVars1.txt
###############################################################################
## 工具检查 ###################################################################
###############################################################################
# https://www.google.com/search?q=%E6%80%8E%E4%B9%88+%E6%A3%80%E6%9F%A5+bash+%E8%84%9A%E6%9C%AC+%E9%87%8C+%E7%94%A8%E4%BA%86+%E5%93%AA%E4%BA%9B+%E5%91%BD%E4%BB%A4%EF%BC%9F
#   strace -f -e execve bash script.sh

#******************************************************************************
#--- 如何导出脚本/程序所用到的『子脚本/程序』？ -------------------------------
#    #!/bin/bash
#
#    #---------------------------------------------------------------------
#    # https://www.google.com/search?q=bash+%E5%A6%82%E4%BD%95+%E4%BB%8E+strace+%E7%9A%84execve%E4%B8%AD+%E8%90%83%E5%8F%96+%E6%89%80%E6%9C%89%E7%9A%84+%E5%91%BD%E4%BB%A4%E6%96%87%E4%BB%B6%E5%90%8D&num=10&sca_esv=ae5c3902509b40ff&pws=0&gl=us&biw=2560&bih=1305&sxsrf=AKL5yDiBjRN-10zDa0KjFGT4uzdI6v8fEA%3A1798031056271&ei=0MYra7WDELWS0PEPpIaL6QQ&uact=5&oq=bash+%E5%A6%82%E4%BD%95+%E4%BB%8E+strace+%E7%9A%84execve%E4%B8%AD+%E8%90%83%E5%8F%96+%E6%89%80%E6%9C%89%E7%9A%84+%E5%91%BD%E4%BB%A4%E6%96%87%E4%BB%B6%E5%90%8D&gs_lp=Egxnd3Mtd2l6LXNlcnAiRGJhc2gg5aaC5L2VIOS7jiBzdHJhY2Ug55qEZXhlY3Zl5LitIOiQg-WPliDmiYDmnInnmoQg5ZG95Luk5paH5Lu25ZCNMggQABjvBRiwAzIIEAAY7wUYsAMyCBAAGO8FGLADMggQABjvBRiwAzILEAAYgAQYogQYsANI9ktQlkZYlkZwAngAkAEAmAEAoAEAqgEAuAEDyAEA-AEBmAICoAIXmAMAiAYBkAYFkgcBMqAHALIHALgHAMIHBTItMS4xyAcNgAgB&sclient=gws-wiz-serp
#    # bash 如何 从 strace 的execve中 萃取 所有的 命令文件名？
#    #
#    # 用 strace -f -e trace=execve 抓取所有子进程和孙进程的 execve 调用（详情可参考 OSCHINA 的 strace 过滤指南），再用 sed/awk 抽出第一个路径参数，最后用 basename（或 awk）取文件名：
#    #     strace -f -e trace=execve -o /tmp/trace.log -- <你的命令>
#    #     # 1. 提取所有执行过的命令文件名（去重、按出现顺序或排序）
#    #     sed -n 's/.*execve("\([^"]*\)".*/\1/p' /tmp/trace.log \
#    #       | xargs -r -n1 basename \
#    #       | sort -u
#    #
#    # 常见进阶用法
#    # * 只看成功的调用（排除 ENOENT 等探测性失败，比如 PATH 查找）：
#    #     grep -E 'execve\("[^"]+".* = 0$' /tmp/trace.log \
#    #       | sed -n 's/.*execve("\([^"]*\)".*/\1/p' \
#    #       | xargs -r -n1 basename \
#    #       | sort -u
#    # * 保留完整路径并统计次数：
#    #     sed -n 's/.*execve("\([^"]*\)".*/\1/p' /tmp/trace.log \
#    #       | sort | uniq -c | sort -nr
#    # * 处理多线程交错输出（strace -f 偶发 <unfinished ...> / <... resuming>）：先用 grep 'execve(' 过滤，或改用 strace -ff -o /tmp/trace 按 PID 分文件后再汇总。
#    # * 直接从已有日志处理（不重跑命令）：把上面的管道直接接在 cat trace.log 后面即可。
#
#    #---------------------------------------------------------------------
#    # https://www.google.com/search?q=bash+%E5%A6%82%E4%BD%95+%E4%BB%8E+strace+%E7%9A%84execve%E4%B8%AD+%E8%90%83%E5%8F%96+%E6%89%80%E6%9C%89%E7%9A%84%E5%91%BD%E4%BB%A4&num=10&sca_esv=ae5c3902509b40ff&pws=0&gl=us&sxsrf=AKL5yDhvvvYcb-Dpi9AbHAvnYWUxCw8XKA%3A1798024404869&ei=1Kwra9XHNJyNm9cP9-676AY&biw=2560&bih=1305&uact=5&oq=bash+%E5%A6%82%E4%BD%95+%E4%BB%8E+strace+%E7%9A%84execve%E4%B8%AD+%E8%90%83%E5%8F%96+%E6%89%80%E6%9C%89%E7%9A%84%E5%91%BD%E4%BB%A4&gs_lp=Egxnd3Mtd2l6LXNlcnAiOmJhc2gg5aaC5L2VIOS7jiBzdHJhY2Ug55qEZXhlY3Zl5LitIOiQg-WPliDmiYDmnInnmoTlkb3ku6QyBRAAGO8FMgUQABjvBTIFEAAY7wUyCBAAGIkFGKIEMggQABiABBiiBEiVxwFQoqEBWO7CAXACeACQAQCYAcsDoAHrN6oBBjMtNC4xM7gBA8gBAPgBAZgCB6ACgxHCAggQABjvBRiwA5gDAIgGAZAGBZIHBTIuNC01oAexJbIHAzQtNbgH8xDCBwMyLTfIBx2ACAE&sclient=gws-wiz-serp
#    strace -f -s 10000 -e trace=execve -o "$1.log" "$1"
#    sed -n 's/.*execve("\([^"]*\)".*/\1/p' "$1.log" | xargs -r -n1 basename  | sort -u > "$1.result"
#------------------------------------------------------------------------------
declare missing_commands
declare allcmdok=true
declare -r -a CMDs=( "awk" "base64" "basename" "cat" "cd" "cp" "curl" "cut"
                     "date" "ln" "ls" "dirname" "eval" "exec" "expr" "find" "file"
                     "flock" "grep" "gzip" "head" "ln" "mkdir" "mktemp" "mv" "nc" "ntpd"
                     "ping" "pip" "printf" "pwd" "python" "readlink" "rm" "sed" "sha256sum" "sort"
                     "source" "stat" "tar" "tee" "tr" "uci" "uniq" "wc" "wget" "xargs" "yq" )
declare cmd
for cmd in "${CMDs[@]}"; do
    if ! command -v "${cmd}" &>/dev/null; then
        missing_commands="${missing_commands}\n\t${cmd}"
        allcmdok=false
    fi
done

if ! $allcmdok; then
    echo -e "None of the following commands are installed on this OS.${missing_commands}\nExit the system now"
    exit 1
fi

unset allcmdok cmd CMDs missing_commands &>/dev/null

declare -p > phaseVars2.txt
#******************************************************************************
#--- 如何查这些脚本/程序/指令的绝对路径、链接指向路径及其时间 -----------------
#    #!/bin/bash
#
#    declare -a CMDs=(
#                      "awk"
#                      "base64"
#                      "basename"
#                      "cat"
#                      "cd"
#                      "cp"
#                      "curl"
#                      "cut"
#                      "date"
#                      "ln"
#                      "ls"
#                      "dirname"
#                      "eval"
#                      "exec"
#                      "expr"
#                      "find"
#                      "file"
#                      "flock"
#                      "grep"
#                      "gzip"
#                      "head"
#                      "ln"
#                      "mkdir"
#                      "mktemp"
#                      "mv"
#                      "nc"
#                      "ntpd"
#                      "ping"
#                      "pip"
#                      "printf"
#                      "pwd"
#                      "python"
#                      "readlink"
#                      "rm"
#                      "sed"
#                      "sha256sum"
#                      "sort"
#                      "source"
#                      "stat"
#                      "tar"
#                      "tee"
#                      "tr"
#                      "uci"
#                      "uniq"
#                      "wc"
#                      "wget"
#                      "xargs"
#                      "yq"
#                    )
#    echo "command,path,datetime,which,realdatetime"
#    for cmd in "${CMDs[@]}"; do
#        unset path mtime realpath rtime
#        path=$( which "${cmd}" )
#        if ! [ -z "${path}" ]; then
#            mtime=$(date -d "@$(stat -c '%Y' ${path})" '+%Y-%m-%d %H:%M:%S')
#            realpath=$(readlink -f "${path}")
#            if [[ "${path}" != "${realpath}" ]]; then
#                rtime=$(date -d "@$(stat -c '%Y' ${realpath})" '+%Y-%m-%d %H:%M:%S')
#            else
#                unset realpath rtime
#            fi
#        fi
#        echo ${cmd},${path},${mtime},${realpath},${rtime}
#    done
#------------------------------------------------------------------------------
#    command,   path,               datetime,            which,                         realdatetime
#    eval,      ,                   ,                    ,
#    exec,      ,                   ,                    ,
#    cd,        ,                   ,                    ,
#    source,    ,                   ,                    ,
#    file,      /usr/bin/file,      2020-06-26 08:36:42, ,
#    uci,       /sbin/uci,          2021-06-30 22:02:26, ,
#    curl,      /usr/bin/curl,      2022-10-10 23:12:12, ,
#    pip,       /usr/bin/pip,       2026-01-07 14:30:24, ,
#    yq,        /usr/bin/yq,        2023-04-06 18:54:23, ,
#    date,      /bin/date,          2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    grep,      /bin/grep,          2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    gzip,      /bin/gzip,          2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    ln,        /bin/ln,            2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    ln,        /bin/ln,            2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    ls,        /bin/ls,            2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    mkdir,     /bin/mkdir,         2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    mktemp,    /bin/mktemp,        2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    mv,        /bin/mv,            2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    ping,      /bin/ping,          2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    pwd,       /bin/pwd,           2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    rm,        /bin/rm,            2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    sed,       /bin/sed,           2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    tar,       /bin/tar,           2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    awk,       /usr/bin/awk,       2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    basename,  /usr/bin/basename,  2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    cut,       /usr/bin/cut,       2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    dirname,   /usr/bin/dirname,   2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    expr,      /usr/bin/expr,      2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    find,      /usr/bin/find,      2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    flock,     /usr/bin/flock,     2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    head,      /usr/bin/head,      2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    cat,       /bin/cat,           2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    printf,    /usr/bin/printf,    2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    readlink,  /usr/bin/readlink,  2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    sha256sum, /usr/bin/sha256sum, 2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    sort,      /usr/bin/sort,      2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    tee,       /usr/bin/tee,       2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    tr,        /usr/bin/tr,        2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    uniq,      /usr/bin/uniq,      2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    wc,        /usr/bin/wc,        2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    xargs,     /usr/bin/xargs,     2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    cp,        /bin/cp,            2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    ntpd,      /usr/sbin/ntpd,     2026-03-18 10:12:23, /bin/busybox,                  2022-01-0321:28:13
#    nc,        /usr/bin/nc,        2026-12-05 12:42:58, /usr/bin/netcat,               2021-02-2501:26:05
#    python,    /usr/bin/python,    2021-06-30 22:02:26, /usr/bin/python3.9,            2021-06-3022:02:26
#    base64,    /bin/base64,        2021-06-30 22:02:26, /usr/libexec/base64-coreutils, 2021-06-3022:02:26
#    stat,      /bin/stat,          2026-12-17 11:53:46, /usr/libexec/stat-coreutils,   2021-02-2501:26:05
#    wget,      /usr/bin/wget,      2021-06-30 22:02:26, /usr/libexec/wget-ssl,         2021-06-3022:02:26

#------------------------------------------------------------------------------
declare -r OPKG_LIST_INSTed=$(mktemp "${TMPDIR:-/tmp/}$(basename "$0").${FUNCNAME[0]}.1.XXXXXXXXXXXX")
opkg list-installed > "${OPKG_LIST_INSTed}" 2>/dev/null
# if    true; then    echo ok; else echo error; fi
# if !  true; then echo error; else echo    ok; fi
# if   false; then echo error; else echo    ok; fi
# if ! false; then    echo ok; else echo error; fi
if ! ( true \
       && cat "${OPKG_LIST_INSTed}" | grep "coreutils-sort"   &>/dev/null \
       && cat "${OPKG_LIST_INSTed}" | grep "coreutils-base64" &>/dev/null \
       && cat "${OPKG_LIST_INSTed}" | grep "coreutils-stat"   &>/dev/null \
       && cat "${OPKG_LIST_INSTed}" | grep "netcat"           &>/dev/null \
       && cat "${OPKG_LIST_INSTed}" | grep "python3"          &>/dev/null \
       && cat "${OPKG_LIST_INSTed}" | grep "wget-ssl"         &>/dev/null \
    ); then
    echo The system is missing required components.
    exit 0
fi
rm -f "${OPKG_LIST_INSTed}" &>/dev/null

unset OPKG_LIST_INSTed &>/dev/null

declare -p > phaseVars3.txt
###############################################################################
## 基本的系统准入检查 #########################################################
###############################################################################
# https://www.google.com/search?q=sh+%E5%88%A4%E6%96%AD+%E6%98%AF%E4%B8%8D%E6%98%AF+bash
if ! [ -n "${BASH_VERSION:-}" ]; then
    echo "This system is restricted to running on bash."
    exit 0
fi

# https://www.google.com/search?q=bash+%E5%88%A4%E6%96%AD+%E5%85%B6%E7%89%88%E6%9C%AC+%E6%98%AF%E4%B8%8D%E6%98%AF+%E5%A4%A7%E4%BA%8E+%E6%9F%90%E4%B8%AA%E7%89%88%E6%9C%AC
# https://www.google.com/search?q=%E4%BB%8E+BASH_VERSION+%E4%B8%AD+%E8%90%83%E5%8F%96+%E7%89%88%E6%9C%AC%E5%8F%B7
declare -r MyBASHV=${BASH_VERSION%%(*}
declare -r TARGETV="5.1.16"
# 若较小的版本排在第一行，说明 MyBASHV >= TARGETV
if ! { [[ "${MyBASHV}" == "${TARGETV}" ]] || [[ "$(printf '%s\n%s\n' "${TARGETV}" "${MyBASHV}" | sort -V | head -n1)" == "${TARGETV}" ]]; }; then
    echo "This version of bash ${MyBASHV} is below the minimum requirement of ${TARGETV}."
    exit 0
fi

unset MyBASHV TARGETV &>/dev/null

declare -p > phaseVars4.txt
###############################################################################
## 程序流程图 #################################################################
###############################################################################
# https://zhuanlan.zhihu.com/p/54494213
# https://stackoverflow.com/questions/43158140/way-to-create-multiline-comments-in-bash
: '
    original
        --> slice
            --> pass2subconverter
                --> filterout_snioff
                    --> etc_config_openclash.mutable("PLACEHOLDER_ACTIVE_OPENCLASH_CONFIG_PATH")
                        --> /etc/config/openclash
'

###############################################################################
## BASE_NAME ##################################################################
###############################################################################
# https://stackoverflow.com/questions/2664740/extract-file-basename-without-path-and-extension-in-bash
BASE_FNAME_EXT=$(basename "$0"); declare -r BASE_FNAME_EXT
declare -r BASE_NAME="${BASE_FNAME_EXT%.*}"
unset BASE_FNAME_EXT &>/dev/null

###############################################################################
## 程序运行单例 ###############################################################
###############################################################################
# https://stackoverflow.com/questions/6870221/is-there-any-mutex-semaphore-mechanism-in-shell-scripts
# https://breezetemple.github.io/2018/07/19/shell-flock/
declare -r F_LOCK=/var/tmp/${BASE_NAME}.lock
declare -r F_PID=/var/tmp/${BASE_NAME}.pid
exec 3> "${F_LOCK}"

###############################################################################
## 全局变量 ###################################################################
###############################################################################
declare -r EXISTENTIAL_CONFIGs="http://127.0.0.1:8080"
# https://www.google.com/search?q=bash+get+absolute+dirname
DIR0=$(dirname "$(readlink -f "$0")"); declare -r DIR0
declare -ri CVT_PORT=25522
declare -r CONVERTER="http://127.0.0.1:${CVT_PORT}"
declare -r                          DATA_DIR="/www/Hxy/openclash"
declare -r          WEB_ORIG_DAT="http://127.0.0.1/Hxy/openclash/original"
declare -r          WEB_SLIC_DAT="http://127.0.0.1/Hxy/openclash/slice"
declare -r WEB_PASS2SUBCONVERTER="http://127.0.0.1/Hxy/openclash/pass2subconverter"
declare -r  WEB_FILTEROUT_SNIOFF="http://127.0.0.1/Hxy/openclash/filterout_snioff"
declare -ri ACCEPTABLE_DAYs=7
declare -ri SLICE_SIZE=20
declare -ri SUBCONVERTER_SLICE_SIZE=5

declare -i i=-1 j=-2

declare -p > phaseVars5.txt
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
## is_not_running() ###########################################################
###############################################################################
if ! is_not_running; then exit 1; fi

tee_echo "Try to synchronize and calibrate time from WAN"
###############################################################################
## 从WAN上同步校准时间 ########################################################
###############################################################################
ntpd -dnq             \
    -p pool.ntp.org   \
    -p 0.pool.ntp.org \
    -p 1.pool.ntp.org \
    -p 2.pool.ntp.org \
    -p 3.pool.ntp.org   &>/dev/null

tee_echo "Main program starts running"
###############################################################################
## 主程序开始运行 #############################################################
###############################################################################
TIMEBEGIN=$(date +%s); declare -ri TIMEBEGIN
tee_echo "Begin: $(date -d @${TIMEBEGIN} +%Y%m%d_%H%M%S)"

tee_echo "Check system integrity"
###############################################################################
## 检查系统的完备性 ###########################################################
###############################################################################
if are_there_spaces_in_string "${DIR0}"; then
    tee_echo "Keep it simple: ensure there are no spaces in the installation or execution directory.."
    singleton_clean_up 1
fi

# https://www.google.com/search?q=bash+%E5%88%A4%E6%96%AD+%E5%BD%93%E5%89%8D%E7%9B%AE%E5%BD%95%E6%98%AF%E4%B8%8D%E6%98%AF+%E7%AD%89%E4%BA%8E+%E6%9F%90%E4%B8%AA%E7%9B%AE%E5%BD%95&pws=0&gl=us&gws_rd=cr
if [ "$(pwd -P)" != "$(cd "${DIR0}" 2>/dev/null && pwd -P)" ]; then
    cd "${DIR0}" &>/dev/null
fi

############################################################################ {{
# 由以上的if
#     [ "$(pwd -P)" != "$(cd "${DIR0}" 2>/dev/null && pwd -P)" ]
# 对其中的所有的双引号进行\转义
#     [ \"$(pwd -P)\" != \"$(cd \"${DIR0}\" 2>/dev/null && pwd -P)\" ]
# 再对其中恰在其位的，亦即运行指令(之前的，$，进行\转义
#     [ \"$(pwd -P)\" != \"\$(cd \"${DIR0}\" 2>/dev/null && pwd -P)\" ]
# 条件取反得
#     [ \"$(pwd -P)\" = \"\$(cd \"${DIR0}\" 2>/dev/null && pwd -P)\" ]
ASSERT "[ \"$(pwd -P)\" = \"\$(cd \"${DIR0}\" 2>/dev/null && pwd -P)\" ]" "This script is restricted to running only within directory '${DIR0}'."
############################################################################ }}

python -c "import PyYAML" &>/dev/null || ( pip install PyYAML &>/dev/null || ( tee_echo "Python installation of PyYAML failed"; singleton_clean_up 1 ) )

declare -r -a EXISTING_DIRs=("${DIR0}/loop6.bak"
                             "${DATA_DIR}"
                             "${DATA_DIR}/original"
                             "${DATA_DIR}/slice"
                             "${DATA_DIR}/pass2subconverter"
                             "${DATA_DIR}/filterout_snioff"
                             "${DIR0}/myamlbak")
declare dir
for dir in "${EXISTING_DIRs[@]}"; do mkdir -p "${dir}" &>/dev/null; done
for dir in "${EXISTING_DIRs[@]}"; do
    if [ ! -d "${dir}" ]; then
        tee_echo "\tFolder \"${dir}\" not found!"
        singleton_clean_up 1
    fi
done

declare -r -a EXISTING_FILEs=("${DIR0}/${BASE_NAME}.urls"
                              "${DIR0}/${BASE_NAME}.etc_config_openclash.const"
                              "${DIR0}/${BASE_NAME}.sliceyaml.py"
                              "${DIR0}/${BASE_NAME}.SortCsvByFiled.py")
declare aExsFile
for aExsFile in "${EXISTING_FILEs[@]}"; do
    if [ ! -f "${aExsFile}" ]; then
        tee_echo "\tFile \"${aExsFile}\" not found!"
        singleton_clean_up 1
    fi
done

CONST_ETC_CONFIG_OPENCLASH=$(sha256sum "${DIR0}/${BASE_NAME}.etc_config_openclash.const" 2>/dev/null | awk '{print $1}'); declare -r CONST_ETC_CONFIG_OPENCLASH
if [ "$CONST_ETC_CONFIG_OPENCLASH" != "ea9a93132a9fc2ba28d5c21dcd2e0668088c78fbdded072348ad5c9628f58609" ]; then
    tee_echo "\tThe SHA256 of file \"${DIR0}/${BASE_NAME}.etc_config_openclash.const\" is incorrect, please check"
    singleton_clean_up 1
fi

declare -i STATUS_CODE=-1
declare -i bashReturn=-1
#STATUS_CODE=$(curl --output /dev/null --silent --head --write-out "%{http_code}" "http://127.0.0.1)
#if (( STATUS_CODE != 200 )); then
# https://unix.stackexchange.com/questions/86556/testing-remote-tcp-port-using-telnet-by-running-a-one-line-command
(( bashReturn=$(bash -c 'exec 3<> /dev/tcp/127.0.0.1/80;echo $?' 2>/dev/null) ))
if (( bashReturn != 0 )); then
    tee_echo "\tWeb service \"http://127.0.0.1\" is not started"
    singleton_clean_up 1
fi

(( STATUS_CODE=$(curl --output /dev/null --silent --head --write-out "%{http_code}" "$EXISTENTIAL_CONFIGs") ))
if (( STATUS_CODE != 200 )); then
    tee_echo "\tWeb service \"$EXISTENTIAL_CONFIGs\" is not started"
    singleton_clean_up 1
fi

# https://unix.stackexchange.com/questions/86556/testing-remote-tcp-port-using-telnet-by-running-a-one-line-command
(( bashReturn=$(bash -c 'exec 3<> /dev/tcp/127.0.0.1/'$CVT_PORT';echo $?' 2>/dev/null) ))
if (( bashReturn != 0 )); then
    tee_echo "Service \"subconverter:${CVT_PORT}\" is not started!"
    singleton_clean_up 1
fi

unset STATUS_CODE dir EXISTING_DIRs EXISTING_FILEs aExsFile CONST_ETC_CONFIG_OPENCLASH bashReturn &>/dev/null

declare -p > phaseVars6.txt
tee_echo "Start running the feedback subsystem"
###############################################################################
## 开始运行节点链接检测反馈子系统 #############################################
###############################################################################
fnFeedbackSubsystem "${ACCEPTABLE_DAYs}" "${DIR0}/${BASE_NAME}.urls.constrict"
python "${DIR0}/${BASE_NAME}.SortCsvByFiled.py" "-i${DIR0}/${BASE_NAME}.urls.constrict" "-o${DIR0}/${BASE_NAME}.urls.constrict" -x1
ASSERT "[ -f \"${DIR0}/${BASE_NAME}.urls.constrict\" ]" "The generated file \"${DIR0}/${BASE_NAME}.urls.constrict\" does not exist."

tee_echo "Check for duplicate 'configuration names'"
###############################################################################
## 检查是否有重复的『配置名』##################################################
###############################################################################
declare -a clashConfigNames=()
declare -a arrSubscri=()
readarray -t arrSubscri < <(cat "${DIR0}/${BASE_NAME}.urls.constrict" | sed -e 's/[[:space:]]*#.*//' -e '/^[[:space:]]*$/d')
declare -i subsSize=${#arrSubscri[@]}
if (( subsSize <= 0 )); then
    tee_echo "\tSubscription configuration item count is 0"
    singleton_clean_up 1
fi
for (( j=0; j<subsSize; j++ )); do
    declare subscri=${arrSubscri[$j]}
    declare -a arrSplit=(${subscri//,/ })

    declare split0=${arrSplit[0]}
    declare split1=${arrSplit[1]}
    declare split2=${arrSplit[2]}
    split0=$(echo "${split0}" | xargs)
    split1=$(echo "${split1}" | xargs)
    split2=$(echo "${split2}" | xargs)

   #if [[ -z "${split0}" || -z "${split1}" || -n "${split2}" ]]; then
    if [[ -z "${split0}" || -z "${split1}" ]]; then
        tee_echo "\tLine format error:\n\t\t${subscri}"
        singleton_clean_up 1
    fi

    declare configFNameDotExtension=${split1}
    # https://stackoverflow.com/questions/965053/extract-filename-and-extension-in-bash
    declare configFName="${configFNameDotExtension%.*}"
    # https://www.google.com/search?q=bash+trim+string&pws=0&gl=us&gws_rd=cr
    clashConfigNames[j]=$(echo "${configFName}" | xargs)
done

unset arrSplit configFName configFNameDotExtension split0 split1 split2 subscri &>/dev/null

declare -A uniqClashConfigNames=()
declare ip
for ip in "${clashConfigNames[@]}"; do uniqClashConfigNames[$ip]=0; done
if (( ${#uniqClashConfigNames[@]} < ${#clashConfigNames[@]} )); then
    tee_echo "\tItems with counts (duplicates have count > 1):"
    printf "%s\n" "${clashConfigNames[@]}" | sort | uniq -c | sed '/^      1 /d' | sed 's/^/\t /' | tee -a "${DIR0}/${BASE_NAME}.log"
    singleton_clean_up 1
fi

unset clashConfigNames arrSubscri ip subsSize uniqClashConfigNames &>/dev/null

declare -p > phaseVars7.txt
tee_echo "Check for available domain name servers"
###############################################################################
## 检查有否可用并且是最快的域名服务器 #########################################
###############################################################################
declare DIRECT_DNS=''
if ! [ -f "${DIR0}/collectdns3gsearch.result.txt" ]; then
    declare -r -a dnsServers=("211.136.192.6"
                              "211.139.136.68"
                              "114.114.114.114"
                              "114.114.115.115"
                              "223.5.5.5"
                              "223.6.6.6"
                              "119.29.29.29"
                              "1.2.4.8"
                              "210.2.4.8"
                              "114.114.114.119"
                              "114.114.115.119"
                              "211.138.180.2"
                              "211.138.180.3"
                              "211.136.20.203")
    DIRECT_DNS=$( seleFastestDns "qq.com" "${dnsServers[@]}" )
else
    DIRECT_DNS=$( ExternalDns "${DIR0}/collectdns3gsearch.result.txt" 100 )
fi

if [ -z "${DIRECT_DNS}" ]; then
    tee_echo "\tNo available DNS."; singleton_clean_up 1;
fi

declare -r DIRECT_DNS

tee_echo "If the intranet is down, cancel the subscription."
###############################################################################
## 如果连内网都已宕机，那么就取消此次的订阅 ###################################
###############################################################################
declare -a arrSpeedTestResult=()
readarray -t arrSpeedTestResult < <( wget --no-check-certificate -p -O/dev/null "http://www.baidu.com" --dns-timeout=10 --connect-timeout=10 --read-timeout=10 --tries=3 --waitretry=4 2>&1 | grep -o "[0-9.]\\+ [KM]*B/s" )
declare -i speedSize=${#arrSpeedTestResult[@]}
if (( speedSize <= 0 )); then
    tee_echo "\tThe Baidu is NOT available. Exit this time."
    singleton_clean_up 1
fi
unset arrSpeedTestResult speedSize

#    tee_echo "If the external network is still available, cancel the subscription."
#    ###############################################################################
#    ## 如果外网尚且可用，那么就取消此次的订阅 #####################################
#    ###############################################################################
#    readarray -t arrSpeedTestResult < <( wget --no-check-certificate -p -O/dev/null "http://www.youtube.com" --dns-timeout=10 --connect-timeout=10 --read-timeout=10 --tries=3 --waitretry=4 2>&1 | grep -o "[0-9.]\\+ [KM]*B/s" )
#    speedSize=${#arrSpeedTestResult[@]}
#    if (( speedSize <= 0 )); then
#        tee_echo "\tThe Youtube is still available. Exit this time."
#        singleton_clean_up 1
#    fi
#    unset arrSpeedTestResult speedSize

tee_echo "Download the subscribed raw data to local ${DATA_DIR}/original after a maximum of 5 attempts."
###############################################################################
## 最多尝试5次，把所订阅的原始的数据下载到本地${DATA_DIR}/original ############
###############################################################################
# https://stackoverflow.com/questions/62021429/why-does-command-line-rm-not-accept-quotation-marks-for-directories-with-spaces
if [ -f "${DIR0}/${BASE_NAME}.loop"6 ]; then
    mv -f "${DIR0}/${BASE_NAME}.loop"6 "${DIR0}/loop6.bak/${BASE_NAME}.loop6.$(date -d @${TIMEBEGIN} +%Y%m%d_%H%M%S)" &>/dev/null
    tar_old_files "${DIR0}/loop6.bak/${BASE_NAME}.backup.loop6" "${DIR0}/loop6.bak/${BASE_NAME}.loop6" 2 1000
fi

rm -f "${DIR0}/${BASE_NAME}.loop"? &>/dev/null
cp -f "${DIR0}/${BASE_NAME}.urls.constrict" "${DIR0}/${BASE_NAME}.loop1" &>/dev/null
rm -f "${DIR0}/${BASE_NAME}.127.urls" &>/dev/null

declare -p > phaseVars8.txt
for (( i=1; i<=5; i++ )); do
    tee_echo "Loop${i}"
    if ! [ -f "${DIR0}/${BASE_NAME}.loop$i" ]; then break; fi

    # https://unix.stackexchange.com/questions/485221/read-lines-into-array-one-element-per-line-using-bash
    # https://www.google.com/search?q=bash+read+line+except+comment&pws=0&gl=us&gws_rd=cr
    declare -a arrSubscri=()
    readarray -t arrSubscri < <(cat "${DIR0}/${BASE_NAME}.loop$i" | sed -e 's/[[:space:]]*#.*//' -e '/^[[:space:]]*$/d' )
    declare -i subsSize=${#arrSubscri[@]}
    if (( subsSize <= 0 )); then break; fi

    (( j=i+1 ))
    declare subscri
    for subscri in "${arrSubscri[@]}"; do
        # https://stackoverflow.com/questions/918886/how-do-i-split-a-string-on-a-delimiter-in-bash
        declare -a arrSplit=(${subscri//,/ })
        # https://www.google.com/search?q=bash+trim+string&pws=0&gl=us&gws_rd=cr
        declare url; url=$(echo "${arrSplit[0]}" | xargs)
        declare fname; fname=$(echo "${arrSplit[1]}" | xargs)
		declare tobe_sliced; tobe_sliced=$(echo "${arrSplit[2]}" | xargs)

        tee_echo2 "$(GetTitle "${fname}" 60)"

        if ! wget --no-check-certificate --spider "${url}" 2>/dev/null; then
            echo "${url},${fname}" >> "${DIR0}/${BASE_NAME}.loop$j"
            continue
        fi

        wget --no-check-certificate --dns-timeout=10 --connect-timeout=10 --read-timeout=30 --tries=2 "${url}" -O"${DATA_DIR}/original/${fname}.tmp"
        if ! [[ $? -eq 0 && -f "${DATA_DIR}/original/${fname}.tmp" ]]; then
            echo "${url},${fname}" >> "${DIR0}/${BASE_NAME}.loop$j"
            continue
        fi

        declare -i thisFileSize; thisFileSize=$(get_file_size "${DATA_DIR}/original/${fname}.tmp")
        if ! (( 0 < thisFileSize )); then
            tee_echo "\tThe size of URL \"${url}\" is zero"
            echo "$(date -d @${TIMEBEGIN} +%Y%m%d_%H%M%S) ${url},${fname}" >> "${DIR0}/${BASE_NAME}.0size"
            continue
        fi

        declare oldHash; oldHash=$(sha256sum "${DATA_DIR}/original/${fname}" 2>/dev/null | awk '{print $1}')
        declare newHash; newHash=$(sha256sum "${DATA_DIR}/original/${fname}.tmp" 2>/dev/null | awk '{print $1}')
        if [[ "$newHash" == "$oldHash" ]]; then
            # https://stackoverflow.com/questions/16391208/print-a-files-last-modified-date-in-bash
            declare -i oldFiletime; oldFiletime=$(date -r "${DATA_DIR}/original/${fname}" +%s)
            declare -i nowDatetime=TIMEBEGIN
            [[ $((nowDatetime - oldFiletime)) -gt $((ACCEPTABLE_DAYs*24*60*60)) ]] && bTooOldFile=true || bTooOldFile=false
            if $bTooOldFile; then
                tee_echo "\tFile \"${url}\" is too old and has NOT been updated for more than ${ACCEPTABLE_DAYs} days"
                echo "$(date -d @${TIMEBEGIN} +%Y%m%d_%H%M%S) ${url},${fname}" >> "${DIR0}/${BASE_NAME}.oldsubs"
                continue
            fi
        else
            mv -f "${DATA_DIR}/original/${fname}.tmp" "${DATA_DIR}/original/${fname}" &>/dev/null
        fi

        if [[ -z "${tobe_sliced}" ]]; then
            echo "${WEB_ORIG_DAT}/${fname},${fname}" >> "${DIR0}/${BASE_NAME}.127.urls"
        else
            declare targetDisasFPath="${DATA_DIR}/original/${fname}"

            # If the file is base64 encoded...
            rm -f "${DATA_DIR}/original/${fname}.base64decode.result" &>/dev/null
            if base64 --decode --ignore-garbage "${targetDisasFPath}" > "${DATA_DIR}/original/${fname}.base64decode.result" 2>/dev/null; then
                declare attachmenttype; attachmenttype=$(file -i "${DATA_DIR}/original/${fname}.base64decode.result" | cut -d' ' -f2)
                if [[ "${attachmenttype}" == "text/plain;" ]]; then
                    targetDisasFPath="${DATA_DIR}/original/${fname}.base64decode.result"
                else
                    rm -f "${DATA_DIR}/original/${fname}.base64decode.result" &>/dev/null
                fi
            else
                rm -f "${DATA_DIR}/original/${fname}.base64decode.result" &>/dev/null
            fi

            # If it is a YAML file format ...
            # https://fabianlee.org/2024/06/22/yq-validate-yaml-syntax
            if yq --exit-status 'tag == "!!map" or tag== "!!seq"' "${targetDisasFPath}" &>/dev/null; then
                # Slicing the node data of yaml
                declare -a arrSliceYaml=()
                readarray -t arrSliceYaml < <( python "${DIR0}/${BASE_NAME}.sliceyaml.py" "-i${targetDisasFPath}" "-o${DATA_DIR}/slice" "-f${fname}" -z${SLICE_SIZE} )
                if (( ${#arrSliceYaml[@]} )) && [ -f "${DATA_DIR}/slice/${arrSliceYaml[0]}" ]; then
                    declare aSlice
                    for aSlice in "${arrSliceYaml[@]}"; do
                        ASSERT "[ -f \"${DATA_DIR}/slice/${aSlice}\" ]" "File \"${DATA_DIR}/slice/${aSlice}\" that should exist does not exist"
                        echo "${WEB_SLIC_DAT}/${aSlice},${aSlice}" >> "${DIR0}/${BASE_NAME}.127.urls"
                    done
                fi
            else
                # Slicing the node data of v2ray
                declare -i lineNo=1
                declare -i fileNo=1
                declare -a v2rayLines=()
                readarray -t v2rayLines < <(cat "${targetDisasFPath}" | sort -u)
                declare v2rayLine
                for v2rayLine in "${v2rayLines[@]}"; do
                    v2rayLine=$(trimstring "${v2rayLine}")
                    if ! [[ ${v2rayLine} == \#* || ${v2rayLine} == "ss://"* ]]; then
                        if (( lineNo % SLICE_SIZE == 1 )); then
                            declare newSubFName; newSubFName=${fname}.$(printf %05d ${fileNo}).txt
                            echo "${WEB_SLIC_DAT}/${newSubFName},${newSubFName}" >> "${DIR0}/${BASE_NAME}.127.urls"
                            rm -f "${DATA_DIR}/slice/${newSubFName}" &>/dev/null
                            echo "$v2rayLine" > "${DATA_DIR}/slice/${newSubFName}"
                            ((fileNo++))
                        else
                            echo "$v2rayLine">> "${DATA_DIR}/slice/${newSubFName}"
                        fi
                        ((lineNo++))
                    fi
                done
            fi
        fi

    done
    rm -f "${DATA_DIR}/original/"*".tmp" &>/dev/null
done

unset subscri subsSize arrSubscri arrSplit aSlice arrSliceYaml attachmenttype bTooOldFile fileNo fname lineNo newHash newSubFName nowDatetime oldFiletime oldHash targetDisasFPath thisFileSize tobe_sliced url v2rayLine v2rayLines &>/dev/null

declare -p > phaseVars9.txt
tee_echo "Convert data files that 'cannot be subscribed to via Openclash' to ${DATA_DIR}/pass2subconverter using base64 encoding."
###############################################################################
## 把哪些『不能“通过Openclash进行订阅”』的数据文件进行base64的编码转换到${DATA_DIR}/pass2subconverter
###############################################################################
rm -f "${DIR0}/${BASE_NAME}.127.pass2subconverter.urls" &>/dev/null
declare -a arrSubscri=()
readarray -t arrSubscri < <(cat "${DIR0}/${BASE_NAME}.127.urls")

if [ ${#arrSubscri[@]} -le 0 ]; then
    tee_echo "\tNo valid download, program exits.!"
    singleton_clean_up 1
fi

declare subscri
for subscri in "${arrSubscri[@]}"; do
    declare -a arrSplit=(${subscri//,/ })
    declare fname=${arrSplit[1]}
    declare url127=${arrSplit[0]}
    declare folderName=$( tweezers_original_folder_name "${url127}" )
    declare operation="ln"
    ASSERT "[ -f \"${DATA_DIR}/${folderName}/${fname}\" ]" "File \"${DATA_DIR}/${folderName}/${fname}\" that should exist does not exist"
    rm -f "${DATA_DIR}/${folderName}/${fname}.base64decode.result" &>/dev/null
    if base64 --decode --ignore-garbage "${DATA_DIR}/${folderName}/${fname}" > "${DATA_DIR}/${folderName}/${fname}.base64decode.result" 2>/dev/null; then
        declare attachmenttype; attachmenttype=$(file -i "${DATA_DIR}/${folderName}/${fname}.base64decode.result" | cut -d' ' -f2)
        if [[ "${attachmenttype}" == "text/plain;" ]]; then
            # https://fabianlee.org/2024/06/22/yq-validate-yaml-syntax
            if yq --exit-status 'tag == "!!map" or tag== "!!seq"' "${DATA_DIR}/${folderName}/${fname}.base64decode.result" &>/dev/null; then
                ln -sf "${DATA_DIR}/${folderName}/${fname}.base64decode.result" "${DATA_DIR}/pass2subconverter/${fname}" &>/dev/null
            else
                rm -f "${DATA_DIR}/${folderName}/${fname}.base64decode.result" &>/dev/null
                ln -sf "${DATA_DIR}/${folderName}/${fname}" "${DATA_DIR}/pass2subconverter/${fname}" &>/dev/null
            fi
        else
            rm -f "${DATA_DIR}/${folderName}/${fname}.base64decode.result" &>/dev/null
            ln -sf "${DATA_DIR}/${folderName}/${fname}" "${DATA_DIR}/pass2subconverter/${fname}" &>/dev/null
        fi
    else
        rm -f "${DATA_DIR}/${folderName}/${fname}.base64decode.result" &>/dev/null
        if [[ "${fname}" == *.yaml || "${fname}" == *.yml ]] || yq --exit-status 'tag == "!!map" or tag== "!!seq"' "${DATA_DIR}/${folderName}/${fname}" &>/dev/null; then
            ln -sf "${DATA_DIR}/${folderName}/${fname}" "${DATA_DIR}/pass2subconverter/${fname}"  &>/dev/null
        else
            rm -f "${DATA_DIR}/pass2subconverter/${fname}" &>/dev/null
            base64 -w0 "${DATA_DIR}/${folderName}/${fname}" > "${DATA_DIR}/pass2subconverter/${fname}"
            operation="base64"
        fi
    fi
    ASSERT "[[ $? -eq 0 ]]" "Operation \"${operation}\" on file \"${DATA_DIR}/${folderName}/${fname}\" failed"
    echo "${WEB_PASS2SUBCONVERTER}/${fname},${fname}" >> "${DIR0}/${BASE_NAME}.127.pass2subconverter.urls"
done

unset arrSubscri attachmenttype arrSplit subscri fname url127 folderName operation &>/dev/null

declare -p > phaseVarsA.txt
tee_echo "Check if the configuration file passes Mihomo's validity check."
###############################################################################
## 生成 "${DATA_DIR}/filterout_snioff/* #######################################
##***************************************************************************##
## 之所以有这么一节代码的插入，是因为经过clash/mihomo核心的订阅检测过程之后，##
## 开始应用之于运行的时刻，有错误报告说该yaml譬如41.yaml中有sni给出bool类型的##
## 值。clash/mihomo核心检测认为sni: off是布尔值的表达。WTF！###################
###############################################################################
# # test coding 1/2
# read -p "Press enter to continue"
# cp -f "/xyH.tmp/aaa/H087-freev2.txt" "/www/Hxy/openclash/pass2subconverter/H087-freev2.txt"
# cp -f "/xyH.tmp/aaa/H120-emzclash.txt" "/www/Hxy/openclash/pass2subconverter/H120-emzclash.txt"
# read -p "Press enter to continue"
if [ ! -f "${DIR0}/${BASE_NAME}.127.pass2subconverter.urls" ]; then
    tee_echo "\tFile \"${DIR0}/${BASE_NAME}.127.pass2subconverter.urls\" not found!"
    singleton_clean_up 1
fi

declare -a arrSubscri=()
readarray -t arrSubscri < <(cat "${DIR0}/${BASE_NAME}.127.pass2subconverter.urls")
declare -i subsSize=${#arrSubscri[@]}
if (( subsSize <= 0 )); then
    tee_echo "\tThe number of PASS2SUBCONVERTERS is zero.!"
    singleton_clean_up 1
fi

rm -f "${DIR0}/${BASE_NAME}.snioff.urls" &>/dev/null
for (( j=0; j<subsSize; j++ )); do
    # subscri
    declare subscri=${arrSubscri[$j]}

    # url, configFNameDotExtension
    declare -a arrSplit=(${subscri//,/ })
    declare url=${arrSplit[0]}
    declare configFNameDotExtension=${arrSplit[1]}

    # pass2subfname
    declare pass2subfname; pass2subfname=$( tweezers_pass2subconverter_fname "${url}" )

    # beEdited
    declare beEdited=false

    if base64 --decode --ignore-garbage "${DATA_DIR}/pass2subconverter/${pass2subfname}" > "${DATA_DIR}/filterout_snioff/${pass2subfname}.base64decode.result" 2>/dev/null; then
        # https://unix.stackexchange.com/questions/172464/check-if-a-file-is-a-text-file-in-bash
        declare attachmenttype; attachmenttype=$(file -i "${DATA_DIR}/filterout_snioff/${pass2subfname}.base64decode.result" | cut -d' ' -f2)
        if [[ "${attachmenttype}" == "text/plain;" ]]; then
            if phuck_sni_error "${DATA_DIR}/filterout_snioff/${pass2subfname}.base64decode.result" "${DATA_DIR}/filterout_snioff/${pass2subfname}"; then
                beEdited=true
            fi
        else
            rm -f "${DATA_DIR}/filterout_snioff/${pass2subfname}.base64decode.result" &>/dev/null
        fi
    else
        rm -f "${DATA_DIR}/filterout_snioff/${pass2subfname}.base64decode.result" &>/dev/null
        if phuck_sni_error "${DATA_DIR}/pass2subconverter/${pass2subfname}" "${DATA_DIR}/filterout_snioff/${pass2subfname}"; then
            beEdited=true
        fi
    fi

    if $beEdited; then
        echo "${WEB_FILTEROUT_SNIOFF}/${pass2subfname},${configFNameDotExtension}" >> "${DIR0}/${BASE_NAME}.snioff.urls"
    else
        echo "${subscri}" >> "${DIR0}/${BASE_NAME}.snioff.urls"
    fi
done
# # test coding 2/2
# exit 0

unset attachmenttype arrSubscri url configFNameDotExtension subscri subsSize arrSplit beEdited pass2subfname &>/dev/null

declare -p > phaseVarsB.txt
tee_echo "Generate '${DIR0}/${BASE_NAME}.etc_config_openclash.mutable'."
###############################################################################
## 生成 "${DIR0}/${BASE_NAME}.etc_config_openclash.mutable" ###################
###############################################################################
if [ ! -f "${DIR0}/${BASE_NAME}.snioff.urls" ]; then
    tee_echo "\tFile \"${DIR0}/${BASE_NAME}.snioff.urls\" not found!"
    singleton_clean_up 1
fi

rm -f "${DIR0}/${BASE_NAME}.etc_config_openclash.mutable" &>/dev/null
echo -e "\toption config_path 'PLACEHOLDER_ACTIVE_OPENCLASH_CONFIG_PATH'\n" >> "${DIR0}/${BASE_NAME}.etc_config_openclash.mutable"
echo -e "\toption custom_domain_dns_server '${DIRECT_DNS}'\n" >> "${DIR0}/${BASE_NAME}.etc_config_openclash.mutable"

declare -a clashConfigNames=()
declare -a arrSubscri=()
readarray -t arrSubscri < <(cat "${DIR0}/${BASE_NAME}.snioff.urls")
declare -i subsSize=${#arrSubscri[@]}
tee_echo "\tsubsSize:${subsSize}"

if (( subsSize <= 0 )); then
    tee_echo "\tThe number of PASS2SUBCONVERTERS is zero.!"
    singleton_clean_up 1
fi

for (( j=0; j<subsSize; j++ )); do
    declare subscri=${arrSubscri[$j]}
    declare arrSplit=(${subscri//,/ })
    declare url=${arrSplit[0]}
    declare configFNameDotExtension=${arrSplit[1]}
    if ! [[ "${configFNameDotExtension}" == *.yaml || "${configFNameDotExtension}" == *.yml ]]; then
        declare url_uhttpd=$(urlencode "${url}")
        url="${CONVERTER}/sub?target=clashr&url=${url_uhttpd}"
    fi
    # https://stackoverflow.com/questions/965053/extract-filename-and-extension-in-bash
    declare configFName="${configFNameDotExtension%.*}"
    # https://www.google.com/search?q=bash+trim+string&pws=0&gl=us&gws_rd=cr
    clashConfigNames[j]=$(echo "${configFName}" | xargs)
    # https://stackoverflow.com/questions/525872/echo-tab-characters-in-bash-script
    {
        echo -e "config config_subscribe"
        echo -e "\toption sub_ua 'clash.meta'"
        echo -e "\toption sub_convert '0'"
        echo -e "\toption enabled '1'"
        echo -e "\toption name '${clashConfigNames[${j}]}'"
        echo -e "\toption address '${url}'"
        echo -e ""
    } >> "${DIR0}/${BASE_NAME}.etc_config_openclash.mutable"
done
unset arrSubscri subsSize configFName subscri arrSplit url configFNameDotExtension url_uhttpd

###############################################################################
declare -i optNameSize=${#clashConfigNames[@]}
ASSERT "[ $optNameSize -gt 0 ]" "The count of configuration items must be greater than 0."
FINAL1=${clashConfigNames[0]}
if (( 1 < ${#clashConfigNames[@]} )); then
    FINAL1=$(combine_subscri "1" "${clashConfigNames[@]}")
fi
declare -r FINAL1

###############################################################################
sed -i "s#PLACEHOLDER_ACTIVE_OPENCLASH_CONFIG_PATH#${DIR0}\/config\/${FINAL1}.yaml#g" "${DIR0}/${BASE_NAME}.etc_config_openclash.mutable"

###############################################################################
# "${DIR0}/${BASE_NAME}.cfg"
rm -f "${DIR0}/${BASE_NAME}.cfg" &>/dev/null
cat "${DIR0}/${BASE_NAME}.etc_config_openclash.const"   >  "${DIR0}/${BASE_NAME}.cfg"
cat "${DIR0}/${BASE_NAME}.etc_config_openclash.mutable" >> "${DIR0}/${BASE_NAME}.cfg"

###############################################################################
# "/etc/config/openclash"
mv -f "/etc/config/openclash" "/etc/config/openclash.$(date -d @${TIMEBEGIN} +%Y%m%d_%H%M%S)" &>/dev/null
cp -f "${DIR0}/${BASE_NAME}.cfg" "/etc/config/openclash" &>/dev/null

###############################################################################
#SC2012 (info): Use find instead of ls to better handle non-alphanumeric filenames {{
#FNAME_MOST_RECENT_YAML=$(ls "${DIR0}/config" -t | head -n 1); declare -r FNAME_MOST_RECENT_YAML
#
# https://www.google.com/search?q=openwrt+%E6%9F%A5%E8%AF%A2+%E6%96%87%E4%BB%B6+%E5%88%9B%E5%BB%BA+%E6%97%B6%E9%97%B4
# https://www.google.com/search?q=openwrt+bash+%E5%AF%B9find%E7%BB%93%E6%9E%9C%E7%9A%84%E6%96%87%E4%BB%B6%E6%8C%89%E5%88%9B%E5%BB%BA%E6%97%B6%E9%97%B4%E8%BF%9B%E8%A1%8C%E6%8E%92%E5%BA%8F
# https://superuser.com/questions/294161/unix-linux-find-and-sort-by-date-modified
# https://www.google.com/search?q=openwrt+find+%E6%9C%89%E6%B2%A1%E6%9C%89+%22-printf%22
# https://superuser.com/questions/1192960/how-do-i-use-find-and-execute-a-command-for-each-file-in-bash-shell
# "opkg install coreutils-stat"
FNAME_MOST_RECENT_YAML=$(find "${DIR0}/config" -type f -exec stat -c '%Y %n' {} \; | sort -n -r | cut -d' ' -f2- | head -n 1); FNAME_MOST_RECENT_YAML=$(basename "${FNAME_MOST_RECENT_YAML}"); declare -r FNAME_MOST_RECENT_YAML
# }}
if ! [ -z "${FNAME_MOST_RECENT_YAML}" ]; then
    cp -f "${DIR0}/config/${FNAME_MOST_RECENT_YAML}" "${DIR0}/myamlbak/${FNAME_MOST_RECENT_YAML}"
fi

unset clashConfigNames optNameSize DIRECT_DNS &>/dev/null

declare -p > phaseVarsC.txt
tee_echo "Package redundant config Openclash files. Only 5 external files are left."
###############################################################################
## 打包多余的config openclash文件。外头只留5个 ################################
###############################################################################
tar_old_files "/etc/config/backup.openclash" "/etc/config/openclash."  2 1000
tar_old_files "${DIR0}/yamls"                "${DIR0}/*.yaml"          2 1000
tar_old_files "${DIR0}/wget.log"             "${DIR0}/wget-log.[0-9]*" 1 1000
tar_old_files "${DIR0}/config/config_yamls"  "${DIR0}/config/*.yaml."  0 1000

###############################################################################
## 避免使用了NNN.yaml们的旧文件（总有订阅通不过Openclash的检查） ##############
###############################################################################
find "${DIR0}/config" -maxdepth 1 -type f -regex '.*/[0-9]*$*.ya\?ml' -exec rm {} \;

declare -p > phaseVarsD.txt
tee_echo "Restart Openclash."
###############################################################################
## 重启 openclash #############################################################
###############################################################################
rm -f "${DIR0}/${FINAL1}.yaml" &>/dev/null
# "/etc/init.d/openclash" restart &>/dev/null
/usr/share/openclash/openclash.sh &>/dev/null

###############################################################################
## 如果启动失败...fuckoffsnioff的细作都干过了，看起来Mihomo的订阅合并有毛病 ###
###############################################################################
OC_PORT=$(uci get "openclash.config.cn_port"); declare -ri OC_PORT
ASSERT "isdigit \"${OC_PORT}\"" "The console port specified in the OpenClash configuration must be a digit."
declare -i counter=0
# https://www.google.com/search?q=bash+%E9%80%BB%E8%BE%91%E8%BF%90%E7%AE%97+%E7%BB%93%E5%90%88+%E6%98%AF%E4%B8%8D%E6%98%AF%E7%94%A8%E6%8B%AC%E5%8F%B7&pws=0&gl=us&gws_rd=cr
tee_echo "Waiting for Clash to start"
until { [ -s "${DIR0}/${FINAL1}.yaml" ] && pgrep -x "${DIR0}/clash" &>/dev/null && nc -z "127.0.0.1" "${OC_PORT}"; } || [ $counter -gt 180 ]; do sleep 1; ((counter++)); done
tee_echo "Stop waiting for Clash to start"
if ! { ( pgrep -x "${DIR0}/clash" &>/dev/null ) && ( nc -z "127.0.0.1" "${OC_PORT}" ); }; then
    uci set openclash.config.enable='1'
    uci commit openclash
    tee_echo "Perhaps there is an error with Mihomo's subscription merging"

    # https://www.baeldung.com/linux/single-quote-within-single-quoted-string
    if    grep -q  'sni: off,'     "${DIR0}/config/${FINAL1}.yaml" &>/dev/null \
       || grep -q $'sni: \'off\',' "${DIR0}/config/${FINAL1}.yaml" &>/dev/null \
       || grep -q  'sni: "off",'   "${DIR0}/config/${FINAL1}.yaml" &>/dev/null \
       || grep -q  'sni: off$'     "${DIR0}/config/${FINAL1}.yaml" &>/dev/null \
       || grep -q $'sni: \'off\'$' "${DIR0}/config/${FINAL1}.yaml" &>/dev/null \
       || grep -q  'sni: "off"$'   "${DIR0}/config/${FINAL1}.yaml" &>/dev/null \
    ; then
        sed -i -e  's/sni: off,/sni: fuck\.off,/g'         "${DIR0}/config/${FINAL1}.yaml" &>/dev/null
        sed -i -e $'s/sni: \'off\',/sni: \'fuck\.off\',/g' "${DIR0}/config/${FINAL1}.yaml" &>/dev/null
        sed -i -e  's/sni: "off",/sni: "fuck\.off",/g'     "${DIR0}/config/${FINAL1}.yaml" &>/dev/null
        sed -i -e  's/sni: off$/sni: fuck\.off/g'          "${DIR0}/config/${FINAL1}.yaml" &>/dev/null
        sed -i -e $'s/sni: \'off\'$/sni: \'fuck\.off\'/g'  "${DIR0}/config/${FINAL1}.yaml" &>/dev/null
        sed -i -e  's/sni: "off"$/sni: "fuck\.off"/g'      "${DIR0}/config/${FINAL1}.yaml" &>/dev/null

        tee_echo "Modify '/etc/config/openclash' to trigger a full restart of Mihomo."
        sed -i '1i' /etc/config/openclash &>/dev/null
        /etc/init.d/openclash start &>/dev/null && sleep 5
        tee_echo "Restarted it after fixing the configuration editing error."
    fi
fi
unset counter &>/dev/null

declare -p > phaseVarsE.txt
declare -i counter=0
tee_echo "Waiting for Clash to start"
until { [ -s "${DIR0}/${FINAL1}.yaml" ] && pgrep -x "${DIR0}/clash" &>/dev/null && nc -z "127.0.0.1" "${OC_PORT}"; } || [ $counter -gt 180 ]; do sleep 1; ((counter++)); done
tee_echo "Stop waiting for Clash to start"
if ! { ( pgrep -x "${DIR0}/clash" &>/dev/null ) && ( nc -z "127.0.0.1" "${OC_PORT}" ); }; then
    uci set openclash.config.enable='1'
    uci commit openclash
    tee_echo "After correcting the SNI, the startup still failed. Reverting to the old configuration now."
    mv -f "${DIR0}/myamlbak/${FNAME_MOST_RECENT_YAML}" "${DIR0}/config/${FINAL1}.yaml" &>/dev/null
    sed -i '1i' /etc/config/openclash &>/dev/null
    /etc/init.d/openclash start &>/dev/null && sleep 5
fi
unset counter &>/dev/null

declare -i counter=0
tee_echo "Waiting for Clash to start"
until { [ -s "${DIR0}/${FINAL1}.yaml" ] && pgrep -x "${DIR0}/clash" &>/dev/null && nc -z "127.0.0.1" "${OC_PORT}"; } || [ $counter -gt 180 ]; do sleep 1; ((counter++)); done
tee_echo "Stop waiting for Clash to start"
if ! { ( pgrep -x "${DIR0}/clash" &>/dev/null ) && ( nc -z "127.0.0.1" "${OC_PORT}" ); }; then
    uci set openclash.config.enable='1'
    uci commit openclash
    tee_echo "Restored the old configuration, but it still failed to start."
fi

unset counter &>/dev/null

declare -p > phaseVarsF.txt
tee_echo "Main program finishes running."
###############################################################################
## 主程序运行结束，程序运行单例清场 ###########################################
###############################################################################
singleton_clean_up 0

exit 0
# HELPER FUNCTIONS #

###############################################################################
######################### function: is_not_running ############################
###############################################################################
function is_not_running () {
    if ! flock -xn 3
    then
        local -r pid=$(cat "${F_PID}")
        ASSERT "isdigit \"${pid}\"" "A PID must be a number."
        echo "${0} (PID: ${pid}) already running ..."
        return 1
    else
        echo ${$} > "${F_PID}"
        return 0
    fi
}

###############################################################################
######################### function: singleton_clean_up ########################
###############################################################################
function singleton_clean_up() {
    local -ri timeEnd=$(date +%s)
    local -ri total_seconds=timeEnd-TIMEBEGIN
    local -ri seconds=total_seconds%60
    local -ri minutes=$(( (total_seconds / 60) % 60 ))
    local -ri hours=total_seconds/3600
    printf -v formatted_string "%02d:%02d:%02d" "$hours" "$minutes" "$seconds"
    tee_echo "\tEnd: $(date -d @"${timeEnd}" +%Y%m%d_%H%M%S), time escaped:${formatted_string}"
    flock -u 3
    exec 4>&-
    rm -f "${F_LOCK}" &>/dev/null
    rm -f "${F_PID}" &>/dev/null
    exit "$1"
}

###############################################################################
######################### function: urlencode #################################
###############################################################################
function urlencode() {
    local -r old_lc_collate=$LC_COLLATE
    LC_COLLATE=C
    local -ri length="${#1}"
    local -i i=-1
    for (( i = 0; i < length; i++ )); do
        local c="${1:i:1}"
        case $c in
            [a-zA-Z0-9.~_-]) printf "%s" "$c" ;;
            ' ') printf "%%20" ;;
            *) printf "%%%02X" "'$c" ;;
        esac
    done
    LC_COLLATE=$old_lc_collate
}

###############################################################################
######################### function: get_file_size #############################
###############################################################################
function get_file_size() {
    local -r filepath="$1"
    ASSERT "[ -f \"${filepath}\" ]" "You cannot request the size of a file named \"${filepath}\" that does not exist."
    local -r size=$(wc -c < "${filepath}")
    ASSERT "isdigit \"${size}\"" "The return value \"${size}\" is the file size, which should be a number."
    echo "$size"
}

###############################################################################
######################### function: combine_subscri ###########################
###############################################################################
# https://askubuntu.com/questions/674333/how-to-pass-an-array-as-function-argument
function combine_subscri() {
    local depth="$1"
    shift

    ASSERT "isdigit \"${depth}\"" "The first parameter \"${depth}\", which specifies the depth, must be a number."

    local arr=("$@")
    local asize=${#arr[@]}
    local -ri groupCount=(asize+SUBCONVERTER_SLICE_SIZE-1)/SUBCONVERTER_SLICE_SIZE

    local -i i=-1
    local arrGroup=()
    for (( i = 0; i<groupCount; i++ )); do
        local -i begin=$((i*SUBCONVERTER_SLICE_SIZE))
        local -i thissize=0
        if (( SUBCONVERTER_SLICE_SIZE < asize-begin )); then
            (( thissize=SUBCONVERTER_SLICE_SIZE ))
        else
            (( thissize=asize-begin ))
        fi
        local -i end=begin+thissize

        local thisCombine="${EXISTENTIAL_CONFIGs}/${arr[${begin}]}.yaml"
        local -i j=-1
        for (( j = ++begin; j < end; j++ )); do
            thisCombine="${thisCombine}|${EXISTENTIAL_CONFIGs}/${arr[${j}]}.yaml"
        done
        local url_uhttpd; url_uhttpd=$(urlencode "${thisCombine}")
        local resultOptName="${depth}$((i+1))"
        arrGroup[i]="${resultOptName}"

        local fpathMuta="${DIR0}/${BASE_NAME}.etc_config_openclash.mutable"
        {
            echo -e "config config_subscribe"
            echo -e "\toption sub_ua 'clash.meta'"
            echo -e "\toption sub_convert '0'"
            echo -e "\toption enabled '1'"
            echo -e "\toption name '${resultOptName}'"
            echo -e "\toption address '${CONVERTER}/sub?target=clashr"`
                    `"&config=ACL4SSR_Online_Full_AdblockPlus.ini&emoji=true"`
                    `"&list=false&udp=true&tfo=true&scv=true&fdn=true"`
                    `"&enable_filter=true"`
                    `"&filter_script=function%20filter%28N%29%7Bif%28N.Type%3D%3D"`
                    `"%3D0%7C%7CN.Type%3D%3D%3D1%7C%7CN.Type%3D%3D%3D2%7C%7CN.Typ"`
                    `"e%3D%3D%3D3%7C%7CN.Type%3D%3D%3D4%7C%7CN.Type%3D%3D%3D6%7C%"`
                    `"7CN.Type%3D%3D%3D7%7C%7CN.Type%3D%3D%3D8%29%7Breturn%20true"`
                    `"%3B%7Dlet%20M%3DN.EncryptMethod%3Bif%28M%3D%3D%3Dnull%7C%7C"`
                    `"M.length%3D%3D%3D0%29%7Bif%28N.Type%3D%3D%3D1%29%7Breturn%2"`
                    `"0true%3B%7Dreturn%20false%3B%7Dlet%20C%3D%5B%27aes-128-cfb%"`
                    `"27%2C%27aes-128-ctr%27%2C%27aes-128-gcm%27%2C%27aes-192-cfb"`
                    `"%27%2C%27aes-192-ctr%27%2C%27aes-192-gcm%27%2C%27aes-256-cf"`
                    `"b%27%2C%27aes-256-ctr%27%2C%27aes-256-gcm%27%2C%27auto%27%2"`
                    `"C%27chacha20%27%2C%27chacha20-ietf%27%2C%27chacha20-ietf-po"`
                    `"ly1305%27%2C%27rc4-md5%27%2C%27xchacha20%27%2C%27xchacha20-"`
                    `"ietf-poly1305%27%5D%3Blet%20m%3DM.toLowerCase%28%29%3Bfor%2"`
                    `"8let%20i%3D0%3Bi%3CC.length%3Bi%2B%2B%29%7Bif%28m%3D%3D%3DC"`
                    `"%5Bi%5D%29%7Breturn%20false%3B%7D%7Dreturn%20true%3B%7D"`
                    `"&exclude=%28CN%7CHK%7CHong%20Kong%7CHongKong%7Cripaojiedian"`
                    `"%7Cv2cross%7C%E5%BB%A3%E6%9D%B1%7C%E5%B9%BF%E4%B8%9C%7C%E5%"`
                    `"8C%97%E4%BA%AC%7C%E7%94%B5%E6%8A%A5%7C%E7%94%B5%E6%8A%A5%E7"`
                    `"%BE%A4%7C%E8%AE%A2%E9%98%85%7C%E8%AE%A2%E9%98%85%E9%9A%8F%E"`
                    `"6%97%B6%E4%BC%9A%E5%A4%B1%E6%95%88%7C%E8%B4%B5%E5%B7%9E%7C%"`
                    `"E8%B2%B4%E5%B7%9E%7C%E6%9C%BA%E5%9C%BA%E6%8E%A8%E8%8D%90%7C"`
                    `"%E5%85%8D%E8%B4%B9%7C%E5%85%8D%E8%B4%B9VPN%7C%E6%97%A5%E6%9"`
                    `"C%9F%7C%E4%B8%8A%E6%B5%B7%7C%E9%A6%99%E6%B8%AF%7C%E7%A7%BB%"`
                    `"E5%8B%95%7C%E7%A7%BB%E5%8A%A8%7C%E4%B8%AD%E5%9C%8B%7C%E4%B8"`
                    `"%AD%E5%9B%BD%29"`
                    `"&url=${url_uhttpd}'"
            echo -e ""
        } >> "${fpathMuta}"
    done

    # https://askubuntu.com/questions/385528/how-to-increment-a-variable-in-bash
    ((depth++))

    if (( 1 < groupCount )); then
        echo "$(combine_subscri "${depth}" "${arrGroup[@]}")"
    else
        echo "${arrGroup[0]}"
    fi
}

###############################################################################
######################### function: ASSERT ####################################
###############################################################################
function ASSERT() {
    local -r condition="$1"
    local -r message="${2:-Assertion failed!}"

  # echo "$condition"
    if ! eval "$condition"; then
        fnStacktrace "failed: ${message}"
        singleton_clean_up 1
    fi
}
# -----------------------------------------------------------------------------
# # Test Case:
#     VALUE=10
#     ASSERT "[ $VALUE -eq 10 ]" "Value is not 10"
#
#     ANOTHER_VALUE=5
#     ASSERT "[ $ANOTHER_VALUE -gt 10 ]" "Another value is not greater than 10" # This will fail

###############################################################################
######################### function: tee_echo ##################################
###############################################################################
function tee_echo() {
    echo -e "$(date "+%Y-%m-%d %H:%M:%S $1")" | tee -a "${DIR0}/${BASE_NAME}.log"
}

function tee_echo2() {
    echo -e "\n\n\n"
    echo -e "$(date "+%Y-%m-%d %H:%M:%S $1")" | tee -a "${DIR0}/${BASE_NAME}.log"
}

###############################################################################
######################### function: tar_old_files #############################
###############################################################################
function tar_old_files() {
    # https://stackoverflow.com/questions/369758/how-to-trim-whitespace-from-a-bash-variable
    local -r                   tarFPath=$(echo "$1" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    local -r targetFPathMatchingPattern=$(echo "$2" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    local -r                   nOutside=$(echo "$3" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    local -r                   nReserve=$(echo "$4" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

    ASSERT "isdigit \"${nOutside}\"" "This parameter \"${nOutside}\" must be a number."
    ASSERT "isdigit \"${nReserve}\"" "This parameter \"${nReserve}\" must be a number."

    # {0/filetime0}  {coordA/filetimeA}          coordB/filetimeB}
    #   ^                   ^                          ^
    #   |-------------------------- bakSize ---------------------------------|
    #                                                  |<----- nOutside ---->|
    #                       |<-------------- nReserve ---------------------->|
    ASSERT "(( nReserve >= nOutside ))" "The number of files to be retained is less than the number of files to be left outside the package; this is incorrect."

    local -r folder1="$(dirname "${tarFPath}")"
    local -r folder2="$(dirname "${targetFPathMatchingPattern}")"
    ASSERT "[[ \"${folder1}\" == \"${folder2}\" ]]" "\"${folder1}\" and \"${folder2}\" must have the same parent folder"
    ASSERT "! [[ ${targetFPathMatchingPattern} == *\"${tarFPath}\"* || ${tarFPath} == *\"${targetFPathMatchingPattern}\"* ]]" "It must be ensured that \"${tarFPath}\" is not in the pattern matching of \"${targetFPathMatchingPattern}\""

    if [ -f "${tarFPath}.tar.gz" ]; then
        gzip -d "${tarFPath}.tar.gz" &>/dev/null
        ASSERT "[ ! -f \"${tarFPath}.tar.gz\" ]" "Failed to unzip file \"${tarFPath}.tar.gz\"."
        tar x -v -f "${tarFPath}.tar" -C "/" &>/dev/null
        ASSERT "[ -f \"${tarFPath}.tar\" ]" "tar's behavior towards file \"${tarFPath}.tar\" does not meet expectations."
        rm -f "${tarFPath}.tar" &>/dev/null
        ASSERT "[ ! -f \"${tarFPath}.tar\" ]" "Delete file \"${tarFPath}.tar\" failed."
    fi

    local -r ListFPathTemp=$(mktemp "${TMPDIR:-/tmp/}$(basename "$0").${FUNCNAME[0]}.XXXXXXXXXXXX")
    local timemarkPattern=".2???????_??????"
    if [[ "${targetFPathMatchingPattern: -1}" == "." ]]; then timemarkPattern="2???????_??????"; fi

    # https://www.google.com/search?q=%E9%80%9A%E8%BF%87%E5%8F%98%E9%87%8F%E4%BC%A0%E9%80%92%E9%80%9A%E9%85%8D%E7%AC%A6%E5%92%8C%E7%A9%BA%E6%A0%BC+%E7%BB%99+ls&num=10&sca_esv=8a5d9e18ff23fe5f&pws=0&gl=us&sxsrf=AKL5yDjQmCCLuzA0R4GNS7EEvzH3M26n8Q%3A1797763398594&ei=RrEna6zmI6v2yckPvqCGwAE&biw=2560&bih=1305&uact=5&oq=%E9%80%9A%E8%BF%87%E5%8F%98%E9%87%8F%E4%BC%A0%E9%80%92%E9%80%9A%E9%85%8D%E7%AC%A6%E5%92%8C%E7%A9%BA%E6%A0%BC+%E7%BB%99+ls&gs_lp=Egxnd3Mtd2l6LXNlcnAiK-mAmui_h-WPmOmHj-S8oOmAkumAmumFjeespuWSjOepuuagvCDnu5kgbHNI_2BQ8kZYgV1wA3gAkAEAmAHwAaABkRKqAQQyLTEwuAEDyAEA-AEBmAIBoALsAcICBRAAGO8FmAMAiAYBkgcDMi0xoAeuBbIHAzItMbgH7AHCBwMwLjHIBwKACAE&sclient=gws-wiz-serp
    # 在 Shell 中同时保留变量的空格保护并展开通配符，最安全的方法是使用 Bash 数组，或者将路径拆分后对固定部分加双引号、对通配符部分不加引号。
    # 直接使用单个字符串变量（如 ls "$var" 或 ls $var）无法同时满足这两个需求：加双引号会阻止通配符展开，不加双引号会导致空格被拆分。
    #
    # 方法一：使用数组（推荐，最安全）
    #
    #     数组在赋值时直接完成通配符展开，完美保留文件名中的空格：
    #         # 定义数组时，引号保护空格，不加引号的部分展开通配符
    #         files=("my folder/"*.txt)
    #
    #         # 传递给 ls 时使用 "${files[@]}" 保留每个元素的完整性
    #         ls -l "${files[@]}"
    #     提示：如果担心没有匹配到任何文件，可在前面加上 shopt -s nullglob，避免将字面量 * 传给 ls。
    #
    # 方法二：部分加引号（适合简单路径变量）
    #
    #     如果变量只存储包含空格的目录或前缀，可以在调用 ls 时只给变量加双引号，把通配符放在引号外面：
    #         dir="my folder"
    #         prefix="test file"
    #
    #         # 变量在引号内保护空格，* 在引号外正常展开
    #         ls -l "$dir"/"$prefix"*.txt
    #
    # 方法三：临时修改 IFS（兼容 POSIX sh）
    #
    #     如果脚本必须运行在不支持数组的纯 sh 环境中，可以临时将内部字段分隔符 IFS 设为换行符，禁止按空格分词：
    #         pattern="my folder/*.txt"
    #
    #         OLD_IFS="$IFS"
    #         IFS=$'\n'
    #         # 禁用分词后，不加引号即可展开通配符且不拆分空格
    #         ls -l $pattern
    #         IFS="$OLD_IFS"
    #
    # 常见误区对比
    #
    # 写法              结果                原因
    # ls "$var"         报错找不到文件      双引号屏蔽了 * 的通配符功能，将其视为普通字符
    # ls $var	        报错找不到文件      空格导致路径被拆分成多个参数（如 my 和 folder/*.txt）
    # eval "ls $var"    存在安全风险        若变量包含分号或反引号等特殊字符，会触发命令注入
    local -r OLD_IFS="$IFS"; IFS=$'\n'
    ls -t -r -1 ${targetFPathMatchingPattern}                    > "${ListFPathTemp}" 2>/dev/null
    ls -t -r -1 ${targetFPathMatchingPattern}${timemarkPattern} >> "${ListFPathTemp}" 2>/dev/null
    IFS="$OLD_IFS"
    CombileSpacesAndTrimFile "${ListFPathTemp}"
    # https://stackoverflow.com/questions/9964823/how-to-check-if-a-file-is-empty-in-bash
    if ! [ -s "${ListFPathTemp}" ]; then return; fi
    local -a arrOpenclashConfigBakup
    readarray -t arrOpenclashConfigBakup < <(cat "${ListFPathTemp}")
    # https://stackoverflow.com/questions/13648410/how-can-i-get-unique-values-from-an-array-in-bash
    IFS=" " read -r -a arrOpenclashConfigBakup <<< "$(tr ' ' '\n' <<< "${arrOpenclashConfigBakup[@]}" | sort -u | tr '\n' ' ')"
    rm -f "${ListFPathTemp}" &>/dev/null
    local -i bakSize=${#arrOpenclashConfigBakup[@]}
    if (( bakSize == 0 )); then return; fi

    local -ri coordB=bakSize-nOutside
    if (( coordB <= 0  )); then return; fi
    local -i coordA=bakSize-nReserve
    ASSERT "(( coordA <= coordB ))" "Error in input parameters for tar call"
    local -r NowDatetime="$(date -d @"${TIMEBEGIN}" +'%Y%m%d_%H%M%S')"
    local -i j=-1
    for (( j=0; j<bakSize; j++ )); do
        local fpath=${arrOpenclashConfigBakup[$j]}
        local -i fpathLen=${#fpath}

        # bRename
        local bRename=false
        if (( 15 < fpathLen )); then
            local last15chars=${fpath: -15}
            if ! is_valid_datetime "${last15chars}"; then
                bRename=true
            fi
        else
            bRename=true
        fi

        if $bRename; then
            local newFpath="${fpath}.${NowDatetime}"
            mv -f "${fpath}" "${newFpath}" &>/dev/null
            arrOpenclashConfigBakup[j]="${newFpath}"
        fi
    done
    local tar_command_string="tar c -v -f \"${tarFPath}.tar\""
    local rm_command_string="rm -f"

    local bExecution=false
    local -ri indexB=coordB-1
    local -ri indexA=coordA-1
    for (( j=indexB; indexA<j && 0<=j; j-- )); do
        bExecution=true
        tar_command_string="${tar_command_string} \"${arrOpenclashConfigBakup[$j]}\""
        rm_command_string="${rm_command_string} \"${arrOpenclashConfigBakup[$j]}\""
    done

    for (( j=indexA; 0<=j; j-- )); do
        rm_command_string="${rm_command_string} \"${arrOpenclashConfigBakup[$j]}\""
    done

    tar_command_string="${tar_command_string} &>/dev/null"
    rm_command_string="${rm_command_string} &>/dev/null"

    if ! $bExecution; then return; fi

    eval "$tar_command_string"
    eval "$rm_command_string"
    gzip "${tarFPath}.tar"  &>/dev/null
    ASSERT "[[ -f \"${tarFPath}.tar.gz\" && ! -f \"${tarFPath}.tar\" ]]" "Compressed file \"${tarFPath}.tar\" failed."
}

###############################################################################
######################### function: LeapYear ##################################
###############################################################################
# https://blog.csdn.net/Stars____/article/details/106972527
function LeapYear() {
    local -r year=$1
    ASSERT "isdigit \"${year}\"" "The \"${year}\" used to represent the year is not a number."
    if ( (( year%4==0 )) && (( year%100!=0 )) ) || (( year%400==0 )); then
        return 0 # 0
    fi
    return 1 # 1
}

###############################################################################
######################### function: MonthDays #################################
###############################################################################
function MonthDays() {
    ASSERT "isdigit \"$1\" && isdigit \"$2\" && (( 0 < \"$2\" )) && (( \"$2\" < 13 )) && (( 0 < \"$1\"))" "The input year or month, \"$1\" or \"$2\", are not valid."
    local -ri year=$(( "$1" + 0 )) # 02 ==> 2
    local -ri month=$(( "$2" + 0 ))
    local -ra Days=( 29 31 28 31 30 31 30 31 31 30 31 30 31 )

    if (( 2==month )) && LeapYear "$year"; then
        month=0;
    fi

    echo "${Days[$month]}"
}

###############################################################################
######################### function: isdigit ###################################
###############################################################################
# https://stackoverflow.com/questions/806906/how-do-i-test-if-a-variable-is-a-number-in-bash
function isdigit() {
    local -r str=$1
    if [[ ! $str =~ ^[0-9]+$ ]]; then
        return 1
    fi
    return 0
}

###############################################################################
######################### function: is_valid_datetime #########################
###############################################################################
# https://blog.csdn.net/weixin_45956148/article/details/107862145
function is_valid_datetime() { # 20260123_102345
    local -r sDate=$1

    if [ ${#sDate} -ne 15 ];then
        return 1
    fi

    local -r       YYYYMMDD=${sDate:0:8}
    local -r CONNECTED_CHAR=${sDate:8:1}
    local -r         hhmmss=${sDate:9:6}

    if [ ! "$CONNECTED_CHAR" == "_" ];then
        return 1
    fi

    if ! isdigit "${YYYYMMDD}"; then
        return 1
    fi

    if ! isdigit "${hhmmss}"; then
        return 1
    fi

    if [ ${#YYYYMMDD} -ne 8 ];then
        return 1
    fi

    if [ ${#hhmmss} -ne 6 ];then
        return 1
    fi

    local -r   sYear=${sDate:0:4}
    local -r  sMonth=${sDate:4:2}
    local -r    sDay=${sDate:6:2}
    local -r   sHour=${sDate:9:2}
    local -r sMinute=${sDate:11:2}
    local -r sSecond=${sDate:13:2}

    # Numbers like "08" and "09" are treated as octal by bash.
    local -ri   nYear=$((10#$sYear))
    local -ri  nMonth=$((10#$sMonth))
    local -ri    nDay=$((10#$sDay))
    local -ri   nHour=$((10#$sHour))
    local -ri nMinute=$((10#$sMinute))
    local -ri nSecond=$((10#$sSecond))

    if ! { (( 0 < nMonth )) && (( nMonth <= 12 )); }; then
        return 1
    fi

    local -ri nLastDayOfMonth=$(MonthDays "${nYear}" "${nMonth}")
    if (( nDay <= 0 )) || (( nLastDayOfMonth < nDay )); then
        return 1
    fi

    if (( nHour < 0 )) || (( 23 < nHour )); then
        return 1
    fi

    if (( nMinute < 0 )) || (( 59 < nMinute )); then
        return 1
    fi

    if (( nSecond < 0 )) || (( 59 < nSecond )); then
        return 1
    fi

    return 0
}
# -----------------------------------------------------------------------------
# # Test Case:
#     function Testcase() {
#         if is_valid_datetime "$1"; then
#             echo "'$1' is a valid date."
#         else
#             echo "'$1' is not a valid date."
#         fi
#     }
#
#     Testcase "20240228_120342"
#     Testcase "20240231_120342"
#     Testcase "20240232_120342"

###############################################################################
######################### function: checkIP ###################################
###############################################################################
# https://stackoverflow.com/questions/6118948/bash-loop-ping-successful
function checkIP() {
    local -r ip=$1
    local -i rc=-1
    ((count = 3))                           # Maximum number to try.
    while [[ $count -ne 0 ]] ; do
        ping -c 1 "${ip}"  &>/dev/null      # Try once.
        rc=$?
        if [[ $rc -eq 0 ]] ; then
            ((count = 1))                   # If okay, flag loop exit.
        else
            sleep 1                         # Minimise network storm.
        fi
        ((count--))                         # So we don't go forever.
    done

    if [[ $rc -eq 0 ]] ; then               # Make final determination.
        return 0
    else
        return 1
    fi
}
# -----------------------------------------------------------------------------
# # Test Case:
#     if checkIP "8.8.8.8"; then
#         echo "8.8.8.8" is ok.
#     else
#         echo "8.8.8.8" is bad.
#     fi
#
#     if checkIP "114.114.114.114"; then
#         echo "114.114.114.114" is ok.
#     else
#         echo "114.114.114.114" is bad.
#     fi

###############################################################################
######################### function: seleFastestDns ############################
###############################################################################
#    # https://www.google.com/search?q=bash+%E6%B5%8B%E8%AF%95+%E4%B8%80%E7%BB%84+%E5%9F%9F%E5%90%8D%E6%9C%8D%E5%8A%A1%E5%99%A8+%E5%B9%B6%E8%BF%94%E5%9B%9E+%E6%9C%80%E5%BF%AB%E7%9A%84%E4%B8%80%E4%B8%AA&pws=0&gl=us&gws_rd=cr
#    # https://www.google.com/search?q=bash+%E6%8A%8A+%E4%BB%8E%E7%AC%AC%E4%BA%8C%E4%B8%AA%E5%BC%80%E5%A7%8B%E7%9A%84%E5%8F%82%E6%95%B0+%E5%AD%98%E5%85%A5+%E6%95%B0%E7%BB%84&pws=0&gl=us&gws_rd=cr
#    # 要测试的 DNS 服务器列表
#    DNS_SERVERS=("${@:2}")
#
#    # 用于测试解析的域名
#    declare -r TEST_DOMAIN="$1"
#
#    fastest_dns=""
#    min_time=999999
#
#    echo "正在测试 DNS 服务器响应速度 (测试域名: $TEST_DOMAIN)..."
#    echo "----------------------------------------"
#
#    for dns in "${DNS_SERVERS[@]}"; do
#        # 使用 dig 查询并提取 Query time (毫秒)
#        query_time=$(dig @"$dns" "$TEST_DOMAIN" +time=2 +tries=1 +stats 2>/dev/null | grep "Query time:" | awk '{print $4}')
#
#        # 判断是否查询成功（返回纯数字）
#        if [[ "$query_time" =~ ^[0-9]+$ ]]; then
#            printf "%-15s : %s ms\n" "$dns" "$query_time"
#            if [ "$query_time" -lt "$min_time" ]; then
#                min_time=$query_time
#                fastest_dns=$dns
#            fi
#        else
#            printf "%-15s : 超时或失败\n" "$dns"
#        fi
#    done
#
#    echo "----------------------------------------"
#    if [ -n "$fastest_dns" ]; then
#        echo "最快的 DNS 服务器是: $fastest_dns (${min_time} ms)"
#    else
#        echo "所有 DNS 服务器均测试失败。"
#    fi
# -----------------------------------------------------------------------------
function seleFastestDns() {
    # https://www.google.com/search?q=bash+%E6%B5%8B%E8%AF%95+%E4%B8%80%E7%BB%84+%E5%9F%9F%E5%90%8D%E6%9C%8D%E5%8A%A1%E5%99%A8+%E5%B9%B6%E8%BF%94%E5%9B%9E+%E6%9C%80%E5%BF%AB%E7%9A%84%E4%B8%80%E4%B8%AA&pws=0&gl=us&gws_rd=cr
    # https://www.google.com/search?q=bash+%E6%8A%8A+%E4%BB%8E%E7%AC%AC%E4%BA%8C%E4%B8%AA%E5%BC%80%E5%A7%8B%E7%9A%84%E5%8F%82%E6%95%B0+%E5%AD%98%E5%85%A5+%E6%95%B0%E7%BB%84&pws=0&gl=us&gws_rd=cr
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
# # Test Case:
#     declare -r -a dnsServers=("211.139.136.68"
#                               "211.136.192.6"
#                               "114.114.114.114"
#                               "114.114.115.115"
#                               "223.5.5.5"
#                               "223.6.6.6"
#                               "119.29.29.29"
#                               "1.2.4.8"
#                               "210.2.4.8"
#                               "114.114.114.119"
#                               "114.114.115.119"
#                               "211.138.180.2"
#                               "211.138.180.3"
#                               "211.136.20.203")
#     result=$( seleFastestDns yahoo.com "${dnsServers[@]}" )
#     echo $result

###############################################################################
########################### function: ExternalDns #############################
###############################################################################
function ExternalDns() {
    local -r externalDnsFile=$1
    local -ri threshold=$2
    ASSERT "[ -f \"${externalDnsFile}\" ]" "The file '${externalDnsFile}', which stores the dig values ​​for DNS, does not exist."
    ASSERT "isdigit \"${threshold}\"" "The threshold must be a number."
    mapfile -t records < <( awk -F',' -v val="$threshold" '$2 < val' "${externalDnsFile}" )
    if (( 0 < ${#records[@]} )); then
        echo "${records[0]}" | cut -d',' -f1
    fi
}

###############################################################################
########################### function: trimstring ##############################
###############################################################################
# https://jcgoran.github.io/2021/02/07/bash-string-trimming.html
function trimstring() {
    ASSERT "[ $# -eq 1 ]" "USAGE: trimstring [STRING]."
    local s="${1}"
    local -i size_before=${#s}
    local -i size_after=0
    while [ "${size_before}" -ne "${size_after}" ]; do
        size_before=${#s}
        s="${s#[[:space:]]}"
        s="${s%[[:space:]]}"
        size_after=${#s}
    done
    echo "${s}"
    return 0
}

###############################################################################
############### function: tweezers_original_folder_name #######################
###############################################################################
function tweezers_original_folder_name() {
    ASSERT "[ $# -eq 1 ]" "There must be one and only one parameter."
    local -r url127="${1}"
    local -r old_ifs="$IFS"
    local -a my_array
    IFS="/" read -r -a my_array <<< "${url127}"
    IFS="$old_ifs"
    echo "${my_array[5]}"
    return 0
}

###############################################################################
############### function: tweezers_pass2subconverter_fname ####################
###############################################################################
function tweezers_pass2subconverter_fname() {
    ASSERT "[ $# -eq 1 ]" "There must be one and only one parameter."
    local -r url127="${1}"
    local -r old_ifs="$IFS"
    local -a my_array
    IFS="/" read -r -a my_array <<< "${url127}"
    IFS="$old_ifs"
    echo "${my_array[6]}"
    return 0
}

###############################################################################
######################### function: GetTitle ##################################
###############################################################################
# $1 -- title, $2 -- total width
function GetTitle() {
    local -r title=$1
    local -ri totalWidth=$2
    local -ri zTitle=${#title}

    # # aaaaaaaaaaaaa #
    if (( totalWidth < (zTitle +4) )); then
        echo \# "${title}"
        return
    fi

    local -ri half=$(( (totalWidth-zTitle-4) / 2 ))
    local -i half2=half
    if (( (half+2+zTitle+2+half2) < totalWidth )); then ((half2++)); fi
    # https://stackoverflow.com/questions/5349718/how-can-i-repeat-a-character-in-bash
    local -r str=$(printf "%${half}s")
    local -r str2=$(printf "%${half2}s")
    echo "${str// /#}"\# "${title}" \#"${str2// /#}"
}
# -----------------------------------------------------------------------------
# # Test Case:
#     GetTitle "H255-github.snakem982.txt" 60
#     GetTitle "H266-github.free-nodes.yml" 60
#     GetTitle "H255-github.snakem982.txtPPPPPPPPPPPPPPPPPPPPPPPPPPPPP56" 60
#     GetTitle "H255-github.snakem982.txtPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP57" 60
#     exit 0

###############################################################################
############################# function: _DEBUG ################################
###############################################################################
# # Debugging switch, on means enabled, others mean disabled
# # IS_DEBUG="off"
# # Debugging switch function
function _DEBUG() {
    [ "$IS_DEBUG" == "on" ] && "$@"
}
# -----------------------------------------------------------------------------
# # Test Case:
#     va=1
#     _DEBUG echo 'old value:'$va
#     #Increment variable val by 1
#     let va++
#     echo 'new value:'$va

##{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{
## stacktrace {{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{
##{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{
# https://stackoverflow.com/questions/51653450/show-call-stack-in-bash

###############################################################################
## fnStacktrace ###############################################################
###############################################################################
function fnStacktrace() {
    local traceinfo=
    local i pref="TRACE: "
    for (( i=${#FUNCNAME[@]}-1; i; i-- )); do
        # https://www.junmajinlong.com/shell/bash_source/index.html <理解$0和BASH_SOURCE>
        traceinfo="${traceinfo}$pref{${BASH_SOURCE[0]}}${FUNCNAME[i]}[${BASH_LINENO[i-1]}]"
        pref=" -> "
    done
    tee_echo "${traceinfo}: $1"
}

# ###########################################################################
# ## fnStacktrace2 ##########################################################
# ###########################################################################
# function fnStacktrace2 {
#    local i=1 line file func
#    while read -r line func file < <(caller $i); do
#       echo >&2 "[$i] $file:$line $func(): $(sed -n ${line}p $file)"
#       ((i++))
#    done
# }
#
# ###########################################################################
# ## Test ###################################################################
# ###########################################################################
# function func_a() {
#     count=-1
#     echo case 1 ++++++++++++++++++++
#     (( count > 0 )) || fnStacktrace "Unexpected count: $count"
#
#     echo -e "\ncase 2 ++++++++++++++++++++"
#     (( count > 0 )) || fnStacktrace2
# }
#
# #//////////////////////////////////////////////////////////////////////////
# function func_b() {
#     func_a
# }
#
# #//////////////////////////////////////////////////////////////////////////
# function func_c() {
#     func_b
# }
#
# #//////////////////////////////////////////////////////////////////////////
# func_c

##}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}
## stacktrace }}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}
##}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}

###############################################################################
######################### function: reverse_array #############################
###############################################################################
function reverse_array() {
    local -n arr_=$1
    local -a rev_arr_=()
    local -i i=-1
    local -ri len=${#arr_[@]}
    for (( i = len - 1; i >= 0; i-- )); do
        rev_arr_+=("${arr_[i]}")
    done
    arr_=("${rev_arr_[@]}")
}

###############################################################################
###############################################################################
###############################################################################
###############################################################################
###############################################################################
#
#                           --------------------------------------------------------------------------------------------------------------->
#                           ^            |------------------------|      |--------------------|                                            |
#                           |       ---->|        Link0size       | ---> |   Link0sizeOver7   | ----                                       |
#                           |       |    |------------------------|      |--------------------|    |                              /------------------/
#                          /\       |                                                              |                       ----> / LinkWorthTrying  /
#    /--------------/     /  \      |    |------------------------|      |--------------------|    |    |-------------|    |    /------------------/
#   / SubscriUrls  /---->/ O7 \---->|--->|      LinkInactive      | ---> | LinkInactiveOver7  | ---|--> | LinkDiscard | ---|
#  /--------------/      \    /     |    |------------------------|      |--------------------|    |    |-------------|    |      /---------------------/
#                         \  /      |                                                              |                       ----> / LinkNotWorthTrying  /
#                          \/       |    |------------------------|      |--------------------|    |                            /---------------------/
#                           |       ---->|        Link404         | ---> |    Link404Over7    | ----                                       ^
#                           |            |------------------------|      |--------------------|                                            |
#                           |                                                                                                              |
#                           ->--------------------------------------------------------------------------------------------------------------

###############################################################################
############ function: fnTableExtractPresent4Last7consecutiveDays #############
###############################################################################
function fnTableExtractPresent4Last7consecutiveDays() {
    local -r sTableFPath=$1
    local -n arrNNresult=$2
    local -r NN=$3

    ASSERT "! (( ${#arrNNresult[@]} ))" "The array used to hold the returned data must initially be empty."
    ASSERT "isdigit \"${NN}\"" "This parameter \"${NN}\" must be a number."

    local -i j=-1 k=-1

    # arrNNdatetime, arrNNUrlName
    local -a arrNNdatetime
    local -a arrNNUrlName
    if ! _all_datetime_urlnameslice_records_from_the_last_NN_days "${sTableFPath}" "${NN}" arrNNdatetime arrNNUrlName; then return; fi
    ASSERT "(( ${#arrNNdatetime[@]} == ${#arrNNUrlName[@]} ))" "\"arrNNdatetime\" must be equal to \"arrNNUrlName\"."
    if ! (( 0 < ${#arrNNdatetime[@]} )); then return; fi

    local -i nRecNNsize=${#arrNNUrlName[@]}
    if (( nRecNNsize < NN )); then
        return
    fi

    # nNNdaysago
    local -ri nNow=TIMEBEGIN
    local -ri nTodayYYYYmmdd=$( date -d "$( date -d @"${TIMEBEGIN}" '+%F' )" +%s )
    local -ri nNNdaysago=$(( nNow-(NN*24*60*60)-(nNow-nTodayYYYYmmdd) )) # Today doesn't count.

    # arrBucketNN
    local -a arrBucketNN
    for (( j=0; j<nRecNNsize; j++ )); do
        local -i nBucketIdx=$(( (arrNNdatetime[j]-nNNdaysago)/(24*60*60) ))
        ASSERT "(( 0 <= nBucketIdx )) && (( nBucketIdx < NN ))" "The records obtained after filtering must all fall within the last 7 days."
        arrBucketNN[ nBucketIdx ]+=${arrNNUrlName[j]}
        arrBucketNN[ nBucketIdx ]+="|"
    done

    local -ri nBucketNNsize=${#arrBucketNN[@]}
    if (( nBucketNNsize < NN )); then
        return
    fi

    ASSERT "(( NN == nBucketNNsize ))" "The number of buckets $nBucketNNsize should be equal to ${NN}."

    # There are only ${NN} buckets, and each bucket contains one or more urls, with each url separated by a '|'.
    # arrUrlName0
    local -a arrUrlName0
    arrUrlName0=(${arrBucketNN[0]//|/ })
    for (( k=1; k<nBucketNNsize; k++ )); do
        local -a arrUrlNameK
        arrUrlNameK=( ${arrBucketNN[k]//|/ })
        local -a arrUrlNameIntersetResult
        arrUrlNameIntersetResult=()
        ArrayIntersect arrUrlName0 arrUrlNameK arrUrlNameIntersetResult
        arrUrlName0=("${arrUrlNameIntersetResult[@]}")
    done

    arrNNresult=("${arrUrlName0[@]}")
}

###############################################################################
############ function: fnTableExtractPresent4Last7Days ########################
###############################################################################
function fnTableExtractPresent4Last7Days() {
    local -r sTableFPath=$1
    local -n arrNNresult=$2
    local -r NN=$3

    ASSERT "! (( ${#arrNNresult[@]} ))" "The array used to hold the returned data must initially be empty."
    ASSERT "isdigit \"${NN}\"" "This parameter \"${NN}\" must be a number."

    local -i j=-1 k=-1

    # arrNNdatetime, arrNNUrlName
    local -a arrNNdatetime
    local -a arrNNUrlName
    if ! _all_datetime_urlnameslice_records_from_the_last_NN_days "${sTableFPath}" "${NN}" arrNNdatetime arrNNUrlName; then return; fi
    ASSERT "(( ${#arrNNdatetime[@]} == ${#arrNNUrlName[@]} ))" "\"arrNNdatetime\" must be equal to \"arrNNUrlName\"."
    if ! (( 0 < ${#arrNNdatetime[@]} )); then return; fi

    # nNNdaysago
    local -ri nNow=TIMEBEGIN
    local -ri nTodayYYYYmmdd=$( date -d "$( date -d @"${TIMEBEGIN}" '+%F' )" +%s )
    local -ri nNNdaysago=$(( nNow-(NN*24*60*60)-(nNow-nTodayYYYYmmdd) )) # Today doesn't count.

    # arrBucketNN
    local -a arrBucketNN
    local -ri nRecNNsize=${#arrNNUrlName[@]}
    for (( j=0; j<nRecNNsize; j++ )); do
        local -i nBucketIdx=$(( (arrNNdatetime[j]-nNNdaysago)/(24*60*60) ))
		ASSERT "(( 0 <= nBucketIdx )) && (( nBucketIdx < NN ))" "The records obtained after filtering must all fall within the last 7 days."
        arrBucketNN[ nBucketIdx ]+=${arrNNUrlName[j]}
        arrBucketNN[ nBucketIdx ]+="|"
    done

    # arrUrlName0
    local -a arrUrlName0
    local -ri nBucketNNsize=${#arrBucketNN[@]}
    arrUrlName0=(${arrBucketNN[0]//|/ })
    for (( k=1; k<nBucketNNsize; k++ )); do
        local -a arrUrlNameK
        arrUrlNameK=( ${arrBucketNN[k]//|/ })
        local -a arrUrlNameIntersetResult
        arrUrlNameIntersetResult=( "${arrUrlName0[@]}" "${arrUrlNameK[@]}" )
        arrUrlName0=("${arrUrlNameIntersetResult[@]}")
    done
    # https://stackoverflow.com/questions/13648410/how-can-i-get-unique-values-from-an-array-in-bash
    arrUrlName0=($(echo "${arrUrlName0[@]}" | tr ' ' '\n' | sort -u | tr '\n' ' '))

    arrNNresult=("${arrUrlName0[@]}")
}

###############################################################################
############ function: fnTableExtractPresent4NCDays ###########################
###############################################################################
function fnTableExtractPresent4NCDays() {
    local -n arrNNresult=$1
    local sTableFPath=$2
    local -r NN=$3
    local -r nCount=$4

    ASSERT "! (( ${#arrNNresult[@]} ))" "The array used to hold the returned data must initially be empty."
    ASSERT "isdigit \"${NN}\"" "This parameter \"${NN}\" must be a number."
    ASSERT "isdigit \"${nCount}\"" "This parameter \"${nCount}\" must be a number."

    # arrNNdatetime, arrNNUrlName
    local -a arrNNdatetime
    local -a arrNNUrlName
    if ! _all_datetime_urlnameslice_records_from_the_last_NN_days "${sTableFPath}" "${NN}" arrNNdatetime arrNNUrlName; then return; fi
    ASSERT "(( ${#arrNNdatetime[@]} == ${#arrNNUrlName[@]} ))" "\"arrNNdatetime\" must be equal to \"arrNNUrlName\"."
  # print_yyyyMMddHHmmss_urlNameSlice arrNNdatetime arrNNUrlName; exit 0
    if ! (( 0 < ${#arrNNdatetime[@]} )); then return; fi

    # nNNdaysago
    local -ri nNow=TIMEBEGIN
    local -ri nTodayYYYYmmdd=$( date -d "$( date -d @"${TIMEBEGIN}" '+%F' )" +%s )
    local -ri nNNdaysago=$(( nNow-(NN*24*60*60)-(nNow-nTodayYYYYmmdd) )) # Today doesn't count.

    # arrBucketNN
    local -a arrBucketNN
    local -ri nRecNNsize=${#arrNNUrlName[@]}
    local -i j=-1
    for (( j=0; j<nRecNNsize; j++ )); do
        local -i nBucketIdx=$(( (arrNNdatetime[j]-nNNdaysago)/(24*60*60) ))
		ASSERT "(( 0 <= nBucketIdx )) && (( nBucketIdx < NN ))" "The records obtained after filtering must all fall within the last 7 days."
        if (( nBucketIdx < nCount )); then
            arrBucketNN[ nBucketIdx ]+=${arrNNUrlName[j]}
            arrBucketNN[ nBucketIdx ]+="|"
        fi
    done

    if ! (( ${#arrBucketNN[@]} )); then return; fi

    # arrUrlName0
    local -a arrUrlName0
    local -ri nBucketNNsize=${#arrBucketNN[@]}
    local -i k=-1
    arrUrlName0=(${arrBucketNN[0]//|/ })
    for (( k=1; k<nBucketNNsize; k++ )); do
        local -a arrUrlNameK
        arrUrlNameK=( ${arrBucketNN[k]//|/ })
        local -a arrUrlNameIntersetResult
        arrUrlNameIntersetResult=( "${arrUrlName0[@]}" "${arrUrlNameK[@]}" )
        arrUrlName0=("${arrUrlNameIntersetResult[@]}")
    done
    # https://stackoverflow.com/questions/13648410/how-can-i-get-unique-values-from-an-array-in-bash
    arrUrlName0=($(echo "${arrUrlName0[@]}" | tr ' ' '\n' | sort -u | tr '\n' ' '))

    arrNNresult=("${arrUrlName0[@]}")
}

###############################################################################
########################## function: fnFile2Table #############################
###############################################################################
# 把诸如如下格式的文件:
#     ${BASE_NAME}.loop6.20260827_130247:
#         https://raw.githubusercontent.com/ssrsub/ssr/master/ss-sub,H009-github.ssrsub.txt
#         https://cdn.jsdelivr.net/gh/Alvin9999/pac2@latest/clash/config.yaml,H011-ChromeGo02.yaml
# 转换为形如格式:
#     20260830_043432 https://www.gitlabip.xyz/Alvin9999/pac2/master/quick/3/config.yaml,H176-ChromeGo32.yaml
#     20260830_043433 https://gitlab.com/free9999/ipupdate/-/raw/master/quick/3/config.yaml,H177-github.free9999-ChromeGo33.yaml
#     20260830_043435 https://www.githubip.xyz/Alvin9999/pac2/master/quick/4/config.yaml,H178-github.Alvin9999-ChromeGo34.yaml
function fnFile2Table() {
    local -r sTarFPath=$1 # such as: "${DIR0}/loop6.bak/${BASE_NAME}"
    local -r sTableResultFPath=$2
    [ -f "${sTableResultFPath}" ] || touch "${sTableResultFPath}"
    ASSERT "[ -f \"${sTableResultFPath}\" ]" "There cannot be a file at that location \"${sTableResultFPath}\"."

    if [ -f "${sTarFPath}.backup.loop6.tar.gz" ]; then
        gzip -d "${sTarFPath}.backup.loop6.tar.gz" &>/dev/null
        ASSERT "[ ! -f \"${sTarFPath}.backup.loop6.tar.gz\" ]" "Failed to unzip file \"${sTarFPath}.backup.loop6.tar.gz\"."
        tar x -v -f "${sTarFPath}.backup.loop6.tar" -C "/" &>/dev/null
        ASSERT "[ -f \"${sTarFPath}.backup.loop6.tar\" ]" "tar's behavior towards file \"${sTarFPath}.backup.loop6.tar\" does not meet expectations."
        rm -f "${sTarFPath}.backup.loop6.tar" &>/dev/null
        ASSERT "[ ! -f \"${sTarFPath}.backup.loop6.tar\" ]" "Delete file \"${sTarFPath}.backup.loop6.tar\" failed."
    fi

    local -r fpathTemp=$(mktemp "${TMPDIR:-/tmp/}$(basename "$0").${FUNCNAME[0]}.XXXXXXXXXXXX")

    # arrFilepaths
    local -i j=-1
    local -a arrFilepaths
    readarray -t arrFilepaths < <( ls -t -r -1  "${sTarFPath}".loop6.2???????_?????? 2>/dev/null )
    local -ri nFPathCounts=${#arrFilepaths[@]}
    for (( j=0; j<nFPathCounts; j++ )); do
        local sFPath=${arrFilepaths[j]}
        local -i nFPathLen=${#sFPath}
        ASSERT "(( 15 < nFPathLen ))" "The list of filenames for naturalization is incorrect."
        local sLast15chars=${sFPath: -15}
        ASSERT "is_valid_datetime \"${sLast15chars}\"" "The last 15 characters \"${sLast15chars}\" of the filename must be a date expression."
        local -a arrUrlNames
		# https://blog.bachi.net/?p=1715 <<Convert the line endings from DOS to UNIX format>>
        tr -d '\r' < "${sFPath}" > "${fpathTemp}"
        readarray -t arrUrlNames < "${fpathTemp}"
        local aUrlName
        for aUrlName in "${arrUrlNames[@]}"; do
            echo "${sLast15chars} ${aUrlName}" >> "${sTableResultFPath}"
        done
    done

    rm -f "${fpathTemp}" &>/dev/null
}

###############################################################################
################# function: fnAddDatetimeMarkAndAppend2Eof ####################
###############################################################################
function fnAddDatetimeMarkAndAppend2Eof() {
    local -nr arrUrlNameSlice=$1
    local -r fpath=$2
    local -r nDaysToGoBack=$3

    # ticks
    local -i ticks=TIMEBEGIN
    if ! [ -z "$nDaysToGoBack" ]; then
        ASSERT "isdigit \"${nDaysToGoBack}\"" "The third input parameter must be a number."
        (( ticks-=24*60*60*nDaysToGoBack ))
    fi

    # sDatetime <== ticks
    local -r sDatetime=$(date -d @"${ticks}" +"%Y%m%d_%H%M%S")

    local -i j=-1
    for (( j=0; j<${#arrUrlNameSlice[@]}; j++ )); do
        echo "${sDatetime} ${arrUrlNameSlice[j]}" >> "${fpath}"
    done
}

###############################################################################
########################## function: fnLinkDiscard ############################
###############################################################################
function fnLinkDiscard() {
    local -nr Link404Over7_=$1
    local -nr LinkInactiveOver7_=$2
    local -nr Link0sizeOver7_=$3
    local -n LinkDiscard_=$4

    ASSERT "! (( ${#LinkDiscard_[@]} ))" "The array used to hold the returned data must initially be empty."

    # ( Link404Over7_, LinkInactiveOver7_, Link0sizeOver7_ ) ==> LinkDiscard_
    LinkDiscard_=($(printf "%s\n" "${Link404Over7_[@]}" "${LinkInactiveOver7_[@]}" "${Link0sizeOver7_[@]}" | sort -u))
}

###############################################################################
############### function: fnClashNodeSubcriUrlsSubtractDiscarded ##############
###############################################################################
function fnClashNodeSubcriUrlsSubtractDiscarded() {
    local -nr arrSubscri_=$1           # in
    local -nr AllDiscarded=$2          # in
    local -n arrLinkWorthTrying_=$3    # out
    local -n arrLinkNotWorthTrying_=$4 # out
    ASSERT "! (( ${#arrLinkWorthTrying_[@]} ))" "The array used to hold the returned data must initially be empty."
    ASSERT "! (( ${#arrLinkNotWorthTrying_[@]} ))" "The array used to hold the returned data must initially be empty."

    local -i j=-1 k=-1 L=-1

    # arrDiscardCfgName
    local -a arrDiscardCfgName
    local -ri discardSize=${#AllDiscarded[@]}
    for (( j=0; j<discardSize; j++ )); do
        local discard=${AllDiscarded[j]}
        local arrSplit=(${discard//,/ })
        arrDiscardCfgName[j]=${arrSplit[1]}
    done

    local -ri subsSize=${#arrSubscri_[@]}
    for (( j=0, k=0, L=0; j<subsSize; j++ )); do
        local subscri="${arrSubscri_[j]}"
        local -a arrSplit=(${subscri//,/ })

        local split0=${arrSplit[0]}
        local split1=${arrSplit[1]}
        local split2=${arrSplit[2]}
        split0=$(echo "${split0}" | xargs)
        split1=$(echo "${split1}" | xargs)
        split2=$(echo "${split2}" | xargs)

        local subscriLine=${subscri// /}
        # https://stackoverflow.com/questions/3685970/check-if-a-bash-array-contains-a-value?page=1&tab=scoredesc#tab-top
        if ! [[ " ${arrDiscardCfgName[*]} " =~ " ${split1} " ]]; then
            arrLinkWorthTrying_[L]=${subscriLine}; ((L++))
        else
            arrLinkNotWorthTrying_[k]=${subscriLine}; ((k++))
        fi
    done
}

###############################################################################
###################### function: fnIsCompliantFolders #########################
###############################################################################
function fnIsCompliantFolders() {
    local -r fpathFolder=$1 # such as: "${DIR0}/loop6.bak"
    local -a arrLoop6Files=()
	# https://www.google.com/search?q=bash+%E6%8A%8A%E6%9F%90%E4%B8%AA%E7%9B%AE%E5%BD%95%E4%B8%8B+%E5%8C%B9%E9%85%8D%E7%9A%84+%E6%96%87%E4%BB%B6%E5%85%A8%E8%B7%AF%E5%BE%84%E5%90%8D+%E5%A1%9E%E5%88%B0+%E6%95%B0%E7%BB%84%E9%87%8C&pws=0&gl=us&gws_rd=cr
    mapfile -d '' -t arrLoop6Files < <(find "$fpathFolder" -maxdepth 1 -type f -name "${BASE_NAME}.loop6.????????_??????" -print0)
    if [ -f "${fpathFolder}/${BASE_NAME}.backup.loop6.tar.gz" ]; then
        arrLoop6Files+=("${fpathFolder}/${BASE_NAME}.backup.loop6.tar.gz")
    fi
    if [[ ${#arrLoop6Files[@]} -gt 0 ]]; then
        return 0
    fi
    return 1
}

###############################################################################
####################### function: fnFeedbackSubsystem #########################
###############################################################################
function fnFeedbackSubsystem() {
    local -r NN=$1
    local -r fpathClashNodeSubcriNew=$2
    ASSERT "isdigit \"${NN}\"" "The first input parameter must be a number."

    #//////////////////////////////////////////////////////////////////////
    # 1. arrSubscri
    local -a arrSubscri
    readarray -t arrSubscri < <(cat "${DIR0}/${BASE_NAME}.urls" | sed -e 's/[[:space:]]*#.*//' -e '/^[[:space:]]*$/d')
    ASSERT "(( 0 < ${#arrSubscri[@]} ))" "Subscription configuration item count is 0"
    # https://stackoverflow.com/questions/30294514/replace-blank-spaces-in-an-array-in-bash
    arrSubscri=( "${arrSubscri[@]// /}" ) # perform expansion on all array members at once
  # printf '%s\n' "${arrSubscri[@]}"; exit 0

    #//////////////////////////////////////////////////////////////////////
    # 2. LinkDiscardOld ==> arrSubscri, Link8thDays
    local -a Link8thDays
    if [ -f "${DIR0}/${BASE_NAME}.urls.db.LinkDiscard" ]; then
        # 2.1 LinkDiscardOld
        local -a LinkDiscardOld
        fnTableExtractPresent4Last7Days \
            "${DIR0}/${BASE_NAME}.urls.db.LinkDiscard" \
            LinkDiscardOld \
            "${NN}"

        # 2.2 arrSubscri
        if (( ${#LinkDiscardOld[@]} )); then
            local -a arrSubscriTmp
            ArraySubtract arrSubscri LinkDiscardOld arrSubscriTmp
            arrSubscri=("${arrSubscriTmp[@]}")
        fi

        # 2.3 Link8thDays
        fnTableExtractPresent4NCDays \
            Link8thDays \
            "${DIR0}/${BASE_NAME}.urls.db.LinkDiscard" \
            $(( NN + 1 )) \
            1
        local -a arr8thTmp
        ArraySubtract Link8thDays LinkDiscardOld arr8thTmp
        Link8thDays=("${arr8thTmp[@]}")
    fi
    if ! (( ${#arrSubscri[@]} )); then return; fi

    #//////////////////////////////////////////////////////////////////////
    # 3. LinkDiscard
    local -a Link404Over7 LinkInactiveOver7 Link0sizeOver7

    # 3.1 loop6.bak/Link404Over7
    if fnIsCompliantFolders "${DIR0}/loop6.bak"; then
        local fpathTmp; fpathTmp=$(mktemp "${TMPDIR:-/tmp/}$(basename "$0").${FUNCNAME[0]}.XXXXXXXXXXXX")
        fnFile2Table \
            "${DIR0}/loop6.bak/${BASE_NAME}" \
            "${fpathTmp}"
        fnTableExtractPresent4Last7consecutiveDays \
            "${fpathTmp}" \
            Link404Over7 \
            "${NN}"
        rm -f "${fpathTmp}" &>/dev/null
    fi
    fnAddDatetimeMarkAndAppend2Eof Link404Over7 "${DIR0}/${BASE_NAME}.urls.db.Link404Over7"

    # 3.2 oldsubs/LinkInactiveOver7
    if [ -f "${DIR0}/${BASE_NAME}.oldsubs" ]; then
        fnTableExtractPresent4Last7consecutiveDays \
            "${DIR0}/${BASE_NAME}.oldsubs" \
            LinkInactiveOver7 \
            "${NN}"
    fi
    fnAddDatetimeMarkAndAppend2Eof LinkInactiveOver7 "${DIR0}/${BASE_NAME}.urls.db.LinkInactiveOver7"

    # 3.3 0size/Link0sizeOver7
    if [ -f "${DIR0}/${BASE_NAME}.0size" ]; then
        fnTableExtractPresent4Last7consecutiveDays \
            "${DIR0}/${BASE_NAME}.0size" \
            Link0sizeOver7 \
            "${NN}"
    fi
    fnAddDatetimeMarkAndAppend2Eof Link0sizeOver7 "${DIR0}/${BASE_NAME}.urls.db.Link0sizeOver7"

    # 3.4 LinkDiscard <== (Link404Over7, LinkInactiveOver7, Link0sizeOver7)
    local -a LinkDiscard
    fnLinkDiscard \
        Link404Over7 \
        LinkInactiveOver7 \
        Link0sizeOver7 \
        LinkDiscard
    fnAddDatetimeMarkAndAppend2Eof LinkDiscard "${DIR0}/${BASE_NAME}.urls.db.LinkDiscard"
    fnAddDatetimeMarkAndAppend2Eof Link8thDays "${DIR0}/${BASE_NAME}.urls.db.LinkDiscard"

    #//////////////////////////////////////////////////////////////////////
    # 4. LinkWorthTrying, LinkNotWorthTrying
    local -a LinkWorthTrying LinkNotWorthTrying
    fnClashNodeSubcriUrlsSubtractDiscarded \
        arrSubscri \
        LinkDiscard \
        LinkWorthTrying \
        LinkNotWorthTrying

    fnAddDatetimeMarkAndAppend2Eof LinkWorthTrying "${DIR0}/${BASE_NAME}.urls.db.LinkWorthTrying"
    fnAddDatetimeMarkAndAppend2Eof LinkNotWorthTrying "${DIR0}/${BASE_NAME}.urls.db.LinkNotWorthTrying"

    printf '%s\n' "${LinkWorthTrying[@]}" > "${fpathClashNodeSubcriNew}"
}

###############################################################################
################## function: trans2stddatetimestring ##########################
###############################################################################
function trans2stddatetimestring() {
    local -r s="$1"
    ASSERT "((15 <= ${#s}))" "trans2stddatetimestring() cannot accept strings shorter than 15."
    local -r sDatetime="${s:0:4}-${s:4:2}-${s:6:2} ${s:9:2}:${s:11:2}:${s:13:2}"
    echo "${sDatetime}"
}

###############################################################################
################# function: ArrayIntersect ####################################
###############################################################################
# https://www.google.com/search?q=bash+function+trans+2+array+as+param
# https://stackoverflow.com/questions/7870230/array-intersection-in-bash
# https://stackoverflow.com/questions/10582763/how-to-return-an-array-in-bash-without-using-globals
function ArrayIntersect() {
    local -nr array1=$1
    local -nr array2=$2
    local -n result=$3                    # use nameref for indirection
    ASSERT "! (( ${#result[@]} ))" "The array used to hold the returned data must initially be empty."

    local -r l2=" ${array2[*]} "             # add framing blanks
    # https://stackoverflow.com/questions/8880603/loop-through-an-array-of-strings-in-bash
    local item
    for item in "${array1[@]}"; do
        if [[ $l2 =~ " $item " ]] ; then  # use $item as regexp
            result+=($item)
        fi
    done
}

###############################################################################
################# function: ArraySubtract #####################################
###############################################################################
# https://stackoverflow.com/questions/10020148/bash-delete-items-present-in-one-array-from-another?rq=3
function ArraySubtract() {
    local -nr array1_=$1
    local -nr array2_=$2
    local -n result_=$3
    ASSERT "! (( ${#result_[@]} ))" "The array used to hold the returned data must initially be empty."
    result_=("${array1_[@]}")
    local i
    for i in "${array2_[@]}"; do
        result_=(${result_[@]//*$i*})
    done
}

###############################################################################
################# function: ArrayIntersect4element_contain_spaces #############
###############################################################################
# https://www.google.com/search?q=bash+array+interset+with+space&pws=0&gl=us&gws_rd=cr
function ArrayIntersect4element_contain_spaces() {
    local -nr array1=$1
    local -nr array2=$2
    local -n result=$3
    ASSERT "! (( ${#result[@]} ))" "The array used to hold the returned data must initially be empty."

    local -A map
    local item
    for item in "${array1[@]}"; do
        map["$item"]=1
    done

    for item in "${array2[@]}"; do
        if [[ -n "${map["$item"]}" ]]; then
            result+=("$item")
        fi
    done
}
# -----------------------------------------------------------------------------
# # Test Case:
# # Define arrays with spaces in the elements
#     list1=("apple pie" "banana split" "cherry tart" "date")
#     list2=("banana split" "fig" "cherry tart" "elderberry")
#     ArrayIntersect4element_contain_spaces list1 list2 list3
#     printf '%s\n' "${list3[@]}"

###############################################################################
###### function: _all_datetime_urlnameslice_records_from_the_last_NN_days #####
###############################################################################
function _all_datetime_urlnameslice_records_from_the_last_NN_days() {
    local -r sTableFPath=$1
    local -r NN=$2
    local -n arrNNdatetime_=$3
    local -n arrNNUrlName_=$4
    ASSERT "! (( ${#arrNNdatetime_[@]} ))" "Parameter 3 is an output parameter; its initial value must be empty."
    ASSERT "! (( ${#arrNNUrlName_[@]} ))" "Parameter 4 is an output parameter; its initial value must be empty."
    ASSERT "isdigit \"${NN}\"" "This parameter must be a digit."
    ASSERT "(( 0 < NN ))" "The specified number of days must be greater than 0."
    ASSERT "[ -f ${sTableFPath} ]" "The specified table file must exist."
    if ! (( 0 < $(get_file_size "$sTableFPath") )); then return 1; fi

    local -i j=-1 k=-1

    # arrTableRec_sorted_unique
    local -a arrTableRec
    local -a arrTableRec_sorted_unique
    readarray -t arrTableRec < "${sTableFPath}"
    if ! (( 0 < ${#arrTableRec[@]} )); then return 1; fi
    readarray -t arrTableRec_sorted_unique < <(printf "%s\n" "${arrTableRec[@]}" | sort -u)
    local -ri nRecords=${#arrTableRec_sorted_unique[@]}
    if ! (( 0 < nRecords )); then return 1; fi

    # nNNdaysago, n1daysago
    local -ri nNow=TIMEBEGIN
    local -ri nTodayYYYYmmdd=$( date -d "$( date -d @"${TIMEBEGIN}" '+%F' )" +%s )
    local -ri nNNdaysago=$(( nNow-(NN*24*60*60)-(nNow-nTodayYYYYmmdd) )) # Today doesn't count.
    local -ri n1daysago=$(( nNow-(nNow-nTodayYYYYmmdd) ))

    # arrNNdatetime_, arrNNUrlName_
    for (( k=0, j=nRecords-1; 0<=j; j-- )); do
        local -i nThisLen=${#arrTableRec_sorted_unique[j]}
        ASSERT "(( 20 < nThisLen ))" "This record \"${arrTableRec_sorted_unique[j]}\" is too short; it doesn't seem like a legitimate record."
        local sDatetime=${arrTableRec_sorted_unique[j]: 0: 15 }
        local sUrlName=${arrTableRec_sorted_unique[j]: 16 }
        ASSERT "is_valid_datetime \"${sDatetime}\"" "The first 15 characters of the \"${arrTableRec_sorted_unique[j]}\" are not a valid timestamp."
        local sStdDatetime; sStdDatetime=$(trans2stddatetimestring "${sDatetime}")
        local -i nDatetime; nDatetime=$(date -d "${sStdDatetime}" +%s)
        if (( n1daysago <= nDatetime )); then continue; fi # Today doesn't count.
        if (( nDatetime < nNNdaysago )); then break; fi # Right, use `break` instead of `continue`, because the data has already been sorted and we are iterating in reverse order.
        arrNNdatetime_[k]=${nDatetime}
        arrNNUrlName_[k]=${sUrlName}
        ((k++))
    done

    ASSERT "(( ${#arrNNdatetime_[@]} == ${#arrNNUrlName_[@]} ))" "\"arrNNdatetime_\" must be equal to \"arrNNUrlName_\"."
    reverse_array arrNNdatetime_
    reverse_array arrNNUrlName_

    return 0
}

###############################################################################
############### function: print_yyyyMMddHHmmss_urlNameSlice ###################
###############################################################################
function print_yyyyMMddHHmmss_urlNameSlice() {
    local -n arrNNdatetime_=$1
    local -n arrNNUrlName_=$2
    local -i i=-1
    local -i nArrSize=${#arrNNdatetime_[@]}
    for (( i = 0; i < nArrSize; i++)); do
        sDatetime=$(date -d @"${arrNNdatetime_[i]}" +"%Y-%m-%d %H:%M:%S")
        printf "%s %s\n" "$sDatetime" "${arrNNUrlName_[i]}"
    done
}

###############################################################################
################### function: CombileSpacesAndTrimFile() ######################
###############################################################################
# https://unix.stackexchange.com/questions/102008/how-do-i-trim-leading-and-trailing-whitespace-from-each-line-of-some-output
function CombileSpacesAndTrimFile() {
    local fpath="$1"
    local -r tmpfpath=$(mktemp "${TMPDIR:-/tmp/}$(basename "$0").${FUNCNAME[0]}.XXXXXXXXXXXX")
    cat "${fpath}" | awk 'NF{$1=$1;print}' > "${tmpfpath}"
    mv -f "${tmpfpath}" "${fpath}" &>/dev/null
}
# -----------------------------------------------------------------------------
# # Test Case:
#     declare fpathtemp=tmptmptmp.txt
#     printf "\n\taaa\n\n  bbb\t   \n c   c\tc" > "${fpathtemp}"
#     CombileSpacesAndTrimFile "${fpathtemp}"
#     cat "${fpathtemp}"

###############################################################################
######################## function: phuck_sni_error ############################
###############################################################################
function phuck_sni_error() {
    local -r fpathPlaintext=$1
    local -r fpathCorrected2=$2
    # https://carets.app/zh/articles/yaml-bu-er-zhi-yes-no-on-off-true-false-yinhao
    # https://stackoverflow.com/questions/1250079/how-to-escape-single-quotes-within-single-quoted-strings#
    # - name: 🇺🇸230834 | ⚡️Telegram = t.me/L...
    #   password: AIcYjw5Oc9Rrrr9SGDUBbBIC
    #   port: 36712
    #   server: 38.76.150.108
    #   skip-cert-verify: true
    #   sni: 'off'
    #   tls: false
    #   type: hysteria2
    local beEdited=false
    if yq --exit-status 'tag == "!!map" or tag== "!!seq"' "${fpathPlaintext}" &>/dev/null; then
        # https://www.baeldung.com/linux/single-quote-within-single-quoted-string
        if    grep -q  'sni: off,'     "${fpathPlaintext}" &>/dev/null \
           || grep -q $'sni: \'off\',' "${fpathPlaintext}" &>/dev/null \
           || grep -q  'sni: "off",'   "${fpathPlaintext}" &>/dev/null \
           || grep -q  'sni: off$'     "${fpathPlaintext}" &>/dev/null \
           || grep -q $'sni: \'off\'$' "${fpathPlaintext}" &>/dev/null \
           || grep -q  'sni: "off"$'   "${fpathPlaintext}" &>/dev/null \
        ; then
            cp -f "${fpathPlaintext}" "${fpathCorrected2}" &>/dev/null

            sed -i -e  's/sni: off,/sni: fuck\.off,/g'         "${fpathCorrected2}" &>/dev/null
            sed -i -e $'s/sni: \'off\',/sni: \'fuck\.off\',/g' "${fpathCorrected2}" &>/dev/null
            sed -i -e  's/sni: "off",/sni: "fuck\.off",/g'     "${fpathCorrected2}" &>/dev/null
            sed -i -e  's/sni: off$/sni: fuck\.off/g'          "${fpathCorrected2}" &>/dev/null
            sed -i -e $'s/sni: \'off\'$/sni: \'fuck\.off\'/g'  "${fpathCorrected2}" &>/dev/null
            sed -i -e  's/sni: "off"$/sni: "fuck\.off"/g'      "${fpathCorrected2}" &>/dev/null

            beEdited=true
        fi
    else
        if grep -q 'sni=off&' "${fpathPlaintext}" 2>/dev/null; then
            sed -i -e 's/sni=off&/sni=fuck.off&/g' "${fpathPlaintext}" 2>/dev/null
            base64 -w0 "${fpathPlaintext}" > "${fpathCorrected2}"
            beEdited=true
        fi
    fi
    if $beEdited; then tee_echo "\"${fpathPlaintext}\" to \"${fpathCorrected2}\""; fi
    # https://stackoverflow.com/questions/5431909/returning-a-boolean-from-a-bash-function
    if $beEdited; then return 0; else return 1; fi
}

###############################################################################
################### function: are_there_spaces_in_string ######################
###############################################################################
function are_there_spaces_in_string() {
    # https://stackoverflow.com/questions/1473981/how-to-check-if-a-string-has-spaces-in-bash-shell
    local -r pattern=" |'"
    local -r string="$1"
    if [[ ${string} =~ ${pattern} ]]; then # slightly more readable: if [[ "$string" =~ ( |\') ]]
       return 0
    fi
    return 1
}
# -----------------------------------------------------------------------------
# # Test Case:
#     string="a b '' c '' d"
#     if are_there_spaces_in_string "$string"; then
#        echo "Matches"
#     else
#        echo "No matches"
#     fi

###############################################################################
##################################### END #####################################
###############################################################################