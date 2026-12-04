# PengTouch —— 支付宝「碰一下」iOS 14 兼容补丁
# 用 Theos 编译：make package FINALPACKAGE=1

include $(THEOS)/makefiles/common.mk

TARGET = iphone:latest:14.0
ARCHS = arm64

TWEAK_NAME = PengTouch AppClipBypass

PengTouch_FILES = Sources/PengTouch.m
PengTouch_FRAMEWORKS = Foundation UIKit
PengTouch_CFLAGS = -fobjc-arc -Wno-unused-parameter

AppClipBypass_FILES = Sources/AppClipBypass.m
AppClipBypass_FRAMEWORKS = Foundation
AppClipBypass_CFLAGS = -fobjc-arc -Wno-unused-parameter

include $(THEOS_MAKE_PATH)/tweak.mk
