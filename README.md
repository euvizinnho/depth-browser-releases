# Depth Browser — downloads

![Latest version](https://img.shields.io/github/v/release/euvizinnho/depth-browser-releases?label=version&color=5a91fb)
![Downloads](https://img.shields.io/github/downloads/euvizinnho/depth-browser-releases/total?label=downloads&color=5a91fb)
![Windows](https://img.shields.io/badge/Windows-10%20%2F%2011-0078d4)

Installers for **Depth Browser** and the metadata its automatic updater reads
(`latest.yml` and equivalents).

This repository **contains no source code**. It exists so that installed copies
can download updates without a token, and so that anyone can download the
installer without a GitHub account.
[Official website](https://www.depthbrowser.site) · [Help](https://www.depthbrowser.site/ajuda)

## Contents

- [Download](#download)
- [Install from the command line (PowerShell)](#install-from-the-command-line-powershell)
- [Download from the command line without installing](#download-from-the-command-line-without-installing)
- ["Windows protected your PC"](#windows-protected-your-pc)
- [Verify that the file is the published one](#verify-that-the-file-is-the-published-one)
- [Updates](#updates)
- [Uninstall](#uninstall)
- [FAQ](#faq)

## Download

Get the latest version from **[Releases](../../releases/latest)**.

| System | File |
| --- | --- |
| Windows 10 / 11 (64-bit) | `Depth-Browser-Setup-<version>.exe` |

There are no macOS or Linux builds yet. Watch [Releases](../../releases) for them.

## Install from the command line (PowerShell)

Downloads the latest version, checks its hash against the one published by the
build and opens the installer, with no need to visit the releases page:

```powershell
irm https://raw.githubusercontent.com/euvizinnho/depth-browser-releases/main/scripts/install.ps1 | iex
```

`irm` and `iex` are PowerShell aliases for `Invoke-RestMethod` and
`Invoke-Expression`, available on any Windows 10/11. Want to read the script
first? It is [`scripts/install.ps1`](scripts/install.ps1). The command above
downloads and runs that file and nothing else.

From **Command Prompt (cmd)**, call PowerShell:

```cmd
powershell -Command "irm https://raw.githubusercontent.com/euvizinnho/depth-browser-releases/main/scripts/install.ps1 | iex"
```

## Download from the command line without installing

Only the file, without opening the installer or checking the hash. Useful in your
own scripts:

```powershell
$release = irm https://api.github.com/repos/euvizinnho/depth-browser-releases/releases/latest
$asset = $release.assets | Where-Object { $_.name -like '*.exe' }
irm $asset.browser_download_url -OutFile $asset.name
```

If you already know the version number, you can use `curl` (included since
Windows 10 version 1803). Replace both occurrences of `<version>`:

```cmd
curl -L -o Depth-Browser-Setup.exe "https://github.com/euvizinnho/depth-browser-releases/releases/download/v<version>/Depth-Browser-Setup-<version>.exe"
```

To always get the latest version without looking up the number, use the
PowerShell script above.

## "Windows protected your PC"

When you open the installer, **SmartScreen** shows this warning:

> Microsoft Defender SmartScreen prevented an unrecognized app from starting.

This happens because the installer is **not digitally signed**: a code signing
certificate has a recurring cost and has not been purchased for this project
yet. The warning is about the *missing certificate*, not about the contents of
the file.

To install anyway:

1. Click **More info**
2. Click **Run anyway**

## Verify that the file is the published one

Each release includes a `latest.yml` with the installer's SHA-512 hash. If you
installed with the [PowerShell script](#install-from-the-command-line-powershell),
this check already ran. To check a downloaded file by hand:

```powershell
$bytes = [System.IO.File]::ReadAllBytes((Resolve-Path "Depth-Browser-Setup-<version>.exe"))
[Convert]::ToBase64String([System.Security.Cryptography.SHA512]::Create().ComputeHash($bytes))
```

The result must match the `sha512` field in the `latest.yml` of the same release
([latest](../../releases/latest/download/latest.yml)). If it matches, the file is
exactly what the build produced.

## Updates

Once installed, Depth updates itself: it checks on startup and every 3 hours,
downloads in the background and tells you when the update is ready.

The download is **incremental**: it fetches only the parts that changed instead
of the whole installer.

## Uninstall

Like any Windows program: **Settings → Apps → Installed apps → Depth Browser →
Uninstall**.

## FAQ

**Is it in the Microsoft Store?**
Yes. You can [get Depth Browser from the Microsoft Store](https://apps.microsoft.com/detail/9PHBJS0J5NF5),
or download the installer from this repository.

**Is the installer safe without a signature?**
The file is public and each release publishes its hash (see
[verification](#verify-that-the-file-is-the-published-one)). What is missing is
the *seal* of a paid certificate. You can check the hash before installing.

**Why doesn't this repository have the source code?**
Depth Browser's code lives in a private repository. This one only hosts the
binaries publicly, so that no access token has to be shipped inside the app.
