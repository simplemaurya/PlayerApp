//
//  PhoenixSearchViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 07/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixSearchViewController: UIViewController {
    
    //MARK: - IBOutlets and Variables
    
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var searchCategoryCollectionView: UICollectionView!
    @IBOutlet weak var searchResultCollectionView: UICollectionView!
    @IBOutlet weak var searchResultCountLabel: UILabel!
    @IBOutlet weak var searchResultStackView: UIStackView!
    @IBOutlet weak var showingTextLabel: UILabel!
    @IBOutlet weak var noResultsLabel: UILabel!
    @IBOutlet weak var noResultsLabelConstraint: NSLayoutConstraint!

    //Variables
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var sortedBy:Int = 0
    var movieID: String!
    var movieName: String = ""
    var posterImage:String = ""
    var movieGenre:String!
    var permaLink:String!
    var desc:String!
    var content_types_id:String!
    var displayName:String!
    var videoURL:String!
    var is_Episode:Bool!
    var isSorting:Bool = false
    var country:String!
    var taskID:Int!
    var connection:NSURLConnection!
    var length:Int!
    var startTime:Date!
    var internetSpeed:Double!
    var ip:String!
    var selectedTabIndex = 0;
    var index:Int = 0
    var embedUrl:String!
    var limit:String! = "10"
    var story:String!
    var is_episode:String!
    var muvi_uniq_id:String!
    var contentUuid:String! //Previously movie_stream_uniq_id
    var is_advance:Int!
    var is_ppv:Int!
    var thirdparty_url:String!
    var objectC = Controller()
    var willSearchStop = false
    var searchTimer: Timer!
    
    var isInternetAvailable: Bool = false
    var titles:[SearchModelData] = [SearchModelData]()
    var SearchString:String!
    var isSearchOn:Bool! = false
    var offsetNumber:Int! = 1
    var itemCount:Int!
    
    /// It is used for no internet connection
    var noInternetView : PhoenixNoInternetView!
    var button2: UIBarButtonItem!
    var video_duration:String!
    var release_date:String!
    var alertUtility = AlertUtility()
    var activityIndicator:NVActivityIndicatorView!
    
    //SEARCH VIEW MODEL
    let SearchModel = SearchViewModel()
    var titleName :  String = ""
    var showNavBar : Bool = false
  
    var selectedCategoryIndex:Int = 0
    //MARK: - LifeCycle Methods
    private var searchLayoutWidth: CGFloat = 0

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let availableWidth = searchResultCollectionView.bounds.width
            - searchResultCollectionView.adjustedContentInset.left
            - searchResultCollectionView.adjustedContentInset.right
        if searchLayoutWidth != availableWidth {
            searchLayoutWidth = availableWidth
            searchResultCollectionView.collectionViewLayout.invalidateLayout()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
    }
  override var preferredStatusBarStyle: UIStatusBarStyle {
    return statusBarStyle
  }

  func changeStatusBarStyle(){
    switch appd.themeType {
      case 0: statusBarStyle = .lightContent
      case 1: statusBarStyle = .default
      default: break
    }
    setNeedsStatusBarAppearanceUpdate()
}
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.view.layoutIfNeeded()
        self.searchBar.becomeFirstResponder()
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        UIApplication.shared.keyWindow?.backgroundColor = UIColor.appbackgroundColor()
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if showNavBar == false {
            self.navigationController?.setNavigationBarHidden(true, animated: true)
        }
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        if (self.appd.fromPaymentPage){
            self.appd.fromPaymentPage = false
            return
        }
        else if (self.appd.loginPlay) {
            self.SearchModel.checkPPVSubscriptionForEndChild(contentUuid: self.SearchModel.muvi_uniq_id ?? "")
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(refreshSearchData(_:)), name: Notification.Name("loginFirstTime"), object: nil)
        NotificationCenter.default.addObserver(self,
                                                 selector: #selector(handleAudioMiniCloseNotification(_:)),
                                                 name: Notification.Name("audioMiniClose"),
                                                 object: nil)
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
        
        //UPDATE LANGAUGE
        self.showingTextLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SHOWING_)
        self.searchBarDesign()
        self.searchResultCollectionView.reloadData()
        self.adjustFloatyPositionVC()
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "ThanthiOne" || targetName == "Starrrt App" {
            self.hideFloatyButton()
        } else {
            if UserDefaults.standard.value(forKey: "mini_status") == nil {
                self.hideFloatyButton()
            } else if UserDefaults.standard.value(forKey: "mini_status") != nil {
                if UserDefaults.standard.value(forKey: "mini_status") as! String != "1" {
                    self.hideFloatyButton()
                }
            } else {
                self.showFloatyButton()
            }
        }
    }
    
    //MARK: - Initialsetup For the View
    private func initialSetup(){
        self.searchResultStackView.isHidden = true
        self.noResultsLabel.isHidden = true
        self.noResultsLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.noSearchContent)
        self.noResultsLabel.textColor = UIColor.textColor()
        self.noResultsLabel.backgroundColor = UIColor.clear
        self.noResultsLabel.font = UIFont.lblNormal().withSize(17)

        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        self.setBackgroundColor()
        self.searchBarDesign()
        self.changeStatusBarStyle()
        self.setupFloatyButton(action: #selector(floatyButtonTapped))
        
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
        let appWindow =  UIApplication.shared.keyWindow!
          self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
          appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.searchCategoryCollectionView?.isHidden = UserDefaultsManager.shared.isShortsEnabled ? false : true
      
        //Setup The Search Result Text Label and Collectionview
        self.searchResultCollectionView.register(UINib(nibName: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL)
        self.searchResultCollectionView.delegate = self
        self.searchResultCollectionView.dataSource = self
        self.searchBar.delegate = self
        self.searchResultCollectionView.backgroundColor = UIColor.clear
        self.showingTextLabel.textColor = UIColor.textColor()
        self.showingTextLabel.font = UIFont.lblNormal().withSize(14)
        self.showingTextLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SHOWING_)
        self.searchResultCountLabel.textColor = UIColor.buttonColor()
        self.searchResultCountLabel.font = UIFont.lblNormal().withSize(14)
        self.setupCallBack()
        self.titles = SearchModel.titles
        self.tabBarController?.delegate = self
        if showNavBar {
            self.configureNavBar()
            self.navigationController?.setNavigationBarHidden(false, animated: true)
        }
    }
    //MARK: - Setup Phoenix Search Bar Design
    func searchBarDesign(){
        self.searchBar.searchBarStyle = .minimal
        
        //Search Text Field
        var searchTextField: UITextField?
        if #available(iOS 13.0, *) {
                searchTextField = searchBar.searchTextField
        } else {
            if let searchField = searchBar.value(forKey: "searchField") as? UITextField {
                searchTextField = searchField
            }
        }
        searchTextField?.backgroundColor = UIColor.placeHolderColor()
        searchTextField?.textColor = UIColor.textColor()
        searchTextField?.tintColor = UIColor.textColor()
        // UISearchBar manages its text field's frame as the available width changes.
        //Set The Placeholder for the Search Bar
        
        searchTextField?.attributedPlaceholder = NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.TEXT_SEARCH_PLACEHOLDER), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)])
        
        //Set The Icon For the UISearchBar
        //Left Search Icon
        let leftImageView = UIImageView()
        leftImageView.image = UIImage(named: "Icon_search")?.withRenderingMode(.alwaysTemplate)
        leftImageView.translatesAutoresizingMaskIntoConstraints = false
        leftImageView.widthAnchor.constraint(equalToConstant: 20.0).isActive = true
        leftImageView.heightAnchor.constraint(equalToConstant: 20.0).isActive = true
        leftImageView.tintColor = UIColor.textColor()
        searchTextField?.leftView = leftImageView
        
        
        //Right Clear Icon
        if let clearButton = searchTextField?.value(forKey: "_clearButton")as? UIButton {
            let clearIcon = UIImage(named: "Icon_clear")
            clearButton.setImage( clearIcon, for: .normal)
            clearButton.addTarget(self, action: #selector(self.hideKeyboard), for: .primaryActionTriggered)
        }
//        self.searchResultStackView.isHidden = true
        self.noResultsLabel.isHidden = true
    }
    @objc func hideKeyboard(){
         self.view.endEditing(true)
     }
    
//    MARK: Customised NavigationBar
    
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
    }
    
    //MARK: - Back Action
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    
    //MARK: - CALL BACKS FOR THE SEARCH VIEW MODEL
    func setupCallBack(){
        SearchModel.makeToastForSearch = { message, success in
            if success {
                UIApplication.shared.keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        SearchModel.reloadCollectionView = { success in
            self.searchResultCollectionView?.reloadData()
            self.searchResultCollectionView?.layoutIfNeeded()
            self.searchCategoryCollectionView?.reloadData()
            self.searchCategoryCollectionView?.layoutIfNeeded()
        }
        SearchModel.finishInfiniteScroll = { success in
            self.searchResultCollectionView.finishInfiniteScroll()
        }
        SearchModel.collectionViewShowAction = { success in
            self.searchResultStackView.isHidden = false
            self.searchResultCollectionView.isHidden = false
            
        }
        SearchModel.collectionViewHideAction = { success in
            self.searchResultCollectionView.isHidden = true
        }
        SearchModel.showSearchResult = { success in
            if success {
                self.titles.removeAll()
                self.searchResultStackView.isHidden = true
                self.noResultsLabel.isHidden = false
                self.searchResultCountLabel.text = "\(self.titles.count) \(LanguageTranslation.shared.getLangString(key: LanguageKey.RESULTS))"
                self.searchCategoryCollectionView.reloadData()
                self.searchResultCollectionView.reloadData()
            } else {
                self.searchResultStackView.isHidden = true
            }
        }
        SearchModel.showActivityIndicator = { success in
            if success {
                ProgressIndicator.shared.show(blocksInteraction: false)
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        SearchModel.noInternet = { success in
          if success {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.searchResultCollectionView.isUserInteractionEnabled = false
            self.searchResultCollectionView.isScrollEnabled = false
            ProgressIndicator.shared.hide()
          }
        }
        SearchModel.setSearchData = { data in
            self.titles.append(contentsOf: data)
            self.searchResultCountLabel.text = "\(self.SearchModel.searchTotalCount) \(LanguageTranslation.shared.getLangString(key: LanguageKey.RESULTS))"
            self.searchResultStackView.isHidden = false
            self.noResultsLabel.isHidden = true
        }
        SearchModel.goToLoginPage = { success in
            if success {
               //TODO: - Go To Phoenix Login Page
                self.gotoLoginPage()
            }
        }
        SearchModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
            if success {
                if self.appd.expandViewShowing{
                    return
                }
                //Push Notification
                self.appd.homeAodData = audiodata ?? nil
                
                let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
                self.appd.isComingFromOffline = false
                self.appd.isAudioAddonPlaying = false
                self.appd.isAudioChannelPlaying = false
                viewcontroller.posterUrl = self.SearchModel.endChildPoster
                viewcontroller.name = self.SearchModel.endChildName
                viewcontroller.rootParentUuid = audiodata?.rootParentUuid ?? ""
                viewcontroller.maturityRatingMinAge = audiodatamodel?.maturityRating ?? 0
                
                //Custom data for media log
                viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                viewcontroller.customData.contentName = audiodata?.contentName ?? ""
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
                self.appd.isAudioPostRollPlaying = false
                
                //MARK: Repeat & shuffle
                Audio.shared.nextShuffleSet.removeAll()
                Audio.shared.shuffleLoop.removeAll()
         
                self.appd.mediaCustomData = viewcontroller.customData
                
                let def = UserDefaults.standard
                def.setValue("Yes", forKey: "showMini")
                def.synchronize()
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                    return
                }
                
                //MARK: Audio ad
                tabBarController.audioStickyPlayer.isHidden = true
                viewcontroller.phoenixAudioPlayerDelegate = self
                
                viewcontroller.tabBarControllerRef = tabBarController
                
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
                self.adjustFloatyPositionVC()
            }
        }
        
        SearchModel.makeToast = { message in
            self.view.makeToast(message: message,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
        }
        
        SearchModel.sendToPaymentViewController = { output in
            //MARK: - Send to Phoenix Payment VC
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
            let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
            paymentVc.page = output
            paymentVc.isMultipartContent = false
            
            if self.SearchModel.contentLevel == 2 {
                self.appd.selectedContentUUID = self.SearchModel.rootParentUuid
                paymentVc.multiPartContentUUIDs.append(self.SearchModel.rootParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.SearchModel.contentParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.SearchModel.selectedContentUuid)
                paymentVc.isMultipartContent = true
            }
            else if self.SearchModel.contentLevel == 1 {
                self.appd.selectedContentUUID = self.SearchModel.rootParentUuid
                paymentVc.multiPartContentUUIDs.append(self.SearchModel.rootParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.SearchModel.selectedContentUuid)
                paymentVc.isMultipartContent = true
            }
          paymentVc.hidesBottomBarWhenPushed = true
          self.navigationController?.pushViewController(paymentVc, animated: true)
        }
        
        SearchModel.showDefaultAlert = { message in
            self.alertUtility.showAlertDefault(vc: self, message: message)
        }
        
        SearchModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    
    
    //MARK: - Start The Search operation
    @objc func startSearch(){
        ProgressIndicator.shared.hide()
        //Start Search
        if (self.searchBar.text?.isEmpty)!{
            self.searchResultCollectionView.reloadData()
            self.searchResultStackView.isHidden = true
            self.noResultsLabel.isHidden = true
            self.searchResultCountLabel.text = "\(self.SearchModel.searchTotalCount) \(LanguageTranslation.shared.getLangString(key: LanguageKey.RESULTS))"
            self.titles.removeAll(keepingCapacity: false)
            return
        }
        if(!searchBar.text!.isEmpty && searchBar.text != "") {
          if Reachability.isConnectedToNetwork() == true {
                isSearchOn = true
                offsetNumber = 1
                SearchModel.searchCurrentPage = 1
                self.searchResultCollectionView.addInfiniteScroll { [weak self] (collView) -> Void in
                    guard let searchBarText = self?.searchBar.text else {
                        return
                    }
                  if self?.selectedCategoryIndex == 0{
                    self?.SearchModel.getSearchData(searchBarText,searchType: 4)
                  }else if self?.selectedCategoryIndex == 1{
                    self?.SearchModel.getSearchData(searchBarText,ugcContentType: 2)
                  }
                }
                self.searchResultCollectionView.beginInfiniteScroll(false)
          } else {
            if self.noInternetView != nil {
              self.noInternetView.isHidden = false
            }
            self.searchResultCollectionView.isHidden = true
          }
        } else {
            self.searchResultCollectionView.isHidden = true
        }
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
        self.appd.isAudioPlaying = false
        self.appd.currentAudioPlayingId = ""
        
        if self.appd.pictureInPictureController != nil {
            if self.appd.pictureInPictureController.isPictureInPictureActive {
                self.appd.stopPIP = true
                self.appd.pipFromBackground = false
                self.appd.pictureInPictureController.stopPictureInPicture()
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
    
    @objc func refreshSearchData(_ notification : Notification) {
        if let data = notification.userInfo as? [String: Bool]{
            let check = data["data"] ?? false
                if check{
                    var searchTextField: UITextField?
                    if #available(iOS 13.0, *) {
                            searchTextField = searchBar.searchTextField
                    } else {
                        if let searchField = searchBar.value(forKey: "searchField") as? UITextField {
                            searchTextField = searchField
                        }
                    }
                    searchTextField?.text = ""
                    self.searchResultStackView.isHidden = true
                    self.noResultsLabel.isHidden = true
                    self.titles.removeAll()
                    guard self.searchResultCollectionView != nil else {
                        return
                    }
                    self.searchResultCollectionView.reloadData()
                }
        }
    }
    
}

extension PhoenixSearchViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
      if Reachability.isConnectedToNetwork() == true {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = true
        }
        self.searchResultCollectionView.isScrollEnabled = true
        self.searchResultCollectionView.isUserInteractionEnabled = true
        ProgressIndicator.shared.hide()
        self.startSearch()
      }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
      if collectionView == self.searchResultCollectionView{
        return self.titles.count
      }else{
        return SearchModel.categoryNameArray.count
      }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
      if collectionView == self.searchResultCollectionView{
        guard let searchCell = searchResultCollectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL, for: indexPath) as? PhoenixSearchResultCollectionViewCell else {
          return UICollectionViewCell()
        }
        
        searchCell.backgroundColor = UIColor.clear
        searchCell.clipsToBounds = true
        
        guard self.titles.count > 0 else {
          return searchCell
        }
        
        searchCell.SearchModel = self.titles[indexPath.row]
        
        let allowedLabel = getContentLevel(structureUuid: self.titles[indexPath.item].structureUuid)
        
        //Only Showing Play icon for End Level Child.
        if (allowedLabel == 3 && self.titles[indexPath.item].contentAssetType == 2) {
          if (self.titles[indexPath.item].contentParentUuid != self.titles[indexPath.item].rootParentUuid) && (self.titles[indexPath.item].contentUuid != self.titles[indexPath.item].contentParentUuid && self.titles[indexPath.item].contentUuid != self.titles[indexPath.item].rootParentUuid) {
            searchCell.playIcon.isHidden = false
          } else {
            searchCell.playIcon.isHidden = true
          }
        }
        else if (allowedLabel == 2 && self.titles[indexPath.item].contentAssetType == 2) {
          if (self.titles[indexPath.item].contentParentUuid == self.titles[indexPath.item].rootParentUuid) && (self.titles[indexPath.item].contentUuid != self.titles[indexPath.item].contentParentUuid && self.titles[indexPath.item].contentUuid != self.titles[indexPath.item].rootParentUuid) {
            searchCell.playIcon.isHidden = false
          } else {
            searchCell.playIcon.isHidden = true
          }
        } else {
          searchCell.playIcon.isHidden = true
        }
        
        return searchCell
      }
      else{
        return configSearchCategoryCell(collectionView, cellForItemAt: indexPath)
      }
      
    }
  
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
      if collectionView == self.searchResultCollectionView{
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3
        let insets = (collectionViewLayout as? UICollectionViewFlowLayout)?.sectionInset ?? .zero
        let spacing = self.collectionView(collectionView, layout: collectionViewLayout, minimumInteritemSpacingForSectionAt: indexPath.section)
        let availableWidth = collectionView.bounds.width
            - collectionView.adjustedContentInset.left - collectionView.adjustedContentInset.right
            - insets.left - insets.right - spacing * (numberOfItemInRow - 1)
        let scale = max(1, collectionView.traitCollection.displayScale)
        // Leave one pixel per row so fractional widths cannot wrap the last column.
        let cellWidth = max(1, floor((availableWidth - 1 / scale) / numberOfItemInRow * scale) / scale)
        if self.selectedCategoryIndex == 1{
          return CGSize(width: cellWidth , height: cellWidth * 1.76)
        }else{
          return CGSize(width: cellWidth , height: cellWidth * 1.9823) //1.900
        }
      }
        else{
          let itemSize = (SearchModel.categoryNameArray[indexPath.row]).size(withAttributes: [
            NSAttributedString.Key.font : UIFont.normalText()
          ])
          return CGSize(width: (itemSize.width) + 50, height: 35)
        }
    }
  
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
      if collectionView == self.searchResultCollectionView{
        return 20
      }else{
        return 0
      }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
      if collectionView == self.searchResultCollectionView{
        return 20
      }else{
        return 0
      }
    }
    
    func configSearchCategoryCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> PhoenixSearchCategoryViewCell{
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_SEARCH_CATEGORY_VIEW_CELL, for: indexPath) as! PhoenixSearchCategoryViewCell
        cell.searchCategoryName.layer.cornerRadius = 16
        cell.searchCategoryName.layer.masksToBounds = true
        cell.searchCategoryName.baselineAdjustment = .alignCenters
        if selectedCategoryIndex == indexPath.row{
              cell.searchCategoryName.setLabelDefaultProperty(text: SearchModel.categoryNameArray[indexPath.row],font: UIFont.normalText(),textAlignment: .center,backgroundColor: UIColor.buttonColor())
          }else{
             cell.searchCategoryName.setLabelDefaultProperty(text: SearchModel.categoryNameArray[indexPath.row],font: UIFont.normalText(),textAlignment: .center,backgroundColor:UIColor.placeHolderColor())
          }
        return cell
    }
  
   
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        self.view.endEditing(true)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        //TODO: - Need to Move the Content Details Page
        print("Index No: \(indexPath.item)")
      if collectionView == self.searchResultCollectionView{
        guard self.titles.count > 0 else {
          return
        }
        
        let selectedContent = self.titles[indexPath.item]
        
        var navigationData = Navigation.Model(content: selectedContent)
        navigationData.allowedLevel = getContentLevel(structureUuid: selectedContent.structureUuid)
        
        if (selectedContent.contentAssetType == 1 && selectedContent.ugcType == 2 ) {
          guard let searchBarText = self.searchBar.text else{
            return
          }
            let shortsInputModel = ShortsInputModel(context: selectedContent)
            shortsInputModel.searchQuery = searchBarText.trimmingCharacters(in: .whitespacesAndNewlines)
            shortsInputModel.screen = .SEARCH
            ShortsPlayerManager.shared.validatePlayerNavigation(self, input: shortsInputModel, sectionUuid: "")
            return
        }
        
        self.checkAndNavigate(with: navigationData, for: indexPath.item)
      }else{
        guard indexPath.row != selectedCategoryIndex, let searchBarText = self.searchBar.text, searchBarText != "" else {
          selectedCategoryIndex = indexPath.row
          self.searchCategoryCollectionView?.reloadData()
          return
        }
        selectedCategoryIndex = indexPath.row
        self.SearchModel.searchTotalCount = 0
        self.SearchModel.searchCurrentPage = 1
        self.titles.removeAll()
        if indexPath.row == 0{
          self.SearchModel.getSearchData(searchBarText,searchType: 4)
        }else if indexPath.row == 1{
          self.SearchModel.getSearchData(searchBarText,ugcContentType: 2)
        }
      }
    }
    
}

//MARK: - Delegate Methods for UISearch Bar
extension PhoenixSearchViewController : UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            ProgressIndicator.shared.show(blocksInteraction: false)
        }
        
        if (self.searchTimer != nil) {
            self.searchTimer.invalidate()
            self.searchTimer = nil;
        }
        self.titles.removeAll()
        //Reschedule the search: in 1.0 second, call the searchForKeyword: method on the new textfield content
        self.searchTimer = Timer.scheduledTimer(timeInterval: 1.2, target: self, selector: #selector(self.startSearch), userInfo: nil, repeats: false)
    }
}

//MARK: - Search Editing Events
extension PhoenixSearchViewController {
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        self.view.endEditing(true)
    }
    
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        self.noResultsLabelConstraint.constant = -120
    }
    
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        self.noResultsLabelConstraint.constant = 0
    }
}

extension PhoenixSearchViewController: UITabBarControllerDelegate{
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        
    }
}

extension PhoenixSearchViewController { // Navigation Extension
    
    
    func checkAndNavigate(with navigationData: Navigation.Model?, for index: Int) {
        
        if let isPlaylist = navigationData?.isPlaylist, isPlaylist == 1 {
            
            self.checkForPlaylistContents(with: navigationData)
            
        } else if navigationData?.contentTypeId == 1 || navigationData?.contentTypeId == 4 || navigationData?.contentTypeId == 8{
            
            self.checkForVideoContents(with: navigationData)
            
        } else if navigationData?.contentTypeId == 2 {
            
            self.checkForAudioContents(with: navigationData, for: index)
        }else if navigationData?.contentTypeId == 6 {
            
            self.checkForDocumentContents(with: navigationData)
        }else if navigationData?.contentTypeId == 7 {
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
                viewController.fromsearchvc = true
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        }
        
    }
    
    func checkForAudioContents(with navigationData: Navigation.Model?, for index: Int) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Video
            
            if let viewController = Navigation.shared.singlePartAudioDetailsVC(for: navigationData) as PhoenixAudioDetailsPageViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        } else if navigationData?.contentUuid != navigationData?.contentParentUuid,
                    navigationData?.contentUuid != navigationData?.rootParentUuid,
                  Navigation.shared.isEndLevelChildToPlay(isParentRoot: navigationData?.contentParentUuid == navigationData?.rootParentUuid,
                                                          with: navigationData?.allowedLevel ?? 0){ // For End Level Audio Contents
            
            //MARK: Do not play audio if chromecast already connected
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            if self.appd.airplayConnected == true {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            self.view.addSubview(ProgressIndicator.shared.activityIndicator)
            SearchModel.playEndLevelChild(content: self.titles[index])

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
                viewController.fromSearchVC = true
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

extension PhoenixSearchViewController {
    @objc private func floatyButtonTapped() {
        
        guard (UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil) else {
            self.appd.fromMiniTabbar = true
            self.gotoLoginPage()
            return
        }
        
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.VC.deviceVideoListing) as! DeviceVideoListingViewController
        destination.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(destination, animated: true)
    }
}

extension PhoenixSearchViewController : PhoenixAudioPlayerDelegate {
    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
            DispatchQueue.main.async {
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                    return
                }
                tabBarController.audioStickyPlayer.isHidden = true
                self.adjustFloatyPositionVC()
            }
        }
    }
    
    func isAudioPlaying(status: Bool) {
        
    }
    
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
        
    }
    
    @objc private func handleAudioMiniCloseNotification(_ notification: Notification) {
        if let userInfo = notification.userInfo,
           let data = userInfo["data"] as? Bool {
            if data {
                self.adjustFloatyPositionVC()
            }
        }
    }
}
