//
//  PhoenixMyLibraryViewController.swift
//  Vishwam.tv
//
//  Created by Abdul Jaafar on 06/04/26.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixMyLibraryViewController: UIViewController {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var myLibraryCollectionView: UICollectionView!
    @IBOutlet weak var noLibraryContentLabel: UILabel!
    
    //It is used for no internet connection
    var noInternetView : PhoenixNoInternetView!
    
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    //MyLibrary Model
    let myLibraryModel  = MyLibraryViewModel()
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    //Shimmer view
    var shimmer: ViewallShimmer!
    
    //Pagination
    var myLibraryTotalCount = 0
    var hasMoreData = true
    
    //MARK: - Lifecycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.initialSetup()
        self.setUpCallBacks()
        self.changeStatusBarStyle()
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return appD.statusBarStyle
    }
    
    func changeStatusBarStyle(){
        switch appD.themeType {
        case 0: appD.statusBarStyle = .lightContent
        case 1: appD.statusBarStyle = .default
        default: break
        }
        setNeedsStatusBarAppearanceUpdate()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        self.noLibraryContentLabel.isHidden = true
        self.myLibraryModel.showMyLibraryContents()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        //        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        self.updateTabbarStickyPlayerView()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.updateAudioMiniViewForProfile()
        ProgressIndicator.shared.activityIndicator.stopAnimating()
    }
    
    //MARK: - Initial Setup For the View
    private func initialSetup(){
        self.setBackgroundColor()
        self.configureNavbar()
        
        
        self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.shimmer = ViewallShimmer(frame: self.view.bounds)
        self.view.addSubview(shimmer)
        
        self.noLibraryContentLabel.isHidden = true
        self.noLibraryContentLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND)
        self.noLibraryContentLabel.textColor = UIColor.textColor()
        self.noLibraryContentLabel.backgroundColor = UIColor.clear
        self.noLibraryContentLabel.font = UIFont.lblNormal().withSize(17)
        
        //My Library CollectionView
        self.myLibraryCollectionView.delegate = self
        self.myLibraryCollectionView.dataSource = self
        self.myLibraryCollectionView.backgroundColor = .clear
        self.myLibraryCollectionView.register(UINib(nibName: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL)
        //ProgressIndicator.shared.show()
        
        //        self.myLibraryCollectionView.register(LoadingFooterView.self,  forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "LoadingFooter")
        
    }
    
    
    
    //MARK: - Confugure the Navigation Bar
    func configureNavbar(){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.MY_LIBRARY), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    private func setUpCallBacks(){
        self.myLibraryModel.reloadTableView = { success, totalcount in
            if success {
                self.myLibraryTotalCount = totalcount
                self.myLibraryCollectionView.reloadData()
            }
        }
        
        self.myLibraryModel.showActivityIndicator = { success in
            if success {
                self.shimmer.startShimmeringEffect()
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
                self.shimmer.stopShimmeringEffect()
            }
        }
        
        self.myLibraryModel.showNoDataAlert = { success, message in
            if success {
                let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: message, preferredStyle: .alert)
                let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
                    UIAlertAction in
                    self.navigationController?.popViewController(animated: true)
                }
                alertController.addAction(okAction)
                self.present(alertController, animated: true, completion: nil)
            }
        }
        
        self.myLibraryModel.showNoContentMsg = { success in
            if success {
                self.noLibraryContentLabel.isHidden = false
                self.myLibraryModel.myLibraryContents.removeAll()
                ProgressIndicator.shared.activityIndicator.stopAnimating()
                self.myLibraryCollectionView.reloadData()
            } else {
                self.noLibraryContentLabel.isHidden = true
            }
        }
        
        self.myLibraryModel.showNoInternetView = { success in
            if success {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                }
            } else {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = true
                }
            }
        }
        
        self.myLibraryModel.noInternet = { success in
          if success {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.myLibraryCollectionView.isUserInteractionEnabled = false
            self.myLibraryCollectionView.isScrollEnabled = false
            ProgressIndicator.shared.hide()
          }
        }
        self.myLibraryModel.goToLoginPage = { success in
            if success {
               //TODO: - Go To Phoenix Login Page
                self.gotoLoginPage()
            }
        }
        
        self.myLibraryModel.sendToPaymentViewController = { output in
            //MARK: - Send to Phoenix Payment VC
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
            let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
            paymentVc.page = output
            paymentVc.isMultipartContent = false
            
            if self.myLibraryModel.contentLevel == 2 {
                self.appD.selectedContentUUID = self.myLibraryModel.rootParentUuid
                paymentVc.multiPartContentUUIDs.append(self.myLibraryModel.rootParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.myLibraryModel.contentParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.myLibraryModel.selectedContentUuid)
                paymentVc.isMultipartContent = true
            }
            else if self.myLibraryModel.contentLevel == 1 {
                self.appD.selectedContentUUID = self.myLibraryModel.rootParentUuid
                paymentVc.multiPartContentUUIDs.append(self.myLibraryModel.rootParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.myLibraryModel.selectedContentUuid)
                paymentVc.isMultipartContent = true
            }
          paymentVc.hidesBottomBarWhenPushed = true
          self.navigationController?.pushViewController(paymentVc, animated: true)
        }
        
        self.myLibraryModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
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
                viewcontroller.posterUrl = self.myLibraryModel.endChildPoster
                viewcontroller.name = self.myLibraryModel.endChildName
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
                self.appD.isAudioPostRollPlaying = false
                
                //MARK: Repeat & shuffle
                Audio.shared.nextShuffleSet.removeAll()
                Audio.shared.shuffleLoop.removeAll()
         
                self.appD.mediaCustomData = viewcontroller.customData
                
                let def = UserDefaults.standard
                def.setValue("Yes", forKey: "showMini")
                def.synchronize()
                
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else {
                        return
                    }
                    //MARK: Audio ad
                    tabBarController.audioStickyPlayer.isHidden = true
                    viewcontroller.phoenixAudioPlayerDelegate = self
                    
                    viewcontroller.tabBarControllerRef = tabBarController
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
                } else {
                    guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else {
                        return
                    }
                        //MARK: Audio ad
                        tabBarController.audioStickyPlayer.isHidden = true
                        viewcontroller.phoenixAudioPlayerDelegate = self
                        viewcontroller.tabBarControllerRef = tabBarController
                        if tabBarController.audioStickyPlayer.isHidden == true {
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

                self.adjustFloatyPositionVC()
            }
        }
        
        self.myLibraryModel.showToast = { message in
            UIApplication.shared.keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
}

extension PhoenixMyLibraryViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.myLibraryModel.myLibraryContents.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let myLibraryCell = myLibraryCollectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL, for: indexPath) as? PhoenixSearchResultCollectionViewCell else {
            return UICollectionViewCell()
        }
        myLibraryCell.myLibraryCell = self.myLibraryModel.myLibraryContents[indexPath.row]
        let posterUrl = self.myLibraryModel.myLibraryContents[indexPath.row].posters?.mobileApps?[0].fileUrl ?? ""
        if posterUrl == "" {
            myLibraryCell.searchResultContentPoster.image = nil
            myLibraryCell.searchResultContentPoster.backgroundColor = UIColor.gray
            if self.appD.targetName == Target.BritAsiaTV {
                myLibraryCell.searchResultContentPoster.contentMode = .scaleToFill
            } else {
                myLibraryCell.searchResultContentPoster.contentMode = .scaleAspectFill
            }
            myLibraryCell.searchResultContentPoster.layer.cornerRadius = 4.0
            myLibraryCell.layer.masksToBounds = true
        } else {
            myLibraryCell.searchResultContentPoster.kf.setImage(with: URL(string: self.myLibraryModel.myLibraryContents[indexPath.row].posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                myLibraryCell.searchResultContentPoster.backgroundColor = UIColor.gray
                if self.appD.targetName == Target.BritAsiaTV {
                    myLibraryCell.searchResultContentPoster.contentMode = .scaleToFill
                } else {
                    myLibraryCell.searchResultContentPoster.contentMode = .scaleAspectFill
                }
                myLibraryCell.searchResultContentPoster.layer.cornerRadius = 4.0
                myLibraryCell.layer.masksToBounds = true
            })
        }
        myLibraryCell.backgroundColor = UIColor.clear
        myLibraryCell.layer.masksToBounds = true
        myLibraryCell.clipsToBounds = true
        
        return myLibraryCell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        guard MuviTemplate.shared.activeTemplate != .Raiden else {
            let cellSize = CellSize.shared.getLandscapeCellSize()
            return CGSize(width: cellSize.width, height: cellSize.height + 50)
        }
        //        if let posters = self.myLibraryModel.myLibraryContents[0].contentDetails?.posters?.mobileApps?[0].fileUrl {
        //            let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: posters)
        //            let width = cellSize.width
        //            let height = cellSize.height
        //            return CGSize(width: width, height: height + 50);
        //        } else {
        let cellSize = CellSize.shared.getPortrateCellSize()
        let width = cellSize.width
        let height = cellSize.height
        return CGSize(width: width, height: height + 50);
        //        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            let selectedContent = self.myLibraryModel.myLibraryContents[indexPath.item]

            var navigationData = Navigation.Model(content: selectedContent)
            navigationData.allowedLevel = getContentLevel(structureUuid: selectedContent.structureUuid ?? "")
                    
            self.checkAndNavigate(with: navigationData, for: indexPath.item)

        } else {
            self.raidenNavigation(indexPath: indexPath)
        }

    }
    
    //    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
    //        let footer = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "LoadingFooter", for: indexPath) as! LoadingFooterView
    //        return footer
    //    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForFooterInSection section: Int) -> CGSize {
        return hasMoreData ? CGSize(width: collectionView.frame.width, height: 50) : .zero
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        let lastIndex = self.myLibraryModel.myLibraryContents.count - 1
        
        if indexPath.row == lastIndex {
            if #available(iOS 13.0, *) {
                print("$$$ ViewMyLibrary", self.myLibraryModel.myLibraryContents.count, self.myLibraryTotalCount)
                if self.myLibraryTotalCount > self.myLibraryModel.myLibraryContents.count && !self.myLibraryModel.apiIsCalling{
                    self.myLibraryModel.offsetNumber = self.myLibraryModel.offsetNumber + 1
                    self.myLibraryModel.showMyLibraryContents()
                    self.hasMoreData = true
                }
                else {
                    self.hasMoreData = false
                }
            }
        }
    }
}

extension PhoenixMyLibraryViewController : NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
            }
            self.myLibraryModel.showMyLibraryContents()
        } else {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
}

extension PhoenixMyLibraryViewController { // Navigation Extension
    
    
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
            
            if self.appD.airplayConnected == true {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            self.view.addSubview(ProgressIndicator.shared.activityIndicator)
            let searchModel = SearchModelData(searchModel: self.myLibraryModel.myLibraryContents[index])
            myLibraryModel.playEndLevelChild(content: searchModel)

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
    
    func raidenNavigation(indexPath: IndexPath) {
        
        let contentTypeId = self.myLibraryModel.myLibraryContents[indexPath.item].contentAssetType
        let is_parent = self.myLibraryModel.myLibraryContents[indexPath.item].isParent
        let is_episode = ""
        let content_level = self.myLibraryModel.myLibraryContents[indexPath.item].contentLevel
        let contentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid
        let contentParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].contentParentUuid
        let contentRootParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].rootParentUuid
        let allowedLabel = getContentLevel(structureUuid: self.myLibraryModel.myLibraryContents[indexPath.item].structureUuid ?? "")
        let isPlayList = self.myLibraryModel.myLibraryContents[indexPath.item].isPlaylist
        
      if ((contentTypeId == 1 || contentTypeId == 4 || contentTypeId == 8 ) && allowedLabel == 0 ) && isPlayList == 0 {
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_VOD_VC) as! RaidenSinglePartVideoViewController
            viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid ?? ""
            viewController.name = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
            viewController.contentType = self.myLibraryModel.myLibraryContents[indexPath.item].contentAssetType ?? 1
        
            if self.myLibraryModel.myLibraryContents[indexPath.item].banners?.mobileApps?[0].fileUrl != "" {
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
            } else {
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            }
            
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        } else if (contentTypeId == 1 && allowedLabel == 2 ) && isPlayList == 0 {
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
            viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid
            viewController.contentName = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
            viewController.structureUuid = self.myLibraryModel.myLibraryContents[indexPath.item].structureUuid ?? ""
            viewController.fromsearchvc = true
            if (self.myLibraryModel.myLibraryContents[indexPath.item].contentParentUuid ?? "" == ""){
                viewController.contentParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].rootParentUuid ?? ""
            }else{
                viewController.contentParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].contentParentUuid ?? ""
            }
            viewController.rootParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].rootParentUuid ?? ""
            viewController.path = self.myLibraryModel.myLibraryContents[indexPath.item].path ?? ""
            if self.myLibraryModel.myLibraryContents[indexPath.item].banners?.mobileApps?[0].fileUrl != "" {
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
            } else {
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            }
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        } else if (contentTypeId == 1 && allowedLabel == 3 ) && isPlayList == 0 {
            //MARK: - Go To Multipart Video Page
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
            viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid
            viewController.contentName = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
            viewController.structureUuid = self.myLibraryModel.myLibraryContents[indexPath.item].structureUuid ?? ""
            viewController.contentParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].contentParentUuid ?? ""
            viewController.rootParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].rootParentUuid ?? ""
            viewController.path = self.myLibraryModel.myLibraryContents[indexPath.item].path ?? ""
            viewController.fromsearchvc = true
            if self.myLibraryModel.myLibraryContents[indexPath.item].banners?.mobileApps?[0].fileUrl != "" {
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
            } else {
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            }
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        } else if (contentTypeId == 2 && allowedLabel == 0) && isPlayList == 0  {
            //Audio Single Part
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_AOD_VC) as! RaidenSinglepartAudioViewController
            viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid ?? ""
            viewController.name = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
            viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        } else if (contentTypeId == 2 && allowedLabel == 2) && isPlayList == 0 {
            if (contentParentUuid == contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid) {
                
                // Do not play audio if chromecast already connected
                if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                    UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    return
                }
                
                
                if self.appD.airplayConnected == true {
                    UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    return
                }
                self.view.addSubview(ProgressIndicator.shared.activityIndicator)
                let searchModel = SearchModelData(searchModel: self.myLibraryModel.myLibraryContents[indexPath.item])
                myLibraryModel.playEndLevelChild(content: searchModel)
            } else {
                let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
                viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid
                viewController.contentName = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
                viewController.structureUuid = self.myLibraryModel.myLibraryContents[indexPath.item].structureUuid ?? ""
                viewController.contentParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].contentParentUuid ?? ""
                viewController.rootParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].rootParentUuid ?? ""
                viewController.path = self.myLibraryModel.myLibraryContents[indexPath.item].path ?? ""
                if allowedLabel == 3 {
                    viewController.isSeason = true
                }
                viewController.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(viewController, animated: true)
            }
        } else if (contentTypeId == 2 &&  allowedLabel == 3) && isPlayList == 0 {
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
                
                let searchModel = SearchModelData(searchModel: self.myLibraryModel.myLibraryContents[indexPath.item])
                myLibraryModel.playEndLevelChild(content: searchModel)
            } else {
                let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
                viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid
                viewController.contentName = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
                viewController.structureUuid = self.myLibraryModel.myLibraryContents[indexPath.item].structureUuid ?? ""
                viewController.contentParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].contentParentUuid ?? ""
                viewController.rootParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].rootParentUuid ?? ""
                viewController.path = self.myLibraryModel.myLibraryContents[indexPath.item].path ?? ""
                if allowedLabel == 3 {
                    viewController.isSeason = true
                }
                viewController.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(viewController, animated: true)
            }
        }
        //MARK: DOCUMENT SINGLE PART
        else if (contentTypeId == 6 && allowedLabel == 0 && isPlayList == 0){
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(
                withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_DOC_VC) as! RaidenSinglePartDocumentViewController
            viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid ?? ""
            viewController.name = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
            viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            
            let contentCreatedBy = self.myLibraryModel.myLibraryContents[indexPath.item].contentCreatedBy
            if contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy ?? ""
            }
            let userType = self.myLibraryModel.myLibraryContents[indexPath.item].userType
            if userType != "" {
                viewController.userType = userType ?? ""
            }
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        }
        //MARK: DOCUMENT MULTI PART
        else if (contentTypeId == 6 && allowedLabel == 2 && isPlayList == 0) || (contentTypeId == 6 && allowedLabel == 3 && isPlayList == 0){
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(
                withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_DOC_VC) as! RaidenMultiPartDocumentViewController
            viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid
            viewController.contentName = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
            viewController.structureUuid = self.myLibraryModel.myLibraryContents[indexPath.item].structureUuid
            if allowedLabel == 2, (self.myLibraryModel.myLibraryContents[indexPath.item].contentParentUuid ?? "" == ""){
                viewController.contentParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].rootParentUuid ?? ""
            } else {
                viewController.contentParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].contentParentUuid ?? ""
            }
            viewController.rootParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].rootParentUuid ?? ""
            viewController.path = self.myLibraryModel.myLibraryContents[indexPath.item].path ?? ""
            viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            
            if allowedLabel == 2 {
                viewController.mainParentUuid = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid ?? ""
            }
            let contentCreatedBy = self.myLibraryModel.myLibraryContents[indexPath.item].contentCreatedBy
            if contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy ?? ""
            }
            let userType = self.myLibraryModel.myLibraryContents[indexPath.item].userType
            if userType != "" {
                viewController.userType = userType ?? ""
            }
            viewController.fromSearchVC = true
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        }
        else if (contentTypeId == 6 && isPlayList == 1) {
            //MARK: - Go To Document PlayList
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_DOCUMENT_PLAYLIST_VC) as! RaidenDocumentPlaylistViewController
            viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid
            viewController.contentName = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
            viewController.contentDesc = self.myLibraryModel.myLibraryContents[indexPath.item].contentDesc ?? ""
            //  viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        }
        else if (contentTypeId == 2 && isPlayList == 1) {
            //MARK: - Go To Audio PlayList
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_AUDIOPLAYLIST_VC) as! RaidenAudioPlaylistViewController
            viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid
            viewController.contentName = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
            viewController.contentDesc = self.myLibraryModel.myLibraryContents[indexPath.item].contentDesc ?? ""
            viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        } else if (contentTypeId == 1 && isPlayList == 1) {
            //MARK: - Video Play List
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_VIDEOPLAYLIST_VC) as! RaidenVideoPlaylistViewController
            viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid
            viewController.contentName = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
            viewController.contentDesc = self.myLibraryModel.myLibraryContents[indexPath.item].contentDesc ?? ""
            if self.myLibraryModel.myLibraryContents[indexPath.item].banners?.mobileApps?[0].fileUrl != "" {
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
            } else {
                viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            }
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        }
      else if (contentTypeId == 7) {
        //MARK: - Channel Content List
        let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsRaidenViewController, from: .EPG) as! EPGDetailsRaidenViewController
        viewController.permalink = self.myLibraryModel.myLibraryContents[indexPath.item].contentUuid ?? ""
        viewController.contentName = self.myLibraryModel.myLibraryContents[indexPath.item].contentName ?? ""
     //   viewController.contentDesc = self.myLibraryModel.myLibraryContents[indexPath.item].contentDesc ?? ""
        viewController.poster = self.myLibraryModel.myLibraryContents[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
        viewController.banner = self.myLibraryModel.myLibraryContents[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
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
}

extension PhoenixMyLibraryViewController : PhoenixAudioPlayerDelegate {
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
