# Cuecard

A floating script reader for presentations, available on macOS and Windows.

Open Cuecard from its menu bar or tray icon. Keep the panel visible while you advance slides, type in a browser, or use another app. Drag the header to place it anywhere on screen. The panel receives keyboard focus when you choose Edit.

## Features

- A menu bar icon on macOS and notification area icon on Windows.
- A movable, resizable panel that stays above ordinary application windows and stays open when you click elsewhere.
- Plain text and basic Markdown, with sections created from headings.
- Multiple scripts with create, edit, rename, delete, and quick switching.
- Automatic local saving.
- Adjustable reading size, auto-scroll speed, and a presenter timer.
- Saved panel placement, restored within the available displays.
- One running instance per user session.

| Platform | Requirement | Install location | Script storage |
| --- | --- | --- | --- |
| macOS | macOS 13 or later, Apple Silicon or Intel | `~/Applications/Cuecard.app` | `~/Library/Application Support/Cuecard/scripts.json` |
| Windows | Windows 10 or 11 with .NET Framework 4.8 | `%LOCALAPPDATA%\Programs\Cuecard` | `%LOCALAPPDATA%\Rocieval\Cuecard\scripts.json` |

.NET Framework 4.8 is included with current Windows 10 and Windows 11 installations. Users with an older Windows installation can install it from Microsoft. The runtime apps have no external packages, account system, telemetry, or network requests.

## Install a compiled release

**macOS**

1. Extract the macOS release ZIP in Finder.
2. Double-click `install-cuecard.command`. It installs the included universal app and launches it.
3. Click the lined menu bar icon.

If Finder reports execute privileges, type `/bin/bash ` in Terminal, drag the installer into Terminal, and press Return.

**Windows**

1. Extract the entire Windows release ZIP to a folder.
2. Double-click `install-cuecard.cmd`.
3. Open Cuecard from Start, then click its icon beside the clock. Windows may place it in the `^` tray overflow.

The Windows release contains the executable and installer together. Keep them in the same extracted folder while installing. You can also run `Cuecard.exe` directly for portable use. The installer requests an orderly exit from the installed app before replacing it and makes one Start menu shortcut.

The local release builds use ad-hoc signing on macOS and an unsigned executable on Windows. Operating systems may show publisher warnings. Commercial distribution should use Developer ID signing and notarization on macOS and Authenticode signing on Windows.

## Presenting

Click the script title to switch scripts. Use the `···` menu to create, rename, or delete scripts. Choose Edit to change the script and Done to return to reading.

Write `# Introduction`, `## Main points`, or similar headings to create section jumps. Markdown supports headings, bold, italics, strikethrough, bullets, and code. Disable Markdown to display the source literally. Heading jumps are available in either mode.

Use A− and A+ to change reading size. Start auto-scroll and adjust its speed. Manual scrolling, jumping to a section, hiding, and editing pause it. Starting again after the last line returns to the top. A short script shows “Script fits on screen.”

The elapsed timer has start, pause, resume, and reset. It continues while the panel is hidden. Quit ends the presentation timer.

Drag the top header to move the panel. Resize from the edges or corners. Move it to the presenter display for a presentation with an external screen. The app remembers its last position and size.

Topmost positioning works over ordinary windows and browser tabs. macOS requests access to full-screen Spaces through native window behavior. A Windows exclusive full-screen application, another topmost window, or a protected system screen can cover the panel. Windowed or borderless presentation modes provide the most reliable overlay. Showing a panel on a shared screen also makes it visible in a full-display screen share.

## Build on macOS

Install Apple Command Line Tools if needed using `xcode-select --install`.

```sh
cd macos
bash build.sh
open build/Cuecard.app
bash package.sh
```

The build script creates an Apple Silicon + Intel bundle using `swiftc`, verifies its signature, and generates its icon. Packaging creates `macos/build/install-cuecard.command` with the compiled app embedded. Full Xcode and external Swift packages are unnecessary.

## Build on Windows

Open Command Prompt in this repository.

```bat
windows\build.cmd
windows\build\Cuecard.exe
```

The build uses the C# compiler that ships with .NET Framework. A Visual Studio project is also provided at `windows/Cuecard.csproj` for editing and debugging with the .NET Framework 4.8 developer pack.

To install your build, run `windows\build\install-cuecard.cmd`. Package the `windows\build` application files with the installers, keeping them together.

## Verification

```sh
bash macos/verify.sh
```

On Windows, run `windows\verify.cmd`. The Windows checks exercise the model and the native panel, including foreground preservation, topmost status, edit mode, minimum-speed scrolling, resizing, and placement.

The portable data and Markdown checks can also run on a machine with .NET 10 using `dotnet run --project tests/ModelChecks.csproj`. All tests use temporary script files.

## Publish from GitHub

1. Create a GitHub repository and upload this folder's contents, including `.github`, `.gitignore`, and `.gitattributes`. Keep README.md at the repository root.
2. Open **Actions → Build Cuecard → Run workflow**. The workflow builds each app on its own operating system, runs checks, and uploads macOS and Windows ZIP artifacts.
3. Download the artifacts from the completed workflow run for testing.
4. To publish a GitHub release, create and push a version tag such as `v1.2.0`. After both builds pass, the workflow creates the release and attaches both installers.

```sh
git init -b main
git add .
git commit -m "Add Cuecard for macOS and Windows"
```

Connect the local repository to the GitHub repository you created, then push `main`. Generated build output, logs, caches, and user data are excluded from version control.

## Project layout

```text
macos/
  Sources/            Native AppKit application, storage, and reader
  Tools/              Icon generator and installer template
  Info.plist
  build.sh
  package.sh
  verify.sh
windows/
  Sources/            Native WinForms application, storage, Markdown, and Win32 focus behavior
  Assets/Cuecard.ico
  Cuecard.csproj
  app.manifest
  build.cmd
  verify.cmd
  install-cuecard.cmd
  install.ps1
  uninstall-cuecard.cmd
tests/
  MacHarness.swift
  ModelChecks.cs
  ModelChecks.csproj
  WindowsChecks.cs
.github/workflows/build.yml
```

## Data and permissions

Neither app requires Accessibility, Input Monitoring, Screen Recording, administrator access, or browser permissions. Scripts remain in the local storage paths above. The two apps use the same script JSON keys, so a saved library can be copied between computers while Cuecard is closed. Panel placement is saved separately per computer.

Unreadable script data produces an error instead of overwriting the library. Windows also writes a bounded diagnostic log to its local data directory.

To remove the macOS app, quit it and move `~/Applications/Cuecard.app` to Trash. To remove Windows Cuecard, quit it and run `uninstall-cuecard.cmd` from its install folder. Script data remains available for reinstalling.

Licensed under the MIT License. See LICENSE.
