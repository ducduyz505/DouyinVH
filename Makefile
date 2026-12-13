TARGET := iphone:clang:latest:14.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = Aweme

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = DouyinVN
DouyinVN_FILES = Tweak.xm
DouyinVN_CFLAGS = -fobjc-arc
DouyinVN_FRAMEWORKS = UIKit Foundation

include $(THEOS)/makefiles/tweak.mk