# LuCI panel for Navidrome (legacy Lua CBI panel)

include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-navidrome
PKG_VERSION:=0.65.0
PKG_RELEASE:=1

PKG_LICENSE:=Apache-2.0
PKG_MAINTAINER:=Local repackage

LUCI_TITLE:=LuCI support for Navidrome
LUCI_DEPENDS:=+navidrome

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
