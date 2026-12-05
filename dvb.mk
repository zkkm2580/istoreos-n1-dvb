# ============================================================================
# Self-contained DVB kernel module definitions for OpenWrt / iStoreOS 24.10
# (Linux 6.6). OpenWrt 24.10 removed the old dvb.mk / multimedia.mk, so we
# register the modules ourselves.
#
# INSTALL: copy this file to
#   openwrt/package/kernel/linux/modules/dvb.mk
#
# Supports: ITE IT9306 bridge (USB 048d:9306) via dvb-usb-af9035,
#           with af9033 / si2168 demod and si2157 tuner.
# ============================================================================

DVB_MENU:=DVB Support

define KernelPackage/dvb-core
  SUBMENU:=$(DVB_MENU)
  TITLE:=DVB core support
  KCONFIG:= \
	CONFIG_MEDIA_SUPPORT=m \
	CONFIG_MEDIA_USB_SUPPORT=y \
	CONFIG_MEDIA_DIGITAL_TV_SUPPORT=y \
	CONFIG_DVB_CORE=m
  FILES:=$(LINUX_DIR)/drivers/media/dvb-core/dvb-core.ko
  AUTOLOAD:=$(call AutoProbe,dvb-core,1)
endef

define KernelPackage/dvb-core/description
 DVB (Digital Video Broadcasting) core framework. Required by all DVB drivers.
endef
$(eval $(call KernelPackage,dvb-core))

define AddDepends/dvb-usb-v2
  SUBMENU:=$(DVB_MENU)
  DEPENDS:=+kmod-dvb-core +kmod-i2c-core +kmod-input-core $(1)
  KCONFIG:=CONFIG_DVB_USB_V2=m
  FILES:=$(LINUX_DIR)/drivers/media/usb/dvb-usb-v2/dvb-usb-v2.ko
  AUTOLOAD:=$(call AutoProbe,dvb-usb-v2)
endef

define KernelPackage/dvb-usb-v2
  $(call AddDepends/dvb-usb-v2)
  TITLE:=USB DVB devices (v2)
endef

define KernelPackage/dvb-usb-v2/description
 Support for DVB USB devices using the v2 framework (IT930x, AF9035, etc.).
endef
$(eval $(call KernelPackage,dvb-usb-v2))

define KernelPackage/dvb-usb-af9035
  SUBMENU:=$(DVB_MENU)
  TITLE:=Afatech AF9035 / ITE IT930x USB DVB bridge
  KCONFIG:= \
	CONFIG_DVB_USB_AF9035=m \
	CONFIG_DVB_AF9033=m \
	CONFIG_DVB_SI2168=m \
	CONFIG_MEDIA_TUNER_SI2157=m
  DEPENDS:=+kmod-dvb-usb-v2 +kmod-regmap-i2c
  FILES:= \
	$(LINUX_DIR)/drivers/media/usb/dvb-usb-v2/dvb-usb-af9035.ko \
	$(LINUX_DIR)/drivers/media/dvb-frontends/af9033.ko \
	$(LINUX_DIR)/drivers/media/dvb-frontends/si2168.ko \
	$(LINUX_DIR)/drivers/media/tuners/si2157.ko
  AUTOLOAD:=$(call AutoProbe,dvb-usb-af9035 si2168 af9033 si2157)
endef

define KernelPackage/dvb-usb-af9035/description
 USB DVB bridge driver for ITE IT9306 (048d:9306), used by many
 DVB-C/T/T2/DTMB sticks. Includes af9033 and si2168 demodulators
 and si2157 tuner.
endef
$(eval $(call KernelPackage,dvb-usb-af9035))

# ---- Optional extra demodulators / tuners (increase compatibility) --------

define DvbFrontend
  SUBMENU:=$(DVB_MENU)
  DEPENDS:=+kmod-dvb-core +kmod-i2c-core +kmod-regmap-i2c $(2)
  KCONFIG:=$(3)
  FILES:=$(LINUX_DIR)/drivers/media/dvb-frontends/$(1).ko
  AUTOLOAD:=$(call AutoProbe,$(1))
endef

define KernelPackage/dvb-af9033
  $(call DvbFrontend,af9033,+kmod-dvb-usb-v2,CONFIG_DVB_AF9033=m)
  TITLE:=Afatech AF9033 DVB demodulator
endef
$(eval $(call KernelPackage,dvb-af9033))

define KernelPackage/dvb-si2168
  $(call DvbFrontend,si2168,+kmod-dvb-usb-v2,CONFIG_DVB_SI2168=m)
  TITLE:=Silicon Labs Si2168 DVB demodulator
endef
$(eval $(call KernelPackage,dvb-si2168))

define KernelPackage/dvb-tuner-si2157
  SUBMENU:=$(DVB_MENU)
  TITLE:=Silicon Labs Si2157 TV tuner
  DEPENDS:=+kmod-dvb-core +kmod-i2c-core
  KCONFIG:=CONFIG_MEDIA_TUNER_SI2157=m
  FILES:=$(LINUX_DIR)/drivers/media/tuners/si2157.ko
  AUTOLOAD:=$(call AutoProbe,si2157)
endef
$(eval $(call KernelPackage,dvb-tuner-si2157))
