#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

FEEDS_PATH="./feeds"
PACKAGE_PATH="./package"

#修补命令统一入口：FIX <名称> <守卫目录> <命令...>
#守卫目录不存在时直接跳过，保证在 bash -e 下不中断
FIX() {
	local NAME=$1
	local GUARD=$2
	shift 2

	[ -d "$GUARD" ] || [ -f "$GUARD" ] || return 0

	echo " "
	if "$@"; then
		echo "$NAME has been fixed!"
	else
		echo "$NAME fix failed; continuing!"
	fi
}

#关闭GnuTLS的TPM2自动探测，避免引入未声明的TSS2依赖
GNUTLS_FILE="$FEEDS_PATH/packages/libs/gnutls/Makefile"
FIX "gnutls" "$GNUTLS_FILE" sed -i '/package.mk/a CONFIGURE_ARGS += --without-tpm2' "$GNUTLS_FILE"

#Argon青色预设直接写进主题包（不装argon-config设置页，保留#31a1a1外观）
#ARGON_CONFIG_DIR="$PACKAGE_PATH/luci-theme-argon/luci-theme-argon/root/etc/config"
#if [ -d "$PACKAGE_PATH/luci-theme-argon/luci-theme-argon" ]; then
#	mkdir -p "$ARGON_CONFIG_DIR"
#	cat > "$ARGON_CONFIG_DIR/argon" <<'EOF'
#config global
#	option primary '#31a1a1'
#	option dark_primary '#483d8b'
#	option progressbar_font '#2e2b60'
#	option font_weight 'normal'
#	option blur '10'
#	option blur_dark '10'
#	option transparency '0.5'
#	option transparency_dark '0.5'
#	option mode 'normal'
#	option online_wallpaper 'bing'
#EOF
#	echo "theme-argon-preset has been fixed!"
#fi

#去掉LuCI自带插件菜单（无界面扩展插件，空页面）
LUCI_SYSTEM_MENU="$FEEDS_PATH/luci/modules/luci-mod-system/root/usr/share/luci/menu.d/luci-mod-system.json"
FIX "luci-plugins-menu" "$LUCI_SYSTEM_MENU" sed -i '/"admin\/system\/plugins": {/,/^\t},$/d' "$LUCI_SYSTEM_MENU"

#Argon只注册备用，不抢默认主题（默认7dollar）
#ARGON_DEFAULTS="$PACKAGE_PATH/luci-theme-argon/luci-theme-argon/root/etc/uci-defaults/30_luci-theme-argon"
#FIX "theme-argon-defaults" "$ARGON_DEFAULTS" sed -i "/set luci.main.mediaurlbase=\/luci-static\/argon/d" "$ARGON_DEFAULTS"

#ttyd 1.7.7配libwebsockets 5.1会起来就退，确保feed带run-libuv-loop补丁，缺了就补下载
TTYD_PATCH_DIR="$FEEDS_PATH/packages/utils/ttyd/patches"
if [ -d "$FEEDS_PATH/packages/utils/ttyd" ] && [ ! -f "$TTYD_PATCH_DIR/110-run-libuv-loop-directly.patch" ]; then
	mkdir -p "$TTYD_PATCH_DIR"
	curl -fsSL -o "$TTYD_PATCH_DIR/110-run-libuv-loop-directly.patch" https://raw.githubusercontent.com/immortalwrt/packages/master/utils/ttyd/patches/110-run-libuv-loop-directly.patch && echo "ttyd-libuv-patch has been fixed!"
fi

#7dollar模板import自家luci.7dollar模块，ucode预编译解析不到路径，关闭UT预编译
DOLLAR_MAKEFILE="$PACKAGE_PATH/luci-theme-7dollar/Makefile"
FIX "theme-7dollar-utmin" "$DOLLAR_MAKEFILE" sed -i '/^LUCI_MINIFY_JS:=0/a LUCI_MINIFY_UT:=0' "$DOLLAR_MAKEFILE"

#菜单位置整理：磁盘管理器服务->系统，UPnP服务->网络，UniShare NAS->服务
DISK_MENU="$PACKAGE_PATH/luci-app-mini-diskmanager/root/usr/share/luci/menu.d/luci-app-mini-diskmanager.json"
FIX "menu-diskmanager-system" "$DISK_MENU" sed -i 's|admin/services/mini-diskmanager|admin/system/mini-diskmanager|g' "$DISK_MENU"
UPNP_MENU="$PACKAGE_PATH/packages/luci-app-upnp/root/usr/share/luci/menu.d/luci-app-upnp.json"
FIX "menu-upnp-network" "$UPNP_MENU" sed -i 's|admin/services/upnp|admin/network/upnp|g' "$UPNP_MENU"
UNISHARE_CTRL="$PACKAGE_PATH/luci-app-unishare/luasrc/controller/unishare.lua"
FIX "menu-unishare-services" "$UNISHARE_CTRL" sed -i 's|"admin", "nas", "unishare"|"admin", "services", "unishare"|g' "$UNISHARE_CTRL"
FIX "menu-unishare-title" "$UNISHARE_CTRL" sed -i 's|_("UniShare")|_("文件共享")|g' "$UNISHARE_CTRL"
DDNSTO_CTRL="$PACKAGE_PATH/luci-app-ddnsto/luasrc/controller/ddnsto.lua"
FIX "menu-ddnsto-title" "$DDNSTO_CTRL" sed -i 's|_("DDNSTO 远程控制")|_("DDNSTO")|' "$DDNSTO_CTRL"
#HOMEPROXY_MENU="$PACKAGE_PATH/packages/luci-app-homeproxy/root/usr/share/luci/menu.d/luci-app-homeproxy.json"
#FIX "menu-homeproxy-title" "$HOMEPROXY_MENU" sed -i 's/"title": "HomeProxy"/"title": "Homeproxy"/' "$HOMEPROXY_MENU"
#HomeProxy客户端页适配新版LuCI：tools/firewall.js要求Hosts对象，传原始字典会报getIPHints is not a function
HOMEPROXY_CLIENT="$PACKAGE_PATH/packages/luci-app-homeproxy/htdocs/luci-static/resources/view/homeproxy/client.js"
FIX "homeproxy-hosts-object" "$HOMEPROXY_CLIENT" sed -i 's/hosts *= *data\[2\]?\.hosts;/hosts = data[2];/' "$HOMEPROXY_CLIENT"
HOMEBOX_CTRL="$PACKAGE_PATH/luci-app-homebox/luasrc/controller/homebox.lua"
FIX "menu-homebox-title" "$HOMEBOX_CTRL" sed -i 's|_("Homebox")|_("内网测速")|' "$HOMEBOX_CTRL"
FRPC_MENU="$FEEDS_PATH/luci/applications/luci-app-frpc/root/usr/share/luci/menu.d/luci-app-frpc.json"
FIX "menu-frpc-title" "$FRPC_MENU" sed -i 's/"title": "frp"/"title": "反向代理"/' "$FRPC_MENU"
FIX "menu-upnp-title" "$UPNP_MENU" sed -i 's/"title": "UPnP IGD & PCP"/"title": "UPNP"/' "$UPNP_MENU"
WIFIROAM_MENU="$PACKAGE_PATH/luci-app-wifiroam/root/usr/share/luci/menu.d/luci-app-wifiroam.json"
FIX "menu-wifiroam-network" "$WIFIROAM_MENU" sed -i 's|admin/mesh|admin/network/mesh|g' "$WIFIROAM_MENU"
DOLLAR_MENU="$PACKAGE_PATH/luci-theme-7dollar/root/usr/share/luci/menu.d/luci-theme-7dollar.json"
FIX "menu-7dollar-appearance-zh" "$DOLLAR_MENU" sed -i 's/"title": "Appearance"/"title": "外观与首页"/' "$DOLLAR_MENU"
FIX "menu-7dollar-appearance-only" "$DOLLAR_MENU" sed -i '/admin\/system\/appearance/,/^}/ s|"acl": \[ "luci-theme-7dollar" \]|"acl": [ "luci-theme-7dollar" ], "uci": {"luci": {"main": {"mediaurlbase": "/luci-static/7dollar"}}}|' "$DOLLAR_MENU"
DOLLAR_APPS="$PACKAGE_PATH/luci-theme-7dollar/htdocs/luci-static/resources/view/7dollar/apps.js"
FIX "7dollar-apps-system-cat" "$DOLLAR_APPS" sed -i "s/const CAT = { services:/const CAT = { system: T('系统', 'System'), network: T('网络', 'Network'), services:/" "$DOLLAR_APPS"
DOLLAR_COMMON="$PACKAGE_PATH/luci-theme-7dollar/htdocs/luci-static/resources/7dollar/common.js"
FIX "7dollar-system-plugins" "$DOLLAR_COMMON" sed -i "s|'admin/system/leds', 'admin/status/syslog'|'admin/system/leds', 'admin/system/ttyd', 'admin/system/mini-diskmanager', 'admin/system/partexp', 'admin/status/syslog'|" "$DOLLAR_COMMON"
FIX "7dollar-system-order" "$DOLLAR_COMMON" sed -i "s|pages: \[ 'admin/system/system', 'admin/system/appearance', 'admin/status/overview', 'admin/status/logs',|pages: [ 'admin/system/system', 'admin/system/appearance', 'admin/status/overview', 'admin/status/logs', 'admin/status/realtime', 'admin/status/processes',|" "$DOLLAR_COMMON"
FIX "7dollar-system-order2" "$DOLLAR_COMMON" sed -i "s|'admin/system/package-manager', 'admin/system/opkg', 'admin/system/flash', 'admin/system/reboot' \],|'admin/system/package-manager', 'admin/system/opkg', 'admin/system/flash', 'admin/system/crontab', 'admin/system/startup', 'admin/system/mounts', 'admin/system/mini-diskmanager', 'admin/system/partexp', 'admin/system/ttyd', 'admin/system/leds', 'admin/system/reboot' ],|" "$DOLLAR_COMMON"
#wifiroam安全修复：禁用WAN侧配对放行、默认关闭、补iw/tc依赖
WIFIROAMD="$PACKAGE_PATH/wifiroam/files/wifiroamd.uc"
FIX "wifiroam-no-wan-pair" "$WIFIROAMD" sed -i 's/let want = state.cfg.role == "unconfigured" && has_wan;/let want = false;/' "$WIFIROAMD"
WIFIROAM_CFG="$PACKAGE_PATH/wifiroam/files/wifiroam.config"
FIX "wifiroam-default-off" "$WIFIROAM_CFG" sed -i "2s/option enabled '1'/option enabled '0'/" "$WIFIROAM_CFG"
WIFIROAM_MK="$PACKAGE_PATH/wifiroam/Makefile"
FIX "wifiroam-deps" "$WIFIROAM_MK" sed -i 's/+ucode-mod-digest/+ucode-mod-digest +iw +tc-tiny/' "$WIFIROAM_MK"

#修改aurora菜单式样
AURORA_PATH="$PACKAGE_PATH/luci-app-aurora-config/root/usr/share/aurora"
FIX "theme-aurora" "$AURORA_PATH" find "$AURORA_PATH" -type f -name '*.template' -exec sed -i \
	"s/nav_type '.*'/nav_type 'dropdown'/g; s/struct_radius_base '.*'/struct_radius_base '0.125rem'/g" {} +

#修改natmapt菜单位置
FIX "natmapt" "$PACKAGE_PATH/luci-app-natmapt" sed -i "s/network/services/g" \
	"$PACKAGE_PATH/luci-app-natmapt/root/usr/share/luci/menu.d/luci-app-natmap.json"
# 全局强制注入 13.6px 紧凑高密度字体与排版优化 (Handles.sh 阶段)
#echo "==> 正在全局注入 13.6px 紧凑主题样式..."
#for d in ./feeds/luci ./package/feeds/luci ./package/luci-theme-argon; do
#	[ -d "$d" ] || continue
#	find "$d" -type f -name "*.css" | while read -r css_file; do
#		grep -q "Auto injected compact font" "$css_file" && continue
#		printf '\n/* Auto injected compact font */\nhtml { font-size: 13.6px !important; }\ndiv[style*="grid-template-columns:repeat"]{grid-template-columns:repeat(auto-fit,minmax(160px,1fr))!important}\ndiv[style*="grid-template-columns:repeat"] .ifacebox{width:auto!important;flex-basis:auto!important}\n' >> "$css_file"
#	done
#done

