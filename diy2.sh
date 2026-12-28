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
sed -i 's/192.168.1.1/192.168.199.1/g' package/base-files/files/bin/config_generate
#sed -i 's/9625784cf2e4fd9842f1d407681ce4878b5b0dcddbcd31c6135114a30c71e6a8/5de8c8e29aaa3fb9cc6b47bb27299f271354ebb72514e3accadc7d38b5bbaa72/g' feeds/packages/utils/jq/Makefile
#sed -i 's/result.insecure = "0"/result.insecure = "1"/g' package/feeds/helloworld/luci-app-ssr-plus/root/usr/share/shadowsocksr/subscribe.lua
#sed -i 's/7a0154d2de18373e52783d1b64cf5204471049c2d2c64f0b3323d7f430aa4275/da5af052265fbfba7a11ee4195257f9bc13f44d054d8fdcbace0639360870035/g' feeds/helloworld/simple-obfs/Makefile
#sed -i 's/b3898ad0a557bc8b0bbb2f3888101d461944239b0b7d4d4c6f164d73694a4595/9d2293f16629d1e30ede304ccddbaaa4e922c1c5e7ea04cef0e9d274aafa6109/g' feeds/helloworld/shadowsocks-libev/Makefile
find feeds/helloworld/ -name "Makefile" -exec sed -i 's/PKG_MIRROR_HASH:=.*/PKG_MIRROR_HASH:=skip/g' {} +
#sed -i 's/+3proxy//g' feeds/helloworld/luci-app-ssr-plus/Makefile
# 移除 luci-app-ssr-plus 中缺失的 3proxy 和 kcptun-client 依赖，防止 apk 打包报错
#sed -i 's/+3proxy//g; s/+kcptun-client//g' feeds/helloworld/luci-app-ssr-plus/Makefile
# 1. 在 .config 中明确禁用 SSR-Plus 的 HTTP 代理 (3proxy) 和 Kcptun 组件
sed -i '/CONFIG_PACKAGE_luci-app-ssr-plus_INCLUDE_Http_Proxy/d' .config
sed -i '/CONFIG_PACKAGE_luci-app-ssr-plus_INCLUDE_Kcptun/d' .config
echo "# CONFIG_PACKAGE_luci-app-ssr-plus_INCLUDE_Http_Proxy is not set" >> .config
echo "# CONFIG_PACKAGE_luci-app-ssr-plus_INCLUDE_Kcptun is not set" >> .config

# 2. 双保险：直接从 luci-app-ssr-plus 的 Makefile 中移除这两个缺失的依赖声明
sed -i '/INCLUDE_Http_Proxy:3proxy/d; /INCLUDE_Kcptun:kcptun-client/d' package/feeds/helloworld/luci-app-ssr-plus/Makefile

# 3. 移除 serverchan 对缺失的 wrtbwmon 的依赖
#sed -i 's/+wrtbwmon//g' package/luci-app-serverchan/Makefile




# Set Rust build arg llvm.download-ci-llvm to false.
RUST_MAKEFILE="feeds/packages/lang/rust/Makefile"
if [[ -f "${RUST_MAKEFILE}" ]]; then
  sed -i 's/--set=llvm\.download-ci-llvm=true/--set=llvm.download-ci-llvm=false/' "${RUST_MAKEFILE}"
else
  echo "File ${RUST_MAKEFILE} does not exist." >&2
fi


#or use below code in workflow 
#printf '#!/bin/sh\nCLIENT_LUA="/usr/lib/lua/luci/model/cbi/shadowsocksr/client.lua"\nif [ -f "$CLIENT_LUA" ] && ! grep -q "m.on_after_commit" "$CLIENT_LUA"; then\n    sed -i '\''/^return m/i m.on_after_commit = function(self)\\n\\tluci.sys.call("/etc/init.d/shadowsocksr restart >/dev/null 2>&1 &")\\nend\\n'\'' "$CLIENT_LUA"\n    rm -rf /tmp/luci-indexcache /tmp/luci-modulecache/*\nfi\nuci -q delete ucitrack.@shadowsocksr[0] 2>/dev/null || true\nuci add ucitrack shadowsocksr\nuci set ucitrack.@shadowsocksr[-1].init="shadowsocksr"\nuci commit ucitrack\nexit 0\n' > package/base-files/files/etc/uci-defaults/99-custom-ssr-trigger && chmod +x package/base-files/files/etc/uci-defaults/99-custom-ssr-trigger

mkdir -p package/base-files/files/etc/uci-defaults
cat << 'EOF' > package/base-files/files/etc/uci-defaults/99-custom-ssr-trigger
#!/bin/sh

# 1. 修复客户端主页面 (client.lua) 保存后不触发重启的问题
CLIENT_LUA="/usr/lib/lua/luci/model/cbi/shadowsocksr/client.lua"
if [ -f "$CLIENT_LUA" ] && ! grep -q "m.on_after_commit" "$CLIENT_LUA"; then
    sed -i '/^return m/i m.on_after_commit = function(self)\n\tluci.sys.call("/etc/init.d/shadowsocksr restart >/dev/null 2>&1 &")\nend\n' "$CLIENT_LUA"
fi

uci -q delete ucitrack.@shadowsocksr[0] 2>/dev/null || true
uci add ucitrack shadowsocksr
uci set ucitrack.@shadowsocksr[-1].init='shadowsocksr'
uci commit ucitrack
exit 0
EOF
chmod +x package/base-files/files/etc/uci-defaults/99-custom-ssr-trigger

cat << 'EOF' > package/base-files/files/etc/uci-defaults/99-fix-ecm-boot
#!/bin/sh

# 1. 禁用 qca-nss-ecm 默认 S19 开机自启
if [ -f /etc/init.d/qca-nss-ecm ]; then
    /etc/init.d/qca-nss-ecm disable
fi

# 2. 在 /etc/rc.local 的 exit 0 前插入延迟 30 秒启动（防止重复写入）
if [ -f /etc/rc.local ] && ! grep -q "qca-nss-ecm" /etc/rc.local; then
    sed -i '/exit 0/i sleep 30 && /etc/init.d/qca-nss-ecm start &' /etc/rc.local
fi

exit 0
EOF
chmod +x package/base-files/files/etc/uci-defaults/99-fix-ecm-boot


