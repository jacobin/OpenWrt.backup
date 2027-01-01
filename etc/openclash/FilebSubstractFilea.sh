#!/bin/bash

# https://www.google.com/search?q=bash+%E6%8A%8A%E6%96%87%E4%BB%B6a%E4%B8%AD%E4%B8%8D%E5%AD%98%E5%9C%A8%E4%BA%8E%E6%96%87%E4%BB%B6b%E7%9A%84%E8%A1%8C%E5%86%85%E5%AE%B9%E8%BF%87%E6%BB%A4%E5%87%BA%E6%9D%A5
grep -Fxvf "$2" "$1" > "$3"