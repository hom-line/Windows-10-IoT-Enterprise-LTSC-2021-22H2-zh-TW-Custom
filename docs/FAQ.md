# Windows 10 LTSC FAQ / 常見問答

## Which Windows version is supported? / 版本如何判斷？
Official Windows 10 IoT Enterprise LTSC 2021 is 21H2 / 19044; project 22H2 / 19045 is a custom servicing configuration.
Check the installed edition and build instead of relying on ISO filenames. / 請以實際 Edition、Build 為準，不依檔名判斷。

## Can I run the scripts on my daily PC? / 能直接在日常電腦安裝嗎？
Start with read-only verification or preflight in a disposable reference VM with a snapshot. Apply mode changes the system and is not a troubleshooting shortcut. Obtain Microsoft media, app packages and licenses from authorized sources. / 先建立 VM Snapshot，使用合法來源，預檢通過仍不代表可以直接部署。

## Why is an app installed but not provisioned? / 為何已安裝卻未佈建？
A per-user installation and provisioning for future users are different states. Compare the verifier output, app identity, architecture and version with your intended source. Check the 14 app and 18 framework/architecture reference entries.

## Why is CI green when my VM fails? / CI 通過但 VM 失敗？
CI exercises PowerShell contracts without deploying software. Full application launch, OOBE and hardware/software compatibility require separate VM validation. Preserve the exact exit code and redacted log; do not treat a parser test as proof of deployment success.

## Where should I report a problem? / 如何回報？
Consult [troubleshooting](TROUBLESHOOTING.md) and [edition guide](EDITION.md).
Ask in [Discussions](https://github.com/hom-line/Windows-10-IoT-Enterprise-LTSC-2021-22H2-zh-TW-Custom/discussions); report reproducible script failures via [Issues](https://github.com/hom-line/Windows-10-IoT-Enterprise-LTSC-2021-22H2-zh-TW-Custom/issues/new/choose). Include OS build, shell, selected script, expected result and sanitized actual output. Never post activation keys, package license XML, credentials or unauthorized binaries.
