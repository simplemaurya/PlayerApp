//
//  ContentListingViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 31/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//
import Foundation
import UIKit
import Muvi6APISDK

class PhoenixContentListingViewController: UIViewController,customLayoutDelegate {
    //MARK: - IBOutlets and Variables
    
    @IBOutlet weak var contentListingCollectionView: UICollectionView!
    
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
    var shimmer: ViewallShimmer!
    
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
    var isMiniFeature:Int?
  
    var recentlyWatchedSection = false
    
    //MARK: - LifeCycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        self.configureNavBar()
        self.setBackgroundColor()
        self.changeStatusBarStyle()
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
  
    override func viewWillAppear(_ animated: Bool) {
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
        
        //MuviDownloadManager.shared.delegate = self
        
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
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
          tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
      }
    
    //MARK: - Initial Setup For the View
    private func initialSetup(){
        self.contentListModel.permalink = self.permalink
        self.contentListModel.isMiniFeature = self.isMiniFeature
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
        
        
       // self.view.addSubview(activityIndicator)
        self.shimmer = ViewallShimmer(frame: self.view.bounds,fromShorts:self.isMiniFeature == 1 ? true : false)
        self.view.addSubview(shimmer)
          
        self.contentListingCollectionView.delegate = self
        self.contentListingCollectionView.dataSource = self
        
        //Content Listing Collection View Cell
        self.contentListingCollectionView.register(UINib(nibName: Storyboard.PHOENIX_CONTENTLISTING_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_CONTENTLISTING_COLLECTIONVIEW_CELL)
        self.contentListingCollectionView.backgroundColor = UIColor.clear
    
        //MARK: - Call For the View All
        // 1 - Coming from Feature Section
        if self.call == "1"  {
            if self.selectedIndex == 0 {
                self.contentListModel.viewAllModels.removeAll()
                let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
                indicatorView.startAnimating()
                self.contentListingCollectionView.infiniteScrollIndicatorView = indicatorView
                self.contentListingCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
                
                self.contentListingCollectionView.infiniteScrollIndicatorMargin = 40
                self.contentListingCollectionView.infiniteScrollTriggerOffset = 500
                
                self.contentListingCollectionView.addInfiniteScroll { [weak self] (colview) in
                    self?.contentListModel.getFeatureContents()
                }
                self.contentListingCollectionView.beginInfiniteScroll(false)
            } else {
                
                //Category Wise View All
                self.contentListModel.viewAllModels.removeAll()
                let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
                indicatorView.startAnimating()
                self.contentListingCollectionView.infiniteScrollIndicatorView = indicatorView
                self.contentListingCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
                self.contentListingCollectionView.infiniteScrollIndicatorMargin = 40
                self.contentListingCollectionView.infiniteScrollTriggerOffset = 500
                self.contentListingCollectionView.addInfiniteScroll { [weak self] (colview) in
                    self?.contentListModel.getContentListByCategory(categoryUuid: self?.permalink ?? "")
                }
                self.contentListingCollectionView.beginInfiniteScroll(false)
            }
        }
        // 2 - Coming From Related Content
        else if self.call == "2" {
            self.contentListModel.viewAllModels.removeAll()
            let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
            indicatorView.startAnimating()
            self.contentListingCollectionView.infiniteScrollIndicatorView = indicatorView
            self.contentListingCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
            
            self.contentListingCollectionView.infiniteScrollIndicatorMargin = 40
            self.contentListingCollectionView.infiniteScrollTriggerOffset = 500
            
            self.contentListingCollectionView.addInfiniteScroll { [weak self] (colview) in
                self?.contentListModel.getRelatedContentViewAllData(contentUuid: self?.permalink ?? "")
            }
            self.contentListingCollectionView.beginInfiniteScroll(false)
        }
        NotificationCenter.default.addObserver(self, selector: #selector(self.contentListModel.refreshList(_:)), name: NSNotification.Name(rawValue: "indexPathRecieved"), object: nil)
    }
    
    
    //MARK: - Setup Call Back For the View Model
    func setupCallBack(){
        //MARK: - Reload Collection View
        contentListModel.reloadCollectionView = { success in
            self.contentListingCollectionView.reloadData()
        }
        
        //MARK: - No Internet
        contentListModel.noInternet = { success in
          if success {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.contentListingCollectionView.isScrollEnabled = false
            self.contentListingCollectionView.isUserInteractionEnabled = false
          }
        }
        
        //MARK: - Alert call Back
        contentListModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        //MARK: - Infinite Scroll
        contentListModel.finishInfiniteScroll = { success in
            self.contentListingCollectionView.finishInfiniteScroll()
        }
        
        //MARK: - Collection View Hide
        contentListModel.collectionViewHideAction = { success in
            self.willStopLoading = true
            self.contentListingCollectionView?.isHidden = true
            self.contentListingCollectionView.backgroundColor = UIColor.white
        }
        
        //MARK: - Collection View Show
        contentListModel.collectionViewShowAction = { success in
            self.contentListingCollectionView.isHidden = false
            self.contentListingCollectionView.backgroundColor = UIColor.clear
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
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                    return
                }
                
                //MARK: Audio ad
                tabBarController.audioStickyPlayer.isHidden = true
                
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
    
    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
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
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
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

//MARK: - Extension for Collection View
extension PhoenixContentListingViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.contentListModel.viewAllModels.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let contentListingCell = contentListingCollectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_CONTENTLISTING_COLLECTIONVIEW_CELL, for: indexPath) as? PhoenixContentListingCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        if self.contentListModel.viewAllModels.count == 0 {
            return contentListingCell
        }
        contentListingCell.fromShorts = self.isMiniFeature == 1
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
          if (self.contentListModel.viewAllModels[indexPath.item].contentParentUuid == self.contentListModel.viewAllModels[indexPath.item].rootParentUuid) && (self.contentListModel.viewAllModels[indexPath.item].permalink != self.contentListModel.viewAllModels[indexPath.item].contentParentUuid && self.contentListModel.viewAllModels[indexPath.item].permalink != self.contentListModel.viewAllModels[indexPath.item].rootParentUuid){
            contentListingCell.playIcon.isHidden = false
          } else {
            contentListingCell.playIcon.isHidden = true
          }
        }
        //For Three Level Child AudioContent
        else if (allowedLabel == 3 && self.contentListModel.viewAllModels[indexPath.item].contentAssetType == 2){
          if (self.contentListModel.viewAllModels[indexPath.item].contentParentUuid != self.contentListModel.viewAllModels[indexPath.item].rootParentUuid) && (self.contentListModel.viewAllModels[indexPath.item].permalink != self.contentListModel.viewAllModels[indexPath.item].contentParentUuid && self.contentListModel.viewAllModels[indexPath.item].permalink != self.contentListModel.viewAllModels[indexPath.item].rootParentUuid){
            contentListingCell.playIcon.isHidden = false
          } else {
            contentListingCell.playIcon.isHidden = true
          }
        }else if self.recentlyWatchedSection{
          contentListingCell.playIcon.isHidden = false
        }
        else {
          contentListingCell.playIcon.isHidden = true
        }
        
        return contentListingCell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//      if self.contentListModel.isMiniFeature == 1{
//        let portraitScreenWidth = UIScreen.main.bounds.width
//        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3
//        let cellWidth : CGFloat = (portraitScreenWidth - CGFloat((40 + (numberOfItemInRow - 1)*12))) / numberOfItemInRow
//        return CGSize(width: cellWidth , height:cellWidth * 1.33)
//      }else{
        return self.contentListModel.viewAllModels[indexPath.item].cellSize
   //   }
        
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if self.contentListModel.isMiniFeature == 1 {
            //MARK: Do not play minis if chromecast already connected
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
          //  self.openMinisPlayer(for: indexPath.item)
            return
        }

        let selectedContent = self.contentListModel.viewAllModels[indexPath.item]

        var navigationData = Navigation.Model(content: selectedContent)
        navigationData.allowedLevel = getContentLevel(structureUuid: selectedContent.structureuuid ?? "")
        navigationData.recentlyWatchedContent = self.recentlyWatchedSection
      
        self.checkAndNavigate(with: navigationData, for: indexPath.item)
    }
    
    func openMinisPlayer(for index: Int) {
        
        if self.contentListModel.viewAllModels[index].videourl == nil || self.contentListModel.viewAllModels[index].videourl == "" {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_URL_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINI_PLAYER_VIEW_CONTROLLER) as! MiniPlayViewController
        destination.minisList = []
        destination.fromHomeVC = true
        destination.movieUniqueId = self.contentListModel.viewAllModels[index].permalink ?? ""
        destination.selectedIndex = index
        destination.noscroll = false
        destination.modalPresentationStyle = .fullScreen
        destination.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(destination, animated: true)
        
    }
    
}

//MARK: -  Extension for Internetcontroller
extension PhoenixContentListingViewController: NoInternetConnectionViewDelegate {
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }

    func refreshCurrentViewController(sender: UIButton) {
      if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
            }
            self.shimmer = ViewallShimmer(frame: self.view.bounds)
            self.view.addSubview(shimmer)
            self.contentListingCollectionView.isScrollEnabled = true
            self.contentListingCollectionView.isUserInteractionEnabled = true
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
}


extension  PhoenixContentListingViewController : PhoenixAudioPlayerDelegate {
    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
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


extension PhoenixContentListingViewController { // Navigation Extension
    
    
    func checkAndNavigate(with navigationData: Navigation.Model?, for index: Int) {
        
        if let isPlaylist = navigationData?.isPlaylist, isPlaylist == 1 {
            
            self.checkForPlaylistContents(with: navigationData)
            
        } else if navigationData?.contentTypeId == 1 || navigationData?.contentTypeId == 4 || navigationData?.contentTypeId == 8{

            self.checkForVideoContents(with: navigationData)
            
        } else if navigationData?.contentTypeId == 2 {
            
            //MARK: Do not play audio if chromecast already connected
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            self.checkForAudioContents(with: navigationData, for: index)
        }else if navigationData?.contentTypeId == 6 {
            
            self.checkForDocumentContents(with: navigationData)
        }
        else if navigationData?.contentTypeId == 7 {
            self.checkForChannelContents(with: navigationData)
        }

    }
    
    func checkForPlaylistContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.contentTypeId == 1 { // For Video Playlist
            
            if let viewController = Navigation.shared.videoPlaylistVC(for: navigationData) as PhoenixVideoPlaylistViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        } else if navigationData?.contentTypeId == 2 { // For Audio Playlist
            
            if let viewController = Navigation.shared.audioPlaylistVC(for: navigationData) as PhoenixAudioPlayListViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
        }else if navigationData?.contentTypeId == 6 { // For Document Playlist
            
            if let viewController = Navigation.shared.documentPlaylistVC(for: navigationData) as PhoenixDocumentPlayListViewContoller? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
        }
        
    }
    
    func checkForVideoContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Video
            
            if let viewController = Navigation.shared.singlePartVideoDetailsVC(for: navigationData) as PhoenixDetailsPageViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        } else if navigationData?.allowedLevel == 2 || navigationData?.allowedLevel == 3 { // For Multi Part Video
            
            if let viewController = Navigation.shared.multiPartVideoDetailsVC(for: navigationData) as PhoenixMultipartDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        }
        
    }
    
    func checkForAudioContents(with navigationData: Navigation.Model?, for index: Int) {
        
      if navigationData?.allowedLevel == 0,!(navigationData?.recentlyWatchedContent ?? true) { // For Single Part Video
            
            if let viewController = Navigation.shared.singlePartAudioDetailsVC(for: navigationData) as PhoenixAudioDetailsPageViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        } else if (navigationData?.contentUuid != navigationData?.contentParentUuid &&
                   navigationData?.contentUuid != navigationData?.rootParentUuid &&
                 Navigation.shared.isEndLevelChildToPlay(isParentRoot: navigationData?.contentParentUuid == navigationData?.rootParentUuid,
                                                         with: navigationData?.allowedLevel ?? 0)) || (navigationData?.recentlyWatchedContent ?? false){ // For End Level Audio Contents
            
            if self.appD.airplayConnected == true {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            self.contentListModel.playEndLevelChild(content: self.contentListModel.viewAllModels[index])

        } else { // For Single Part Audio
            
            if let viewController = Navigation.shared.multiPartAudioDetailsVC(for: navigationData) as PhoenixMultipartAudioDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        }
        
    }
    
    func checkForDocumentContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Document
            
            if let viewController = Navigation.shared.documentDetailsVC(for: navigationData) as PhoenixDocumentDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        } else if navigationData?.allowedLevel == 2 || navigationData?.allowedLevel == 3 { // For Multi Part Video
            
            if let viewController = Navigation.shared.multipartDocumentDetailsVC(for: navigationData) as PhoenixMultipartDocumentDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        }
    }
        
  func checkForChannelContents(with navigationData: Navigation.Model?) {
      if let viewController = Navigation.shared.channelDetailsVC(for: navigationData) as EPGDetailsPageViewController? {
         self.navigationController?.pushViewController(viewController, animated: true)
      }
    }
}
