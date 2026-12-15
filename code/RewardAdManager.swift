import SwiftUI
import GoogleMobileAds

/// リワード広告を管理するクラス
class RewardAdManager2: NSObject, ObservableObject {
    static let shared = RewardAdManager2()
    
    /// リワード広告のインスタンス
    private var rewardedAd: RewardedAd?
    
    /// 広告の読み込み状態
    @Published var isAdLoaded = false
    
    /// 広告の表示状態
    @Published var isAdShowing = false
    
    /// 広告視聴完了状態
    @Published var isRewardEarned = false
    
    /// 広告ユニットID（テスト用IDを使用。本番環境では実際のIDに変更してください）
    private let adUnitID = "ca-app-pub-3940256099942544/1712485313" // テスト用リワード広告ID
    
    /// リワード獲得時のコールバック
    private var rewardCallback: (() -> Void)?
    
    private override init() {
        super.init()
        loadAd()
    }
    
    /// リワード広告を読み込む
    func loadAd() {
        guard rewardedAd == nil else { return }
        
        let request = Request()
        RewardedAd.load(
            with: adUnitID,
            request: request
        ) { [weak self] ad, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("リワード広告の読み込みに失敗しました: \(error.localizedDescription)")
                    self?.isAdLoaded = false
                    return
                }
                
                self?.rewardedAd = ad
                self?.rewardedAd?.fullScreenContentDelegate = self
                self?.isAdLoaded = true
                print("リワード広告の読み込みが完了しました")
            }
        }
    }
    
    /// リワード広告を表示する
    func showAd(onReward: @escaping () -> Void) {
        guard let rewardedAd = rewardedAd else {
            print("リワード広告が読み込まれていません")
            onReward() // 広告が表示できない場合でも処理を継続
            return
        }
        
        guard !isAdShowing else { return }
        
        // 適切なビューコントローラーを取得
        guard let presentingViewController = findTopViewController() else {
            print("表示可能なビューコントローラーが見つかりません")
            onReward() // 広告が表示できない場合でも処理を継続
            return
        }
        
        isAdShowing = true
        isRewardEarned = false
        rewardCallback = onReward
        
        rewardedAd.present(from: presentingViewController) { [weak self] in
            // リワード獲得時の処理
            print("リワード広告の視聴が完了しました")
            self?.isRewardEarned = true
        }
    }
    
    /// 現在表示可能な最上位のビューコントローラーを取得
    private func findTopViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return nil
        }
        
        var topViewController = window.rootViewController
        
        while let presentedViewController = topViewController?.presentedViewController {
            topViewController = presentedViewController
        }
        
        // NavigationControllerの場合は、その中の最上位のViewControllerを取得
        if let navigationController = topViewController as? UINavigationController {
            topViewController = navigationController.visibleViewController
        }
        
        // TabBarControllerの場合は、選択されているViewControllerを取得
        if let tabBarController = topViewController as? UITabBarController {
            topViewController = tabBarController.selectedViewController
        }
        
        return topViewController
    }
    
    /// 広告を破棄する
    private func dismissAd() {
        rewardedAd = nil
        isAdLoaded = false
        isAdShowing = false
        
        // 次の広告を事前に読み込んでおく
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.loadAd()
        }
    }
}

// MARK: - GADFullScreenContentDelegate
extension RewardAdManager2: FullScreenContentDelegate {
    /// 広告が表示された時
    func adWillPresentFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("リワード広告が表示されました")
    }
    
    /// 広告が閉じられた時
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("リワード広告が閉じられました")
        
        // リワードが獲得された場合のみコールバックを実行
        if isRewardEarned {
            rewardCallback?()
        }
        
        rewardCallback = nil
        dismissAd()
    }
    
    /// 広告の表示に失敗した時
    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("リワード広告の表示に失敗しました: \(error.localizedDescription)")
        
        // 広告表示に失敗した場合でも処理を継続
        rewardCallback?()
        rewardCallback = nil
        dismissAd()
    }
}
