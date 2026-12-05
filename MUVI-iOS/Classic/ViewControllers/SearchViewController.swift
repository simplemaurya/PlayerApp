//
//  SearchViewController.swift
//  zianPLAYApp
//
//  Created by Muvi on 24/11/16.
//  Copyright © 2016 Muvi. All rights reserved.
//

import Foundation
import  UIKit
import Muvi6APISDK

class SearchViewController:UIViewController, UICollectionViewDelegateFlowLayout, UICollectionViewDelegate, UICollectionViewDataSource, UISearchBarDelegate,customLayoutDelegate
{
    var isPotrait = true
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    
    @IBOutlet weak var searchBarButton: UIBarButtonItem!
   
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var nodataLabel: UILabel!
    
    var alertUtility = AlertUtility()
    var videoData:MuviPlayerModel?
    
    /// Added : Required for child content play
    // movie url
    var movieUrl:String!
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var played_length:String = ""
    var isResume:Bool = false
    var movieUrls:String!
    ///
    
    var searchBar:UISearchBar = UISearchBar()
    var SearchString:String!
    var isSearchOn:Bool! = false
    var offsetNumber:Int! = 1
    var itemCount:Int!
    var titles:[SearchModelData] = [SearchModelData]()
   // var titles:[SearchDataOutput] = [SearchDataOutput]()
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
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
    var activityIndicator:NVActivityIndicatorView!
    var thirdparty_url:String!
    var objectC = Controller()
    var willSearchStop = false
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var button2: UIBarButtonItem!
    var video_duration:String!
    var release_date:String!
    @IBOutlet weak var audioMiniheit: NSLayoutConstraint!
    @IBOutlet weak var collectionViewBtmConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var subView: UIView!
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    var columncount: Int = 0
    var miniInteriorSpacing: Int = 0
    var firstSearch = true
    var searchTimer: Timer!
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    var controler = Muvi6ApiController()
    var bannerUrl: String = ""
    // for PPV data
    var PPVData: PPVCheckModel?
    
    /// Pagination
    var searchCurrentPage = 1
    var searchTotalCount = 0
    var perPage = 12
    
    var isUserSubscribed = false
    var showPaymentPageAlert = true
    var is_parent = ""
    var structureUuid = ""
    var audioPlayedCount = 0
    
    private var searchLayoutWidth: CGFloat = 0

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let availableWidth = collectionView.bounds.width
            - collectionView.adjustedContentInset.left
            - collectionView.adjustedContentInset.right
        if searchLayoutWidth != availableWidth {
            searchLayoutWidth = availableWidth
            collectionView.collectionViewLayout.invalidateLayout()
        }
    }

    override func viewDidLoad() {
   
        if #available(iOS 13.0, *){
            searchBar.searchTextField.backgroundColor = .appbackgroundColor()
            searchBar.searchTextField.textColor = .textColor()
            searchBar.setImage(UIImage(named: "mic")?.withTintColor(.red, renderingMode: .alwaysTemplate), for: .bookmark, state: .normal)
            searchBar.searchTextField.leftView?.tintColor = .hintcolor()
            searchBar.searchTextField.font = UIFont.normalText()
        }
        else{
            searchBar.setImage(UIImage(named: "mic"), for: .bookmark, state: .normal)
        }
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
     //   navigationItem.setLeftBarButton(button2, animated: false)
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        searchBar.accessibilityIdentifier = "searchbar"
        searchBar.delegate = self
        searchBar.tintColor = UIColor.textColor()
        
        let textFieldInsideUISearchBar = searchBar.value(forKey: "searchField") as? UITextField
        textFieldInsideUISearchBar?.font = .normalText()
        
        searchBar.showsBookmarkButton = true
        if let con = UserDefaults.standard.string(forKey: "text_search_placeholder") {
            searchBar.placeholder = con
        }
        else{
            searchBar.placeholder = "Search"
        }
        
        self.showSearchBar()
        
        let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
        indicatorView.startAnimating()
        self.collectionView.infiniteScrollIndicatorView = indicatorView
        self.collectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
        // self.myCollectionView.infiniteScrollIndicatorView?.isHidden = false
        // Set custom indicator margin
        self.collectionView.infiniteScrollIndicatorMargin = 40
        // Set custom trigger offset
        self.collectionView.infiniteScrollTriggerOffset = 500
        
        if UIDevice.current.userInterfaceIdiom == .pad{
            let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(holeSwiped(_:)))
            swipeLeft.direction = .up
            
        }
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        
        //Register to receive notification in your class
        NotificationCenter.default.addObserver(self, selector: #selector(self.searchVoice(_:)), name: NSNotification.Name(rawValue: "VoiceSearch"), object: nil)
        
        //--Anu
        let button3 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(SearchViewController.dismissVC))
        button3.accessibilityIdentifier = "back"
        self.navigationItem.setLeftBarButton(button3, animated: false)
        
        appd.moveToSearchPage = false
    }
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        self.searchBar.endEditing(true)
        print("called noti")
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
        self.audioMiniheit.constant = 60
        self.collectionViewBtmConstraint.constant = 62
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheit.constant = 0
        AudioPlayerManager.shared.stop()
        self.collectionViewBtmConstraint.constant = 0
    }
    
      @objc func searchVoice(_ notification: NSNotification){
        
         if let url = notification.userInfo?["data"] as? String {
            
            searchBar.text = url
            self.startSearch()
        }
    }
    
    //auto search by dipya
    
    var searchActive : Bool = false
    var filtered:[String] = []
    
    
    private func searchBarTextDidBeginEditing(searchBar: UISearchBar) {
        searchActive = true;
        
    }
    
    private func searchBarTextDidEndEditing(searchBar: UISearchBar) {
        searchActive = false;
    }
    
    func searchBarCancelButtonClicked(searchBar: UISearchBar) {
        searchActive = false;
    }
    
    func searchBarBookmarkButtonClicked(_ searchBar: UISearchBar) {
        searchActive = false;
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let destination = storyboard.instantiateViewController(withIdentifier: "SpeechViewController") as! SpeechViewController
        destination.modalPresentationStyle = .fullScreen
        self.present(destination, animated: true, completion: nil)
    }
        
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        // if a timer is already active, prevent it from firing
        if (self.searchTimer != nil) {
            self.searchTimer.invalidate()
            self.searchTimer = nil;
        }
        
        // reschedule the search: in 1.0 second, call the searchForKeyword: method on the new textfield content
        self.searchTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.startSearch), userInfo: nil, repeats: false)//true
        
    }
    /// This function is used to dismiss the current ViewController.
    ///
    /// - Parameter sender: It holds the sender Object.
    @objc func dissmiss(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: true)
//        DispatchQueue.main.async(execute: { () -> Void in
//
//            if self.objectC.task != nil{
//                if self.objectC.task.state == .completed || self.objectC.task.state == .running
//                {
//                    print("Satys its running")
//                    self.objectC.task.cancel()
//                }
//            }
//            self.dismiss(animated: false, completion: nil)
//
//        })
        
    }
    /// startSearch : Called When Search Started
    /// - Returns: Void
    @objc func startSearch()
    {
        //Added by for 0 character search
        if (self.searchBar.text?.isEmpty)!{
            self.titles.removeAll(keepingCapacity: false)
            self.collectionView.reloadData()
            return
        }

      
            if(!searchBar.text!.isEmpty && searchBar.text != "")
            {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = true
                }
                
                if self.isInternetAvailable == true
                {
                    isSearchOn = true
                    offsetNumber = 1
                    self.searchCurrentPage = 1
                    //self.collectionView.addInfiniteScroll { [weak self] (collView) -> Void in
                    self.callForSearchContent()
                    //}
                    //self.collectionView.beginInfiniteScroll(false)
                    
                }
                else
                {
                    if self.noInternetView != nil{
                        self.noInternetView.isHidden = false
                    }
                    
                    self.collectionView.isHidden = true
                    self.activityIndicator.stopAnimating()
                }
                
            }
            else
            {
                self.collectionView.isHidden = true
            }
            
        
    }
    
    
    /// holeSwiped : function for Infinite Search
    /// - Parameter _ gesture: UIGestureRecognizer
    /// - Returns: Void
    @objc func holeSwiped(_ gesture: UIGestureRecognizer)  {
        
        //changed by for infinite search
        if !willSearchStop{
            self.firstSearch = true
            self.refreshView()
        }
    }
    
    /// BackButtonActionFunc :Back Button Function
    /// - Returns: Void
    func BackButtonActionFunc()
    {
        
        self.dismiss(animated: true, completion: nil)
    }
    
    /// showSearchBar : function for Showing the searchBar
    /// - Returns: Void
    func showSearchBar()
    {
        searchBar.alpha = 0
                //self.navigationItem.titleView?.hidden = false
        navigationItem.titleView = searchBar
        self.searchBar.becomeFirstResponder()
        self.firstSearch = true

        navigationItem.setLeftBarButton(nil, animated: false)
        navigationItem.setRightBarButton(nil, animated: false)
        navigationItem.setRightBarButtonItems(nil, animated: false)
//        UIView.animate(withDuration: 0.5, animations: {
//            self.searchBar.alpha = 1
//        }, completion: { finished in
//
//        })
        
        if(UIDevice.current.userInterfaceIdiom == UIUserInterfaceIdiom.pad)
        {
            if let con = UserDefaults.standard.string(forKey: "btn_cancel")
            {
                let b = UIBarButtonItem(title: con, style: .plain, target: self, action: #selector(SearchViewController.sayHello))
                b.setTitleTextAttributes([NSAttributedString.Key.font: UIFont.btnCancel()], for: .normal)
                self.navigationItem.rightBarButtonItem = b
                
            }else{
                let b = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(SearchViewController.sayHello))
                b.setTitleTextAttributes([NSAttributedString.Key.font: UIFont.btnCancel()], for: .normal)
                self.navigationItem.rightBarButtonItem = b
            }
        }
        else
        {
            if let con = UserDefaults.standard.string(forKey: "btn_cancel")
            {
                let b = UIBarButtonItem(title: con, style: .plain, target: self, action: #selector(SearchViewController.sayHello))
                b.setTitleTextAttributes([NSAttributedString.Key.font: UIFont.btnCancel()], for: .normal)
                b.accessibilityIdentifier = "cancel"
                self.navigationItem.rightBarButtonItem = b
            }
            else{
                let b = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(SearchViewController.sayHello))
                b.setTitleTextAttributes([NSAttributedString.Key.font: UIFont.btnCancel()], for: .normal)
                self.navigationItem.rightBarButtonItem = b
            }
        }
    }
    
    
    /// searchBarCancelButtonClicked : When Cancel on Searchbar Pressed
    /// - Returns: Void
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        
        self.searchBar.text = ""
        self.searchBar.showsCancelButton = false
        
        self.hideSearchBar()
        
    }
    
    /// hideSearchBar : Used for hiding the searchbar
    /// - Returns: Void
    func hideSearchBar()
    {
        self.navigationItem.titleView = nil
        
        if let con = UserDefaults.standard.string(forKey: "search_hint")
        {
            self.navigationItem.title = con.capitalized
        }
        else
        {
            self.navigationItem.title = "Search"
        }
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        let button2 = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(SearchViewController.searchOption1))
        
        
        let button3 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(SearchViewController.dismissVC))
        
        button3.accessibilityIdentifier = "back"
        self.navigationItem.setLeftBarButton(button3, animated: false)
        
        self.navigationItem.setRightBarButton(button2, animated: false)
        
        self.navigationController?.popViewController(animated: true)
//        self.dismiss(animated: true, completion: nil)
        
    }
    
    /// dismissVC : Used for dismissing the ViewController
    /// - Returns: Void
    @objc func dismissVC() {
        appd.fromSearchPage = false
        appd.isParent_fromSearch = ""
        appd.rootPath = ""
        appd.rootParentUuid_fromSearch = ""
        appd.contentParentUuid_fromSearch = ""
        appd.contentUuid_fromSearch = ""
        appd.structureUuid_fromSearch = ""
       
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        self.appd.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.appd.window?.rootViewController = slideMenuController
        self.appd.window?.makeKeyAndVisible()
    }
    @objc func searchOption1()
    {
        self.showSearchBar()
    }
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        self.searchBar.enablesReturnKeyAutomatically = false
        self.searchBar.setShowsCancelButton(false, animated: false)
        var searchBarTextField: UITextField? = nil
        let views = (Float(UIDevice.current.systemVersion) ?? 0.0 < 7.0) ? searchBar.subviews : searchBar.subviews[0].subviews
        for subview: UIView in views {
            if (subview is UITextField) {
                searchBarTextField = subview as? UITextField
                break
            }
        }
        searchBarTextField?.enablesReturnKeyAutomatically = false
        
    }
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        self.searchBar.setShowsCancelButton(false, animated: false)
        
    }
    
    @objc func sayHello()
    {
        self.hideSearchBar()
    }
    
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        self.searchBar.resignFirstResponder()
        
    }
  
    //function call
   
    /// callForSearchContent : function for individual Search
    /// - Parameter _offset: String
     /// - Parameter _limit: String
    /// - Returns: Void
    func callForSearchContent()
    {
        if self.searchTotalCount > 0 {
            if (self.searchCurrentPage > Int(ceil((Double(self.searchTotalCount)/Double(Utility.shared.perPageContent))))) {
                self.collectionView.finishInfiniteScroll()
                return
            }
        }
        print(self.searchBar.text!)
        
        self.activityIndicator.startAnimating()
        //=======
        ApiGateway.shared.getSearchData(query: self.searchBar.text!, page: searchCurrentPage) { (output, page, error) in
            
            self.activityIndicator.stopAnimating()
            self.collectionView.finishInfiniteScroll()
            
            //--Anu
            self.titles.removeAll()
            
            if let output = output {
                self.searchTotalCount = output.contentList?.pageInfo?.totalCount ?? 0
                //==
                if output.contentList?.contentList?.count == 0
                {
                    if (self.firstSearch){
                        if let con = UserDefaults.standard.string(forKey: "no_result_found_refine_your_search")
                        {
                            UIApplication.shared.keyWindow?.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        } else {
                            UIApplication.shared.keyWindow?.makeToast(message: "No result found. Please refine your search.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        }
                    }
                    
                    if self.titles.count == 0 {
                        self.collectionView.isHidden = true
                        if let con = UserDefaults.standard.string(forKey: "no_result_found_refine_your_search")
                        {
                            UIApplication.shared.keyWindow?.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }else{
                            UIApplication.shared.keyWindow?.makeToast(message: "No result found. Please refine your search.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        }
                    }
                    self.willSearchStop = true
                    
                } else {
                    
                    if page == 1 {
                        self.titles.removeAll()
                    }
                    self.searchCurrentPage += 1
                    let contentData = output.contentList?.contentList?.map({return SearchModelData(searchModel: $0)})
                    self.titles.append(contentsOf: contentData ?? [SearchModelData] ())
                    let cellSize = self.getCollectionViewCellSize(imageUrl: self.titles[0].posterImage)
                    self.imageSizeWidth = cellSize.width
                    self.imageSizeHeight = cellSize.height
                    self.isPotrait = cellSize.height > cellSize.width
                    self.willSearchStop = false
                    self.collectionView?.isHidden = false
                    self.collectionView?.reloadData()
                    self.collectionView?.layoutIfNeeded()
                }
            } else {
                self.willSearchStop = true
                if let con = UserDefaults.standard.string(forKey: "no_result_found_refine_your_search")
                {
                    UIApplication.shared.keyWindow?.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    
                }else{
                    UIApplication.shared.keyWindow?.makeToast(message: "No result found. Please refine your search.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
                if self.titles.count == 0{
                    
                    self.collectionView.isHidden = true
                } else {
                    
                }
            }
        }
        
    }
    
    
    
    override func canAutoRotate() -> Bool {
        
        return false
    }
    
    var comingIndex:Int = -1
    
    override func viewWillDisappear(_ animated: Bool) {
        let defaults = UserDefaults.standard
        defaults.set(self.comingIndex, forKey: "selectedTab")
        defaults.synchronize()
    }
    
    //code by debashish
    override func viewWillAppear(_ animated: Bool) {
        UIApplication.shared.keyWindow?.backgroundColor = UIColor.appbackgroundColor()
        
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation") // editated by suraj
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        self.navigationController?.navigationBar.isTranslucent = false
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
//        self.view.addSubview(activityIndicator)
        
        if (self.appd.fromPaymentPage){
            self.appd.fromPaymentPage = false
            return
        }
        else if (self.appd.loginPlay) {
            self.appd.loginPlay = false
            actionAfterPayment()
        }
        
        if AudioPlayerManager.shared.isPlaying() {
            self.subView.isHidden = false
            self.audioMiniheit.constant = 60
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.posterUrl = self.posterUrl
            initialViewcontroller.bannerUrl = self.bannerUrl
            initialViewcontroller.name = self.name
            initialViewcontroller.genre = self.appd.genre
            
            let def = UserDefaults.standard
            def.setValue("no", forKey: "comingNow")
            def.synchronize()
            
            addChild(initialViewcontroller)
            initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
            self.subView.addSubview(initialViewcontroller.view)
            
            NSLayoutConstraint.activate([
                initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
                initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
                initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
                initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
                ])
            
            initialViewcontroller.didMove(toParent: self)
        }
        else {
            self.subView.isHidden = true
            self.audioMiniheit.constant = 0
        }
       
        if appd.fromSearchPage {
            self.activityIndicator.startAnimating()
            self.collectionView.isHidden = true

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                self.activityIndicator.stopAnimating()
                self.collectionView.isHidden = false
            }
        }
    }
    
    func actionAfterPayment(){
        // if self.dataAarray.count > 0{
        self.appd.loginPlay = false
        self.activityIndicator.startAnimating()
        self.checkPPVSubscription()
        return
        // }
    }
    func playEndLevelChild(searchContent: SearchModelData) {
        
        self.content_types_id = String(describing: searchContent.contentAssetType)
        self.contentUuid = searchContent.contentUuid
        self.name = searchContent.movieName
        self.posterUrl = searchContent.posterImage
        self.bannerUrl = searchContent.bannerImage
        self.appd.audioBannerUrl = searchContent.bannerImage
        
        //--Anu
        if searchContent.contentLevel == 2 {
            self.appd.multipartUUIDDict[0] = searchContent.rootParentUuid
            self.appd.multipartUUIDDict[1] = searchContent.contentParentUuid
            self.appd.multipartUUIDDict[2] = searchContent.contentUuid
            self.structureUuid = searchContent.structureUuid ?? ""
            self.is_parent = "1"
        }
        else if searchContent.contentLevel == 1 {
            self.appd.multipartUUIDDict[0] = searchContent.rootParentUuid
            self.appd.multipartUUIDDict[1] = searchContent.contentUuid
            self.structureUuid = searchContent.structureUuid ?? ""
            self.is_parent = "1"
            
            //No child content
            if searchContent.isParent == 0 {
                
            }
        }
       
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
            self.getVideoDetails(muvi_uniq_id ?? "", contentUuid ?? "")
            return
        }
            
        ///This will be implement later
        /*
        else if isFreeContent == "1" && UserDefaults.standard.string(forKey: "is_login_required_for_freecontent") == "0"{
            self.objectOfHome.getVideoDetails(muvi_uniq_id ?? "", contentUuid ?? "" )
            return
        }
        */
        
        else{
            if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                DispatchQueue.main.async {
                    self.activityIndicator.startAnimating()
                    self.checkPPVSubscription()
                    return
                }
            }
            else{
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                
                destination.mainPageComing = "Fromsearch"
                let navigationController = ActionBarNavController(rootViewController: destination)
                navigationController.modalPresentationStyle = .fullScreen
                self.present(navigationController, animated: false)
            }
        }
    }
    
    /// This function is used to check for PPV Subscription.
    func checkPPVSubscription() {
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            var user_id = ""
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            }
            else{
                if let c = UserDefaults.standard.object(forKey: "id"){
                    user_id = c as! String
                }
                else{
                    return
                }
            }
            
            var purchaseType = "show"
            
            if self.content_types_id == "3"{
                purchaseType = "episode"
            }
            self.activityIndicator.startAnimating()
            
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.contentUuid) { (output, error) in
                self.activityIndicator.stopAnimating()
                if let output = output {
                    print("output:", output)
                    let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                  
                    if isAuthorized == 1{
                        self.getVideoDetails("", "")
                    }
                    else{
                        let monetizationMethods = output.data?.isAuthorized?.monetizationDetailsList?[0].monetizationMethods
                        
                        if monetizationMethods?.count ?? 0 > 0 {
                            let monetizationCode:[String] = monetizationMethods?.map({ return $0.monetizationCode
                            }) as! [String]
                            
                            for code in monetizationCode {
                                if code == "subscription" {
                                    self.isUserSubscribed = false
                                    UserDefaults.standard.set("false", forKey: "subscribed")
                                    self.getPurchaseDetailsSubscription(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.", code: 0)
                                    
                                    return
                                }
                                
                                else if code == "ppv" {
                                    self.showPaymentPageAlert = true
                                    self.isUserSubscribed = true
                                    UserDefaults.standard.set("true", forKey: "subscribed")
                                    self.callppvListApi()
                                    
                                    return
                                }
                            }
                        }
                    }
                } else {
                    if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                    {
                        self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        
                    } else {
                        self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                }
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.activityIndicator.stopAnimating()
        }
    }
   
    // for getting purchase details
    func getPurchaseDetails(title:String, desc:String,code:Int){
        
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        
        self.GetMonetizationDetails(title: title, desc: desc, code: code)
       
    }
    // checking monetization details
    func GetMonetizationDetails(title:String, desc:String,code:Int){
        self.activityIndicator.startAnimating()
        
        _ = UserDefaults.standard
        
        var is_a_guestuser = ""
        var user_id = ""
        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            is_a_guestuser = "1"
        }
        else{
            if let c = UserDefaults.standard.object(forKey: "id"){
                user_id = c as! String
                is_a_guestuser = "0"
            }
            else{
                return
            }
        }
        //====
        ApiGateway.shared.getMonetizationDetails("") { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
            } else {
                self.showPurchaseAlert(code: code)
            }
        }
    }
    
    func showPurchaseAlert(code: Int){
            
            
            if(code == 425){
                
                if let con = UserDefaults.standard.string(forKey:"activate_subscription_watch_video")
                {
                 self.alertUtility.showAlertDefault(vc: self, message: con)
                    
                }
                else
                {
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.Please activate your subscription to watch video.")
                    
                }
                
                
            }
            if(self.PPVData?.code == 426){
                
                if let con = UserDefaults.standard.string(forKey: "activate_subscription_watch_video")
                {
                    
                    
                    
                    self.alertUtility.showAlertDefault(vc: self, message: con)
                    
                }
                else
                {
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.Please activate your subscription to watch video.")
                    
                }
            }
            if(self.PPVData?.code == 427){
                
                if let con = UserDefaults.standard.string(forKey: "content_not_available_in_your_country"){
                    self.alertUtility.showAlertDefault(vc: self, message: con)
                }
                else
                {
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "This video is not allowed to play in your country.")
                }
                
            }
            
            if(self.PPVData?.code == 428){
                if let con = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching"){
                    self.alertUtility.showAlertDefault(vc: self, message: con)
                    
                }
                else
                {
                    
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content.")
                    
                }
            }
            if(self.PPVData?.code == 431){
                
    //            let av = self.dataAarray[0].isADV
    //            if av == true{
    //
    //                self.view.makeToast(message: UserDefaults.standard.string(forKey: "no_content")!,backgroundColor: nil,messageColor: UIColor.toast_message_Color())
    //
    //            }
                
            }
            
            if self.PPVData?.code! == 430 || self.PPVData?.code! == 811
            {
                
                // self.dismiss(animated: false, completion: {
                if let con = UserDefaults.standard.string(forKey: "activate_subscription_watch_video"){
                    
                    
                    self.alertUtility.showAlertDefault(vc: self, message: con)
                    
                }
                else
                {
                    
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.")
                    
                }
                
                
            }
        }
    // For sending to payment page
    func sendTopaymentPage(title:String, desc:String){
        self.showPaymentPageAlert = false
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        
        var purchaseButtonTitle = "Purchase"
        if let con =  UserDefaults.standard.string(forKey: "purchase"){
            purchaseButtonTitle = con
        }
        var btnok:String = "Ok"
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            btnok = con
        }
        // Create the alert controller
        let alertController = UIAlertController(title: title,
                                                message: desc,
                                                preferredStyle: .alert)
        
        alertController.addAction(UIAlertAction(title: purchaseButtonTitle ,
                                                style: .default,
                                                handler: {(alert: UIAlertAction!) in
                            
            self.showPaymentPageAlert = true
            
            let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                destination.page = "afterClickDownload"
            }
            else if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                destination.page = "guestUser"
            }
            
            destination.isMultipartContent = (self.is_parent == "" || self.is_parent == "0") ? false : true
            destination.singlePartUUID = self.contentUuid
            destination.contentName = self.name
            destination.structureUuid = self.structureUuid

            /*
            if self.appd.multipartUUIDDict.count >= 2{
                self.appd.multipartUUIDDict[2] = self.dataAarray[0].contentUuid
            }else if self.appd.multipartUUIDDict.count == 1{
                self.appd.multipartUUIDDict[1] = self.dataAarray[0].contentUuid
            }else{
                self.appd.multipartUUIDDict[0] = self.dataAarray[0].contentUuid
            }
            */
           
            //self.appd.muvi_id = self.muvi_uniq_id
            //self.appd.season_id = self.season_id
            self.appd.stream_unique_id = ""//self.movie_stream_uniq_id
            
            
            let navBar = UINavigationController(rootViewController: destination)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false)
        }))
        
        let cancelAction = UIAlertAction(title: btnok, style:.cancel) {
            UIAlertAction in
        }
        alertController.addAction(cancelAction)
        
        self.present(alertController, animated: true, completion: nil)
    }
    
    func playChildAudio(audioData: AudioPlayerModel) {
        self.appd.currentQueue.removeAll()
        
        let currentSong = QueueModel(name: self.name, permalink: audioData.contentUniqID ?? "", movieStreamID: audioData.contentUniqID ?? "", movieStreamUniqID: audioData.contentUniqID ?? "", uniq_id: audioData.contentUniqID ?? "", posterUrl: self.posterUrl, bannerUrl: self.bannerUrl, content_types_id: "2", cast: "", 0, isLive: 0)
        
        self.appd.currentQueue.append(currentSong)
        
        self.appd.content_uniq_id = audioData.contentUniqID ?? ""
        self.appd.stream_uniq_id = audioData.contentUniqID ?? ""
    
        let aodResumeTime = self.appd.aod_resumeTime
        if aodResumeTime > 0.0 {
            self.appd.resumePlay = true
        }
        appd.aodPlaying = true
       
        //Close video player before audio player plays
        if self.appd.pictureInPictureController != nil {
            if self.appd.pictureInPictureController.isPictureInPictureActive {
                appd.stopPIP = true
                self.appd.pictureInPictureController.stopPictureInPicture()
            }
        }
        
        AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
      
        self.subView.isHidden = false
        self.audioMiniheit.constant = 60
        self.collectionViewBtmConstraint.constant = 62
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        
        initialViewcontroller.posterUrl = self.posterUrl
        initialViewcontroller.bannerUrl = self.bannerUrl
        initialViewcontroller.name = self.name
        initialViewcontroller.genre = self.appd.genre
        
        let def = UserDefaults.standard
        def.setValue("no", forKey: "comingNow")
        
        def.synchronize()
        
        addChild(initialViewcontroller)
        
        initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
        self.subView.addSubview(initialViewcontroller.view)
        
        NSLayoutConstraint.activate([
            initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
            initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
            initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
            initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
        ])
        
        initialViewcontroller.didMove(toParent: self)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
    }
    
    /// This function is used to get the details of a Particular Video Content.
    ///
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - contentUuid: It identifies the stream uniq id for the video.
    /*open func getVideoDetails(_ muvi_uniq_id:String, _ contentUuid: String) {
        
    }
    */
    open func getVideoDetails(_ muvi_uniq_id:String, _ contentUuid: String)
    {
        if self.isInternetAvailable {
            ApiGateway.shared.getVideoMediaDetails(self.contentUuid) { (output, error) in
                self.activityIndicator.stopAnimating()
                if let output = output {
                    //let x = MuviPlayerModel()
                    MuviPIPVideoPlayer.shared.destroy()
                    AudioPlayerManager.shared.pause()
                    //Close video player before audio player plays
                    if self.appd.pictureInPictureController != nil {
                        if self.appd.pictureInPictureController.isPictureInPictureActive {
                            self.appd.stopPIP = true
                            self.appd.pictureInPictureController.stopPictureInPicture()
                        }
                    }
                    //// Audio
                    if output.data?.mediaDetails?.contentAssetType == 2{
                        print("AOD output:", output)
                        
                        let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        audioModel?.contentUniqID = self.contentUuid
                        audioModel?.parentContentName = self.name
                        self.appd.aod_resumeTime = Double(audioModel?.resumeTime ?? 0.0)
                        
                        if Double(audioModel?.resumeTime ?? 0.0) >= Double(audioModel?.duration?.secondFromString ?? Int(0.0)) {
                            self.appd.aod_resumeTime = 0.0
                        }
                        
                        self.played_length = "\(audioModel?.resumeTime)"
                        self.playChildAudio(audioData: audioModel ?? AudioPlayerModel())
                       
                    } else {
                        // Video
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        contentData?.contentUniqID = self.contentUuid
                        
                        self.videoData = contentData
                        //                        self.videoData?.duration = self.videoDurations ?? "00:00"
                        self.videoData?.duration = output.data?.mediaDetails?.videoDetails?.duration ?? "00:00"
                        //self.videoData = contentData
                        self.appd.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                        
                        print("MYVIDEODATA:-(self.videoData)")
                        self.movieUrl = self.videoData?.hls_url
                        self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                        self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                        self.appd.chromeCast_title = self.name ?? ""
                        // self.licenseUrl = self.videoData?.licenseUrl!
                        
                        if UserDefaults.standard.string(forKey: "resume_watch_status") == "1"{
                            self.played_length = (self.videoData?.played_length) ?? ""
                            self.isResume = true
                        }else{
                            self.played_length = "0"
                            self.isResume = false
                        }
                        
                        self.movieUrls = (self.videoData?.videoUrl)!
                        
                        let defauls = UserDefaults.standard
                        defauls.set(self.videoData?.download_status, forKey: "download_status")
                        defauls.synchronize()
                        
                        self.played_length = (self.videoData?.played_length)!
                        
                        if self.videoData?.thirdparty_url != "" {
                            
                            if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))!{
                                
                                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                                let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
                                let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                                destination.thirdparty_url = self.videoData?.thirdparty_url
                                navCon.modalPresentationStyle = .fullScreen
                                self.present(navCon, animated: true, completion: nil)
                                
                            }
                            else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))!{
                                
                                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                                let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer
                                
                                vc.titleNav = "HTML Player"
                                vc.movieUrl = self.videoData?.thirdparty_url
                                
                                let navigationController = UINavigationController(rootViewController: vc)
                                navigationController.modalPresentationStyle = .fullScreen
                                self.present(navigationController, animated: true, completion: nil)
                                
                            }else{
                                if let con = UserDefaults.standard.string(forKey:"play_all_thirdparty_video_msg")
                                {
                                    self.alertUtility.showAlertDefault(vc: self, message: con)
                                    
                                }else{
                                    
                                    self.alertUtility.showAlertDefault(vc: self, message: "This video can't be played")
                                }
                            }
                        }
                        else {
                            
                            let playerData = self.videoData
                            playerData?.parentContentName = self.name
                            playerData?.childContentName = self.name
                            //                            playerData?.duration = self.videoData?.duration ?? ""
                            playerData?.contentStory = self.story ?? ""
                            self.playVideo(with: self.videoData ?? MuviPlayerModel())
                        }
                    }
                } else {
                    
                }
            }
            
        }
    }
    /// This method is used to play the video
    /// - Parameters:
    ///   - data: Player Details Data
    ///   - isTrailer: Indicate that the video is trailer or not
    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false, funcName: String = #function) {
        print("#### \(funcName)")
        if self.appd.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected {
            let playerViewController = MuviPlayerViewController.shared
           playerViewController.muviPlayerData = data
            playerViewController.isComingFromOffline = false
//           playerViewController.code = self.PPVData?.code ?? 0
           playerViewController.modalPresentationStyle = .fullScreen
            
            DispatchQueue.main.async {
                self.present(playerViewController, animated: true) {
                    playerViewController.initializePlayer()
                }
            }
            
        }
        else{
//            self.streamToDevice(data.videoUrl!, isTrailer: isTrailer)
        }
    }
    
    
        
    // MARK :- CollectionView Delegates
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int
    {
        return self.titles.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell
    {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ViewAllControllerCell", for: indexPath) as! ViewAllControllerCell
        
        cell.searchViewModel = self.titles[indexPath.row]
        
        let allowedLabel = getContentLevel(structureUuid: self.titles[indexPath.item].structureUuid)
        
        if allowedLabel == 3 && self.titles[indexPath.item].contentAssetType == 2 {
            if (self.titles[indexPath.item].isParent == 0 && self.titles[indexPath.item].contentLevel == 2) && self.titles[indexPath.item].contentParentUuid != nil {
                cell.playIconOnCell.isHidden = false
            } else {
                cell.playIconOnCell.isHidden = true
            }
        }
        else if allowedLabel == 2 && self.titles[indexPath.item].contentAssetType == 2 {
            if self.titles[indexPath.item].isParent == 0 && self.titles[indexPath.item].contentParentUuid != nil{
                cell.playIconOnCell.isHidden = false
            } else {
                cell.playIconOnCell.isHidden = true
            }
        }else{
            cell.playIconOnCell.isHidden = true
        }
        
        /*
        if self.titles[indexPath.item].isParent == 0 && self.titles[indexPath.item].contentParentUuid != nil && self.titles[indexPath.item].contentAssetType == 2 {
            cell.playIconOnCell.isHidden = false
        } else {
            cell.playIconOnCell.isHidden = true
        }
        */
        
        return cell
    }
//    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
//
//        if !willSearchStop{
//            if(indexPath.row == self.titles.count - 1) && (!(self.searchBar.text?.isEmpty)!)
//            {
//                self.firstSearch = false
//                self.refreshView()
//            }
//        }
//
//    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath){
        self.appd.multipartUUIDDict.removeAll()
//        appd.fromSearchPage = true
//        appd.isParent_fromSearch = "\(self.titles[indexPath.row].isParent)"
//        appd.rootPath = self.titles[indexPath.row].path
//        appd.rootParentUuid_fromSearch = self.titles[indexPath.row].rootParentUuid
//        appd.contentParentUuid_fromSearch = self.titles[indexPath.row].contentParentUuid ?? ""
//        appd.contentUuid_fromSearch = self.titles[indexPath.row].contentUuid
//        appd.structureUuid_fromSearch = self.titles[indexPath.row].structure_uuid
       
        if self.titles.count <= 0 {
            return
        }
        
        else if self.titles[indexPath.row].isParent == 0 && self.titles[indexPath.row].contentParentUuid != nil && self.titles[indexPath.row].contentAssetType == 1{
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
            let permalink = self.titles[indexPath.row].contentUuid
            destination.name = self.titles[indexPath.row].displayName
            destination.story = self.titles[indexPath.row].story
            destination.permalink = permalink
            destination.Isparent = "\(self.titles[indexPath.row].isParent)"
            destination.content_types_id = self.titles[indexPath.row].content_types_id
            destination.pageName = "SearchPage"
            destination.parentContentUuid = self.titles[indexPath.row].contentParentUuid ?? ""
            destination.structureUuid =  self.titles[indexPath.row].structure_uuid ?? ""
            
            //--Anu
            let selectedContentLevel = getContentLevel(structureUuid: self.titles[indexPath.row].structure_uuid)
            
            //3-level
            if selectedContentLevel == 3 {
                //Root parent content
                if self.titles[indexPath.row].contentLevel == 0 {
                    self.appd.multipartUUIDDict[0] = self.titles[indexPath.row].rootParentUuid
                    destination.structureUuid = self.titles[indexPath.row].structure_uuid
                    destination.Isparent = "1"
                }
                //Parent content
                else if self.titles[indexPath.row].contentLevel == 1 {
                    self.appd.multipartUUIDDict[0] = self.titles[indexPath.row].rootParentUuid
                    self.appd.multipartUUIDDict[1] = self.titles[indexPath.row].contentUuid
                    destination.structureUuid =  self.titles[indexPath.row].structure_uuid
                    destination.Isparent = "1"
                }
                //Child content
                else if self.titles[indexPath.row].contentLevel == 2 {
                    self.appd.multipartUUIDDict[0] = self.titles[indexPath.row].rootParentUuid
                    self.appd.multipartUUIDDict[1] = self.titles[indexPath.row].contentParentUuid
                    self.appd.multipartUUIDDict[2] = self.titles[indexPath.row].contentUuid
                    destination.structureUuid =  self.titles[indexPath.row].structure_uuid
                    destination.Isparent = "1"
                }
            }
            
            self.navigationController?.pushViewController(destination, animated: false)
        }
        
        else if self.titles[indexPath.row].isParent == 0 && self.titles[indexPath.row].contentParentUuid != nil && self.titles[indexPath.row].contentAssetType == 2{
            
            let allowedLabel = getContentLevel(structureUuid: self.titles[indexPath.item].structureUuid)
            
            //Parent content do not have child content
            if allowedLabel == 3 {
                if self.titles[indexPath.item].contentLevel != 2 {
                    let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                    destination.Isparent = self.titles[indexPath.row].isParent
                    destination.permalink = self.titles[indexPath.row].contentUuid
                    //destination.ParentContentListForDownload = self.ParentContentList
                    destination.posterurl = self.titles[indexPath.row].bannerImage
                    destination.episodePosterUrl = ""//arr[indexPath.row].poster_url
                    destination.name = self.titles[indexPath.row].movieName
                    // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
                    self.appd.multipartUUIDDict[1] = self.titles[indexPath.row].contentUuid
                    self.navigationController?.pushViewController(destination, animated: false)
                    return
                }
            }
            
            if appd.aodPlaying {
                appd.aodNextContentSelected = true
            }
            
            self.playEndLevelChild(searchContent: self.titles[indexPath.row])
        }
        
        else if self.titles[indexPath.row].isParent == 1 && self.titles[indexPath.row].contentAssetType == 1{
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let destination = storyBoard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as? EpisodeDetailsSingle
            destination?.permalink = self.titles[indexPath.row].contentUuid
            destination?.permalinkForFollow = self.titles[indexPath.row].contentUuid
            destination?.name = self.movieName
            destination?.pageName = "SearchPage"
            self.navigationController?.pushViewController(destination!, animated: false)
        }
        
        else if self.titles[indexPath.row].contentAssetType == 2{ //(self.titles[indexPath.row].content_types_id) == "6"
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            destination.permalink = self.titles[indexPath.row].contentUuid
            destination.Isparent = self.titles[indexPath.row].isParent
            destination.pageName = "SearchPage"
            print("----> ", self.titles[indexPath.row])
            destination.structureUuid =  self.titles[indexPath.row].structure_uuid
            
            //--Anu
            let selectedContentLevel = getContentLevel(structureUuid: self.titles[indexPath.row].structure_uuid)
            
            //3-level
            if selectedContentLevel == 3 {
                //Root parent content
                if self.titles[indexPath.row].contentLevel == 0 {
                    self.appd.multipartUUIDDict[0] = self.titles[indexPath.row].rootParentUuid
                    self.appd.multipartUUIDDict[1] = self.titles[indexPath.row].contentParentUuid
                    self.appd.multipartUUIDDict[2] = self.titles[indexPath.row].contentUuid
                    destination.structureUuid =  self.titles[indexPath.row].structure_uuid
                    destination.Isparent = 1
                }
                //Parent content
                else if self.titles[indexPath.row].contentLevel == 1 {
                    self.appd.multipartUUIDDict[0] = self.titles[indexPath.row].rootParentUuid
                    self.appd.multipartUUIDDict[1] = self.titles[indexPath.row].contentUuid
                    destination.structureUuid =  self.titles[indexPath.row].structure_uuid
                    destination.Isparent = 1
                }
            }
            
            self.navigationController?.pushViewController(destination, animated: false)
        }
       
        else{
            //Single part content
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
            let permalink = self.titles[indexPath.row].contentUuid
            destination.name = self.titles[indexPath.row].displayName
            destination.story = self.titles[indexPath.row].story
            destination.permalink = permalink
            destination.pageName = "SearchPage"
            destination.content_types_id = self.titles[indexPath.row].content_types_id
            destination.Isparent = "\(self.titles[indexPath.row].isParent)"
            self.navigationController?.pushViewController(destination, animated: false)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 3, left: 0, bottom: 3, right: 0)
    }
    
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 3.0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout
        collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 6.0
    }
    
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let columns: CGFloat = UIDevice.current.userInterfaceIdiom == .pad
            ? (isPotrait ? 5 : 3) : (isPotrait ? 3 : 2)
        let insets = self.collectionView(collectionView, layout: collectionViewLayout, insetForSectionAt: indexPath.section)
        let spacing = self.collectionView(collectionView, layout: collectionViewLayout, minimumInteritemSpacingForSectionAt: indexPath.section)
        let availableWidth = collectionView.bounds.width
            - collectionView.adjustedContentInset.left - collectionView.adjustedContentInset.right
            - insets.left - insets.right - spacing * (columns - 1)
        let scale = max(1, collectionView.traitCollection.displayScale)
        // Leave one pixel per row so fractional widths cannot wrap the last column.
        let width = max(1, floor((availableWidth - 1 / scale) / columns * scale) / scale)
        let aspectRatio = imageSizeWidth > 0 ? imageSizeHeight / imageSizeWidth : 10.0 / 7.0
        return CGSize(width: width, height: width * aspectRatio)
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        self.searchBar.resignFirstResponder()
    }
    
    override func didRotate(from fromInterfaceOrientation: UIInterfaceOrientation) {
        self.collectionView.reloadData()
    }
    /// refreshView : function for refresh the Current View
    /// - Returns: Void
    func refreshView()
    {
        
        if self.noInternetView != nil{
            self.noInternetView.isHidden = true
        }
        if self.isInternetAvailable {
            
            
            if(self.titles.count == 0)
            {
                offsetNumber = 1
                self.titles.removeAll()
            }
            else
            {
                self.offsetNumber = self.offsetNumber + 1
                
            }
 
            self.callForSearchContent()
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
        
    }
}

extension SearchViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        self.startSearch()
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }

}

extension SearchViewController {
    
    // Getting Purchase details for subscription
    func getPurchaseDetailsSubscription(title:String, desc:String,code:Int){
        self.activityIndicator.startAnimating()
        
        var countryCode = "IN"
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
         
        ApiGateway.shared.getSubScriptionPlans() { output, error in
            DispatchQueue.main.async {
                if let output = output {
                        self.activityIndicator.stopAnimating()
                        self.appd.subscriptionPlans.removeAll()
                        SubscriptionService.shared.externalIds.removeAll()
                        
                        let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                            PlanListModel(planList: $0)
                        })
                        self.appd.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())
                        
                        // Get all subscription plans external ids
                        let externalIds = output.subscriptionPlans?.subscriptionPlansList?.compactMap({ return
                            $0.externalPlanId
                        })

                        if externalIds != nil {
                            SubscriptionService.shared.externalIds = externalIds ?? []
                        }
                        else {
                            SubscriptionService.shared.externalIds = []
                        }
                   
                        // Get all ppv plans
                        self.callppvListApi()
                    
                        if self.showPaymentPageAlert{
                            self.sendTopaymentPage(title: title, desc: desc)
                        }
                } else if let error = error {
                        self.activityIndicator.stopAnimating()
                        self.showPurchaseAlert(code: error.errorCode)
                }
            }
        }
    }
    
    func updateContentData() {
        if appd.fromSearchPage == true {
            //Parent Content - level 1
            if appd.isParent_fromSearch == "1" && !appd.rootPath.isEmpty && appd.contentParentUuid_fromSearch == appd.rootParentUuid_fromSearch {
                print("Parent Content - level 1")
                self.is_parent = "1"
                self.appd.multipartUUIDDict[0] = appd.rootParentUuid_fromSearch
                self.appd.multipartUUIDDict[1] = appd.contentUuid_fromSearch
            }
            //Child Content - level 2
            else if appd.isParent_fromSearch == "0" && !appd.rootPath.isEmpty && appd.contentParentUuid_fromSearch != appd.rootParentUuid_fromSearch {
                print("Child Content - level 2")
                self.is_parent = "1"
                self.appd.multipartUUIDDict[0] = appd.rootParentUuid_fromSearch
                self.appd.multipartUUIDDict[1] = appd.contentParentUuid_fromSearch
                self.appd.multipartUUIDDict[2] = appd.contentUuid_fromSearch
                getStructureUuid(parentUuid: appd.rootParentUuid_fromSearch) { status in
                    if status {
                        self.structureUuid = self.appd.structureUuid_fromSearch
                    }
                    else {
                        self.structureUuid = ""
                    }
                }
                
            }
        }
    }
    
    func callppvListApi(){
        var countryCode = "IN"
        
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
       
        var ppvPlanListInput : PpvPlanListInput!
      
        if self.is_parent == "0" || self.is_parent == ""{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.contentUuid, contentType: 1, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
        else{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.appd.multipartUUIDDict[0] ?? "", contentType: 2, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
        
        ApiGateway.shared.getPPVPlans(input: ppvPlanListInput) { output, error in
            DispatchQueue.main.async {
                if let output = output {

                    self.activityIndicator.stopAnimating()
                    self.appd.unsubscribedPPVPlans.removeAll()
                    self.appd.subscribedPPVPlans.removeAll()
                    let ppvPlanList:[PpvPlansList] = (output.ppvPlans?.ppvPlansList)!
                  
                    if self.self.is_parent == "0" || self.is_parent == "" {
                            for ppvPlan in ppvPlanList{
                                let unsubscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 0}
                                let subscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 1}
                                var subscribedPlanArr = [PPVPlanListModel]()
                                var unSubscribedPlanArr = [PPVPlanListModel]()
                                
                                if unsubscribePpvPlans!.count > 0{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_unsub"
                                    
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: unsubscribePpvPlans![0].pricingUuid!, price_for_content: unsubscribePpvPlans![0].price!, is_show: 0, currency_id: "", country_code: unsubscribePpvPlans![0].countryCode!, currency_code: unsubscribePpvPlans![0].currencyCode!, currency_symbol: unsubscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: unsubscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if subscribePpvPlans!.count > 0{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_sub"
                                    
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: subscribePpvPlans![0].pricingUuid!, price_for_content: subscribePpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subscribePpvPlans![0].countryCode!, currency_code: subscribePpvPlans![0].currencyCode!, currency_symbol: subscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid!: "",planLevel: subscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if subscribedPlanArr.count > 0{
                                    self.appd.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                                if unSubscribedPlanArr.count > 0{
                                    self.appd.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                            }
                        }
                    
                        if self.is_parent == "1"{
                            let levelDict = self.getLevelStructure(structureUuid: self.structureUuid) //self.callContentSettingsAPI()
                            for ppvPlan in ppvPlanList{
                                let parentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 0}
                                let parentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 1}
                                let subParentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 0}
                                let subParentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 1}
                                let childUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 0}
                                let childSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 1}
                               
                                var subscribedPlanArr = [PPVPlanListModel]()
                                var unSubscribedPlanArr = [PPVPlanListModel]()
                                
                                if parentUnsubPpvPlans!.count > 0 && levelDict[0] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_unsub"
                                  
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentUnsubPpvPlans![0].pricingUuid!, price_for_content: parentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: parentUnsubPpvPlans![0].countryCode!, currency_code: parentUnsubPpvPlans![0].currencyCode!, currency_symbol: parentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_show_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_sub"
                                   
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_show_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if subParentUnsubPpvPlans!.count > 0 && levelDict[1] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_unsub"
                                    
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentUnsubPpvPlans![0].pricingUuid!, price_for_content: subParentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: subParentUnsubPpvPlans![0].countryCode!, currency_code: subParentUnsubPpvPlans![0].currencyCode!, currency_symbol: subParentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_season_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if subParentSubPpvPlans!.count > 0 && levelDict[1] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_sub"
                                    
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentSubPpvPlans![0].pricingUuid!, price_for_content: subParentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subParentSubPpvPlans![0].countryCode!, currency_code: subParentSubPpvPlans![0].currencyCode!, currency_symbol: subParentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_season_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if childUnsubPpvPlans!.count > 0 && levelDict[2] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_unsub"
                                    
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childUnsubPpvPlans![0].pricingUuid!, price_for_content: childUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: childUnsubPpvPlans![0].countryCode!, currency_code: childUnsubPpvPlans![0].currencyCode!, currency_symbol: childUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_episode_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if childSubPpvPlans!.count > 0 && levelDict[2] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_sub"
                                   
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childSubPpvPlans![0].pricingUuid!, price_for_content: childSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: childSubPpvPlans![0].countryCode!, currency_code: childSubPpvPlans![0].currencyCode!, currency_symbol: childSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_episode_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if subscribedPlanArr.count > 0{
                                    self.appd.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                                if unSubscribedPlanArr.count > 0{
                                    self.appd.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                            }
                        }
                        
                        if self.showPaymentPageAlert{
                            self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.")
                        }
                
                } else if let error = error {
                        self.activityIndicator.stopAnimating()
                }
            }
        }
    }
    
    func callContentSettingsAPI() -> [Int:String]{
        var levelDict = [Int:String]()
        let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
        if let levelConfigData = levelConfigCacheData  {
        do {
           let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)

            let levelConfigHeading = levelConfigData.data?.contentSettings
            for i in 0..<(levelConfigHeading?.levelStructures!.count)!{
                let levelStructures = levelConfigHeading?.levelStructures![i]

                print("---> \(self.structureUuid) == \(levelStructures?.structureUuid)")
                if self.structureUuid == levelStructures?.structureUuid{
                   for j in 0..<(levelStructures?.levelStructureDetail?.count)!{
                       print("--- \(levelDict[(levelStructures?.levelStructureDetail?[j].level)!]) == \(levelStructures?.levelStructureDetail?[j].levelName)")
                       levelDict[(levelStructures?.levelStructureDetail?[j].level)!] = levelStructures?.levelStructureDetail?[j].levelName
                    }
                }
            }

            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return levelDict
    }
    
    func getStructureUuid(parentUuid: String, postCompleted: @escaping (Bool) -> Void) {
        ApiGateway.shared.getAllChildContentList(parentUuid: parentUuid, page: 1, perPage: Utility.shared.perPageContent) { output, response, currentPage, error in
            DispatchQueue.main.async {
                if let output = output, let response = response {
                    self.structureUuid = output.childList?.childList?.structureUuid ?? ""
                    if currentPage == 1 {
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.childList.value + parentUuid, cacheJson: response)
                    }

                    if self.structureUuid.isEmpty {
                        postCompleted(false)
                    }
                    postCompleted(true)
                } else if let error = error {
                    postCompleted(false)
                }
            }
        }
    }
}
