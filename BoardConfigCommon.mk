#
# Copyright (C) 2018 The LineageOS Project
# Modified for chagalllte.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

COMMON_PATH := device/samsung/universal5420-common

BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# Include path
TARGET_SPECIFIC_HEADER_PATH := $(COMMON_PATH)/include

# Audio
TARGET_AUDIOHAL_VARIANT := samsung
USE_XML_AUDIO_POLICY_CONF := 1

# Backlight
BACKLIGHT_PATH := "/sys/class/backlight/panel/brightness"

# Binder
# TARGET_USES_64_BIT_BINDER := true

# Bluetooth
BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_BLUETOOTH_BCM := true
$(call soong_config_set,brcm_libbt,custom_bt_config,:universal5420_libbt_vndcfg)

# CPU
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a15

# Compatibility Matrix
DEVICE_MATRIX_FILE := $(COMMON_PATH)/compatibility_matrix.xml

# Dedupe VNDK libraries with identical core variants.
TARGET_VNDK_USE_CORE_VARIANT := true

# Dexpreopt
ifeq ($(HOST_OS),linux)
  ifneq ($(TARGET_BUILD_VARIANT),eng)
    WITH_DEXPREOPT_BOOT_IMG_AND_SYSTEM_SERVER_ONLY ?= false
    WITH_DEXPREOPT := true
  endif
endif

# Extracted with libbootimg
BOARD_CUSTOM_BOOTIMG := true
BOARD_CUSTOM_BOOTIMG_MK := hardware/samsung/mkbootimg.mk
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_IMAGE_NAME := zImage
#BOARD_KERNEL_CMDLINE := The bootloader ignores the cmdline from the boot.img

# Filesystems
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SYSTEMIMAGE_JOURNAL_SIZE := 0
TARGET_USERIMAGES_USE_EXT4 := true

# FIMG2D
BOARD_USES_SKIA_FIMGAPI := true

# Firmware
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# Graphics
BOARD_USES_EXYNOS5_COMMON_GRALLOC := true
TARGET_ADDITIONAL_GRALLOC_10_USAGE_BITS := 0x2000
# From API level 36 libui requires mapper 4 or newer unless legacy gralloc
# is enabled; this gralloc is served through mapper 2.1.
$(call soong_config_set_bool,libui,legacy_gralloc,true)

# HIDL
DEVICE_MANIFEST_FILE := $(COMMON_PATH)/manifest.xml

# ION
$(call soong_config_set_bool,libion,legacy_impl,true)

# Kernel
TARGET_LINUX_KERNEL_VERSION := 3.4
TARGET_KERNEL_SOURCE := kernel/samsung/exynos5420
TARGET_KERNEL_CLANG_COMPILE := false

# LineageOS 24.0 builds kernels with Clang only: give the 3.4 kernel its
# GCC 4.9, called without its Python wrapper script, and Clang for the
# host programs. KERNEL_CROSS_COMPILE reaches both the Kati kernel rules
# and the Soong kernel headers rule, so it carries the host settings too:
# the 3.4 kbuild links one-file host programs with HOSTCFLAGS alone, which
# therefore hold the glibc 2.17 sysroot and the linker flags that
# LineageOS passes in HOSTLDFLAGS.
KERNEL_GCC_PATH := $(abspath prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9/bin)
KERNEL_HOST_SYSROOT := $(abspath prebuilts/gcc/linux-x86/host/x86_64-linux-glibc2.17-4.8/sysroot)
KERNEL_HOST_TOOLS := $(abspath prebuilts/kernel-build-tools/linux-x86)
KERNEL_CROSS_COMPILE := \
    CROSS_COMPILE=$(KERNEL_GCC_PATH)/arm-linux-androideabi- \
    HOSTCC=clang \
    HOSTCXX=clang++ \
    HOSTCFLAGS="--sysroot=$(KERNEL_HOST_SYSROOT) -I$(KERNEL_HOST_TOOLS)/include -fuse-ld=lld --rtlib=compiler-rt -L $(KERNEL_HOST_TOOLS)/lib64 -Wl,-rpath,$(KERNEL_HOST_TOOLS)/lib64 -Wno-unused-command-line-argument"
KERNEL_CC := CC=$(KERNEL_GCC_PATH)/real-arm-linux-androideabi-gcc

# Keymaster
BOARD_USES_TRUST_KEYMASTER := true

# memfd_create() is backported; skip the 3.17 kernel version check in ART
$(call soong_config_set_bool,art_module,has_memfd_backport,true)

# OTA: a non-A/B device. The build system assumes A/B when this is unset.
AB_OTA_UPDATER := false

# Partitions
BOARD_ROOT_EXTRA_FOLDERS := efs metadata persist

# Platform
BOARD_VENDOR := samsung
TARGET_BOARD_PLATFORM := exynos5
TARGET_SLSI_VARIANT := bsp
TARGET_SOC := exynos5420
TARGET_BOOTLOADER_BOARD_NAME := universal5420

# Recovery
BOARD_RECOVERY_SWIPE := true
TARGET_RECOVERY_FSTAB := $(COMMON_PATH)/ramdisk/etc/fstab.universal5420
BOARD_RAMDISK_USE_XZ := true
TARGET_RECOVERY_DENSITY := xhdpi

# Samsung  OpenMAX Video
BOARD_USE_STOREMETADATA := true
BOARD_USE_METADATABUFFERTYPE := true
BOARD_USE_DMA_BUF := true
BOARD_USE_ANB_OUTBUF_SHARE := true
BOARD_USE_IMPROVED_BUFFER := true
BOARD_USE_NON_CACHED_GRAPHICBUFFER := true
BOARD_USE_GSC_RGB_ENCODER := true
BOARD_USE_CSC_HW := true
BOARD_USE_QOS_CTRL := false
BOARD_USE_S3D_SUPPORT := true
BOARD_USE_TIMESTAMP_REORDER_SUPPORT := false
BOARD_USE_DEINTERLACING_SUPPORT := false
BOARD_USE_VP8ENC_SUPPORT := true
BOARD_USE_HEVCDEC_SUPPORT := true
BOARD_USE_HEVCENC_SUPPORT := true
BOARD_USE_HEVC_HWIP := false
BOARD_USE_VP9DEC_SUPPORT := true
BOARD_USE_VP9ENC_SUPPORT := false
BOARD_USE_CUSTOM_COMPONENT_SUPPORT := true
BOARD_USE_VIDEO_EXT_FOR_WFD_HDCP := false
BOARD_USE_SINGLE_PLANE_IN_DRM := false

# Scaler
BOARD_USES_GSC_VIDEO := true
BOARD_USES_ONLY_GSC0_GSC1 := true

# SELinux
include device/lineage/sepolicy/exynos/sepolicy.mk
include device/lineage/sepolicy/libion/sepolicy.mk
BOARD_SEPOLICY_TEE_FLAVOR := mobicore
include device/samsung_slsi/sepolicy/sepolicy.mk
BOARD_VENDOR_SEPOLICY_DIRS += $(COMMON_PATH)/sepolicy/vendor
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(COMMON_PATH)/sepolicy/private
# The inherited vendor policy does not pass the platform neverallow rules
SELINUX_IGNORE_NEVERALLOWS := true

# Wifi
BOARD_HAVE_SAMSUNG_WIFI          := true
BOARD_WLAN_DEVICE                := bcmdhd
WPA_SUPPLICANT_VERSION           := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER      := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_bcmdhd
BOARD_HOSTAPD_DRIVER             := NL80211
BOARD_HOSTAPD_PRIVATE_LIB        := lib_driver_cmd_bcmdhd
WIFI_DRIVER_FW_PATH_PARAM        := "/sys/module/dhd/parameters/firmware_path"
WIFI_DRIVER_FW_PATH_STA          := "/system/etc/wifi/bcmdhd_sta.bin"
WIFI_DRIVER_FW_PATH_AP           := "/system/etc/wifi/bcmdhd_apsta.bin"
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true

# Inherit from the proprietary version
include vendor/samsung/universal5420-common/BoardConfigVendor.mk
