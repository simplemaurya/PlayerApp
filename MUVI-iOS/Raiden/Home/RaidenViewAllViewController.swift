//
//  RaidenViewAllViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 30/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Foundation
import Muvi6APISDK

class RaidenViewAllViewController: UIViewController {

  //MARK: - IBOutlets and Variables
  @IBOutlet weak var viewAllCollectionView: UICollectionView!

  var noContentLabel: UILabel!
  var statusBarStyle: UIStatusBarStyle = .lightContent
  //MARK: - Variables
  let contentListModel = ContentListingViewModel()
  var willStopLoading: Bool = false
  var willStopLoadingAdmin: Bool = false
  // offset number variable
  var offsetNumber = 1;

  // Appdeligate
  let appD = UIApplication.shared.delegate as! AppDelegate

  // Permaink variable
  var permalink: String!


  // represents the content type Id
  var call:String!


  //Selected Index For Home Page
  var selectedIndex: Int = 0

  // Used for title name storing
  var titleName:String = ""

  //used for storing movie name
  var movieName:String!

  // used for default language store
  let defaultsLang = UserDefaults.standard

  //Controller MUVI6 API SDK
  var controler = Muvi6ApiController()

  let apiQueue = OperationQueue()
  // for PPV data

  var PPVData: PPVCheckModel?

  //It is used for no internet connection
  var noInternetView : PhoenixNoInternetView!

  //Shimmer view
  var shimmer: RaidenViewAllShimmer!

  //It holds the current internet connection status
  var isInternetAvailable: Bool = false
  var codeExecuted = false
  var sectionOffSet = 1
  var viewAllModels = [ViewAllViewModel]()
  var bannerUrl = ""
  var parentContentList: ParentContentList? // used for nested content
  var relatedContentList = [RelatedContentList]() // used for nested content
  var alertUtility = AlertUtility()

  /// Pagination
  var contentCurrentPage = 1
  var contentsTotalCount = 0


  //User ID
  var UserId:String!

  //Image Size Calculation
  var isPotrait = true
  var imageSizeWidth: CGFloat = 0.0
  var imageSizeHeight: CGFloat = 0.0

  let homePageViewModel = HomePageViewModel()
  var isDownloadClicked = false
  var Isparent = ""
  var rootParentUuid = ""
  var contentParentUuid = ""
  var selectedContentUuid = ""
  var contentName = ""
  var structureUuid = ""
  var isMiniFature:Int?
  
  var recentlyWatchedSection = false

  //MARK: - Application Life Cycle Methods
  override func viewDidLoad() {
    super.viewDidLoad()
    // Do any additional setup after loading the view.
    self.initialSetup()
    self.configureNavBar()
    self.setBackgroundColor()
    self.changeStatusBarStyle()
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
     
    NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
      
    self.appD.allowRotate = false
    self.contentListModel.isDownloadClicked = self.isDownloadClicked
    
    //Activity Indicator
    self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    
    if (self.appD.fromPaymentPage){
        self.appD.fromPaymentPage = false
        return
    }
    else if (self.appD.loginPlay) {
        self.contentListModel.actionAfterPayment()
    }
    else if self.isDownloadClicked{
        //self.contentListModel.isPPVSuncsFunc(true)
    }
    if UIDevice.current.userInterfaceIdiom == .pad{
        UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
    }
    else{
        UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
        UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
    }

    UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
    self.navigationController?.navigationBar.isTranslucent = false
    self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()

    if #available(iOS 13.0, *) {
        self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
    } else {
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
    }
    if let tabBarController = self.tabBarController as? RaidenTabbarViewController{
      tabBarController.updateAudioStricyPlayerPortion(viewController: self)
    }
  }

  override var preferredStatusBarStyle: UIStatusBarStyle {
    return statusBarStyle
  }

  func changeStatusBarStyle(){
    switch appD.themeType {
      case 0: statusBarStyle = .lightContent
      case 1: statusBarStyle = .default
      default: break
    }
    setNeedsStatusBarAppearanceUpdate()
  }

  private func initialSetup(){
    self.contentListModel.permalink = self.permalink
    self.contentListModel.isMiniFeature = self.isMiniFature
    self.contentListModel.recentlyWatchedSection = self.recentlyWatchedSection
    self.setupCallBack()
    //Add The No Internet Views Over the Window
    if UIApplication.shared.keyWindow != nil {
    let appWindow =  UIApplication.shared.keyWindow!
    self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
        appWindow.addSubview(noInternetView)
    }
    self.noInternetView.isHidden = true
    self.noInternetView.delegate = self
    //Configure No Content Label
    self.noContentLabel = UILabel(frame: CGRect(x: 0, y: (self.view.frame.size.height/2)-30, width: self.view.frame.size.width, height: 30))
    self.view.addSubview(self.noContentLabel)
    self.noContentLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND)
    self.noContentLabel.font = UIFont.showLabel()
    self.noContentLabel.textColor = UIColor.white
    self.noContentLabel.textAlignment = .center
    self.noContentLabel.isHidden = true

    self.isInternetAvailable = Reachability.isConnectedToNetwork()

    //Activity Indicator
//    self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    self.shimmer = RaidenViewAllShimmer(frame: self.view.bounds,fromShorts:self.isMiniFature == 1 ? true : false)
    self.view.addSubview(shimmer)

    //Collection View Setup
    self.viewAllCollectionView.delegate = self
    self.viewAllCollectionView.dataSource = self
    //View All Collection View Cell
    self.viewAllCollectionView.register(UINib(nibName: StoryboardRaiden.RAIDEN_CATEGORY_CONTENT_CV_CELL, bundle: nil), forCellWithReuseIdentifier: StoryboardRaiden.RAIDEN_CATEGORY_CONTENT_CV_CELL)
    self.viewAllCollectionView.backgroundColor = UIColor.clear

    //MARK: - Call For the View All
    // 1 - Coming from Feature Section
    if self.call == "1"  {
      if self.selectedIndex == 0 {
          self.contentListModel.viewAllModels.removeAll()
          let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
          indicatorView.startAnimating()
          self.viewAllCollectionView.infiniteScrollIndicatorView = indicatorView
          self.viewAllCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear

          self.viewAllCollectionView.infiniteScrollIndicatorMargin = 40
          self.viewAllCollectionView.infiniteScrollTriggerOffset = 500

          self.viewAllCollectionView.addInfiniteScroll { [weak self] (colview) in
              self?.contentListModel.getFeatureContents()
          }
          self.viewAllCollectionView.beginInfiniteScroll(false)
      } else {
        //Category Wise View All
        self.contentListModel.viewAllModels.removeAll()
        let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
        indicatorView.startAnimating()
        self.viewAllCollectionView.infiniteScrollIndicatorView = indicatorView
        self.viewAllCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
        self.viewAllCollectionView.infiniteScrollIndicatorMargin = 40
        self.viewAllCollectionView.infiniteScrollTriggerOffset = 500
        self.viewAllCollectionView.addInfiniteScroll { [weak self] (colview) in
            self?.contentListModel.getContentListByCategory(categoryUuid: self?.permalink ?? "")
        }
        self.viewAllCollectionView.beginInfiniteScroll(false)
      }
    }
    // 2 - Coming From Related Content
    else if self.call == "2" {
      self.contentListModel.viewAllModels.removeAll()
      let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
      indicatorView.startAnimating()
      self.viewAllCollectionView.infiniteScrollIndicatorView = indicatorView
      self.viewAllCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
      self.viewAllCollectionView.infiniteScrollIndicatorMargin = 40
      self.viewAllCollectionView.infiniteScrollTriggerOffset = 500
      self.viewAllCollectionView.addInfiniteScroll { [weak self] (colview) in
          self?.contentListModel.getRelatedContentViewAllData(contentUuid: self?.permalink ?? "")
      }
      self.viewAllCollectionView.beginInfiniteScroll(false)
    }
    NotificationCenter.default.addObserver(self, selector: #selector(self.contentListModel.refreshList(_:)), name: NSNotification.Name(rawValue: "indexPathRecieved"), object: nil)
  }

  //MARK: - Back Action
  @objc func backAction(){
      self.navigationController?.popViewController(animated: true)
  }

  //MARK: -  Configure Navbar
  private func configureNavBar(){
      self.navigationController?.navigationBar.isTranslucent = false
      self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()

      let button: UIButton = UIButton(type: .custom)
      button.setImage(UIImage(named: "Icon_back"), for: .normal)
      button.tintColor = UIColor.textColor()
      button.addTarget(self, action: #selector(self.backAction), for: .touchUpInside)
      button.frame = CGRect(x: 0, y: 0.0, width: 24, height: 24)
      let backButton = UIBarButtonItem(customView: button)

      let vcTitleLabelButton = UIButton(type: .custom)
      vcTitleLabelButton.contentHorizontalAlignment = .left
      vcTitleLabelButton.titleLabel?.lineBreakMode = .byTruncatingTail
      vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
      vcTitleLabelButton.setTitle(self.titleName, for: .normal)
      vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
      vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
      let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
      self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
      self.navigationItem.removeBarButtonGlass()
  }

  //MARK: - Setup Call Back For the View Model
  func setupCallBack(){
      //MARK: - Reload Collection View
      contentListModel.reloadCollectionView = { success in
          self.viewAllCollectionView.reloadData()
      }

      //MARK: - No Internet
      contentListModel.noInternet = { success in
        if success {
          if self.noInternetView != nil{
              self.noInternetView.isHidden = false
          }
          self.viewAllCollectionView.isScrollEnabled = false
          self.viewAllCollectionView.isUserInteractionEnabled = false
        }
      }

      //MARK: - Alert call Back
      contentListModel.showAlert = { alert in
          self.present(alert, animated: true, completion: nil)
      }

      //MARK: - Infinite Scroll
      contentListModel.finishInfiniteScroll = { success in
          self.viewAllCollectionView.finishInfiniteScroll()
      }

      //MARK: - Collection View Hide
      contentListModel.collectionViewHideAction = { success in
          self.willStopLoading = true
          self.viewAllCollectionView?.isHidden = true
          self.viewAllCollectionView.backgroundColor = UIColor.white
      }

      //MARK: - Collection View Show
      contentListModel.collectionViewShowAction = { success in
          self.viewAllCollectionView.isHidden = false
          self.viewAllCollectionView.backgroundColor = UIColor.clear
      }
      //MARK: - Shimmer Effect
      contentListModel.shimmeringEffect = { success in
          if success{
              self.shimmer.startShimmeringEffect()
          }else{
              self.shimmer.stopShimmeringEffect()
          }
      }
      //MARK: - Go To Login Page
      contentListModel.goToLoginPage = { success in
          if success {
              self.gotoLoginPage()
          }
      }

      //MARK: - Show Audio Mini Call Back
      contentListModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
          if success {
              if self.appD.expandViewShowing{
                  return
              }
              //Push Notification
              self.appD.homeAodData = audiodata ?? nil
              
              let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
              self.appD.isComingFromOffline = false
              self.appD.isAudioAddonPlaying = false
              self.appD.isAudioChannelPlaying = false
              viewcontroller.posterUrl = self.contentListModel.endChildPoster
              viewcontroller.name = self.contentListModel.endChildName
              viewcontroller.rootParentUuid = audiodata?.rootParentUuid
              viewcontroller.maturityRatingMinAge = audiodatamodel?.maturityRating ?? 0
              
              //Custom data for media log
              viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
              viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
              viewcontroller.customData.contentName = self.contentListModel.endChildName
              viewcontroller.customData.contentCreatedBy = audiodata?.contentCreatedBy ?? ""
              viewcontroller.customData.userType = audiodata?.userType ?? ""
              
              //MARK: Audio ad
              viewcontroller.setAudioAdInfo(preroll: audioadinfo?.preRoll, midroll: audioadinfo?.midRoll, postroll: audioadinfo?.postRoll)
              viewcontroller.currentAdPlayer = "PhoenixAudioMiniViewController"
              AudioAd.shared.isAudioAdPlaying = false
              AudioAd.shared.currentTrackInfo = nil
              AudioAd.shared.isSliderSeeking = false
              AudioAd.shared.currentAudioURL = audiodatamodel?.audioUrl
              AudioAd.shared.currentAudioResumeTime = audiodatamodel?.resumeTime ?? 0.0
              NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
              self.appD.isAudioPostRollPlaying = false
              
              //MARK: Repeat & shuffle
              Audio.shared.nextShuffleSet.removeAll()
              Audio.shared.shuffleLoop.removeAll()
              
              self.appD.mediaCustomData = viewcontroller.customData
              
              let def = UserDefaults.standard
              def.setValue("Yes", forKey: "showMini")
              def.synchronize()
              guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                  return
              }
              
              //MARK: Audio ad
              tabBarController.audioStickyPlayer.isHidden = true
              
              //MARK: Audio Bitrate
              viewcontroller.audioBitrates.removeAll()
              viewcontroller.selectedBitrate = -1
              
              if audiodata?.audioDetails?.isFeed == true {
                  let hlsPath = audiodata?.audioDetails?.hlsPath
                  viewcontroller.currentURL = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
                  Audio.shared.url = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
              } else {
                  viewcontroller.currentURL = audiodata?.audioDetails?.fileUrl ?? ""
                  Audio.shared.url = audiodata?.audioDetails?.fileUrl ?? ""
              }
              
              viewcontroller.tabBarControllerRef = tabBarController
              viewcontroller.phoenixAudioPlayerDelegate = self
              if tabBarController.audioStickyPlayer.isHidden == false {
                  if !tabBarController.audioStickyPlayer.subviews.contains(viewcontroller.view) {
                      tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                      viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                      NSLayoutConstraint.activate([
                          viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                          viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                          viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                          viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                      ])
                      viewcontroller.didMove(toParent: self)
                  }
              } else {
                  tabBarController.audioStickyPlayer.isHidden = false
                  tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                  viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                  NSLayoutConstraint.activate([
                      viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                      viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                      viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                      viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                  ])
                  viewcontroller.didMove(toParent: self)
              }
          }
      }

      //MARK: - Show and Hide Activity Indicator
      contentListModel.showActivityIndicator = { success in
          if success {
              ProgressIndicator.shared.activityIndicator.startAnimating()
          } else {
              ProgressIndicator.shared.activityIndicator.stopAnimating()
          }
      }

      //MARK: - Show Toast call Back
      contentListModel.makeToast = { message in
          self.view.makeToast(message: message,
                              backgroundColor: nil,
                              messageColor: UIColor.toast_message_Color())
      }

      //MARK: - Payment Page
      contentListModel.sendToPaymentViewController = { output in
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
          let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
          paymentVc.page = output
          paymentVc.isMultipartContent = true

          if self.contentListModel.contentLevel == 2 {
              self.appD.selectedContentUUID = self.contentListModel.rootParentUuid
              paymentVc.multiPartContentUUIDs.append(self.contentListModel.rootParentUuid)
              paymentVc.multiPartContentUUIDs.append(self.contentListModel.contentParentUuid)
              paymentVc.multiPartContentUUIDs.append(self.contentListModel.selectedContentUuid)
          }
          else if self.contentListModel.contentLevel == 1 {
              self.appD.selectedContentUUID = self.contentListModel.rootParentUuid
              paymentVc.multiPartContentUUIDs.append(self.contentListModel.rootParentUuid)
              paymentVc.multiPartContentUUIDs.append(self.contentListModel.selectedContentUuid)
          }

        paymentVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(paymentVc, animated: true)
      }

      contentListModel.showDefaultAlert = { message in
          self.alertUtility.showAlertDefault(vc: self, message: message)
      }

      contentListModel.showDefalutAlertController = { alert in
          self.present(alert, animated: true, completion: nil)
      }

  }

    func stopCurrentPlayer(){
        RaidenPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        RaidenOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
        self.appD.currentAudioPlayingId = ""
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
    
  //MARK: - Go To Login Page Here
  func gotoLoginPage(){
      self.stopCurrentPlayer()
    let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
      let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
      viewController.mainTabbar = self.tabBarController
      viewController.modalPresentationStyle = .fullScreen
      self.present(viewController, animated: false, completion: nil)
  }

  @objc func partnerViewTapped(_ sender:UITapGestureRecognizer){
      let index = sender.view?.tag
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_CONTENT_PARTNER, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_PARTNER_DETAILSPAGE_VIEWCONTROLLER) as! PartnerDetailsPageViewController
      let contentPartner =  self.appD.partnerDetailArr.filter{$0.userUuid == self.contentListModel.viewAllModels[index!].contentCreatedBy}
      if contentPartner.count > 0{
          viewController.contentPartner = contentPartner[0]
      }
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
  }

}

extension RaidenViewAllViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    return self.contentListModel.viewAllModels.count
  }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    guard let contentListingCell = viewAllCollectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_CATEGORY_CONTENT_CV_CELL, for: indexPath) as? RaidenCategoryContentCollectionViewCell  else {
        return UICollectionViewCell()
    }
    if self.contentListModel.viewAllModels.count == 0 {
        return contentListingCell
    }
    contentListingCell.contentPartnerDetailView.isHidden = true
    contentListingCell.viewLabel.isHidden = true
    contentListingCell.recentlyWatchedSection = self.recentlyWatchedSection
    
   // contentListingCell.backgroundColor = UIColor.gray
    contentListingCell.layer.cornerRadius = 4.0
    contentListingCell.clipsToBounds = true
    contentListingCell.layer.masksToBounds = true
    contentListingCell.viewAllModel = self.contentListModel.viewAllModels[indexPath.item]
    let allowedLabel = getContentLevel(structureUuid: self.contentListModel.viewAllModels[indexPath.item].structureuuid ?? "")
    //For Two Level End Child Audio Content
      if (allowedLabel == 2 && self.contentListModel.viewAllModels[indexPath.item].contentAssetType == 2){
        if (self.contentListModel.viewAllModels[indexPath.item].contentParentUuid == self.contentListModel.viewAllModels[indexPath.item].rootParentUuid) && (self.contentListModel.viewAllModels[indexPath.item].permalink != self.contentListModel.viewAllModels[indexPath.item].contentParentUuid && self.contentListModel.viewAllModels[indexPath.item].permalink != self.contentListModel.viewAllModels[indexPath.item].rootParentUuid) && !self.recentlyWatchedSection{
          contentListingCell.playIcon.isHidden = false
        } else {
          contentListingCell.playIcon.isHidden = true
        }
      }
      //For Three Level Child AudioContent
      else if (allowedLabel == 3 && self.contentListModel.viewAllModels[indexPath.item].contentAssetType == 2){
        if (self.contentListModel.viewAllModels[indexPath.item].contentParentUuid != self.contentListModel.viewAllModels[indexPath.item].rootParentUuid) && (self.contentListModel.viewAllModels[indexPath.item].permalink != self.contentListModel.viewAllModels[indexPath.item].contentParentUuid && self.contentListModel.viewAllModels[indexPath.item].permalink != self.contentListModel.viewAllModels[indexPath.item].rootParentUuid) && !self.recentlyWatchedSection{
          contentListingCell.playIcon.isHidden = false
        } else {
          contentListingCell.playIcon.isHidden = true
        }
      } else {
        contentListingCell.playIcon.isHidden = true
      }
      
      contentListingCell.freeTag.isHidden = self.contentListModel.viewAllModels[indexPath.item].isFreeContent ?? false ? false : true
      if Target.targetName == Target.ThanthiOne || Target.targetName == Target.SAPPHIRE {
          contentListingCell.freeTag.isHidden = true
      }
    return contentListingCell
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    if self.contentListModel.isMiniFeature == 1{
      let portraitScreenWidth = UIScreen.main.bounds.width
      let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3
      let cellWidth : CGFloat = (portraitScreenWidth - CGFloat((40 + (numberOfItemInRow - 1)*12))) / numberOfItemInRow
      return CGSize(width: cellWidth , height:cellWidth * 1.33)
    }else{
      return self.contentListModel.viewAllModels[indexPath.item].cellSize
    }
  }
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
      return 12
  }
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
      return 10
  }

  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    let contentTypeId = self.contentListModel.viewAllModels[indexPath.item].contentAssetType
    let is_parent = self.contentListModel.viewAllModels[indexPath.item].isParent
    let is_episode = ""
    let content_level = self.contentListModel.viewAllModels[indexPath.item].contentLevel
    let contentUuid = self.contentListModel.viewAllModels[indexPath.item].permalink
    let contentParentUuid = self.contentListModel.viewAllModels[indexPath.item].contentParentUuid
    let contentRootParentUuid = self.contentListModel.viewAllModels[indexPath.item].rootParentUuid
    let allowedLabel = getContentLevel(structureUuid: self.contentListModel.viewAllModels[indexPath.item].structureuuid ?? "")
    let isPlayList = self.contentListModel.viewAllModels[indexPath.item].isPlaylist
    //MARK: Minis are listed
    if self.contentListModel.isMiniFeature == 1 {
        // Do not play minis if chromecast already connected
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_TO_PLAY_THE_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if self.appD.airplayConnected == true {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
      let selectedContent = self.contentListModel.viewAllModels[indexPath.item]
      
      if (selectedContent.isParent == 0)  && (selectedContent.videourl == nil || selectedContent.videourl == "") {
        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_URL_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        return
      }

      let shortsInputModel = ShortsInputModel(context: selectedContent)
      shortsInputModel.screen = .VIEW_ALL
      shortsInputModel.contentParentUuid = self.permalink
      ShortsPlayerManager.shared.validatePlayerNavigation(self, input: shortsInputModel, sectionUuid: self.permalink)
      return
    }

    //Single Part Video - L0
    if ((contentTypeId == 1 || contentTypeId == 4 || contentTypeId == 8 ) && allowedLabel == 0 ) && isPlayList == 0 {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_VOD_VC) as! RaidenSinglePartVideoViewController
      viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
      viewController.name = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
      viewController.recentlyWatchedContent = self.recentlyWatchedSection
      viewController.contentType = self.contentListModel.viewAllModels[indexPath.item].contentAssetType ?? 1
      
        if let banner = self.contentListModel.viewAllModels[indexPath.item].bannerUrl, banner != "" {
            viewController.poster =  banner
        } else {
            viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
        }
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
    //Multipart VOD
    else if (contentTypeId == 1 && allowedLabel == 2 ) && isPlayList == 0 {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
      viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
      viewController.contentName = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
      viewController.structureUuid = self.contentListModel.viewAllModels[indexPath.item].structureuuid
      viewController.recentlyWatchedContent = self.recentlyWatchedSection
      
      if (self.contentListModel.viewAllModels[indexPath.item].structureuuid == ""){
        viewController.contentParentUuid = self.contentListModel.viewAllModels[indexPath.item].rootParentUuid ?? ""
      }else{
        viewController.contentParentUuid = self.contentListModel.viewAllModels[indexPath.item].contentParentUuid ?? ""
      }
      viewController.rootParentUuid = self.contentListModel.viewAllModels[indexPath.item].rootParentUuid ?? ""
      viewController.path = self.contentListModel.viewAllModels[indexPath.item].path ?? ""
        if let banner = self.contentListModel.viewAllModels[indexPath.item].bannerUrl, banner != "" {
            viewController.poster =  banner
        } else {
            viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
        }
      viewController.mainParentUuid = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    } else if (contentTypeId == 1 && allowedLabel == 3 ) && isPlayList == 0 {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
      viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
      viewController.contentName = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
      viewController.structureUuid = self.contentListModel.viewAllModels[indexPath.item].structureuuid ?? ""
      viewController.contentParentUuid = self.contentListModel.viewAllModels[indexPath.item].contentParentUuid ?? ""
      viewController.rootParentUuid = self.contentListModel.viewAllModels[indexPath.item].rootParentUuid ?? ""
      viewController.path = self.contentListModel.viewAllModels[indexPath.item].path ?? ""
      viewController.recentlyWatchedContent = self.recentlyWatchedSection
      
        if let banner = self.contentListModel.viewAllModels[indexPath.item].bannerUrl, banner != "" {
            viewController.poster =  banner
        } else {
            viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
        }
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    } else if (contentTypeId == 2 && allowedLabel == 0) && isPlayList == 0 && !recentlyWatchedSection{
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_AOD_VC) as! RaidenSinglepartAudioViewController
      viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].movie_id ?? ""
      viewController.name = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
      viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
      viewController.recentlyWatchedContent = self.recentlyWatchedSection
      
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
    else if (contentTypeId == 2 && allowedLabel == 0) && isPlayList == 0 && recentlyWatchedSection{
      // Do not play audio if chromecast already connected
      if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        return
      }
      
      if self.appD.airplayConnected == true {
        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        return
      }
      
      //Play Child Content Here
      self.contentListModel.playEndLevelChild(content: self.contentListModel.viewAllModels[indexPath.item])
    }
    else if (contentTypeId == 2 && allowedLabel == 2 ) && isPlayList == 0 {
      if (contentParentUuid == contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid){
          // Do not play audio if chromecast already connected
          if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
          if self.appD.airplayConnected == true {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
          //Play Child Content Here
          self.contentListModel.playEndLevelChild(content: self.contentListModel.viewAllModels[indexPath.item])
      } else {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
        viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
        viewController.contentName = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
        viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
        viewController.structureUuid = self.contentListModel.viewAllModels[indexPath.item].structureuuid ?? ""
        viewController.contentParentUuid = self.contentListModel.viewAllModels[indexPath.item].contentParentUuid ?? ""
        viewController.rootParentUuid = self.contentListModel.viewAllModels[indexPath.item].rootParentUuid ?? ""
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
      }
    } else if (contentTypeId == 2 &&  allowedLabel == 3) && isPlayList == 0{
      if (contentParentUuid != contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid){
          // Do not play audio if chromecast already connected
          if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
          if self.appD.airplayConnected == true {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
          //Play Child Content Here
          self.contentListModel.playEndLevelChild(content: self.contentListModel.viewAllModels[indexPath.item])
      } else {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
        viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
        viewController.contentName = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
        viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
        viewController.structureUuid = self.contentListModel.viewAllModels[indexPath.item].structureuuid ?? ""
        viewController.contentParentUuid = self.contentListModel.viewAllModels[indexPath.item].contentParentUuid ?? ""
        viewController.rootParentUuid = self.contentListModel.viewAllModels[indexPath.item].rootParentUuid ?? ""
        self.navigationController?.pushViewController(viewController, animated: true)
      }
    }
      else if (contentTypeId == 6 && allowedLabel == 0 && isPlayList == 0){
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(
        withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_DOC_VC) as! RaidenSinglePartDocumentViewController
          viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
          viewController.name = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
          viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
      viewController.hidesBottomBarWhenPushed = true
      
          if let contentCreatedBy = self.contentListModel.viewAllModels[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
          viewController.contentCreatedBy = contentCreatedBy
      }
          if let userType = self.contentListModel.viewAllModels[indexPath.item].userType, userType != "" {
          viewController.userType = userType
      }
      
          viewController.hidesBottomBarWhenPushed = true
          self.navigationController?.pushViewController(viewController, animated: true)

      }
      else if (contentTypeId == 6 && allowedLabel == 2 && isPlayList == 0) || (contentTypeId == 6 && allowedLabel == 3 && isPlayList == 0){
          let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(
            withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_DOC_VC) as! RaidenMultiPartDocumentViewController
          viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
          viewController.contentName = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
          viewController.structureUuid = self.contentListModel.viewAllModels[indexPath.item].structureuuid ?? ""
          if allowedLabel == 2, (self.contentListModel.viewAllModels[indexPath.item].contentParentUuid ?? "" == ""){
              viewController.contentParentUuid = self.contentListModel.viewAllModels[indexPath.item].rootParentUuid ?? ""
          } else {
              viewController.contentParentUuid = self.contentListModel.viewAllModels[indexPath.item].contentParentUuid ?? ""
          }
          viewController.rootParentUuid = self.contentListModel.viewAllModels[indexPath.item].rootParentUuid ?? ""
          viewController.path = self.contentListModel.viewAllModels[indexPath.item].path ?? ""
          viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
          
          if allowedLabel == 2 {
              viewController.mainParentUuid = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
          }
          viewController.hidesBottomBarWhenPushed = true
          
          if let contentCreatedBy = self.contentListModel.viewAllModels[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
              viewController.contentCreatedBy = contentCreatedBy
          }
          if let userType = self.contentListModel.viewAllModels[indexPath.item].userType, userType != "" {
              viewController.userType = userType
          }
          
          viewController.hidesBottomBarWhenPushed = true
          self.navigationController?.pushViewController(viewController, animated: true)

      }
      //MARK: - Go To Document PlayList
      else if (contentTypeId == 6 && isPlayList == 1) {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_DOCUMENT_PLAYLIST_VC) as! RaidenDocumentPlaylistViewController
      viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
      viewController.contentName = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
      viewController.contentDesc = self.contentListModel.viewAllModels[indexPath.item].description ?? ""
      viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
     }
      else if (contentTypeId == 2 && isPlayList == 1){
      //MARK: - Go To Audio PlayList
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_AUDIOPLAYLIST_VC) as! RaidenAudioPlaylistViewController
      viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
      viewController.contentName = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
      viewController.contentDesc = self.contentListModel.viewAllModels[indexPath.item].description ?? ""
      viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)

    } else if (contentTypeId == 1 && isPlayList == 1){
      //MARK: - Video Play List
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_VIDEOPLAYLIST_VC) as! RaidenVideoPlaylistViewController
      viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
      viewController.contentName = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
      viewController.contentDesc = self.contentListModel.viewAllModels[indexPath.item].description ?? ""
      viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
    else if (contentTypeId == 7) {
      //MARK: - Channel Content List
      let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsRaidenViewController, from: .EPG) as! EPGDetailsRaidenViewController
      viewController.permalink = self.contentListModel.viewAllModels[indexPath.item].permalink ?? ""
      viewController.contentName = self.contentListModel.viewAllModels[indexPath.item].name ?? ""
   //   viewController.contentDesc = self.contentListModel.viewAllModels[indexPath.item].description ?? ""
      viewController.poster = self.contentListModel.viewAllModels[indexPath.item].poster_url ?? ""
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
  }
}

extension RaidenViewAllViewController : NoInternetConnectionViewDelegate {
  func refreshCurrentViewController(sender: UIButton) {
    if Reachability.isConnectedToNetwork() == true {
          if self.noInternetView != nil {
              self.noInternetView.isHidden = true
          }
          self.shimmer = RaidenViewAllShimmer(frame: self.view.bounds)
          self.view.addSubview(shimmer)
          self.viewAllCollectionView.isScrollEnabled = true
          self.viewAllCollectionView.isUserInteractionEnabled = true
          self.contentListModel.viewAllModels.removeAll()
          self.willStopLoading = false
          self.offsetNumber = 1
          if self.call == "1" {
              if self.selectedIndex == 0 {
                self.contentListModel.viewAllModels.removeAll()
                self.contentListModel.getFeatureContents()
              } else {
                self.contentListModel.viewAllModels.removeAll()
                self.contentListModel.getContentListByCategory(categoryUuid: self.permalink ?? "")
              }
          } else if self.call == "2" {
              self.contentListModel.viewAllModels.removeAll()
              self.contentListModel.getRelatedContentViewAllData(contentUuid: self.permalink ?? "")
          }
      }
  }

  func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
    self.isInternetAvailable = isInternetAvailable
  }
}

extension  RaidenViewAllViewController : PhoenixAudioPlayerDelegate {
    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
            guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
        }
    }

    func isAudioPlaying(status: Bool) {

    }

    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {

    }
}
