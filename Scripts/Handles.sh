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


#去掉LuCI自带插件菜单（无界面扩展插件，空页面）
LUCI_SYSTEM_MENU="$FEEDS_PATH/luci/modules/luci-mod-system/root/usr/share/luci/menu.d/luci-mod-system.json"
FIX "luci-plugins-menu" "$LUCI_SYSTEM_MENU" sed -i '/"admin\/system\/plugins": {/,/^\t},$/d' "$LUCI_SYSTEM_MENU"


#7dollar模板import自家luci.7dollar模块，ucode预编译解析不到路径，关闭UT预编译
DOLLAR_MAKEFILE="$PACKAGE_PATH/luci-theme-7dollar/Makefile"
FIX "theme-7dollar-utmin" "$DOLLAR_MAKEFILE" sed -i '/^LUCI_MINIFY_JS:=0/a LUCI_MINIFY_UT:=0' "$DOLLAR_MAKEFILE"

#菜单位置整理：磁盘管理器服务->系统，UPnP服务->网络，UniShare NAS->服务
DISK_MENU="$PACKAGE_PATH/luci-app-mini-diskmanager/root/usr/share/luci/menu.d/luci-app-mini-diskmanager.json"
FIX "menu-diskmanager-system" "$DISK_MENU" sed -i 's|admin/services/mini-diskmanager|admin/system/mini-diskmanager|g' "$DISK_MENU"
UPNP_MENU="$PACKAGE_PATH/luci-app-upnp/root/usr/share/luci/menu.d/luci-app-upnp.json"
FIX "menu-upnp-network" "$UPNP_MENU" sed -i 's|admin/services/upnp|admin/network/upnp|g' "$UPNP_MENU"
UNISHARE_CTRL="$PACKAGE_PATH/luci-app-unishare/luasrc/controller/unishare.lua"
FIX "menu-unishare-services" "$UNISHARE_CTRL" sed -i 's|"admin", "nas", "unishare"|"admin", "services", "unishare"|g' "$UNISHARE_CTRL"
FIX "menu-unishare-title" "$UNISHARE_CTRL" sed -i 's|_("UniShare")|_("文件共享")|g' "$UNISHARE_CTRL"
WIFIROAM_MENU="$PACKAGE_PATH/luci-app-wifiroam/root/usr/share/luci/menu.d/luci-app-wifiroam.json"
FIX "menu-wifiroam-network" "$WIFIROAM_MENU" sed -i 's|admin/mesh|admin/network/mesh|g' "$WIFIROAM_MENU"
DOLLAR_MENU="$PACKAGE_PATH/luci-theme-7dollar/root/usr/share/luci/menu.d/luci-theme-7dollar.json"
FIX "menu-7dollar-appearance-zh" "$DOLLAR_MENU" sed -i 's/"title": "Appearance"/"title": "外观与首页"/' "$DOLLAR_MENU"
FIX "menu-7dollar-appearance-only" "$DOLLAR_MENU" sed -i '/admin\/system\/appearance/,/^}/ s|"acl": \[ "luci-theme-7dollar" \]|"acl": [ "luci-theme-7dollar" ], "uci": {"luci": {"main": {"mediaurlbase": "/luci-static/7dollar"}}}|' "$DOLLAR_MENU"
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

