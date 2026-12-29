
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
sed -i '/helloworld/d' feeds.conf.default

sed -i '$a src-git helloworld https://github.com/fw876/helloworld;revert-1737-xray-core-25.6.8' feeds.conf.default

#sed -i '$a src-git small https://github.com/xiaorouji/openwrt-passwall' feeds.conf.default
#sed -i '$a src-git small2 https://github.com/xiaorouji/openwrt-passwall2' feeds.conf.default
#sed -i '$a src-git small https://github.com/kenzok8/small' feeds.conf.default
#sed -i '$a src-git kenzo https://github.com/kenzok8/openwrt-packages' feeds.conf.default
#sed -i '$a src-git immortalwrt https://github.com/immortalwrt/packages' feeds.conf.default


git clone https://github.com/tty228/luci-app-serverchan.git package/luci-app-serverchan
git clone https://github.com/jerrykuku/luci-theme-argon.git  package/luci-theme-argon
git clone https://github.com/jerrykuku/luci-app-argon-config.git  package/luci-app-argon-config
git clone https://github.com/honwen/luci-app-aliddns.git  package/luci-app-aliddns
#git clone https://github.com/ximiTech/luci-app-msd_lite.git  package/luci-app-msd_lite
#git clone https://github.com/maxmib/luci-app-msd.git package/luci-app-msd_lite
git clone -b openwrt-21.02 https://github.com/maxmib/luci-app-msd-lite.git package/luci-app-msd_lite
