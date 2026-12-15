import SwiftUI
import GoogleMobileAds

/// 起動時広告（App Open Ad）を管理するクラス
class AppOpenAdManager: NSObject, ObservableObject {
    static let shared = AppOpenAdManager()
    
    /// 起動時広告のインスタンス
    private var appOpenAd: AppOpenAd?
    
    /// 広告の読み込み状態
    @Published var isAdLoaded = false
    
    /// 広告の表示状態
    @Published var isAdShowing = false
    
    /// 広告ユニットID（テスト用IDを使用。本番環境では実際のIDに変更してください）
//    private let adUnitID = "ca-app-pub-3940256099942544/5575463023"
    private let adUnitID = "ca-app-pub-3940256099942544/9257395921"//テストID
    
    /// 広告の読み込み時刻を記録（連続表示を防ぐため）
    private var loadTime: Date?
    
    /// 連続表示を防ぐための最小間隔（秒）
    private let minimumInterval: TimeInterval = 4 * 60 * 60 // 4時間
    
    /// 初回起動時の広告表示フラグ
    private var hasShownInitialAd = false
    
    /// 広告読み込み完了時のコールバック
    private var onAdLoadedCallback: (() -> Void)?
    
    /// 初回起動時の広告表示待ちフラグ
    private var isWaitingForInitialAd = false
    
    private override init() {
        super.init()
    }
    
    /// 起動時広告を読み込む
    func loadAd() {
        // 既に読み込み済みの場合は何もしない
        guard appOpenAd == nil else { return }
        
        // 前回の読み込みから十分な時間が経過していない場合は読み込まない
        if let loadTime = loadTime,
           Date().timeIntervalSince(loadTime) < minimumInterval {
            return
        }
        
        let request = Request()
        AppOpenAd.load(
            with: adUnitID,
            request: request,
        ) { [weak self] ad, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("起動時広告の読み込みに失敗しました: \(error.localizedDescription)")
                    self?.isAdLoaded = false
                    return
                }
                
                self?.appOpenAd = ad
                self?.appOpenAd?.fullScreenContentDelegate = self
                self?.isAdLoaded = true
                self?.loadTime = Date()
                print("起動時広告の読み込みが完了しました")
                
                // コールバックがあれば実行
                if let callback = self?.onAdLoadedCallback {
                    callback()
                    self?.onAdLoadedCallback = nil
                }
                
                // 初回起動時の広告表示待ちの場合は自動表示
                if self?.isWaitingForInitialAd == true {
                    self?.isWaitingForInitialAd = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self?.showInitialAdIfAvailable()
                    }
                }
            }
        }
    }
    
    /// 起動時広告を表示する
    func showAdIfAvailable() {
        guard let appOpenAd = appOpenAd,
              let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              let rootViewController = window.rootViewController else {
            print("起動時広告の表示に必要な条件が満たされていません")
            return
        }
        
        // 広告が表示中でない場合のみ表示
        guard !isAdShowing else { return }
        
        isAdShowing = true
        hasShownInitialAd = true
        
        appOpenAd.present(from: rootViewController)
    }
    
    /// 初回起動時の広告表示（特別な処理）
    func showInitialAdIfAvailable() {
        // 初回起動時のみ表示
        guard !hasShownInitialAd else { return }
        
        if isAdLoaded {
            // 広告が読み込み済みの場合はすぐに表示
            showAdIfAvailable()
        } else {
            // 広告がまだ読み込まれていない場合は待機
            print("広告読み込み待ちです...")
            isWaitingForInitialAd = true
        }
    }
    
    /// 広告読み込み完了時のコールバックを設定
    func setOnAdLoadedCallback(_ callback: @escaping () -> Void) {
        onAdLoadedCallback = callback
    }
    
    /// 広告を破棄する
    private func dismissAd() {
        appOpenAd = nil
        isAdLoaded = false
        isAdShowing = false
    }
}

// MARK: - GADFullScreenContentDelegate
extension AppOpenAdManager: FullScreenContentDelegate {
    /// 広告が表示された時
    func adWillPresentFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("起動時広告が表示されました")
    }
    
    /// 広告が閉じられた時
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("起動時広告が閉じられました")
        dismissAd()
        
        // 次の広告を事前に読み込んでおく
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.loadAd()
        }
    }
    
    /// 広告の表示に失敗した時
    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("起動時広告の表示に失敗しました: \(error.localizedDescription)")
        dismissAd()
    }
}
