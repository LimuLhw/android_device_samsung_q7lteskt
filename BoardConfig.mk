# SM-T255S (q7lteskt) - TWRP 7.1.2 device tree
# Values marked [FROM STOCK] were read from the stock boot.img / by-name / DTB.

DEVICE_PATH := device/samsung/q7lteskt

# Platform  [FROM STOCK: DTB says qcom,msm8926, ramdisk has MSM8226_lpm.rc]
TARGET_BOARD_PLATFORM := msm8226
# [FROM DEVICE] getprop ro.product.board
TARGET_BOOTLOADER_BOARD_NAME := MSM8926
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# Architecture (Snapdragon 400, quad Cortex-A7, 32-bit)
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a7
TARGET_CPU_SMP := true

# Kernel: Samsung SM-T255S source + kernel/q7lteskt_kernel_twrp71.patch, built with gcc 4.7
# (kernel/q7lteskt_twrp_defconfig). The stock kernel cannot boot Android 7 recovery init.
# dt.img: QCDT carved out of the stock boot.img.
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/zImage

# [FROM STOCK] boot.img header and cmdline
BOARD_KERNEL_CMDLINE := console=null androidboot.console=null androidboot.hardware=qcom user_debug=31 maxcpus=4 msm_rtb.filter=0x3F androidboot.selinux=permissive
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_MKBOOTIMG_ARGS := --ramdisk_offset 0x02000000 --tags_offset 0x01e00000 --second_offset 0x00f00000 --dt $(DEVICE_PATH)/prebuilt/dt.img
# 2048 * 64
BOARD_FLASH_BLOCK_SIZE := 131072

# [FROM STOCK /proc/partitions] partition sizes (bytes)
BOARD_BOOTIMAGE_PARTITION_SIZE := 10485760
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 10485760
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2411724800
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200
# userdata minus 16384 (encryptable=footer)
BOARD_USERDATAIMAGE_PARTITION_SIZE := 12943260672
TARGET_USERIMAGES_USE_EXT4 := true

# Recovery / TWRP
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
BOARD_HAS_NO_SELECT_BUTTON := true
TARGET_RECOVERY_QCOM_RTC_FIX := true
TWHAVE_SELINUX := true
RECOVERY_SDCARD_ON_DATA := true
# [FROM DEVICE] wm size = 720x1280
TW_THEME := portrait_hdpi
TW_EXTERNAL_STORAGE_PATH := "/external_sd"
TW_EXTERNAL_STORAGE_MOUNT_POINT := "external_sd"
TW_DEFAULT_EXTERNAL_STORAGE := true
# Samsung Odin download mode
TW_HAS_DOWNLOAD_MODE := true
# no fastboot on Samsung
TW_NO_REBOOT_BOOTLOADER := true
# [FROM DEVICE] /sys/class/backlight/panel
TW_BRIGHTNESS_PATH := "/sys/class/backlight/panel/brightness"
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 162

# Keep the ramdisk small (recovery partition is only 10 MiB, see README)
TW_EXCLUDE_ENCRYPTED_BACKUPS := true
TW_EXCLUDE_SUPERSU := true
# Encrypted /data (footer) is NOT handled yet; add TW_INCLUDE_CRYPTO later if needed.

BOARD_RAMDISK_USE_LZMA := true

TW_EXCLUDE_MTP := true
TW_NO_EXFAT_FUSE := true
TW_EXCLUDE_NANO := true
TW_EXCLUDE_TWRPAPP := true
