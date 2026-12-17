# Navidrome — native OpenWrt/iStoreOS package
# (x86_64 / aarch64_generic / arm_cortex-a15_neon-vfpv4 / riscv64_generic)
# Repackaged from the official statically-linked Linux binary. The Navidrome
# binary is built statically (no glibc/musl runtime dependency), so no private
# runtime library needs to be bundled on this musl-based target.

include $(TOPDIR)/rules.mk

PKG_NAME:=navidrome
PKG_VERSION:=0.65.0
PKG_RELEASE:=1

PKG_LICENSE:=GPL-3.0
PKG_MAINTAINER:=Local repackage

# 按目标架构选择对应的官方静态二进制
# NAV_ARCH 同时作为包架构名与资产目录名：
#   x86_64 / aarch64_generic / arm_cortex-a15_neon-vfpv4 / riscv64_generic
ifeq ($(ARCH),x86_64)
  NAV_ARCH:=x86_64
else ifeq ($(ARCH),aarch64)
  NAV_ARCH:=aarch64_generic
else ifeq ($(ARCH),arm)
  NAV_ARCH:=arm_cortex-a15_neon-vfpv4
else ifeq ($(ARCH),riscv64)
  NAV_ARCH:=riscv64_generic
else
  NAV_ARCH:=x86_64
endif

include $(INCLUDE_DIR)/package.mk

define Package/navidrome
  SECTION:=multimedia
  CATEGORY:=Multimedia
  TITLE:=Navidrome music server (Subsonic/Airsonic compatible)
  URL:=https://www.navidrome.org/
  DEPENDS:=@(TARGET_x86_64||TARGET_armsr||TARGET_starfive||TARGET_sifiveu||TARGET_d1)
endef

define Package/navidrome/description
  Navidrome is a self-hosted music server and streamer compatible with the
  Subsonic/Airsonic API. This package repackages the official static Linux
  binary (x86_64 / aarch64 / armv7 / riscv64) with a procd service, UCI config and a generated TOML file.
  Transcoding requires ffmpeg (install the ffmpeg package separately);
  direct streaming of natively supported formats works without it.
  The LuCI administration panel is provided by luci-app-navidrome.
endef

define Package/navidrome/conffiles
  /etc/config/navidrome
  /etc/navidrome/navidrome.toml
endef

define Build/Prepare
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/navidrome/install
	$(INSTALL_DIR) $(1)/etc/config $(1)/etc/init.d $(1)/etc/navidrome $(1)/etc/uci-defaults
	$(INSTALL_DIR) $(1)/usr/bin $(1)/usr/libexec/navidrome
	$(INSTALL_DATA) ./files/etc/config/navidrome $(1)/etc/config/
	$(INSTALL_BIN) ./files/etc/init.d/navidrome $(1)/etc/init.d/
	$(INSTALL_BIN) ./files/etc/uci-defaults/40_navidrome $(1)/etc/uci-defaults/
	$(INSTALL_BIN) ./files/assets/$(NAV_ARCH)/navidrome $(1)/usr/bin/navidrome
	$(INSTALL_BIN) ./files/usr/libexec/navidrome/generate-config $(1)/usr/libexec/navidrome/
	$(INSTALL_BIN) ./files/usr/libexec/navidrome/status $(1)/usr/libexec/navidrome/
endef

define Package/navidrome/postinst
#!/bin/sh
[ -n "${IPKG_INSTROOT:-}" ] && exit 0
/etc/init.d/navidrome enable
/etc/init.d/navidrome start
exit 0
endef

define Package/navidrome/prerm
#!/bin/sh
[ -n "${IPKG_INSTROOT:-}" ] && exit 0
/etc/init.d/navidrome stop 2>/dev/null || true
/etc/init.d/navidrome disable 2>/dev/null || true
exit 0
endef

$(eval $(call BuildPackage,navidrome))
