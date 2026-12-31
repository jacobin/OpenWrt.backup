#!/bin/bash

# https://www.google.com/search?q=bash+%E5%88%86%E6%9E%90+%22declare+-p%22%E7%9A%84%E7%BB%93%E6%9E%9C%EF%BC%8C%E5%B9%B6%E8%90%83%E5%8F%96%E5%85%B6%E4%B8%AD%E5%8F%98%E9%87%8F%E5%90%8D&num=10&newwindow=1&sca_esv=46f02b01e52339b8&pws=0&gl=us&biw=2560&bih=1305&sxsrf=AKL5yDiKsyjXSI0lDPB9HCo4L7XK3RqR1A%3A1798705144769&ei=-A82a_--LryZ3boPj8WKiQ8&ved=2ahUKEwj_mtbpmv2YAxW8TFcBHY-iIvEQ4dUDegQIBxAM&oq=bash+%E5%88%86%E6%9E%90+%22declare+-p%22%E7%9A%84%E7%BB%93%E6%9E%9C%EF%BC%8C%E5%B9%B6%E8%90%83%E5%8F%96%E5%85%B6%E4%B8%AD%E5%8F%98%E9%87%8F%E5%90%8D&gs_lp=Egxnd3Mtd2l6LXNlcnAiPGJhc2gg5YiG5p6QICJkZWNsYXJlIC1wIueahOe7k-aenO-8jOW5tuiQg-WPluWFtuS4reWPmOmHj-WQjUgAUABYAHAAeACQAQCYAQCgAQCqAQC4AQzIAQCYAgCgAgCYAwCSBwCgBwCyBwC4BwDCBwDIBwCACAE&sclient=gws-wiz-serp
while IFS= read -r line; do
    # 匹配行首的 declare，跳过属性参数，捕获合法的变量名
    if [[ "$line" =~ ^declare[[:space:]]+[-a-zA-Z]+[[:space:]]+([a-zA-Z_][a-zA-Z0-9_]*) ]]; then
        echo "${BASH_REMATCH[1]}"
    fi
done < <( cat "$1" ) > "$1".varName