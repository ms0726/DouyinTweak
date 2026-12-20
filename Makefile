TARGET := iphone:clang:latest:14.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := DouyinTweak
DouyinTweak_FILES := Tweak.xm
DouyinTweak_CFLAGS := -fobjc-arc
DouyinTweak_FRAMEWORKS := UIKit Foundation CoreGraphics

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 Aweme || true"
