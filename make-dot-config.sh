#!/bin/bash
set -eE

patch -p1 -i /aa.txt || true
patch -p1 -i /bb.txt || true
patch -p1 -i /cc.txt || true

# 2026-12-19 hym8563.patch for rk3588-orangepi-5-plus.dts
patch -p1 -i /hym8563.patch

# TAMESI
sed -i 's/INSTALL_DTBS_PATH="${pkgdir}\/boot\/dtbs"/INSTALL_DTBS_PATH="${pkgdir}\/boot\/dtbs\/$kernver"/' ../../PKGBUILD
sed -i '/conflicts=/d' ../../PKGBUILD 
sed -i 's/echo "Installing modules..."/mv "${pkgdir}\/boot\/Image.gz" "${pkgdir}\/boot\/vmlinuz-${kernver}"\n  rm "${pkgdir}\/boot\/Image" \n\n\n echo "Installing modules..."/' ../../PKGBUILD
#sed -i 's/unset LDFLAGS/unset LDFLAGS\n export KCFLAGS="-mcpu=cortex-a76.cortex-a55+crypto+dotprod+nosve -fno-plt" \n/' ../../PKGBUILD
sed -i 's/unset LDFLAGS/unset LDFLAGS\n export KCFLAGS=" -O2 -mcpu=cortex-a76.cortex-a55+crypto+dotprod+nosve -fno-plt" \n export MAKEFLAGS="V=1"\n/' ../../PKGBUILD


#make defconfig
cat ../../config > config
sed -i '/_AC97_/d' config
sed -i '/CONFIG_WLAN_VENDOR_SILABS/d' config
sed -i '/^CONFIG_INFINIBAND/d' config
sed -i '/^CONFIG_SND_SOC_FSL_/d' config
sed -i '/^CONFIG_SND_HDA/d' config
sed -i '/^CONFIG_SND_SOC_IMX_AUDMUX/d' config
sed -i '/^CONFIG_DRM_LONTIUM_LT8912B/d' config
sed -i '/^CONFIG_DRM_LONTIUM_LT9611/d' config
sed -i '/^CONFIG_DRM_LONTIUM_LT9611UXC/d' config
sed -i '/^CONFIG_DRM_TOSHIBA_TC358767/d' config
sed -i '/^CONFIG_DRM_TI_TFP410/d' config
# dont delete CONFIG_DRM_TI_SN65DSI86
#sed -i '/^CONFIG_DRM_TI_SN65DSI86/d' config
sed -i '/^CONFIG_DRM_I2C_ADV7511/d' config
sed -i '/^CONFIG_DRM_BOCHS/d' config
sed -i '/^CONFIG_DRM_CIRRUS_QEMU/d' config
sed -i '/^CONFIG_DRM_LIMA/d' config

sed -i '/^CONFIG_BROADCOM_PHY/d' config
sed -i '/^CONFIG_BCM54140_PHY/d' config
sed -i '/^CONFIG_BCM7XXX_PHY/d' config
sed -i '/^CONFIG_BCM87XX_PHY/d' config
sed -i '/^CONFIG_MICROCHIP_PHY/d' config


sed -i '/^CONFIG_VIRTIO_/d' config
sed -i '/^CONFIG_DEBUG_KERNEL/d' config



  ./scripts/kconfig/merge_config.sh -m config /home/builder/my-add.txt
  ./scripts/config --set-val DEBUG_INFO_NONE y
  ./scripts/config --disable DEBUG_INFO_DWARF_TOOLCHAIN_DEFAULT
  ./scripts/config --disable DEBUG_INFO_DWARF4
  ./scripts/config --disable DEBUG_INFO_DWARF5

  make olddefconfig
  

  sed -i 's/CONFIG_LOCALVERSION="-ARCH"/CONFIG_LOCALVERSION=""/' .config
  cp .config ../../config
  cp .config ../config
  sudo cp .config /Config-chg
  make prepare

