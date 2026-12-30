# Battle Bridge — iOS MVP

1. 解壓縮，雙擊 BattleBridge.xcodeproj。
2. Xcode 選擇 BattleBridge scheme 與 iPhone 模擬器（iOS 17 以上），按 Cmd+R。
3. 實機執行需設定 Signing & Capabilities 的 Team 及唯一 Bundle Identifier。

功能：見習專題與本機可編輯紀錄、分享文字、單一賽事名單與手動檢錄、隨機配對單淘汰賽、輪空與冠軍、自訂權重評分原型。

資料使用 AppStorage / JSON 本機儲存，未使用 SwiftData 或雲端。評分測試不保存、不連動正式對戰；無 QR 掃描、遠端報名、多人同步、照片上傳及正式 App Icon。照片與影音先以連結記錄。公開資訊入口待使用者核對，未捏造 2027 見習經驗。正式賽事使用前必須測試資料保護、可靠性與備援。

檔案：PortugalView.swift 可調整公開資料與觀察題目；BattleView.swift 管理賽事；ScoreView.swift 為評分原型。

驗證：Linux Swift 語法解析，不等於 Xcode / iOS SDK 編譯或實機測試。
