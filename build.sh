#!/bin/bash
# douyin-recover-id-mock 一键构建脚本（macOS / Linux 上运行，需安装 Theos）
set -e

echo "==== [1/3] 检查 Theos 环境 ===="
if [ -z "$THEOS" ]; then
    echo "未检测到 THEOS 环境变量。"
    echo "请先安装 Theos，并执行： export THEOS=/path/to/theos"
    echo "并安装 SDK： make douyin-recover-id-mock"
    exit 1
fi

echo "==== [2/3] 开始编译 ===="
make

echo "==== [3/3] 构建完成，deb 文件位置：==== "
ls -lh .theos/douyin-recover-id-mock.deb
echo ""
echo "安装方式（越狱设备）："
echo "  方法A：把 .deb 传到设备，用 Sileo / Zebra 直接安装，重启 SpringBoard"
echo "  方法B：scp 到设备后 dpkg -i 安装，再 killall Douyin 重启抖音"
echo "  方法C：放到 /var/root/Media/Cydia/Install 后重启越狱"
