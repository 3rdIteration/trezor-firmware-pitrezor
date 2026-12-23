#!/bin/bash
set -e

export EMULATOR=1
export PIZERO=1
export PYTHON=python3

# SDK installed from "bitbake pitrezor-image -c populate_sdk" in yocto-pitrezor
SDK=${SDK:-$(ls -d /opt/poky/5.0* 2>/dev/null | sort -V | tail -1)}

#export DEBUG_LINK=1
#export OPTFLAGS=-O0
#export DBGFLAGS=-g3 -ggdb3
#export DEBUG_RNG=1

case "$1" in
  "-clean")
    make clean
    make -C vendor/nanopb/generator/proto clean
    make -C firmware/protob clean
    make -C firmware clean
    make -C emulator clean
    make -C emulator/pizero clean
    exit
    ;;
  "-pizero")
    export PATH=$SDK/sysroots/x86_64-pokysdk-linux/usr/bin:$SDK/sysroots/x86_64-pokysdk-linux/usr/bin/arm-poky-linux-gnueabi:$PATH
    export PKG_CONFIG_SYSROOT_DIR=$SDK/sysroots/arm1176jzfshf-vfp-poky-linux-gnueabi
    export PKG_CONFIG_PATH=$SDK/sysroots/arm1176jzfshf-vfp-poky-linux-gnueabi/usr/lib/pkgconfig
    export CC=arm-poky-linux-gnueabi-gcc
    export CPUFLAGS="-march=armv6 -mfpu=vfp -mfloat-abi=hard -mtune=arm1176jzf-s -mfpu=vfp --sysroot=$SDK/sysroots/arm1176jzfshf-vfp-poky-linux-gnueabi"
    export ARCH_BITS=32
    ;;
  "-pi4")
    export PATH=$SDK/sysroots/x86_64-pokysdk-linux/usr/bin:$SDK/sysroots/x86_64-pokysdk-linux/usr/bin/aarch64-poky-linux:$PATH
    export PKG_CONFIG_SYSROOT_DIR=$SDK/sysroots/cortexa72-poky-linux
    export PKG_CONFIG_PATH=$SDK/sysroots/cortexa72-poky-linux/usr/lib/pkgconfig
    export CC=aarch64-poky-linux-gcc
    export CPUFLAGS="-mcpu=cortex-a53 -march=armv8-a+crc --sysroot=$SDK/sysroots/cortexa72-poky-linux"
    export ARCH_BITS=64
    ;;
  *)
    ;;
esac

git submodule update --init ../vendor/QR-Code-generator ../vendor/libopencm3 ../vendor/nanopb ../vendor/secp256k1-zkp
make -C emulator/pizero
make -C emulator
make -C vendor/nanopb/generator/proto
make -C firmware/protob
make
make -C firmware trezor.elf
