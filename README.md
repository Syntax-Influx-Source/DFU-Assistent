# DFU Assistent

[English](README.md) · [Nederlands](docs/README.nl.md) · [Deutsch](docs/README.de.md) · [Español](docs/README.es.md) · [Français](docs/README.fr.md) · [MIT License](LICENSE)

**A macOS guide for entering Device Firmware Update (DFU) mode on an iPhone 12.** Your Mac restarts the phone into recovery mode, then times a second restart while you hold two buttons. The app highlights each button, plays optional sounds and checks the result over USB.

![Preview of DFU Assistent highlighting the side and volume down buttons during the countdown](docs/images/preview-en.png)

> [!IMPORTANT]
> You still need working buttons. The app never downloads firmware, installs iOS or requests a restore. **Choosing Restore in Finder erases the iPhone.** Dismiss that prompt while using the guide. Back up important data before doing repair work. [Apple explains what Restore does](https://support.apple.com/en-us/118106).

## What you need

- A Mac running macOS 14 or later. The prebuilt `arm64` app is for Apple silicon. The build script targets the architecture of the current Terminal session. Intel builds are untested.
- An iPhone 12, 12 mini, 12 Pro or 12 Pro Max and a Lightning **data** cable. The original guided sequence succeeded on a standard iPhone 12. The other models are recognized by the code but have not been tested on hardware.
- For a local build, a recent version of Apple’s Command Line Tools for Xcode with Swift 5.9 or later. No Homebrew, third-party packages, Apple Developer account or paid tools are needed.

## Build and open the app

You can build and preview the guide without connecting an iPhone.

1. On the repository page, click **Code → Download ZIP**. Double-click the ZIP in Finder. Alternatively, clone the repository with GitHub Desktop. [GitHub’s source download guide](https://docs.github.com/en/repositories/working-with-files/using-files/downloading-source-code-archives) explains the options.
2. Open **Terminal** with Spotlight. If you have not installed the [Apple Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/), run the following command and finish the installer. If the tools are already installed, continue.

   ```bash
   xcode-select --install
   ```

3. Type `cd` followed by **one space**. Drag the unzipped folder containing `build.sh` into Terminal and press Return. This also handles spaces in the folder name.
4. Run these commands in order. Wait for the first one to print `Ready at` before opening the app.

   ```bash
   bash build.sh
   open "build/DFU Assistent.app"
   ```

5. The script runs the automated checks, compiles the app, creates its icon and signs it locally. You can drag **DFU Assistent.app** from the **build** folder to Applications. Quit the old copy before rebuilding.

### If you downloaded a release

If the maintainer has attached a prebuilt app under **Releases → Assets**, choose `DFU-Assistent-1.1.0-macOS-arm64.zip` on an Apple silicon Mac. GitHub’s **Source code** ZIP contains files to compile. The prebuilt app uses an ad hoc signature and has no Apple notarization. If macOS blocks it, review the source and build locally. See [Apple’s guidance for opening downloaded apps](https://support.apple.com/en-us/102445).

To check an archive against the published checksum, put the ZIP and its matching `.sha256` file in the same folder and run this command there.

```bash
shasum -a 256 -c DFU-Assistent-1.1.0-macOS-arm64.zip.sha256
```

## Use the guide

1. **Try the preview first.** Choose your language from the globe menu. The app remembers your choice. Select **Preview guide** and leave the phone untouched. This demonstration sends no device commands.
2. Connect only the target iPhone. Unlock it and choose **Trust** on the Mac and iPhone if asked. Wait until any update or restore already in progress has finished.
3. Select **Restart in recovery mode**. Keep the cable connected and leave the buttons alone. Dismiss Finder’s prompt. If the iPhone was already in recovery mode, go straight to step 4.
4. Rest your fingers on the side button on the right and volume down on the left. Click **Start countdown**. Wait until both buttons turn green, then hold them together. The Mac requests a reboot while you hold them.
5. On **Release the side button**, keep holding volume down. Release all buttons when prompted or as soon as DFU is detected. If you see the Apple logo or an SOS screen, let go immediately.
6. Look for **DFU mode detected** and USB product ID `0x1227`. The iPhone screen should stay black. Finder may also call this recovery mode.

**To leave DFU**, quickly press and release volume up, then volume down. Hold the side button until the Apple logo appears. In recovery mode you can also select **Restart normally**. Stopping the guide cannot retract an already issued restart.

## Troubleshooting

| What you see | What to try |
| --- | --- |
| `build.sh: No such file or directory` | Run `ls`. If you do not see `build.sh`, repeat step 3 using the folder containing the script. |
| Swift or SDK error | Update Command Line Tools in System Settings → General → Software Update. Check `swiftc --version` and `xcode-select -p`. |
| Disconnected or several devices | Disconnect other iPhones, iPads and iPods. Unlock the target phone, allow the connection and try a different data cable or USB port. |
| Normal mode returns | Check the buttons without a case. If using USB-C, try a USB-A to Lightning data cable with an adapter if needed. [USB cable notes](https://theapplewiki.com/wiki/DFU_mode) |
| The cable and computer image returns | The phone is in recovery mode. Dismiss the Finder prompt and retry the countdown. |
| Missing USB function or a hexadecimal error | Note your macOS version, phone model, mode and error code. Apple can change the private framework between releases. Omit serial numbers, ECIDs, UDIDs and personal information from public issues. |

## Technical notes

Apple’s [boot process documentation](https://support.apple.com/en-us/guide/security/secb3000f149/web) distinguishes DFU, selected by Boot ROM, from recovery, selected by iBoot. This app follows the [guided recovery restart approach](https://github.com/tylinux/iDFU/blob/main/README.md). After a five-second countdown, hold both buttons for approximately four seconds. The reboot request is scheduled two seconds into that hold. The guide then allows up to ten seconds on volume down alone.

- IOKit reads [USB product IDs](https://github.com/libimobiledevice/libirecovery/blob/master/include/libirecovery.h) and matches [iPhone 12 board identifiers](https://github.com/libimobiledevice/libirecovery/blob/master/data/devices.txt). Recovery uses `0x1280`–`0x1283`. During an attempt the app checks that the returning device has the same ECID.
- The private Apple MobileDevice framework handles restarts. Preparing a restart from recovery enables normal automatic boot, even if you later cancel the countdown. An unsuccessful attempt can return to iOS or recovery.
- The app makes no network requests of its own. Device identifiers are used in memory. The last 30 log entries disappear when you quit. Your language choice is saved locally.

| Command from the repository folder | What it does |
| --- | --- |
| `bash build.sh --test` | Checks simulated USB transitions, timing, device matching and all five translation files. No device required. |
| `"build/DFU Assistent.app/Contents/MacOS/DFU Assistent" --check` | Reads local framework availability, USB mode and, when available, model and pairing status. Sends no restart. |
| `bash release.sh` | Builds and packages the app with a SHA-256 checksum under `build/`. Nothing is uploaded. |

Translations live in `Resources/<language>.lproj/Localizable.strings`. Keep the same keys in all five files. A new string also needs a case in `Sources/Localization.swift`. Run the tests after editing.

## License and disclaimer

[MIT License](LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent is an independent project. Apple Inc. is not affiliated with it and does not endorse or support it.

Use the app at your own risk. Back up your iPhone before you begin. The app comes without warranty. Entering DFU mode is not guaranteed.

To the extent permitted by applicable law, the authors and copyright holders accept no liability for data loss, device damage, startup problems or other harm arising from use of the app.

You can read the full license in the app under **DFU Assistent → MIT License**.
