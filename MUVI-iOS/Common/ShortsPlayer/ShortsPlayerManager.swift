//
//  ShortsPlayerManager.swift
//  MUVI-iOS
//
//  Created by Muvi on 19/09/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import UIKit
import MinisPlayer
import Muvi6APISDK

final class ShortsPlayerManager: NSObject{

   static let shared = ShortsPlayerManager()
   var alertUtility = AlertUtility()
   let appD = UIApplication.shared.delegate as! AppDelegate
   private weak var playerViewController: MinisPlayerViewController?
   private var playerNavigationController: UINavigationController?
   private var presentingViewController: UIViewController?
   private var presentingTabBarController: UITabBarController?
   
  
   let shortsPlayerViewModel = ShortsPlayerViewModel()

    private override init() {
      super.init()
      setUpCallbacks()
    }

  
    func setUpCallbacks(){
      
      shortsPlayerViewModel.dismissPlayer = {dismiss in
        if dismiss{
          self.dismissTopPlayer()
        }
        
      }
      
      //MARK: - Start and Stop Activity Indicator
      shortsPlayerViewModel.showActivityIndicator = { suceess in
          DispatchQueue.main.async {
              if suceess {
                PlayerLoader.show()
              } else {
                PlayerLoader.hide()
              }
          }
      }
      
      //MARK: - Start and Stop Activity Indicator
      shortsPlayerViewModel.makeToast = { message in
          DispatchQueue.main.async {
            let keyWindow = UIApplication.shared.connectedScenes
              .compactMap { $0 as? UIWindowScene }
              .flatMap { $0.windows }
              .first { $0.isKeyWindow }
             keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          }
      }
      
      shortsPlayerViewModel.showDefaultAlert = {message in
         self.alertUtility.showAlertDefault(vc: self.presentingViewController ?? UIViewController(), message: message)
      }
      
      shortsPlayerViewModel.showAlert = { [weak self] alertController in
          guard let self = self else { return }

          self.playerViewController?.present(
              alertController,
              animated: true
          )
      }
      
      shortsPlayerViewModel.goToLoginPage = {success in
        if success{
          self.gotoLoginPage()
        }
      }
      
      shortsPlayerViewModel.openShortsPlayer = {playerList,contentCount in
        self.presentShortsPlayer(
          from: self.presentingViewController,
          contentList: playerList,
          totalEpisode: contentCount,
          showEpisode: self.shortsPlayerViewModel.showEpisode)
      }
      
      shortsPlayerViewModel.sendToPaymentViewController = { output in
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
          let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
          paymentVc.page = output
          paymentVc.fromShorts = true
        
          paymentVc.hidesBottomBarWhenPushed = true
         
          self.playerViewController?.navigationController?.pushViewController(paymentVc, animated: false)

      }
    }
  
  //MARK: - Go To Login Page
  func gotoLoginPage(){
     // self.stopCurrentPlayer()
      let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
      let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
      viewController.mainTabbar = self.presentingTabBarController
      viewController.modalPresentationStyle = .fullScreen
      presentingViewController?.present(viewController, animated: false, completion: nil)
  }
  
  func dismissTopPlayer(animated: Bool = false, completion: (() -> Void)? = nil) {
      DispatchQueue.main.async { [weak self] in
          guard let self = self else {
              completion?()
              return
          }

          // Stop SDK playback first
          NotificationCenter.default.post(
              name: Notification.Name("StopPlayerPlayback"),
              object: nil
          )

          // Dismiss the navigation controller containing MinisPlayer
          if let playerVC = self.playerViewController {
              if let navigationController = playerVC.navigationController {
                  navigationController.dismiss(animated: animated) {
                      self.playerViewController = nil
                      completion?()
                  }
              } else {
                  playerVC.dismiss(animated: animated) {
                      self.playerViewController = nil
                      completion?()
                  }
              }
          } else {
              completion?()
          }
      }
  }
  
  func validatePlayerNavigation(_ controller: UIViewController,input: ShortsInputModel,sectionUuid:String) {
    self.presentingViewController = controller
    self.presentingTabBarController = controller.tabBarController
    self.shortsPlayerViewModel.validatePlayerNavigation(input: input, sectionUuid: sectionUuid)
  }
  
    func presentShortsPlayer(
        from viewController: UIViewController?,
        contentList: [ContentList],
        totalEpisode: Int,
        showEpisode: Bool) {

       // self.shortsPlayerViewModel.playerContentList = contentList
    
        let minisList = makeMinisList(
            from: contentList,
            totalEpisode: totalEpisode
        )

        guard let playerVC = makePlayerViewController() else {
            return
        }

       
          
        configure(
            playerVC: playerVC,
            showEpisode: showEpisode
        )

        playerVC.minisList = minisList

        MinisSDK.delegate = self

        let navigationController = UINavigationController(
            rootViewController: playerVC
        )

        navigationController.modalPresentationStyle = .fullScreen
        
        navigationController.delegate = self
          
         self.playerViewController = playerVC
         self.playerNavigationController = navigationController
      
        viewController?.present(
            navigationController,
            animated: false
        )
    }

    // MARK: - Create Minis List

    private func makeMinisList(
        from contentList: [ContentList],
        totalEpisode: Int
    ) -> [MinisPlayer.MiniPlayerStruct] {

        contentList.map { content in

            let posterURL =
                content.posters?.mobileApps?.first?.fileUrl ?? ""

            return MinisPlayer.MiniPlayerStruct(
                contentUuid: content.contentUuid ?? "",
                contentName: content.contentName ?? "",
                contentDesc: content.contentDesc ?? "",
                contentVideoURL: content.videoDetails?.hlsPath ?? "",
                contentPosterImage: posterURL,
                totalLikesCount: content.totalLikesCount,
                totalDislikesCount: content.totalDislikesCount,
                likeStatus: content.likeStatus,
                favStatus: content.isFavourite,
                avgRating: content.avgRating,
                totalEpisode: totalEpisode,
                authorized: content.authorized,
                endUserDetails: MinisPlayer.EndUserStruct(
                    profileUserName: content.contentName ?? "",
                    profileImageurl: posterURL
                )
            )
        }
    }

    // MARK: - Storyboard

    private func makePlayerViewController()
        -> MinisPlayerViewController? {

        let storyboard = UIStoryboard(
            name: "MinisPlayer",
            bundle: Bundle(
                for: MinisPlayerViewController.self
            )
        )

        return storyboard.instantiateViewController(
            withIdentifier: "MinisPlayerViewController"
        ) as? MinisPlayerViewController
    }

    // MARK: - Configuration

    private func configure(
        playerVC: MinisPlayerViewController,
        showEpisode: Bool
       ) {

        configureColors(for: playerVC)
        configureFonts(for: playerVC)
        configureButtons(
            for: playerVC,
            showEpisode: showEpisode
        )

        configureSDK()
    }

    // MARK: - Colors

    private func configureColors(
        for playerVC: MinisPlayerViewController
    ) {

        let colorConfig = MinisSDKColorConfiguration()

        colorConfig.appbackgroundColor = .black
        colorConfig.themeColor = .white

        playerVC.colorConfiguration = colorConfig
    }

    // MARK: - Fonts

    private func configureFonts(
        for playerVC: MinisPlayerViewController
    ) {

        let fontConfig = MinisSDKFontConfiguration()

        fontConfig.boldFont = UIFont(
            name: "Roboto-Bold",
            size: 14
        )

        fontConfig.lightFont = UIFont(
            name: "Roboto-Light",
            size: 14
        )

        fontConfig.regularFont = UIFont(
            name: "Roboto-Regular",
            size: 14
        )

        playerVC.fontConfiguration = fontConfig
    }

    // MARK: - Buttons

    private func configureButtons(
        for playerVC: MinisPlayerViewController,
        showEpisode: Bool
    ) {

        let requiresRegistration =
            UserDefaultsManager.shared.requireRegistration == "1"

        playerVC.hideLikeButton = !(requiresRegistration && self.appD.isLikeEnabled)
        playerVC.hideDislikeButton = !(requiresRegistration && self.appD.isDislikeEnabled)
        playerVC.hideLikeCount = !(requiresRegistration && self.appD.isLikeCountEnabled)
        playerVC.hideDisLikeCount = !(requiresRegistration && self.appD.isDislikeCountEnabled)
        playerVC.hideEpisodeButton = !showEpisode
        playerVC.hideRatingButton = !self.appD.isRatingEnabled
    }

    // MARK: - SDK

    private func configureSDK() {

        let requiresRegistration =
            UserDefaultsManager.shared.requireRegistration != "1"

        MinisSDK.isPlayPauseEnabled = true
        MinisSDK.isSeekEnabled = true

        MinisSDK.isMuted =
            UserDefaultsManager.shared.isMuted

        MinisSDK.isAutoplayEnabled =
            appD.isAutoPlayEnable
            ? UserDefaultsManager.shared.isAutoPlayEnabled
            : false

        MinisSDK.hideFavButton =
            requiresRegistration
            ? true
            : !appD.favouriteContentEnabled

        MinisSDK.playerLicenseToken =
            "0erfjht7wuwoccp43ghmqrdlyx9q62dpzjvetlb8kb5kniyz"
    }
  
  func disablePlayerInteraction(){
    playerViewController?.view.isUserInteractionEnabled = false
  }
  
  func enablePlayerInteraction(){
    playerViewController?.view.isUserInteractionEnabled = true
  }
  
  func navigateToReviewRatingPage(mini:MinisPlayer.MiniPlayerStruct){
    guard let navigationController = playerNavigationController else {
          print("❌ Player navigation controller is nil")
          return
      }
    
    let storyboard = UIStoryboard(name: Storyboard.PHOENIX_REVIEW_RATING, bundle: nil)
    let reviewratingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.REVIEW_RATING_VIEW_CONTROLLER) as! ReviewRatingViewController
    reviewratingVC.contentUuid = mini.contentUuid
    reviewratingVC.contentName = mini.contentName
    reviewratingVC.shouldShowWriteReview = true
    
    navigationController.pushViewController(reviewratingVC, animated: true)
    
  }
}

extension ShortsPlayerManager : MinisDelegate{
  
  func ratingTapped(mini: MinisPlayer.MiniPlayerStruct){
    self.navigateToReviewRatingPage(mini: mini)
  }
  
  func favoriteTapped(contentUuid: String, fav_status: Int) {
    print("Favorite Tapped \(fav_status)")
    self.shortsPlayerViewModel.favouriteAction(favKey: "\(fav_status)", contentUuid: contentUuid)
  }
  
  func likeDislikeTapped(contentUuid: String, like_status: Int) {
    print("Liked")
    self.shortsPlayerViewModel.likeAction(contentUuid: contentUuid, likeStatus: like_status)
  }
  
  func muteBtnTapped(isMuted: Bool) {
    print("Mute tapped")
    UserDefaultsManager.shared.isMuted = isMuted
  }
  
  func miniDidStartPlaying(_ index: Int, mini: MinisPlayer.MiniPlayerStruct) {
    print("started playing")
    guard let contentIndex = shortsPlayerViewModel.playerContentList.firstIndex(where: { $0.contentUuid == mini.contentUuid }) else {
        return
    }
    
    let page = contentIndex / shortsPlayerViewModel.pageSize
    let indexInPage = contentIndex % shortsPlayerViewModel.pageSize
    
    shortsPlayerViewModel.selectedEpisodePage = page
    shortsPlayerViewModel.selectedEpisodeIndexInPage = indexInPage
    shortsPlayerViewModel.selectedPageRange = page
    self.shortsPlayerViewModel.selectedEpisodeIndex = shortsPlayerViewModel.selectedPageRange * shortsPlayerViewModel.pageSize + indexInPage
    
    if contentIndex == ((shortsPlayerViewModel.playerContentList.count) - 1) && shortsPlayerViewModel.playerContentList[safe: contentIndex]?.isParent == 0 && shortsPlayerViewModel.playerContentList[safe: contentIndex]?.contentLevel == 0 {
        guard !self.shortsPlayerViewModel.isLoadingMoreData else { return }
        self.shortsPlayerViewModel.isLoadingMoreData = true
        shortsPlayerViewModel.loadContentsForPlayer(input: shortsPlayerViewModel.navigationInput ?? ShortsInputModel()) { result in
            
          let minisList = self.makeMinisList(
                from: result,
                totalEpisode: result.count
            )
          
          //  MinisSDK.isRefreah = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
              self.shortsPlayerViewModel.isLoadingMoreData = false
            })
            NotificationCenter.default.post(
                name: NSNotification.Name("ReloadContents"),
                object: nil,
                userInfo: ["contentArr": minisList]
            )
        }
    }
    else if contentIndex == ((shortsPlayerViewModel.playerContentList.count) - 1) && shortsPlayerViewModel.playerContentList[safe: contentIndex]?.isParent == 0 && shortsPlayerViewModel.playerContentList[safe: contentIndex]?.contentLevel == 1 && (shortsPlayerViewModel.playerContentList.count < shortsPlayerViewModel.totalContentCount) {
        guard !shortsPlayerViewModel.isLoadingMoreData else { return }
        shortsPlayerViewModel.isLoadingMoreData = true
        shortsPlayerViewModel.selectedPageRange = page + 1
        if shortsPlayerViewModel.pagedEpisodes.isEmpty {
          shortsPlayerViewModel.validateMultiPartContent(
                contentUuid: shortsPlayerViewModel.navigationInput?.contentUuid ?? "",
                page: shortsPlayerViewModel.selectedPageRange + 1,
                completion: { result in
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
                      self.shortsPlayerViewModel.isLoadingMoreData = false
                    })
                }
            )
        }
        
    }
    
  }
  
  func miniDidFinishPlaying(_ mini: MinisPlayer.MiniPlayerStruct) {
    self.dismissEpisodeBottomBar(false)
  }
  
  func dismissEpisodeBottomBar(_ animated: Bool = true) {

      guard let bottomVC = playerNavigationController?.presentedViewController
              as? ShortsEpisodeBottomViewController else {
          print("❌ Episode bottom bar is not presented")
          return
      }

      bottomVC.dismiss(animated: animated)
  }
  
  func backButtonTapped() {
    print("back button tapped")
    NotificationCenter.default.post(name: Notification.Name("StopPlayerPlayback"), object: nil)
  //  homeViewModel?.navManager?.pop()
  }
  
  func miniPlaybackFailed(_ mini: MinisPlayer.MiniPlayerStruct) {
    print("Playback failed")
    if mini.authorized == 0 || mini.authorized == 2{
      self.shortsPlayerViewModel.handleEpisodeAuthorization(mini.contentUuid, index: 0, page: 0)
    }
  }
  
  func shareButtonTappped(contentUuid: String) {
    print("Share tapped")
    guard let contentData = self.shortsPlayerViewModel.playerContentList.first(where: { $0.contentUuid == contentUuid }) else {
      return
    }
    self.shareBtnAction(contentData: contentData)
  }
  
  func episodeButtonTappped(contentUuid: String) {
    print("episode tapped")
    if let content = shortsPlayerViewModel.playerContentList.first(where: { $0.contentUuid == contentUuid }) {
      presentEpisodeBottomBar(contentData: content)
    }
  }
  
  func getTopViewController(
      _ rootViewController: UIViewController
  ) -> UIViewController {

      if let presented = rootViewController.presentedViewController {
          return getTopViewController(presented)
      }

      if let navigation = rootViewController as? UINavigationController,
         let visible = navigation.visibleViewController {
          return getTopViewController(visible)
      }

      if let tabBar = rootViewController as? UITabBarController,
         let selected = tabBar.selectedViewController {
          return getTopViewController(selected)
      }

      return rootViewController
  }
  
  func presentEpisodeBottomBar(contentData:ContentList){

      guard let nav = playerNavigationController else {
           print("❌ playerNavigationController nil")
           return
       }
    
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let vc = storyboard.instantiateViewController(withIdentifier: Storyboard.SHORTS_EPISODE_BOTTOM_VIEW_CONTROLLER) as! ShortsEpisodeBottomViewController

        vc.shortsPlayerViewModel = self.shortsPlayerViewModel
        vc.modalPresentationStyle = .overFullScreen

//        if let sheet = vc.sheetPresentationController {
//            sheet.detents = [.medium(), .large()]
//            sheet.prefersGrabberVisible = true
//            sheet.preferredCornerRadius = 20
//        }

       nav.present(
            vc,
            animated: true
        )
  }
  
  func onChangeOfPlayerTime(contentUuid: String, currentTime: Double, totalTime: Double) {
   // ShortsPlayerViewModel.shared.callMediaLog(contentUuid: contentUuid, currentTime: currentTime, totalTime: totalTime)
    if currentTime < 6 {
      self.shortsPlayerViewModel.mediaLogged = false
    }
    if currentTime >= 6 && !self.shortsPlayerViewModel.mediaLogged {
      self.shortsPlayerViewModel.mediaLogged = true
      guard let contentData = self.shortsPlayerViewModel.playerContentList.first(where: { $0.contentUuid == contentUuid }) else {
        return
      }
      let timeStamp =  Int64(Date().timeIntervalSince1970*1000)
      ApiGateway.shared.callMediaLog(contentUuid: contentUuid, seasonUUID: "", playedLength: String(currentTime), contentType:"1", mediaType: "1", resumeTime: String(currentTime), watchStatus: "half_play", contentParentUuid: contentData.rootParentUuid ?? "", isPlaylist: 0, isDrm: 0, mediaDuration: totalTime, timeStamp: "\(timeStamp)", maturityRating: contentData.maturityRating ?? 0, ugcContentType: 2, customData: MediaLogCustomData())
    }
  }
  
  func shareBtnAction(contentData:ContentList) {
      
      DispatchQueue.main.async {
          PlayerLoader.show()
          let deeplinkData = Deeplink(contentUuid: contentData.contentUuid,
                                      rootParentUuid: contentData.contentUuid,
                                      seasonUuid: "",
                                      structureUuid: contentData.structureUuid,
                                      isParent: "\(contentData.isParent ?? 1)",
                                      contentLevel: "0",
                                      contentAssetType: "\(contentData.contentAssetType ?? 1)",
                                      contentFormat:"shorts",
                                      isPlaylist: "0",
                                      contentCreatedBy: contentData.contentCreatedBy,
                                      maturityRating: "\(contentData.maturityRating ?? 0)",
                                      userType: contentData.userType,
                                      contentName: contentData.contentName,
                                      contentPoster: contentData.posters?.mobileApps?[0].fileUrl ?? "")
        if let topVC = UIApplication.shared.keyWindow?.rootViewController?.topMostViewController() {
          NotificationCenter.default.post(
              name: NSNotification.Name("PauseContent"),
              object: nil,
              userInfo: ["contentUuid": contentData.contentUuid ?? ""])
          deeplinkData.shareContent(from: topVC)
        }
         
          return
      }
  }
}

struct PlayerLoader {
    
  private static var spinner: NVActivityIndicatorView?

      static func show() {
          DispatchQueue.main.async {

              guard let window = getKeyWindow() else {
                  return
              }

              // Remove existing spinner first
              spinner?.removeFromSuperview()

              let activityIndicator = NVActivityIndicatorView(
                  frame: CGRect(x: 0, y: 0, width: 50, height: 50),
                  type: .circleStrokeSpin,
                  color: UIColor.buttonColor()
              )

              activityIndicator.center = CGPoint(
                  x: window.bounds.midX,
                  y: window.bounds.midY
              )

              window.addSubview(activityIndicator)

              spinner = activityIndicator

              activityIndicator.startAnimating()
          }
      }

      static func hide() {
          DispatchQueue.main.async {
              spinner?.stopAnimating()
              spinner?.removeFromSuperview()
              spinner = nil
          }
      }

      private static func getKeyWindow() -> UIWindow? {
          UIApplication.shared.connectedScenes
              .compactMap { $0 as? UIWindowScene }
              .filter { $0.activationState == .foregroundActive }
              .flatMap { $0.windows }
              .first(where: { $0.isKeyWindow })
      }
}

extension ShortsPlayerManager: UINavigationControllerDelegate {
    func navigationController(_ navigationController: UINavigationController,
                              willShow viewController: UIViewController,
                              animated: Bool) {
        
        // Hide the bar ONLY if the screen is the SDK's PlayerViewController
        if viewController is MinisPlayerViewController {
            navigationController.setNavigationBarHidden(true, animated: animated)
        } else {
            // Show the bar for ReviewRatingViewController and any subsequent screens
            navigationController.setNavigationBarHidden(false, animated: animated)
        }
    }
  
  func navigationController(
          _ navigationController: UINavigationController,
          didShow viewController: UIViewController,
          animated: Bool
      ) {
        //  if self.appD.loginPlay &&

          if (!self.shortsPlayerViewModel.isAuthCalling || self.appD.loginPlay) && viewController is MinisPlayerViewController  {
              print("Check auth after payment")
            self.shortsPlayerViewModel.isAuthCalling = true
            self.shortsPlayerViewModel.checkAuthAfterPayment()
           
          }
      }
}
