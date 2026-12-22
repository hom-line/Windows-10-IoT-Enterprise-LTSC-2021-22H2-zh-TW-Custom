# Windows 10 IoT Enterprise LTSC — 維護檢查清單

本文件提供文件與 Release metadata 維護時的非破壞性檢查步驟。**不代表已驗證 ISO、WIM 或部署腳本可在實機正常執行。**

## 文件維護

- [ ] 確認 `README.md` 的目前建議 Release 與實際 GitHub Releases 一致。
- [ ] 確認 `docs/RELEASE_AUDIT_zh-TW.md` 的資產清單與所列來源連結仍可存取。
- [ ] 確認 `docs/BUILD.md`、`docs/EDITION.md`、`docs/INBOX-APPS.md` 與 `docs/TROUBLESHOOTING.md` 的交叉參照未失效。
- [ ] 明確區分官方 Windows 10 IoT Enterprise LTSC 2021（21H2）與本專案自訂 22H2 servicing configuration。
- [ ] 若新增日期、雜湊或測試結果，提供可追溯來源；沒有實際驗證時應標示「未驗證」。

## 程式與發布安全

- [ ] PowerShell 腳本更動須先通過語法檢查，且需要另行執行目標系統實測。
- [ ] 未經獨立核對，不修改 ISO/Release 資產、SHA256 清單或既有驗證結論。
- [ ] 對 Windows 與第三方內容的授權／再散布限制，沿用既有專案聲明。

## Pull Request 流程

1. 從 `main` 建立新分支。
2. 只提交已檢查過的變更，說明更動範圍與未執行的測試。
3. 檢查變更差異、衝突及可用的 CI 狀態，再決定是否合併。
4. 合併後核對預期檔案出現在預設分支。

> 這份清單為維護指引，並非新增的部署驗收或發布認證。
