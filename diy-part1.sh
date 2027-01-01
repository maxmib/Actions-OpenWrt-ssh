#!/bin/bash
#============================================================
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
# Lisence: MIT
# Author: P3TERX
# Blog: https://p3terx.com
#============================================================

# Modify default IP
#sed -i 's/192.168.1.1/10.0.0.1/g' package/base-files/files/bin/config_generate

# 1. 添加并锁定 helloworld 源版本
sed -i '/helloworld/d' feeds.conf.default
sed -i '$a src-git helloworld https://github.com/fw876/helloworld^a95e2f63ca3c4ed85118cfb9ca01444303030899' feeds.conf.default

# 2. 单独拉取 helloworld 源码，以便在 part1 阶段直接打补丁
./scripts/feeds update helloworld

# 3. 注入 commit 6c162e1f 修复：解决多行注释导致 fw4 重载语法报错
SSR_RULES="feeds/helloworld/luci-app-ssr-plus/root/usr/bin/ssr-rules"
if [ -f "$SSR_RULES" ]; then
    awk '
    /^persist_nftables_rules\(\)/ {
        print "append_nftables_comment() {"
        print "\tlocal name=\"$1\""
        print "\tlocal value"
        print "\tvalue=$(printf '\''%s'\'' \"$2\" | tr '\''\\r\\n'\'' '\''  '\'')"
        print "\tprintf '\''# %s: %s\\n'\'' \"$name\" \"$value\" >> \"$NFTABLES_RULES_FILE\""
        print "}"
        print ""
    }
    {
        if ($0 ~ /echo "# (WAN_BP_IP|LAN_AC_IP|LAN_BP_IP|WAN_FW_IP|LAN_FP_IP|LAN_GM_IP):/) {
            line = $0
            while (match(line, /(WAN_BP_IP|LAN_AC_IP|LAN_BP_IP|WAN_FW_IP|LAN_FP_IP|LAN_GM_IP)/)) {
                var = substr(line, RSTART, RLENGTH)
                print "\tappend_nftables_comment \"" var "\" \"$" var "\""
                line = substr(line, RSTART + RLENGTH * 2 + 5)
            }
            next
        }
        print
    }' "$SSR_RULES" > "${SSR_RULES}.tmp" && mv "${SSR_RULES}.tmp" "$SSR_RULES"
    chmod +x "$SSR_RULES"
    echo "✅ 已成功修补 ssr-rules 多行注释持久化 Bug，修补后代码片段如下："
    grep -n -C 5 "append_nftables_comment" "$SSR_RULES"
else
    echo "❌ 错误：未找到 $SSR_RULES"
    exit 1
fi



#sed -i '$a src-git small https://github.com/xiaorouji/openwrt-passwall' feeds.conf.default
#sed -i '$a src-git small2 https://github.com/xiaorouji/openwrt-passwall2' feeds.conf.default
#sed -i '$a src-git small https://github.com/kenzok8/small' feeds.conf.default
#sed -i '$a src-git kenzo https://github.com/kenzok8/openwrt-packages' feeds.conf.default
#sed -i '$a src-git immortalwrt https://github.com/immortalwrt/packages' feeds.conf.default


git clone https://github.com/tty228/luci-app-serverchan.git package/luci-app-serverchan
git clone https://github.com/jerrykuku/luci-theme-argon.git  package/luci-theme-argon
git clone https://github.com/jerrykuku/luci-app-argon-config.git  package/luci-app-argon-config
git clone https://github.com/honwen/luci-app-aliddns.git  package/luci-app-aliddns
git clone https://github.com/maxmib/luci-app-msd-lite.git package/luci-app-msd_lite
