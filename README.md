# OpenEPaperLink Access Point Setup Guide

This guide describes how to build a "Minimal" Access Point (AP) for the fantastic [OpenEPaperLink](https://github.com/OpenEPaperLink/OpenEPaperLink) project / [openepaperlink.de](https://openepaperlink.de/) using an ESP32-S3 and an ESP32-C6.

Unlike the standard setup, this method involves **manually pre-flashing both chips**. This is necessary because the specific wiring configuration used here does not support the OpenEPaperLink web flasher to have the ESP32-S3 flash the ESP32-C6.

## Hardware Requirements

*   **ESP32-S3 Controller**: [ESP32-S3 DevKit C - N32R16V](https://nl.aliexpress.com/item/1005003979778978.html) (or compatible)
> [!IMPORTANT]
> Make sure to pick the N32 (or N16) version. Versions with less flash memory will **not** work.
*   **ESP32-C6**: [ESP32-C6 DevKit C](https://nl.aliexpress.com/item/1005005087160183.html)
*   **Wiring**: Jumper cables (Dupont wires)
*   **Enclosure**: 3D Printed Case ([3D_files](./3D_files/))

## Software Setup

You will need **VS Code** with the following extensions installed:
*   **PlatformIO**
*   **ESP-IDF**

## Flashing Instructions

This guide follows the "offline" method where both chips are flashed independently.

### 1. Flash the ESP32-C6 (Radio)

The ESP32-C6 handles the radio communication with the electronic shelf labels.

1.  **Clone the Repository**: Clone the [OpenEPaperLink](https://github.com/OpenEPaperLink/OpenEPaperLink) repository.
2.  **Open Firmware Folder**: In VS Code, open the folder: `ARM_Tag_FW/OpenEPaperLink_esp32_C6_AP`.
3.  **Connect Hardware**: Plug the **ESP32-C6** into your computer via USB.
4.  **Flash**:
    *   Open the **ESP-IDF** extension menu.
    *   Select **Build, Flash, and Monitor** (or press `CMD`+`SHIFT`+`P` and type `ESP-IDF: Build, Flash, and Monitor`).

### 2. Flash the ESP32-S3 (Access Point)

The ESP32-S3 runs the Web Interface and manages the tags.

1.  **Open Firmware Folder**: In VS Code, open the folder `ESP32_AP-Flasher` (inside the previously cloned repo).
2.  **Configure Environment**: Edit the `platformio.ini` file. Add the following configuration to define the `ESP32_S3_C6_32MB_BIG_AP` environment:

    ```ini
    ; -------------------------------------------------------------------
    ; !!! this configuration expects an ESP32-S3 32MB Flash 16MB RAM
    ; -------------------------------------------------------------------
    [env:ESP32_S3_C6_32MB_BIG_AP]
    board = esp32-s3-devkitc-1
    board_build.partitions = 32MB_partition table.csv
    build_unflags =
        -std=gnu++11
        -D CONFIG_MBEDTLS_INTERNAL_MEM_ALLOC=y
    lib_deps =
        ${env.lib_deps}
    build_flags = 
        -std=gnu++17
        ${env.build_flags}
        -D HAS_BLE_WRITER
        -D CORE_DEBUG_LEVEL=0
        -D ARDUINO_USB_CDC_ON_BOOT
        -D CONFIG_ESP32S3_SPIRAM_SUPPORT=1
        -D CONFIG_SPIRAM_USE_MALLOC=1
        -D POWER_NO_SOFT_POWER
        -D BOARD_HAS_PSRAM
        -D CONFIG_MBEDTLS_EXTERNAL_MEM_ALLOC=y
        -D FLASHER_AP_SS=-1
        -D FLASHER_AP_CLK=-1
        -D FLASHER_AP_MOSI=-1
        -D FLASHER_AP_MISO=-1
        -D FLASHER_AP_RESET=47
        -D FLASHER_AP_POWER={-1}
        -D FLASHER_AP_TEST=-1
        -D FLASHER_AP_TXD=13
        -D FLASHER_AP_RXD=14
        -D FLASHER_DEBUG_TXD=UINT32_MAX
        -D FLASHER_DEBUG_RXD=UINT32_MAX
        -D FLASHER_DEBUG_PROG=UINT32_MAX	
        -D FLASHER_LED=-1
        -D MD5_ENABLED=1
        -D SERIAL_FLASHER_INTERFACE_UART=1
        -D SERIAL_FLASHER_BOOT_HOLD_TIME_MS=50
        -D SERIAL_FLASHER_RESET_HOLD_TIME_MS=100
        -D C6_OTA_FLASHING
    build_src_filter =
        +<*>-<usbflasher.cpp>-<swd.cpp>-<webflasher.cpp>
    board_build.flash_mode=dio
    board_build.arduino.memory_type = opi_opi
    board_build.psram_type=qspi_opi
    board_upload.maximum_size = 33554432
    board_upload.maximum_ram_size = 327680
    board_upload.flash_size = 32MB
    ```

3.  **Connect Hardware**: Plug the **ESP32-S3** into your computer via USB.
4.  **Select Environment**: In the **PlatformIO** extension sidebar, select the `ESP32_S3_C6_32MB_BIG_AP` environment.
5.  **Build & Flash**:
    *   Click **Build** (or `CMD`+`SHIFT`+`P` > `PlatformIO: Build`).
    *   Click **Upload and Monitor** (or `CMD`+`SHIFT`+`P` > `PlatformIO: Upload and Monitor`).

## Wiring

Connect the two boards using Jumper/Dupont wires. This "Spaghetti" connection allows the S3 to communicate with the C6.

| ESP32-S3 Pin | ESP32-C6 Pin | Function |
| :--- | :--- | :--- |
| **GND** | **GND** | Common Ground |
| **5V** | **5V** | Power |
| **GPIO 13** (TX) | **GPIO 2** (RX) | UART Data (S3 -> C6) |
| **GPIO 14** (RX) | **GPIO 3** (TX) | UART Data (C6 -> S3) |
| **GPIO 47** | **GPIO 9 (BOOT)** | Reset Signal (S3 -> C6) |

> [!NOTE]
> These pin assignments correspond to the following build flags:
> *   **ESP32-S3**: `FLASHER_AP_TXD=13`, `FLASHER_AP_RXD=14`, `FLASHER_AP_RESET=47`
> *   **ESP32-C6**: `CONFIG_OEPL_HARDWARE_UART_TX=3`, `CONFIG_OEPL_HARDWARE_UART_RX=2`

## 3D Printed Case

The enclosure is designed to hold both the ESP32-S3 and ESP32-C6 boards securely. It is 100% parametric and designed in OpenSCAD.

### Files

*   **Source Code**: [openepaperlink_case.scad](./3D_files/openepaperlink_case.scad) (OpenSCAD Parametric Design)
*   **Project File**: [openepaperlink_case.3mf](./3D_files/openepaperlink_case.3mf) (PrusaSlicer Project)
*   **Case Model**: [openepaperlink_case.stl](./3D_files/openepaperlink_case.stl) (Ready to print)
*   **Lid Model**: [openepaperlink_lid.stl](./3D_files/openepaperlink_lid.stl) (Ready to print)

### Photos

| | |
|:---:|:---:|
| <img src="imgs/img1.jpg" height="300"> | <img src="imgs/img2.jpg" height="300"> |
| <img src="imgs/img3.jpg" height="300"> | <img src="imgs/img4.jpg" height="300"> |
| <img src="imgs/img5.jpg" height="300"> |  |

## Assembly

1.  **Wire it up**: Connect the Dupont wires as described in the [Wiring](#wiring) section.
2.  **Print the Enclosure**: Use one of the files listed in the [3D Printed Case](#3d-printed-case) section.
3.  **Fit the Boards**: Press-fit the ESP32-S3 and ESP32-C6 into the dedicated slots in the enclosure.
4.  **Close it up**: Screw the lids on top of the enclosure.
5.  **Power On**: Connect the ESP32-C6 to a USB power source (plug).

## Getting Started

1.  Wait for the AP to boot.
2.  Look for a Wi-Fi network named **"OpenEPaperLink AP"** (or similar).
3.  Connect to it via its Captive portal, or navigate to `http://192.168.4.1` in your browser.
4.  Go to settings to configure it to connect to your home Wi-Fi.
