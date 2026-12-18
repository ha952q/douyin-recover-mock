# douyin-recover-id-mock Makefile
# 编译环境：macOS + Theos

TARGET := iphone:clang:latest:15.0
ARCHS = arm64 arm64e
INSTALL_PATH := /Library/MobileSubstrate/DynamicLibraries

TWEAK_NAME = douyin-recover-id-mock

douyin-recover-id-mock_FILES = Tweak.xm
douyin-recover-id-mock_CFLAGS = -fobjc-arc -Wno-gnu-null-compare
douyin-recover-id-mock_FRAMEWORKS = UIKit Foundation
douyin-recover-id-mock_PRIVATE_FRAMEWORKS = Cepheus

# 抖音国内版包名，插件只在这个进程里加载
douyin-recover-id-mock_INSTALL_FILTER = com.ss.android.ugc.aweme

include $(THEOS_MAKE_PATH)/tweak.mk

# 清理编译产物
clean:
	rm -rf .theos/obj/debug .theos/obj/release
	rm -f .theos/douyin-recover-id-mock.deb .theos/douyin-recover-id-mock.plist

# 一键构建并打包
package: clean
	$(MAKE)
	@echo "===== 构建完成 ====="
	@ls -lh .theos/douyin-recover-id-mock.deb
