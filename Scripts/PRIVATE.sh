UPDATE_PACKAGE "open-app-filter" "destan19/OpenAppFilter" "oaf-6.1" "" "luci-app-appfilter oaf"

UPDATE_PACKAGE "homebox" "allonmymind/homebox-repo" "main" "pkg" "luci-app-homebox homebox"

#磁盘管理器和分区扩容（仓库名与包目录同名，不能用UPDATE_PACKAGE的pkg模式，会自删）
git clone --depth=1 --single-branch --branch main https://github.com/4IceG/luci-app-mini-diskmanager.git ./package/mini-diskmanager-tmp && mv ./package/mini-diskmanager-tmp/luci-app-mini-diskmanager ./package/ && rm -rf ./package/mini-diskmanager-tmp
git clone --depth=1 --single-branch --branch main https://github.com/sirpdboy/luci-app-partexp.git ./package/partexp-tmp && mv ./package/partexp-tmp/luci-app-partexp ./package/ && rm -rf ./package/partexp-tmp

#UniShare文件共享（linkease nas-packages + nas-packages-luci）
git clone --depth=1 --single-branch --branch master https://github.com/linkease/nas-packages.git ./package/nas-packages-tmp && mv ./package/nas-packages-tmp/network/services/unishare ./package/nas-packages-tmp/network/services/webdav2 ./package/nas-packages-tmp/network/services/ddnsto ./package/ && rm -rf ./package/nas-packages-tmp
git clone --depth=1 --single-branch --branch main https://github.com/linkease/nas-packages-luci.git ./package/nas-luci-tmp && mv ./package/nas-luci-tmp/luci/luci-app-unishare ./package/nas-luci-tmp/luci/luci-app-ddnsto ./package/ && rm -rf ./package/nas-luci-tmp

#wifiroam组网插件（多AP漫游，源码1823774778/wifiroam-plugin）
#git clone --depth=1 https://github.com/1823774778/wifiroam-plugin.git ./package/wifiroam-tmp && mv ./package/wifiroam-tmp/wifiroam ./package/wifiroam-tmp/luci-app-wifiroam ./package/ && rm -rf ./package/wifiroam-tmp
