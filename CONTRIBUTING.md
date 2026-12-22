# Contributing / 貢獻指南

Contributions welcome: original PowerShell fixes, reproducible non-deployment tests, bilingual docs and sanitized error diagnosis. / 歡迎原創腳本修復、非部署測試、雙語文件與去識別化問題分析。

1. Discuss the real use case in [Discussions](https://github.com/hom-line/Windows-10-IoT-Enterprise-LTSC-2021-22H2-zh-TW-Custom/discussions) or report a reproducible defect via [Issues](https://github.com/hom-line/Windows-10-IoT-Enterprise-LTSC-2021-22H2-zh-TW-Custom/issues/new/choose).
2. Create a feature branch from `main`. Keep the PR focused and explain reproduction and expected result.
3. Run `tests/Test-PowerShellContracts.ps1` in Windows PowerShell 5.1 and PowerShell Core where available. Also run `tests/Test-DocumentationLinks.ps1`.
4. Test actual provisioning separately in a disposable VM with authorized media and packages; never claim CI equals full deployment acceptance.
5. Do not modify or distribute existing release assets, ISO images, third-party packages or product keys as part of documentation/script maintenance. The repository license covers original contributions only. Credit actual contributors.
6. Open a PR, describe evidence and limitations, and wait for review.

請勿提交 Windows／Microsoft／Dolby 專有檔案、授權 XML、金鑰、個資或無權散布的素材。保留正式版本與現有 Release。
