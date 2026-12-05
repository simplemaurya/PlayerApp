//
//  AddToPlaylistViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 13/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class AddToPlaylistViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchView: UIView!
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var searchStackView: UIStackView!
    @IBOutlet weak var searchValueFirstLabel: UILabel!
    @IBOutlet weak var searchValueSecondLabel: UILabel!
    
    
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
    var searchType: Int = 0 // 1 - Video, 2 - Audio
    var selectedMappedContentList: [String] = [String]()
    var selectedMappedContent: SearchModelData?
    var currentPlaylistUuid: String = ""
    
    //Playlist Model
    let playlistViewModel = MyPlaylistListsViewModel()
    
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
        self.searchBar.becomeFirstResponder()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        UIApplication.shared.keyWindow?.backgroundColor = UIColor.appbackgroundColor()
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        if (self.appd.fromPaymentPage){
            self.appd.fromPaymentPage = false
            return
        }
        else if (self.appd.loginPlay) {
            self.SearchModel.checkPPVSubscriptionForEndChild(contentUuid: self.SearchModel.muvi_uniq_id ?? "")
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(refreshSearchData(_:)), name: Notification.Name("loginFirstTime"), object: nil)
        self.updateTabbarStickyPlayerView()
        
        //UPDATE LANGAUGE
        self.searchValueFirstLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_WHAT_YOU_LOVE)
        self.searchValueSecondLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SEARCH_FOR_ANYTHING)
        self.selectedMappedContentList.removeAll()
        self.searchBarDesign()
        self.tableView.reloadData()
    }
    
    //MARK: - Initialsetup For the View
    private func initialSetup(){
        self.searchStackView.isHidden = false
        self.searchValueFirstLabel.font = UIFont.lblBold().withSize(16)
        self.searchValueFirstLabel.textAlignment = .center
        self.searchValueSecondLabel.textAlignment = .center
        self.searchValueFirstLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_WHAT_YOU_LOVE)
        self.searchValueSecondLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SEARCH_FOR_ANYTHING)
        self.searchValueFirstLabel.textColor = .textColor()
        self.searchValueSecondLabel.font = UIFont.lblNormal().withSize(11)
        self.searchValueSecondLabel.textColor = .descriptionTextColor()
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.setBackgroundColor()
        self.searchBarDesign()
        self.changeStatusBarStyle()
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
            let appWindow =  UIApplication.shared.keyWindow!
            self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        //Setup The Search Result Text Label and Collectionview
        PlayListStoryboardManager.registerTableViewCell(.PlaylistAddRemoveTableViewCell, in: self.tableView)
        
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.searchBar.delegate = self
        self.tableView.backgroundColor = UIColor.clear
        self.setupCallBack()
        self.titles = SearchModel.titles
        self.setUpNavigationBarMenu()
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
        searchTextField?.delegate = self
        searchTextField?.backgroundColor = UIColor.placeHolderColor()
        searchTextField?.textColor = UIColor.textColor()
        searchTextField?.tintColor = UIColor.textColor()
        searchTextField?.frame = CGRect(x: 0, y: 0, width: self.view.frame.width - 40, height: 100)
        //Set The Placeholder for the Search Bar
        searchTextField?.attributedPlaceholder = NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.TEXT_SEARCH_PLACEHOLDER), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)])
        
        //Set The Icon For the UISearchBar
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
    }
    
    
    @objc func hideKeyboard(){
        self.view.endEditing(true)
    }
    
    //MARK: - Setup Navigation Bar Menu
    func setUpNavigationBarMenu() {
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
        vcTitleLabelButton.setTitle( LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_TO_THIS_PLAYLIST), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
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
            self.tableView.reloadData()
            self.tableView.layoutIfNeeded()
        }
        
        SearchModel.finishInfiniteScroll = { success in
            self.tableView.finishInfiniteScroll()
        }
        
        SearchModel.collectionViewShowAction = { success in
            self.tableView.isHidden = false
        }
        
        SearchModel.collectionViewHideAction = { success in
            self.tableView.isHidden = true
        }
        
        SearchModel.showSearchResult = { success in
            if success {
                self.titles.removeAll()
                self.searchValueFirstLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND)
                self.searchValueSecondLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.TRY_SOMETHING_ELSE)
                self.searchStackView.isHidden = false
                self.tableView.reloadData()
            } else {
                self.searchStackView.isHidden = true
            }
        }
        
        SearchModel.showActivityIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        SearchModel.noInternet = { success in
            if success {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                }
                self.tableView.isUserInteractionEnabled = false
                self.tableView.isScrollEnabled = false
                ProgressIndicator.shared.hide()
            }
        }
        
        SearchModel.setSearchData = { data in
            self.searchStackView.isHidden = true
            self.titles.append(contentsOf: data)
        }
        
        SearchModel.goToLoginPage = { success in
            if success {
                self.gotoLoginPage()
            }
        }
        
        SearchModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioad in
            if success {
                //Push Notification
                self.appd.homeAodData = audiodata ?? nil
                
                let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
                self.appd.isComingFromOffline = false
                self.appd.isAudioAddonPlaying = false
                self.appd.isAudioChannelPlaying = false
                viewcontroller.posterUrl = self.SearchModel.endChildPoster
                viewcontroller.name = self.SearchModel.endChildName
                viewcontroller.rootParentUuid = audiodata?.rootParentUuid ?? ""
                
                //Custom data for media log
                viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                viewcontroller.customData.contentName = audiodata?.contentName ?? ""
                viewcontroller.customData.contentCreatedBy = audiodata?.contentCreatedBy ?? ""
                viewcontroller.customData.userType = audiodata?.userType ?? ""
                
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
        
        playlistViewModel.reloadTableview = { success in
            if success {
                self.tableView.reloadData()
            }
        }
        
        playlistViewModel.makeToast = { message in
            UIApplication.shared.keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        playlistViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
    }
    
    
    
    //MARK: - Start The Search operation
    @objc func startSearch(){
        //Start Search
        if (self.searchBar.text?.isEmpty)!{
            self.tableView.reloadData()
            self.searchValueFirstLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_WHAT_YOU_LOVE)
            self.searchValueSecondLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SEARCH_FOR_ANYTHING)
            self.searchStackView.isHidden = false
            self.titles.removeAll(keepingCapacity: false)
            return
        }
        if(!searchBar.text!.isEmpty && searchBar.text != "") {
            if Reachability.isConnectedToNetwork() == true {
                isSearchOn = true
                offsetNumber = 1
                SearchModel.searchCurrentPage = 1
                self.tableView.addInfiniteScroll { [weak self] (tableView) in
                    guard let searchBarText = self?.searchBar.text else {
                        return
                    }
                  self?.SearchModel.getSearchData(searchBarText, searchType: self?.searchType ?? 0, isPlaylistSearch: true)
                }
                self.tableView.beginInfiniteScroll(false)
            } else {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = false
                }
                self.tableView.isHidden = true
            }
        } else {
            self.tableView.isHidden = true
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
                self.searchStackView.isHidden = true
                self.titles.removeAll()
                guard self.tableView != nil else {
                    return
                }
                self.tableView.reloadData()
            }
        }
    }
}


extension  AddToPlaylistViewController: UITableViewDelegate, UITableViewDataSource, NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
            }
            self.tableView.isScrollEnabled = true
            self.tableView.isUserInteractionEnabled = true
            ProgressIndicator.shared.hide()
            self.startSearch()
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.titles.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard indexPath.row < self.titles.count else {
            return UITableViewCell()
        }
        
        guard let searchCell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .PlaylistAddRemoveTableViewCell, for: indexPath) as? PlaylistAddRemoveTableViewCell else {
            return UITableViewCell()
        }
        
        searchCell.backgroundColor = UIColor.clear
        searchCell.clipsToBounds = true
        
        let searchData = self.titles[indexPath.row]
        
        searchCell.playlistMenuButton.tag = indexPath.row
        searchCell.playlistNameLabel.text = searchData.movieName
        if let castData = searchData.castName {
            if self.searchType == 1 {
                searchCell.playlistCreatedDateLabel.text = ContentSupport.shared.getCastName(castDetails: castData)
            } else {
                searchCell.playlistCreatedDateLabel.text = ContentSupport.shared.getSingerName(castDetails: castData)
            }
        }
        
        //Search Type
        if self.searchType == 1 {
            if searchData.posterImage != "" {
                searchCell.playlistPosterImage.kf.setImage(with: URL(string: searchData.posterImage))
                searchCell.playlistPosterImage.contentMode = .scaleAspectFill
            } else {
                searchCell.playlistPosterImage.image = nil
                searchCell.playlistPosterImage.backgroundColor = .gray
                searchCell.playlistPosterImage.tintColor = .descriptionTextColor()
                searchCell.playlistPosterImage.contentMode = .center
            }
            
            if MuviTemplate.shared.activeTemplate == .Raiden {
                let cellSize = CellSize.shared.getLandscapeCellSize()
                searchCell.posterWidthConstant.constant = cellSize.width
                searchCell.posterHeightConstant.constant = cellSize.height
                searchCell.setNeedsLayout()
            } else {
                let cellSize = CellSize.shared.getPortrateCellSize()
                searchCell.posterWidthConstant.constant = cellSize.width
                searchCell.posterHeightConstant.constant = cellSize.height
                searchCell.setNeedsLayout()
            }
            
        } else {
            if searchData.posterImage != "" {
                searchCell.playlistPosterImage.kf.setImage(with: URL(string: searchData.posterImage))
                searchCell.playlistPosterImage.contentMode = .scaleAspectFill
            } else {
                searchCell.playlistPosterImage.image = UIImage(named: "musicImageIcon")?.withRenderingMode(.alwaysTemplate)
                searchCell.playlistPosterImage.tintColor = .descriptionTextColor()
                searchCell.playlistPosterImage.contentMode = .center
            }
            searchCell.posterWidthConstant.constant = 64
            searchCell.posterHeightConstant.constant = 64
            searchCell.setNeedsLayout()
        }
        
        // Check if contentUuid is in selectedMappedContentList
        if self.selectedMappedContentList.contains(searchData.contentUuid) {
            searchCell.playlistMenuButton.setImage(UIImage(named: "selectedAddToListPlusIcon"), for: .normal)
            searchCell.playlistMenuButton.layer.cornerRadius = searchCell.playlistMenuButton.frame.height/2
            searchCell.playlistMenuButton.backgroundColor = .buttonColor()
            searchCell.playlistMenuButton.tintColor = .textColor()
        } else {
            searchCell.playlistMenuButton.backgroundColor = .clear
            searchCell.playlistMenuButton.setImage(UIImage(named: "playlistAddUnfilledIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
            searchCell.playlistMenuButton.tintColor = .descriptionTextColor()
        }
        
        //Search Menu Button Action
        searchCell.playlistMenuButton.addTarget(self, action: #selector(self.addPlaylistMapAction(sender:)), for: .touchUpInside)
        
        return searchCell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if self.searchType == 1 {
            if MuviTemplate.shared.activeTemplate == .Raiden {
                let cellSize = CellSize.shared.getLandscapeCellSize()
                return cellSize.height + 10
            } else {
                let cellSize = CellSize.shared.getPortrateCellSize()
                return cellSize.height + 10
            }
        } else {
           return 80
        }
    }
    
    @objc func addPlaylistMapAction(sender: UIButton){
        let index = sender.tag
        
        // Check if the index is within the bounds of the titles array
        guard index >= 0 && index < self.titles.count else {
            return
        }
        let data = self.titles[index]
        self.selectedMappedContent = data
        
        if let contentIndex = self.selectedMappedContentList.firstIndex(of: data.contentUuid) {
            self.selectedMappedContentList.remove(at: contentIndex)
            self.playlistViewModel.removedPlaylistContent(playlistUuid: self.currentPlaylistUuid, playlistItems: [data.contentUuid])
        } else {
            self.selectedMappedContentList.append(data.contentUuid)
            self.playlistViewModel.mappedPlaylistContent(playlistUuid: self.currentPlaylistUuid, contentUuid: data.contentUuid)
        }
    }
}

//MARK: - Delegate Methods for UISearch Bar
extension AddToPlaylistViewController : UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if (self.searchTimer != nil) {
            self.searchTimer.invalidate()
            self.searchTimer = nil;
        }
        self.titles.removeAll()
        //Reschedule the search: in 1.0 second, call the searchForKeyword: method on the new textfield content
        self.searchTimer = Timer.scheduledTimer(timeInterval: 1.2, target: self, selector: #selector(self.startSearch), userInfo: nil, repeats: false)
    }
}

//MARK: - Extension For Search Text Field
extension AddToPlaylistViewController: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.backgroundColor = UIColor.placeHolderColor()
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        textField.backgroundColor = UIColor.placeHolderColor()
    }
}

extension AddToPlaylistViewController: UITabBarControllerDelegate{
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        
    }
}
