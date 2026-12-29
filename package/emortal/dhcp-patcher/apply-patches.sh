#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -P "$(dirname "$0")" && pwd -P)
patch="$script_dir/luci-dhcp-instance.patch"

if [ ! -r "$patch" ]; then
    echo "找不到补丁或无法读取：$patch" >&2
    exit 1
fi

cd "${OPENWRT_ROOT:-$script_dir/../../..}"
if [ ! -d feeds/luci/modules ]; then
    echo "找不到 LuCI 源码：$PWD/feeds/luci/modules" >&2
    exit 1
fi

cd feeds/luci
if git apply --reverse --check "$patch" 2>/dev/null; then
    echo "LuCI DHCP 补丁已应用，跳过。"
    exit 0
fi

if ! git apply --check "$patch"; then
    echo "补丁检查失败，请核对 LuCI 版本和本地修改。" >&2
    exit 1
fi

git apply "$patch"
echo "LuCI DHCP 补丁应用成功。"
