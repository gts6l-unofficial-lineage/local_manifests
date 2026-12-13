# LineageOS device support requirements: checklist for gts6l and gts6lwifi

This port is unofficial. The list below measures it against the requirements LineageOS
sets for its official devices, to show what is missing and what has never been tested.

Source: [LineageOS Device Support Requirements](https://github.com/LineageOS/charter/blob/main/device-support-requirements.md)
(as of 2026-11-27, licensed CC-BY-3.0). The requirement texts are shortened; the original
is authoritative. MUST / SHOULD / MAY are used as in that document.

State: the `gts6l-24.0-20261213` release, checked on one SM-T865 (`gts6l`, T865XXU6DXE1).
The Wi-Fi model SM-T860 (`gts6lwifi`, one tablet on T860XXS5DWH1) runs the same code
without the mobile radio: the items apply to it as well unless a note says otherwise, but
on it only installation, boot, Wi-Fi, Google apps and the KernelSU-Next variant have been
checked so far, with this release's build. For the SM-T860 every other `[x]` below means "met on the SM-T865".

- `[x]` met and checked on the tablet or in the tree
- `[ ]` not met, or not tested; the note says which
- **n/a** the tablet (or the named model) does not have the hardware, or the rule cannot apply to an unofficial port

## Open MUST items

| Requirement | State |
|---|---|
| In-call audio | SM-T865: untested (no SIM); microphones record through Samsung's audio HAL with the stock calibration. SM-T860: n/a |
| Mobile data, calls, emergency calls | SM-T865: untested (no SIM). SM-T860: n/a |
| SM-T860 as a whole | Most functions not yet checked one by one on that model |
| Firmware assert | Missing: the build installs on any firmware (it does check the model) |
| `lineage.dependencies` | Names repositories that are not in the LineageOS organisation |
| Copyright headers | Port-written files name their author, not The LineageOS Project |

## Device ownership

- [x] MUST own the device.

## Hardware support

### Audio

- [x] MUST play media audio. Four speakers, rotation aware, with Samsung's Sound Booster as on stock (the engine stock uses for each output); 5.1 audio is mixed down with all its channels.
- [ ] Tablets capable of calls MUST support in-call and speaker audio. **Untested** (no SIM); the microphones record. **n/a** on the SM-T860.
- [x] SHOULD support additional audio configuration (echo cancellation, extra microphones). Samsung's audio HAL with the stock Qualcomm calibration (ACDB).
- [ ] MUST support the other audio outputs of stock:
  - [x] Bluetooth: A2DP checked with SBC, AAC, aptX, aptX HD and LDAC.
  - [x] USB-C: digital headphones and DACs. Analog adapters are not supported by the hardware, as on stock.
- **n/a** FM radio: not present.

### RIL

**n/a** on the SM-T860 (no modem; built as a Wi-Fi only product without the radio services).

- [ ] MUST support calls and data. **Untested** (no SIM); the modem services start.
- [ ] MUST support emergency calls with a SIM. **Untested**.
- [ ] SHOULD support emergency calls without a SIM. **Untested**.

### Encryption

- [x] MUST support hardware-backed encryption if stock did. File-based encryption with the Samsung keymaster 4.0 (TEE).
- [x] SHOULD encrypt by default.
- [x] MUST support software encryption.

### Wi-Fi

- [x] MUST support Wi-Fi. Including WPA3.
- [x] MUST report the same MAC address as stock. The stock MAC loader is shipped unchanged; on the SM-T865 the kernel uses the factory address from the EFS partition (networks get Android's randomised per-network address unless that is switched off).
- [x] MUST support Wi-Fi tethering. WPA2, as on stock (Samsung switches WPA3 off for the hotspot on this model).

### USB

- [x] MUST support file access via MTP. AOSP MTP driver; file managers work, tools that reset the USB port first do not.
- [x] MUST support USB tethering if stock did. Owner-tested.

### GPS

- [x] MUST support GPS.

### Bluetooth

- [x] MUST support Bluetooth. Pairing and audio checked.
- [x] MUST report the same MAC address as stock. The factory address from the EFS partition, checked on the SM-T865.
- [x] SHOULD support Bluetooth tethering. Owner-tested.
- [x] SHOULD support the aptX variants stock supports. Stock has aptX only of these; aptX and aptX HD work here. aptX Adaptive and aptX TWS+ are not in stock either.

### Camera

- [x] MUST support front and rear camera.
- [x] SHOULD support all rear cameras. Wide and ultra-wide.
- **n/a** Multiple front cameras: one.

### Video recording

- [x] MUST support video recording, front and rear, with sound.

### Codecs

- [x] MUST support hardware decoding of the non-proprietary codecs of stock. Playback checked; not every codec individually.
- [x] MUST support hardware encoding. H.264 checked with the hardware encoder (screen recording). Four of the seven encoders of the stock list are built (H.264, HEVC, HEVC CQ, VP8), the others not checked one by one; H.263, MPEG-4 and HEIC fall back to software.

### Display

- [x] MUST use the stock resolution (1600x2560).
- [x] SHOULD use the stock density (360).
- [ ] SHOULD support USB display output (DisplayPort over USB-C). Video works (extended or mirrored); **no audio** over HDMI/DisplayPort.
- [x] SHOULD support HDR10 playback. HDR10 and HDR10+ at up to 500 nits with per-scene HDR10+ tone mapping, also with Widevine L1 (Prime Video). The panel's HDR mode is chosen per content as on stock: HDR10+ the HDR10+ mode (with dithering), HDR10 mastered above 1000 nits and HLG the general HDR mode, other HDR10 the calibrated 1000-nit mode. Dark HDR10+ scenes showed banding in earlier testing with the HDR10+ mode; with dithering it has not been compared on enough material yet. No Dolby Vision decoder, as on stock.

### NFC, IR

- **n/a** Not present.

### Fingerprint sensor

- [x] MUST support the fingerprint sensor (optical, under the display). The circle is lit at 500 nits and the rest of the screen is dimmed back to its brightness, as on stock; colourful content there shifts colour slightly while the finger is on the sensor, which stock does not show.

### SD card

- [x] MUST support SD cards. FAT32 checked. One card rejected all writes at every bus speed; most likely the card.
- [ ] SHOULD support adoptable storage. **Untested.**

### Sensors

- [x] Accelerometer.
- [x] Gyroscope.
- **n/a** Proximity: not present.
- [x] Light sensor (automatic brightness checked).
- [ ] SHOULD support the other sensors of stock. Magnetometer and hall sensor (book cover) checked. The grip sensors work when switched on, but nothing in LineageOS uses them (stock lowers the transmit power while the tablet is held). Step counter, pick-up and the other sensor hub types are listed; **not checked one by one**.

### Accessories

- [x] SHOULD support proprietary accessories: S Pen and book cover work.
- [ ] S Pen Bluetooth remote: LineageOS S Pen Air Gestures is included (off by default; unlike stock it needs Bluetooth on) but **does not connect** (tested on the SM-T865): no remote button, air gestures, battery level or pen charging over Bluetooth; while it is switched on, the tablet retries the connection about every 30 seconds. Writing, pressure, hover, tilt and the side button near the screen (within about 1 cm) work. Keyboard cover: **untested**. DeX: Samsung software, not available.

### Hardware deviations

- [ ] MUST be documented on the Wiki. There is no Wiki page; the README lists them.

## Software support

### Device tree structure

- [ ] MUST use a codename not used by an official device. `gts6l`, `gts6lwifi`: **not verified** against the LineageOS device list.
- [x] MUST have a `lineage_<codename>` makefile: `lineage_gts6l`, `lineage_gts6lwifi`.
- [ ] MUST have a `lineage.dependencies` that works with `breakfast` and names only LineageOS repositories. **Not met**: the common tree and the kernel are not in the LineageOS organisation, and `hardware/samsung` and the display HAL (`hardware/qcom-caf/sm8150/display`) come from this port's forks; the manifest in this repository replaces them.

### Build type

- [x] MUST be `userdebug`.

### Kernel

- [x] MUST NOT ship a prebuilt kernel. Built from source (4.14.357), one source for both models.
- [x] MUST NOT implement wake gestures without hardware support. Double-tap uses the touch controller's own function (`aot_enable`).
- [x] MUST NOT force fast charging over USB.
- [x] CPU and GPU clocks and voltages as on stock. Not changed by this port.
- [x] MUST NOT add register manipulation (sound control and the like).
- [x] MUST NOT add a custom KSM driver.
- [x] Only allowed governors: conservative, ondemand, userspace, powersave, performance, schedutil.
- [x] Only allowed I/O schedulers: noop, deadline, cfq.
- [x] Only OEM or SoC vendor hotplug drivers.

### SELinux

- [x] MUST be enforcing.

### Verity

- [x] MUST disable verity on the system image for userdebug builds.
- [ ] SHOULD support verity on the vendor image. **Not met**: vbmeta disables verification for all partitions.

### Updater

- [x] MUST support updates through the Updater app and the documented recovery. Both checked on the SM-T865: recovery sideload, and an update from `20261127` to `20261128` through the Updater app. SM-T860: recovery sideload, and an update from `20261130` to `20261205` (KSU variant) through the Updater app.

### FRP

- [ ] SHOULD support factory reset protection with Google apps. **Untested.**

### Play Integrity

- [x] MUST NOT alter Play Integrity responses.

### Binder, su, non-PIE

- [x] 64-bit binder.
- [x] No `su`.
- [x] No non-PIE executables among the proprietary files.

### Proprietary files extraction

- [x] MUST have a working extraction script. Checked from the stock firmware dump: a fresh run reproduces the files byte for byte (SM-T865; the SM-T860 tree was extracted with its script and `--only-target`).
- [ ] ... that also works from a running LineageOS installation. **Untested.**
- [x] SHOULD use `tools/extract-utils`.
- [x] MUST take the files from the same device's public firmware. SM-T865: T865XXU6DXE1. SM-T860: its own files from T860XXU5DXJ1. The common list holds only files that are byte-identical in both models' firmware; every file Samsung builds per model comes from each model's own firmware. `vendor/bin/factory.ssc` and the feature list `floating_feature.xml` come from each model's own firmware.
- [x] MUST note the source of un-pinned files in the lists.
- [x] MUST NOT include Megvii or SenseTime blobs. None found by file name.

### CVE

- [ ] MUST have patches for high-profile vulnerabilities; SHOULD receive regular kernel patches. The kernel is merged up to 4.14.357 (OpenELA), plus backported fixes for the CVEs found reachable on this device (each commit names its CVE) and Qualcomm driver fixes (GPU, FastRPC, Wi-Fi, audio, camera, video); the 2025-2026 kernel CVE feed was triaged by script and the app-reachable ones read by hand. Vendor firmware and remaining driver CVEs are not covered.

### Firmware

- [ ] MUST assert on known working firmware. **Not met**: nothing checks the bootloader or modem version at install; the README names the tested firmware (T865XXU6DXE1, T860XXS5DWH1). The update package does refuse the other model.

### exFAT

- [x] MAY support exFAT with a kernel implementation (kernel older than 5.7, stock supports exFAT). Samsung's sdFAT driver, registered as `exfat`; **untested** with an exFAT card.

### Additional features

- [x] SHOULD support in-kernel LiveDisplay colour adjustment: mDNIe screen modes, outdoor mode and adaptive backlight. Colour calibration is not offered (the panel driver applies it only in Samsung's browser and e-book scenarios).

### Software deviations

- [ ] Deviations from other LineageOS devices MUST be approved and documented. Deliberate deviations of this unofficial port: no LineageOS statistics (setup wizard page and Trust entry removed), Updater pointed at this port's own list, "LineageOS (unofficial)" in the setup wizard.
- [x] MUST ship Jelly or another LineageOS browser.

### Vendor images

- [x] MUST NOT require a modified prebuilt vendor image. The vendor image is built.
- [ ] SHOULD verify basic hardware functions with an AOSP GSI. **Not done** on this vendor image.

## Quality of life

- [x] Commit authorship: imported and backported kernel commits keep their original authors.
- [ ] Copyrights: original contributions MUST be "(C) The LineageOS Project". **Not met on purpose**: files written for this port name their actual author; upstream copyrights are kept.
- [x] Workflow: no force pushes since publication.
- **n/a** GitLab issues: bugs go to this repository's issue tracker.
- [x] Licensing: kernel GPL-2.0, Android parts Apache-2.0; exceptions are listed in the `NOTICE` files.
- [ ] Wiki: none. Install instructions and deviations are in the README.
- [ ] Stability: no "screen of death" seen, no resets since the power HAL configuration was replaced in `20261128`; battery drain **not measured** (feels as on stock).
- [x] LineageOS Recovery is built, shipped and used for installation.
- [x] Addon packages install through the recovery (MindTheGapps checked).
