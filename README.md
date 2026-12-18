# DFU Assistent

[English](README.md) · [Nederlands](docs/README.nl.md) · [Deutsch](docs/README.de.md) · [Español](docs/README.es.md) · [Français](docs/README.fr.md) · [MIT License](LICENSE)

**Enter DFU mode on an iPhone 8 or later with help from your Mac.** DFU Assistent times a restart from recovery mode, shows when to press and release the buttons, and checks over USB whether the iPhone reached Device Firmware Update (DFU) mode.

[Compile and open](#compile-and-open) · [Use the app](#use-the-app) · [Supported iPhones](#supported-iphones) · [Troubleshooting](#troubleshooting)

> [!IMPORTANT]
> You need working buttons and a Lightning or USB-C **data** cable. Back up your iPhone first. The app never installs firmware or requests a restore. **Choosing Restore in Finder erases the iPhone.** [Apple explains what Restore does](https://support.apple.com/en-us/118106).

## Compile and open

You need **macOS 14 or later** and recent [Command Line Tools for Xcode](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools) with Swift 5.9 or later. You can build and preview the guide without an iPhone, a developer account or any third-party packages.

1. On GitHub, click **Code → Download ZIP** and double-click the ZIP in Finder. If you already cloned the project in GitHub Desktop, select **DFU-Assistent** and open its folder in Finder.
2. Open **Terminal** with Spotlight. If the command line tools are missing, run the following command and finish the installer. Skip this step if you already have the tools.

   ```bash
   xcode-select --install
   ```

3. In Terminal, type `cd` followed by **one space**. Drag the folder containing `build.sh` from Finder into Terminal and press Return. Run `ls` to check that you see `build.sh`, `Sources` and `Resources`.
4. Compile the app. The script runs the tests, builds the app for your Mac’s current architecture and signs it locally. Wait for `Ready at`.

   ```bash
   bash build.sh
   ```

5. Launch the app from the same Terminal window.

   ```bash
   open "build/DFU Assistent.app"
   ```

You can also double-click **DFU Assistent.app** in the **build** folder or drag it to Applications. Quit any older copy before opening the new one. To update a clone, pull the changes in GitHub Desktop and repeat steps 3–5.

## Use the app

1. **Practice first.** Choose your language from the globe menu and click **Preview guide**. Watch the green buttons and listen for the cues. Leave your phone untouched. The preview sends no commands.
2. **Connect one iPhone.** Wait for any update or restore to finish. Keep the cable connected throughout the guide. Follow the row that matches your screen.

   | What you see | Next step |
   | --- | --- |
   | **Normal mode** or the iOS Lock Screen | Unlock the iPhone. Confirm **Trust** on both devices if asked. Use **Check again** if needed. Verify the model, then click **Restart in recovery mode**. Leave the buttons alone until the app shows **Recovery mode**. |
   | **Recovery mode** or the cable and computer image | You can start here. Dismiss Finder’s prompt without restoring and continue to step 3. |
   | **DFU mode detected** with `0x1227` | Release all buttons. The phone is already in DFU. No restart is needed. |

3. **Start the countdown.** Dismiss any Finder prompt. Rest your fingers on the side button and volume down. Click **Start countdown** and wait five seconds without pressing. On [iPhone Duo](https://support.apple.com/en-euro/guide/iphone/-iph8903c3ee6/ios), volume down is the top button farthest from the side button.
4. **Hold both buttons** when they turn green. The Mac restarts the iPhone while you hold them. Follow the on-screen timer.
5. **Release the side button** at the next cue. Keep holding volume down until the app tells you to let go or detects DFU. **If you see the Apple logo or an SOS screen, release both buttons immediately.**
6. **Check the result.** Look for **DFU mode detected** and USB product ID `0x1227`. The screen stays black. Finder may also call this recovery mode. A black screen alone does not confirm DFU.

![Preview of the countdown with the side and volume down buttons highlighted](docs/images/preview-en.png)

**To leave DFU**, quickly press and release volume up, then volume down. Hold the side button until the Apple logo appears. In recovery mode you can also select **Restart normally**. Stopping the guide cannot retract an already issued restart.

## Supported iPhones

Version **1.2.0** recognizes the following models using the [modern DFU button sequence](https://www.ifixit.com/News/41428/everything-you-need-to-know-about-dfu-mode-for-ios-devices). The Home button on iPhone 8, 8 Plus and SE (2020 and 2022) is not used.

| iPhone connector | Models recognized by the app |
| --- | --- |
| Lightning | 8, 8 Plus, X, XR, XS, XS Max, SE (2nd and 3rd generation), and all models in the 11, 12, 13 and 14 families |
| [USB-C](https://support.apple.com/en-us/105099) | All models in the 15, 16 and 17 families, including 16e and 17e, plus iPhone Air, 18 Pro, 18 Pro Max and iPhone Duo |

The [model list](Sources/IPhoneModel.swift) covers **40 models and 45 hardware variants**. Automated tests simulate all 45. The original guided sequence succeeded on a physical iPhone 12. Timing on the other models still needs hardware testing. Earlier iPhones, the first-generation SE, iPads and unknown devices are excluded.

## Troubleshooting

| What you see | What to try |
| --- | --- |
| `build.sh: No such file or directory` | Run `ls`. If `build.sh` is missing, repeat step 3 of [Compile and open](#compile-and-open). |
| Swift or SDK error | Update Command Line Tools in System Settings → General → Software Update. Check `swiftc --version` and `xcode-select -p`. Intel builds are untested. |
| Disconnected or several devices | Disconnect other iPhones, iPads and iPods. Try a different data cable or USB port. |
| Unknown model | Unlock the iPhone, select it in Finder, confirm **Trust** if prompted and click **Check again** when available. If already in recovery, reconnect the cable. The app blocks restarts when it cannot verify the device. |
| Normal mode returns | Remove the case and check the buttons. On Lightning models you can also try a USB-A to Lightning data cable with an adapter if needed. [USB cable notes](https://theapplewiki.com/wiki/DFU_mode) |
| The cable and computer image returns | The phone is in recovery mode (`0x1280`–`0x1283`). Dismiss the Finder prompt and retry the countdown. |
| Missing USB function or a hexadecimal error | Note your macOS version, phone model, mode and error code. Apple can change the private framework between releases. Omit serial numbers, ECIDs, UDIDs and personal information from public issues. |

### If you downloaded a release

If a prebuilt app is available under **Releases → Assets**, choose `DFU-Assistent-1.2.0-macOS-arm64.zip` for Apple silicon. GitHub’s **Source code** ZIP contains files to compile. The prebuilt app uses an ad hoc signature and has no Apple notarization. If macOS blocks it, review the source and build locally. See [Apple’s guidance for opening downloaded apps](https://support.apple.com/en-us/102445).

To check an archive against the published checksum, put the ZIP and its matching `.sha256` file in the same folder and run this command there.

```bash
shasum -a 256 -c DFU-Assistent-1.2.0-macOS-arm64.zip.sha256
```

## Technical notes

Apple’s [boot process documentation](https://support.apple.com/en-us/guide/security/secb3000f149/web) distinguishes DFU, selected by Boot ROM, from recovery, selected by iBoot. This app follows the [guided recovery restart approach](https://github.com/tylinux/iDFU/blob/main/README.md). After a five-second countdown, hold both buttons for approximately four seconds. The reboot request is scheduled two seconds into that hold. The guide then allows up to ten seconds on volume down alone.

- IOKit reads [USB product IDs](https://github.com/libimobiledevice/libirecovery/blob/master/include/libirecovery.h). [usbmuxd](https://github.com/libimobiledevice/usbmuxd/blob/master/src/usb.h) documents the normal USB range. In iOS the app matches the USB identifier to MobileDevice and verifies `ProductType`. On iPhone 8, 8 Plus and X it reads `UniqueChipID` because the older 40-character identifier does not contain the ECID.
- In recovery and DFU the app looks up the [chip and board IDs](https://github.com/libimobiledevice/libirecovery/blob/4b50afb9963076a3218aec368ae9906f94345569/data/devices.txt) together. The model and ECID must match across restarts. A shared chip alone cannot identify an iPhone.
- The private Apple MobileDevice framework handles restarts. Preparing a restart from recovery enables normal automatic boot, even if you later cancel the countdown. An unsuccessful attempt can return to iOS or recovery.
- The app makes no network requests of its own. Device identifiers are used in memory. The last 30 log entries disappear when you quit. Your language choice is saved locally.

| Command from the repository folder | What it does |
| --- | --- |
| `bash build.sh --test` | Tests simulated USB transitions for all 45 hardware variants, timing, rejection of mismatched devices and all five languages. No device required. |
| `"build/DFU Assistent.app/Contents/MacOS/DFU Assistent" --check` | Reads local framework availability, USB mode and, when available, model and pairing status. Sends no restart. |
| `bash release.sh` | Builds and packages the app with a SHA-256 checksum under `build/`. Nothing is uploaded. |

Translations live in `Resources/<language>.lproj/Localizable.strings`. Keep the same keys in all five files. A new string also needs a case in `Sources/Localization.swift`. Run the tests after editing.

## License and disclaimer

[MIT License](LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent is an independent project. Apple Inc. is not affiliated with it and does not endorse or support it.

Use the app at your own risk. Back up your iPhone before you begin. The app comes without warranty. Entering DFU mode is not guaranteed.

To the extent permitted by applicable law, the authors and copyright holders accept no liability for data loss, device damage, startup problems or other harm arising from use of the app.

You can read the full license in the app under **DFU Assistent → MIT License**.
