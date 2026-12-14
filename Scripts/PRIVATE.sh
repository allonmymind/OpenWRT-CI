UPDATE_PACKAGE "open-app-filter" "destan19/OpenAppFilter" "oaf-6.1" "" "luci-app-appfilter oaf"

UPDATE_PACKAGE "homebox" "allonmymind/homebox-repo" "main" "pkg" "luci-app-homebox homebox"

#磁盘管理器和分区扩容（仓库名与包目录同名，不能用UPDATE_PACKAGE的pkg模式，会自删）
git clone --depth=1 --single-branch --branch main https://github.com/4IceG/luci-app-mini-diskmanager.git ./package/mini-diskmanager-tmp && mv ./package/mini-diskmanager-tmp/luci-app-mini-diskmanager ./package/ && rm -rf ./package/mini-diskmanager-tmp
git clone --depth=1 --single-branch --branch main https://github.com/sirpdboy/luci-app-partexp.git ./package/partexp-tmp && mv ./package/partexp-tmp/luci-app-partexp ./package/ && rm -rf ./package/partexp-tmp
