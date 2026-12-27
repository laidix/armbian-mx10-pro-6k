# Armbian for the MX10 Pro 6K

Unofficial Armbian support for the MX10 Pro 6K TV box (Allwinner H6, 4 GB RAM, 32 GB eMMC).

> **Experimental.** Everything was developed on a single box. This project is not affiliated with Armbian.

![Board MXQ-H6-D4-V2.0](docs/board.jpg)

## Is this your board?

Boxes sold under the same name can have different hardware. Open yours and compare:

| Part | Expected |
|---|---|
| Board print | `MXQ-H6-D4-V2.0`, `2019-07-16` |
| SoC | Allwinner H6 |
| RAM | 4 GB DDR3 |
| Wi-Fi | XR819 |
| Power management chip | None |

## Status

| Feature | Status |
|---|---|
| Boot from SD card and eMMC | Works |
| RAM | Works, 3 GB usable (limit of the H6) |
| eMMC | Works at 25 MHz, about 22 MB/s |
| Wi-Fi, 2.4 GHz | Works, basic speed |
| Serial console | Works, 115200 baud, 3.3 V |
| USB | One port works, see [USB power](#usb-power) |
| Ethernet, HDMI, sound, infrared | Detected by Linux, not tested |

These results come from the stock Armbian image for the Inovato Quadra with the same changes applied by hand. The table will be updated once an image built from this repository has been tested.

## What is different from stock Armbian

- **4 GB boot fix:** stock U-Boot 2026.10 probes memory the H6 cannot address on 4 GB boards.
- **eMMC:** HS200 is disabled and the clock is limited to 25 MHz. The stock settings give read errors on this board.
- **RAM:** no 2 GB limit.
- **Wi-Fi:** includes the upstream fix for connections that stall when the router uses protected management frames. Power saving is off.
- **Kernel packages are held**, because Armbian's own packages do not contain the device tree for this board. Do not remove the hold, or the box may not boot after an update.

## Install

1. Download an image from the Releases page, or build one.
2. Write it to a microSD card with balenaEtcher or Armbian Imager.
3. Insert the card and power on. The first boot takes a few minutes.
4. Log in as `root` with the password `1234` and follow the setup.

The box always tries the SD card first. Remove the card to start from the eMMC.

### Back up Android

Do this before installing to the eMMC. You need enough free space on the SD card.

```
apt install zstd
dd if=/dev/mmcblk2 bs=4M status=progress | zstd -T0 -o /root/android.img.zst
```

Keep the backup private. It contains accounts and Wi-Fi passwords.

### Install to the eMMC

This erases Android. Run `armbian-install` and choose the eMMC. This step has not been tested with an image from this repository yet.

## USB power

Three of the four USB ports need power that is switched by pin `PL5`, according to the Android device tree. **It is off by default.**

On the development board, switching `PL5` on resets the box immediately. That board most likely has a hardware fault on this line. If your other ports have no power, you can try the overlay in [`extras/usb-power.dtso`](extras/usb-power.dtso):

```
apt install device-tree-compiler
dtc -@ -I dts -O dtb -o /boot/usb-power.dtbo usb-power.dtso
```

Then add this line to `/boot/extlinux/extlinux.conf`, below the `fdt` line:

```
  fdtoverlays /boot/usb-power.dtbo
```

If the box keeps restarting, boot from an SD card and remove the line. Test this from an SD card first, not from the eMMC. Please open an issue with your result.

## Build

On Linux x86_64 with Docker and about 50 GB of free space:

```
bash build.sh
```

Other variants:

```
RELEASE=resolute bash build.sh
RELEASE=resolute DESKTOP=xfce bash build.sh
```

The image is written to `build/output/images`. The same build runs on GitHub under Actions > Build image.

## Credits

- [Armbian](https://github.com/armbian/build) for the build framework, kernel patches and the Inovato Quadra support this is based on
- Jernej Skrabec for the Tanix TX6 device tree and the 4 GB U-Boot fix
- Gunjan Gupta for the Inovato Quadra device tree
- Flaviu Tamas and the [xradio](https://github.com/fifteenhex/xradio) contributors for the Wi-Fi driver and fix
- [awawa-dev](https://github.com/awawa-dev/build) and [ktkd](https://github.com/ktkd/linux-5.7-h6-mainline) for earlier work on H6 TV boxes

## License

GPL-2.0. Device trees are GPL-2.0+ OR MIT.
