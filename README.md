# Unofficial LineageOS 24.0 for the Samsung Galaxy Tab S6 (SM-T860/gts6lwifi, SM-T865/gts6l)

## Some Human-Written Words

Heya! This is LineageOS 24.0, with a modified version of the original 4.14 kernel.
Currently tested on SM-T860 and SM-T865, if you have any other SM-T86x variant, feel free to open an issue and report what's broken.

This completely written by Claude, with my input being design decisions and what existing work to base this on.

In my experience, it's fairly usable and seems to be better than GSIs.
Find a table further below on what is confirmed to be good, what's not and what's untested.

If you encounter any bugs or find anything wrong with this, please create an issue, so it can be fixed.

If you want to contribute and help to make this better, I'd be happy to hear from anyone.

### Status updated by me

Expected to work like Stock: 

- Wi-Fi
- Speakers
- Magnetic cover, double-tap to wake
- GPS
- S-Pen Button, Pressure, Tilt (no Samsung Software though)
- Sensors (gyro, accelerometer, magnetometer, light)
- Battery Life feels same as stock (idle drain and in use)
- Fingerprint Sensor
- Widevine L1 (Tested with Amazon Prime Video)
- Microphones
- Display (Color, Auto Brightness, Sun Boost)
- HDR, HDR10+ 
- Performance: CPU Governor, CPU/GPU/Mem/UFS Boost

Works, but known gaps exist:

- Cameras (missing image/video processing)
- Bluetooth audio/tethering works (missing audio codec: aptx Adaptive)
- Hotspot (missing WPA3)
- USB-C connectivity mostly works: MTP, Tethering, Display out, Digital Audio out (broken: HDMI Audio out)
- microSD (standard portable mode only, exFAT untested)

Nits (minor issues):

- During fingerprint sensor activation, screen colors slightly shift and night/extra dim mode gets paused
- S-Pen button doesn't work more than 1cm from the screen away (missing Bluetooth connection)

Broken:

- Bluetooth Call Audio/Microphone for Discord, Whatsapp etc. does not work
- Face Unlock

More Testing Needed:

- Different HDR Modes with different Apps. Something may be subtly or not so subtly wrong in specific situations; a good starting point would be to enumerate all possible configurations.

Untested:

- Sim (Cellular Connectivity)
- Hardware Video Encoders

Doesn't pass Play Integrity as all other Lineage ROMs.

## Everything below is AI generated.

An unofficial port for both models of the Galaxy Tab S6: the LTE model (SM-T865, `gts6l`)
and the Wi-Fi model (SM-T860, `gts6lwifi`). It is not made, endorsed or supported by the
LineageOS project; please do not report its bugs there. Beta quality: it runs as a daily
driver on one SM-T865, the SM-T860 build is new in `gts6l-24.0-20261205`; expect bugs and
keep a backup.

## Installing

Each model has its own files; a build refuses to install on the other model. Download the
three files for your model from the
[latest release](https://github.com/gts6l-unofficial-lineage/local_manifests/releases)
and check them against `SHA256SUMS`:

| | SM-T865 (LTE) | SM-T860 (Wi-Fi) |
|---|---|---|
| Codename | `gts6l` | `gts6lwifi` |
| Build | `lineage-24.0-*-UNOFFICIAL-gts6l.zip` | `lineage-24.0-*-UNOFFICIAL-gts6lwifi.zip` |
| Recovery | `recovery-gts6l.img` | `recovery-gts6lwifi.img` |
| vbmeta | `vbmeta-gts6l.img` | `vbmeta-gts6lwifi.img` |
| Stock firmware it was tested on | T865XXU6DXE1 | T860XXS5DWH1 |

(When building yourself, the three files are in `out/target/product/<codename>/` as
`lineage-*.zip`, `recovery.img` and `vbmeta.img`.)

The tablet should run the stock firmware named in the table; other versions are untested.
You need `heimdall` and `adb`. **Unlocking the bootloader and installing both wipe all
data.**

### Unlocking the bootloader (once)

1. In the stock system, remove your Google and Samsung accounts (otherwise the tablet
   asks for them after the wipe).
2. Enable Developer options (Settings > About tablet > Software information, tap *Build
   number* seven times) and switch on *OEM unlocking* there. The tablet must be online;
   on a new or freshly reset tablet the switch can take a few days to appear.
3. Power the tablet off. Hold Volume Up + Volume Down while plugging in the USB cable
   (connected to a computer). On the warning screen, hold Volume Up until the unlock
   prompt appears and confirm with Volume Up. The tablet erases itself and restarts.
4. Go through the stock setup once with the tablet online and check that *OEM unlocking*
   is still switched on in Developer options. If you skip this, download mode refuses
   images that are not Samsung's.

### Installing LineageOS

The commands are for the SM-T865; for the SM-T860 use the `gts6lwifi` files.

1. Put the tablet in download mode: power it off, then hold Volume Up + Volume Down while
   plugging in the USB cable, and press Volume Up at the warning screen.
2. Flash the recovery and the disabled-verification vbmeta image:

       heimdall flash --RECOVERY recovery-gts6l.img --VBMETA vbmeta-gts6l.img --no-reboot

3. Boot straight into recovery: hold Power + Volume Down until the screen goes black, then
   immediately hold Power + Volume Up. If the stock system starts instead, it replaces the
   recovery and you have to repeat from step 1.
4. Choose *Factory reset* > *Format data/factory reset*.
5. Choose *Apply update* > *Apply from ADB* and sideload the build:

       adb sideload lineage-24.0-*-UNOFFICIAL-gts6l.zip

6. Optional: sideload a GApps package (MindTheGapps for Android 17, arm64) the same way
   before the first boot. The recovery asks whether to install it despite its signature;
   answer *Yes*.
7. Choose *Reboot system now*. The first boot takes a few minutes.

Each release comes as two builds per model: `lineage-24.0-*-UNOFFICIAL-<codename>.zip`, and
`lineage-24.0-*-UNOFFICIAL-KSU-<codename>.zip` with KernelSU-Next (root) built into the
kernel. Install either one the same way. Both are signed with the same keys, so you can
switch between them by sideloading the other one; the Updater stays with the variant you
run.

Updates keep data and GApps. Install them through Settings > System > Updater, or by
sideload: reboot to recovery (`adb reboot recovery`, or *Restart* > *Recovery* in the power
menu with *Advanced restart* enabled in Developer options) and repeat step 5. Flashing
the recovery again is only needed for a new install.

This repository is the entry point: the `repo` manifest, the build environment and the
install notes. The code lives in these repositories:

| Repository | Path in the source tree | Contents |
|---|---|---|
| `android_device_samsung_gts6l` | `device/samsung/gts6l` | SM-T865 configuration: display, speakers, thermal limits, fingerprint, S Pen |
| `android_device_samsung_gts6lwifi` | `device/samsung/gts6lwifi` | The same for the SM-T860: a copy of the gts6l tree without the mobile radio, with that model's blob list, skin temperature estimate and audio policy |
| `android_device_samsung_sm8150-common` | `device/samsung/sm8150-common` | Configuration shared by Samsung Snapdragon 855 devices |
| `android_kernel_samsung_sm8150` | `kernel/samsung/sm8150` | Samsung 4.14 kernel, merged up to 4.14.357, for both models. Branch `lineage-24.0-ksu` (checked out at `kernel/samsung/sm8150-ksu`) adds KernelSU-Next for the KSU variant |
| `android_hardware_samsung` | `hardware/samsung` | LineageOS `hardware/samsung` plus the commits that run Samsung's Sound Booster on the four speakers |
| `android_hardware_qcom_display` | `hardware/qcom-caf/sm8150/display` | LineageOS display HAL for the Snapdragon 855 (branch `lineage-24.0-caf-sm8150`) plus two commits: the panel's HDR mode chosen per kind of HDR content as on stock, and frames with new HDR10+ metadata prepared on the big CPU cores |

Everything else is unmodified LineageOS 24.0.

## Status

As of the `gts6l-24.0-20261213` release. Tested on one SM-T865 (T865XXU6DXE1 bootloader
and firmware) and one SM-T860 (T860XXS5DWH1). The tables describe the SM-T865, where
every entry was checked; it runs this release's build. The SM-T860 was tested with this
release's build as well. It runs the same code without the mobile radio; on it,
installation, boot, Wi-Fi, Google apps and the KernelSU-Next variant were checked, the
other functions have not been gone through one by one. The list follows the functions
LineageOS requires of its official devices, plus what else this tablet has.

### Works as on stock

| Function | Notes |
|---|---|
| Display | Stock resolution and density; brightness from 2 to 360 nits on the stock curve, automatic brightness, sunlight boost to 500 nits, reduced when the tablet gets hot as on stock; automatic colour mode by default; Night Light and Extra dim (applied by the display hardware) |
| HDR video | HDR10 and HDR10+ at up to 500 nits with Samsung's HDR picture modes (Netflix and Prime Video get their own, as on stock) and per-scene HDR10+ tone mapping. As on stock, the panel's HDR mode depends on the content: HDR10+ uses the panel's HDR10+ mode (with dithering), HDR10 mastered above 1000 nits and HLG the general HDR mode, other HDR10 the calibrated 1000-nit mode. Normal picture while split screen, freeform or picture-in-picture is shown |
| Touch screen | Including double-tap to wake |
| S Pen | Writing, pressure, tilt, hover and the side button near the screen (within about 1 cm) work. The pen's Bluetooth remote (LineageOS *S Pen Air Gestures*, Settings > System > Gestures, off by default) does not connect yet: no remote button, air gestures, battery level or pen charging over Bluetooth. Samsung's Air Command is not included |
| Book cover | Sleeps and wakes the tablet |
| Speakers | All four, with Samsung's audio HAL, Sound Booster (the engine stock uses for each output) and the stock tuning: rotation aware, volume-dependent compression as on stock; 5.1 video plays all channels. Sound Booster runs behind the mix on everything the speakers play, not only on media. No Dolby Atmos |
| Microphones | Samsung's audio HAL with the stock calibration (ACDB) |
| Performance | Samsung's CPU, scheduler, memory bus, L3 cache, GPU and storage boosts for touch and app launch |
| Widevine | L1, including HDR10+ in Prime Video |
| USB-C audio | Digital USB-C headphones and DACs. Passive analog adapters do not work, as on stock (no analog switch in the hardware) |
| Wi-Fi | Including WPA3 |
| Wi-Fi hotspot | WPA2, as on stock |
| Bluetooth | Pairing, tethering and audio with SBC, AAC, aptX, aptX HD and LDAC. No aptX Adaptive, as on stock. Samsung's Scalable codec (Galaxy Buds) is missing |
| GPS | |
| PIN, encryption | File-based encryption with the hardware keystore |
| Sensors | Accelerometer, gyroscope, magnetometer, light sensor, auto-rotate |
| microSD | FAT32 cards as portable storage |
| MTP, PTP | File transfer over USB-C with file managers (KDE, GNOME, Windows); command-line tools that reset the USB port first (aft-mtp-mount, go-mtpfs) do not connect |
| USB tethering | |
| Google apps | When sideloaded; kept across updates |
| Battery life | Idle drain and use feel the same as stock; not measured |

### Works, but differs from stock

| Function | Notes |
|---|---|
| Fingerprint sensor | Unlocks as on stock: green circle lit at 500 nits, the rest of the screen keeps its brightness. While the finger is on the sensor, colourful content on the rest of the screen shifts colour slightly (whites and greys do not), and Night Light, Extra dim and the colour mode pause. Stock hides this with Samsung's UI framework; there is no easy fix |
| Cameras | Front, rear and ultra-wide, photo and video, with Samsung's camera driver and tuning. Samsung's multi-frame HDR and scene optimiser are part of its camera app and missing; night mode needs Samsung's app to switch it on. Samsung's camera modes are missing |
| LiveDisplay | Samsung screen modes, outdoor (sunlight) mode and adaptive backlight; colour calibration is not offered |
| Grip sensors | Work, but nothing uses them: stock lowers the radio transmit power while the tablet is held |
| USB-C display output | Video over DisplayPort alt mode (HDMI adapters with DP alt mode): extended display, or mirrored with Settings > Connected devices > External display > Mirror. Audio stays on the tablet's speakers. No DeX |
| Dolby Vision | No Dolby Vision decoder, as on stock: video with an HDR10-compatible base layer (profile 8.1) plays as HDR10 |

### Known issues

- Fingerprint: the colour shift and colour-transform pause described above.
- USB-C display output: no audio over HDMI/DisplayPort.
- HDR10+: dark scenes showed banding in earlier testing with the panel's HDR10+ mode.
  This release uses that mode again, as stock does, now with dithering; it has not been
  compared on enough material yet.
- Dolby Vision profile 7 does not play in players based on ExoPlayer (they find no
  decoder and do not fall back); VLC plays such files.
- S Pen Air Gestures: while the setting is switched on, the tablet tries to reach the pen
  about every 30 seconds, also with the screen off, and never connects. Leave it off.

### Not working

| Function | Notes |
|---|---|
| VoLTE, VoWiFi | Not available (SM-T865) |
| Play Integrity | Fails, because the bootloader is unlocked |
| Samsung software | DeX, Air Command, Samsung Notes integration and the like are Samsung apps |

### Untested

Calls, mobile data, SMS and emergency calls (SM-T865; no working SIM); exFAT microSD cards
and adoptable storage; hardware video encoding other than H.264; fast charging and charging control; the
keyboard cover. On the SM-T860 also
everything not named at the top of this section.

The full comparison with the LineageOS requirements, item by item:
[DEVICE_REQUIREMENTS.md](DEVICE_REQUIREMENTS.md).

## Building

    repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs
    git clone https://github.com/gts6l-unofficial-lineage/local_manifests -b lineage-24.0 .repo/local_manifests
    repo sync

The proprietary Android vendor files (HALs, libraries, firmware and configuration from
Samsung's vendor image) are not distributed; you extract them yourself.
`extract-stock-blobs.sh` downloads the stock firmware from Samsung's update servers (about
6 GB), unpacks its vendor image and runs the extraction scripts:

    ALLOW_OTHER_FIRMWARE=1 .repo/local_manifests/extract-stock-blobs.sh .

This run is needed for both models: the files the two share (`vendor/samsung/sm8150-common`)
come from the SM-T865 firmware. For the SM-T860, run the script a second time; it then
fetches the SM-T860 firmware and takes only that model's own files from it:

    DEVICE=gts6lwifi .repo/local_manifests/extract-stock-blobs.sh .

The kernel repository is a different matter: like Samsung's kernel source release it is
based on, it contains binary firmware for touch, key and charger controllers (`firmware/`)
and a few host tools (`tools/signclient.jar`, `tools/*.so`, `tools/mkdtimg`). They came
with Samsung's source package; this port has not established separate redistribution terms
for them.

The script needs `samloader`, `unzip`, `tar`, `lz4`, `simg2img`, `debugfs` and `python3`.
Pass an already downloaded firmware package as second argument to skip the download. To
extract from an unpacked vendor image by hand, run `./extract-files.py /path/to/dump` in
`device/samsung/gts6l` (in `device/samsung/gts6lwifi` with `--only-target`).

The SM-T865 file lists were made from the vendor image of T865XXU6DXE1, and the releases
are built from it. Samsung's servers only offer the latest firmware, currently
T865XXU6DXJ1, in which 12 of the extracted files differ; a build from it is untested and
still reports the DXE1 fingerprint. The script therefore stops at any other firmware
unless `ALLOW_OTHER_FIRMWARE=1` is set, as in the command above. With a DXE1 package of
your own, pass it as second argument and leave the variable out. The SM-T860 file lists
were made from T860XXU5DXJ1, the latest firmware of that model.

Then build (`lineage_gts6lwifi-cp2a-userdebug` for the SM-T860):

    source build/envsetup.sh
    lunch lineage_gts6l-cp2a-userdebug
    m bacon

For the KSU variant, build with `TARGET_UNOFFICIAL_BUILD_ID=KSU m bacon` instead.
A build made this way is signed with the public AOSP test keys, see *Security notes*.

### Rebuilding a release

`gts6l.xml` follows the LineageOS branches, so a build made later differs from a release.
For each release, `releases/` has a manifest that pins every project to the commit the
release was built from, and the SHA-256 list of the extracted proprietary files. To use
them, clone this repository somewhere outside `.repo` (not into `.repo/local_manifests`,
the pinned manifest is complete) and:

    repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs
    cp /path/to/local_manifests/releases/gts6l-24.0-20261213.xml .repo/manifests/
    repo init -m gts6l-24.0-20261213.xml
    repo sync
    /path/to/local_manifests/extract-stock-blobs.sh . /path/to/T865XXU6DXE1-firmware.zip
    DEVICE=gts6lwifi /path/to/local_manifests/extract-stock-blobs.sh . /path/to/T860XXU5DXJ1-firmware.zip
    (cd vendor/samsung && sha256sum -c --quiet /path/to/local_manifests/releases/gts6l-24.0-20261213.blobs.sha256)

The second extraction is only needed for the SM-T860; without it, the check reports the
`gts6lwifi/` files as missing. The pinned manifest has both kernels, so the KSU variant is
built from it as described above. Releases up to `gts6l-24.0-20261129` were SM-T865 only.

The pinned manifest has not been tested with a fresh `repo sync`.

On NixOS, `nix/fhs.nix` provides the host environment:

    nix-build .repo/local_manifests/nix/fhs.nix -o fhs && ./fhs/bin/lineage-build

## Security notes

- **Signing.** Release builds from this project are signed with the port's own private
  keys (release certificate SHA-256
  `1A:23:19:AC:AA:56:DD:A2:5B:D0:0A:98:AA:E9:53:0C:92:C5:39:03:0F:33:90:84:A2:0D:74:A2:C7:A3:B0:9A`),
  the same for both models.
  A build you make from source is signed with the public AOSP test keys unless you set up
  your own, and anyone can sign an update that such a build accepts. Builds signed with
  different keys cannot be installed over each other without *Format data*. The APEX
  modules are signed with the test keys in both cases.
- **No verified boot.** The bootloader is unlocked and vbmeta is flashed with verification
  and hashtree checking disabled; the recovery image is signed with the public AVB test
  key because the build requires a key. Nothing checks the system, vendor or boot images
  at start-up, so someone with physical access can modify them. User data is still
  encrypted with your lock screen credential.
- **userdebug.** Builds are `userdebug`: `adb root` is available once USB debugging is
  enabled and the computer is authorised. Releases require that authorisation
  (`ro.adb.secure=1`).

## Licence

Files written for this port are under the Apache License 2.0 (`LICENSE`). The device
trees list the files under other terms in their `NOTICE`; the kernel is GPL-2.0.

## Updates

The Updater app reads the list of its model and variant from this repository:
`updates/gts6l.json` and `updates/gts6l-ksu.json` (KSU variant) on the SM-T865,
`updates/gts6lwifi.json` and `updates/gts6lwifi-ksu.json` on the SM-T860. Each list names
the releases signed with the release keys (SM-T865 from `gts6l-24.0-20261128` on, its KSU
variant from `gts6l-24.0-20261129` on, SM-T860 from `gts6l-24.0-20261205` on); updates can
always be installed from recovery as described above.

## Layout notes

- Stock `SYSTEM` holds a dynamic `super` partition (system, system_ext, product, vendor,
  odm); stock `VENDOR`, `PRODUCT` and `ODM` are unused. `SYSTEM` is slightly smaller on
  the SM-T860, which is one reason the two models need their own builds.
- The vendor image is built from the Android 11 stock blobs of each model.
- The kernel is built without Samsung uH/RKP, as the LineageOS Samsung kernels are.
