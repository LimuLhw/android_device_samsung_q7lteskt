# TWRP 7.1.2 for Samsung Galaxy W (SM-T255S, q7lteskt)

[한국어](#한국어) · [English](#english)

---

## 한국어

삼성 SM-T255S(갤럭시 W, `q7lteskt`)용 TWRP 3.7.1 디바이스 트리입니다.

### 기기 정보
| 항목 | 값 |
|---|---|
| SoC | Qualcomm MSM8926 (Snapdragon 400, 플랫폼 `msm8226`), 32-bit ARM |
| 화면 | 720 x 1280 |
| recovery 파티션 | 10,485,760 바이트 (이미지 + 푸터가 이 크기 이하여야 함) |

### 동작 확인된 기능
- 부팅, 터치, 파티션 마운트(System / Data / Cache / EFS / Preload)
- 백업 / 복원, `/cache` 초기화
- 외장 SD 카드 (FAT32, exFAT)
- adb shell (root)
- 재부팅: 시스템 / 리커버리 / 다운로드 모드, 전원 끄기
- 기본 시간대 Asia/Seoul (v5)

제외된 기능: MTP (이미지 크기 제한), 암호화된 /data 해독

### 설치 (Odin)
1. [Releases](../../releases)에서 `twrp712_q7lteskt_v5_tz.tar`를 받습니다.
2. 기기를 다운로드 모드로 부팅합니다.
3. Odin **AP** 칸에 tar 파일을 넣고, **Auto Reboot는 끕니다.**
4. 플래시가 끝나면 시스템으로 부팅하기 전에 리커버리 키 조합으로 바로 리커버리에 진입합니다.

> 사용에 따른 책임은 사용자에게 있습니다. 진행 전 원래 리커버리를 백업해 두세요.

### 빌드
[English → Build](#build) 섹션을 참고하세요.

---

## English

TWRP 7.1.2 device tree for the Samsung SM-T255S (Galaxy W, `q7lteskt`, Korean SKT LTE model).

### Device
| | |
|---|---|
| SoC | Qualcomm MSM8926 (Snapdragon 400, platform `msm8226`), 32-bit ARM |
| Display | 720 x 1280 |
| Recovery partition | 10,485,760 bytes (image + footer must fit) |

### Working
Boot, touch, mounts (System / Data / Cache / EFS / Preload), backup / restore, cache wipe, external SD (FAT32 and
exFAT), adb shell (root), reboot to System / Recovery / Download, power off, default time zone Asia/Seoul (v5).

Not included: MTP (size budget), decryption of encrypted /data.

### Install (Odin)
Download `twrp712_q7lteskt_v5_tz.tar` from [Releases](../../releases), boot the device into Download mode, put the
tar into Odin's **AP** slot with **Auto Reboot off**, flash, then boot straight into recovery with the
recovery key combination before booting Android.

### Build

**Kernel** - the stock kernel cannot boot an Android 7 recovery init, so a kernel built from Samsung's SM-T255S
open-source release (`Kernel.tar.gz`, 3.4.0) is used:

- `kernel/q7lteskt_kernel_twrp71.patch`
  1. `security/selinux/hooks.c` - rootfs `SE_SBLABELSUPP` (Android 7 init runs `restorecon /init`)
  2. `arch/arm/mm/mmap.c`, `kernel/sysctl.c` - `/proc/sys/vm/mmap_rnd_bits` (Android 7 init needs it)
  3. `arch/arm/mach-msm/restart.c` - empty reboot command = normal boot; power-off clears the IMEM restart reason
     (otherwise Reboot/Power off land in recovery). Also contains a debug hook that is only compiled with
     `KCFLAGS=-DQ7_DBG_REBOOT_TO_DLOAD` (not used for releases).
  4. `fs/Makefile`, `fs/Kconfig` - wire Samsung's `fs/exfat` driver (`CONFIG_EXFAT_FS=y`)
- `kernel/q7lteskt_twrp_defconfig` - the `.config` used (`CONFIG_SEC_RESTRICT_*` disabled so adb shell works,
  `CONFIG_EXFAT_FS=y`, `CONFIG_NO_ERROR_ON_MISMATCH=y`)
- Toolchain: **gcc 4.7** (AOSP `arm-eabi-4.7`). Kernels built with gcc 4.8 / 4.9 did not boot. Also apply
  `sed -i 's/if (!defined(@val))/if (!@val)/' kernel/timeconst.pl` for newer Perl, and build with
  `HOSTCFLAGS=-fcommon`.
- Output: `prebuilt/zImage` (gzip). `prebuilt/dt.img` is the QCDT taken from the stock boot.img.

**Recovery** - TWRP minimal manifest `twrp-7.1`, place this repo at `device/samsung/q7lteskt`, then:

    source build/envsetup.sh
    export ALLOW_MISSING_DEPENDENCIES=true LC_ALL=C
    lunch omni_q7lteskt-eng
    mka recoveryimage

Tree-level changes needed for the 3.4 kernel (SELinux policy version 26 max):
- `POLICYVERS=26`, and remove the `allowxperm` / `auditallowxperm` / `dontauditxperm` / `neverallowxperm` rules from
  `system/sepolicy/*.te` (checkpolicy fails at version 26 otherwise).
- No inline `# comment` after makefile values (a trailing space in `TW_THEME` breaks the theme copy).
- Optional: `patches/bootable_recovery/0001-default-timezone-Asia-Seoul.patch` (applied in v5).

**Size** - the build output is about 12.6 MB, too big for the 10 MiB partition, so the image is repacked with an
LZMA ramdisk:

    mkbootfs root/ | xz --format=lzma --lzma1=preset=9e,dict=8MiB > ramdisk.lzma
    mkbootimg --kernel prebuilt/zImage --ramdisk ramdisk.lzma --dt prebuilt/dt.img \
      --cmdline "<BOARD_KERNEL_CMDLINE>" --base 0x00000000 --pagesize 2048 \
      --ramdisk_offset 0x02000000 --tags_offset 0x01e00000 --second_offset 0x00f00000 -o recovery.img
    echo -n SEANDROIDENFORCE >> recovery.img     # Samsung footer, needed for Odin
    tar -H ustar -c recovery.img > twrp.tar       # check: recovery.img <= 10485760 bytes

### Releases
| Version | Changes |
|---|---|
| v5 | default time zone Asia/Seoul |
| v4 | exFAT SD cards |
| v3 | Reboot to System / Power off fixed |
| v2 | adb shell, backup |

### Related
- LineageOS 19.1 kernel for this device: [android_kernel_samsung_msm8226](https://github.com/LimuLhw/android_kernel_samsung_msm8226)
  (branch `q7lteskt-lineage-19.1`)
