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

#修改argon主题字体和颜色
ARGON_FILE="$PACKAGE_PATH/luci-theme-argon/luci-app-argon-config/root/etc/config/argon"
FIX "theme-argon" "$ARGON_FILE" sed -i "s/primary '.*'/primary '#31a1a1'/g; s/'0.2'/'0.5'/g; s/'none'/'bing'/g; s/'600'/'normal'/g" "$ARGON_FILE"

#Argon只注册备用，不抢默认主题（默认7dollar）
ARGON_DEFAULTS="$PACKAGE_PATH/luci-theme-argon/luci-theme-argon/root/etc/uci-defaults/30_luci-theme-argon"
FIX "theme-argon-defaults" "$ARGON_DEFAULTS" sed -i "/set luci.main.mediaurlbase=\/luci-static\/argon/d" "$ARGON_DEFAULTS"

#修改aurora菜单式样
AURORA_PATH="$PACKAGE_PATH/luci-app-aurora-config/root/usr/share/aurora"
FIX "theme-aurora" "$AURORA_PATH" find "$AURORA_PATH" -type f -name '*.template' -exec sed -i \
	"s/nav_type '.*'/nav_type 'dropdown'/g; s/struct_radius_base '.*'/struct_radius_base '0.125rem'/g" {} +

#修改natmapt菜单位置
FIX "natmapt" "$PACKAGE_PATH/luci-app-natmapt" sed -i "s/network/services/g" \
	"$PACKAGE_PATH/luci-app-natmapt/root/usr/share/luci/menu.d/luci-app-natmap.json"
# 全局强制注入 13.6px 紧凑高密度字体与排版优化 (Handles.sh 阶段)
echo "==> 正在全局注入 13.6px 紧凑主题样式..."
for d in ./feeds/luci ./package/feeds/luci ./package/luci-theme-argon; do
	[ -d "$d" ] || continue
	find "$d" -type f -name "*.css" | while read -r css_file; do
		grep -q "Auto injected compact font" "$css_file" && continue
		printf '\n/* Auto injected compact font */\nhtml { font-size: 13.6px !important; }\n' >> "$css_file"
	done
done
