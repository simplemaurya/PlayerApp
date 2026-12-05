//
//  PartnerDetailsPageViewController.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 25/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PartnerDetailsPageViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    var segmentedControl = UISegmentedControl()
    var partnerViewModel = ContentPartnerViewModel()
    var shimmer: ContentPartnerShimmer!
    var noInternetView : PhoenixNoInternetView!
    var isInternetAvailable: Bool = false
    var willStop: Bool = false
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var window: UIWindow!
    var refreshControll : UIRefreshControl = UIRefreshControl()
    var navController:ActionBarNavController!
    var alertUtility = AlertUtility()
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var selectedSegment = 0
    var contentPartner : ContentPartnerModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setCallBacks()
        setUpView()
        initialSetup()
       
        tableView.estimatedRowHeight = 144.5
        tableView.rowHeight = UITableView.automaticDimension
        if #available(iOS 15.0, *) {
              tableView.sectionHeaderTopPadding = 0
         }
        view.backgroundColor = .appbackgroundColor()
        tableView.backgroundColor = .appbackgroundColor()
//        let nib = UINib(nibName: "ContentPartnerDetailView", bundle: nil)
//        tableView.register(nib, forHeaderFooterViewReuseIdentifier: "ContentPartnerDetailView")
        
    }

    override func viewWillAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.setUpNavigationBarMenu()
        if MuviTemplate.shared.activeTemplate == .Phoenix {
          if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
          }
        } else if MuviTemplate.shared.activeTemplate == .Raiden {
          if let tabBarController = self.tabBarController as? RaidenTabbarViewController{
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
          }
        }
    }
    //MARK: - Setup Views
    func setUpView() {
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
          let appWindow =  UIApplication.shared.keyWindow!
          self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
          appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        
        self.isInternetAvailable = Reachability.isConnectedToNetwork()   
    }
    
    func initialSetup(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.setBackgroundColor()
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        self.navigationItem.leftBarButtonItem = self.setNavigation(title:targetName)
        self.navigationItem.removeBarButtonGlass()
        self.changeStatusBarStyle()
        
        self.tableView.backgroundColor = .clear
        if #available(iOS 15.0, *) {
              tableView.sectionHeaderTopPadding = 0
         }
        self.appD.currentWindowPIP = UIApplication.shared.keyWindow
        
        // Add Refresh Control to Table View
//        if #available(iOS 10.0, *) {
//            tableView.refreshControl = refreshControll
//        } else {
//            tableView.addSubview(refreshControll)
//        }
        
        if tableView.responds(to: #selector(getter: UIView.layoutMargins)) {
            tableView.estimatedRowHeight = 144.5
            tableView.rowHeight = UITableView.automaticDimension
        }
        // Shimmer View
        shimmer = ContentPartnerShimmer(frame: self.view.bounds)
        self.view.addSubview(shimmer)

//        tableView.infiniteScrollIndicatorMargin = 0
//        tableView.infiniteScrollTriggerOffset = 500
        
//        let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
//        indicatorView.startAnimating()
//        self.tableView.infiniteScrollIndicatorView = indicatorView
//        self.tableView.infiniteScrollIndicatorView?.backgroundColor = .clear
        
        // Set custom trigger offset
        self.tableView.infiniteScrollIndicatorMargin = 40
        self.tableView.infiniteScrollTriggerOffset = 500
        
        tableView.addInfiniteScroll { [weak self] (tableView) -> Void in
            self?.partnerViewModel.getContentList(contentPartner: self?.contentPartner ?? ContentPartnerModel(),refreshControllIsrefreshing: self?.refreshControll.isRefreshing ?? false)
        }
        // load initial data
        tableView.beginInfiniteScroll(false)
        self.tableView.isUserInteractionEnabled = true
        
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_PARTNER_ABOUTUS_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_PARTNER_ABOUTUS_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_CATEGORY_CONTENTLIST_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_CATEGORY_CONTENTLIST_CELL)
        self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        tableView.separatorColor = .clear
        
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
    
    //MARK: - Setup Navigation Bar Menu
    func setUpNavigationBarMenu() {
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        self.navigationController?.navigationBar.backgroundColor = .clear
        self.setBackgroundColor()
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(contentPartner?.name, for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }

    //MARK: - Call Backs For Home Page
    func setCallBacks(){
        
        //MARK: - Reload Home Table View
        partnerViewModel.reloadTableview = { success in
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }
        
        //MARK: - Start and Stop Activity Indicator
        partnerViewModel.showActivityIndicator = { suceess in
            if suceess {
                ProgressIndicator.shared.activityIndicator.startAnimating()
            } else {
                ProgressIndicator.shared.activityIndicator.stopAnimating()
            }
        }
        
        //MARK: - Show and Hide Shimmer Call Back
        partnerViewModel.shimmeringEffect = { success in
            if success {
                self.shimmer.startShimmeringEffect()
            } else{
                self.shimmer.stopShimmeringEffect()
            }
        }
        
        //MARK: - End Refresh
        partnerViewModel.endRefreshing = { success in
            DispatchQueue.main.async {
                self.refreshControll.endRefreshing()
            }
            
        }
        
        //MARK: - Finish Infinite Scroll Call Back
        partnerViewModel.finishInfiniteScroll = { success in
            DispatchQueue.main.async {
                self.tableView.finishInfiniteScroll()
            }
        }
        
        //MARK: - Show Alert Call Back
        partnerViewModel.showAlert = { message in
            self.alertUtility.showAlertDefault(vc: self, message: message)
        }
        
        //MARK: - Send To Payment Page Call Back
        partnerViewModel.sendTopaymentPage = { title, desc in
            
        }
        
        //MARK: - Show Toast call Back
        partnerViewModel.makeToast = { message in
            self.view.makeToast(message: message,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
        }
        
        //MARK: - No Internet Call Back
        partnerViewModel.noInternet = { success in
            if success {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                    self.tableView.isScrollEnabled = false
                    self.tableView.isUserInteractionEnabled = false
                }
            } else {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = true
                    self.tableView.isScrollEnabled = true
                    self.tableView.isUserInteractionEnabled = true
                }
            }
        }
    }
}

extension PartnerDetailsPageViewController:UITableViewDelegate,UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            return 0
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 1 && segmentedControl.selectedSegmentIndex == 0{
//            let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_CATEGORY_CONTENTLIST_CELL, for: indexPath) as! PhoenixCategoryContentListTableViewCell
//            cell.contentList = self.partnerViewModel.contentListModel
//            cell.backgroundColor = UIColor.clear
//            return cell
            let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_PARTNER_TABLEVIEW_CELL, for: indexPath) as! ContentPartnerMinisTableViewCell
            cell.contentList = self.partnerViewModel.contentListModel
            cell.delegateDetailsPage = self
            return cell
        }else if indexPath.section == 1 && segmentedControl.selectedSegmentIndex == 1{
            let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_PARTNER_ABOUTUS_CELL, for: indexPath) as! PhoenixContentPartnerAboutUsCell
            cell.selectionStyle = .none
            cell.descriptionText.text = self.contentPartner?.about
            if self.contentPartner?.about == "" || self.contentPartner?.about == nil{
                cell.descriptionHeading.isHidden = true
            }
            cell.joiningDate.text =  "\(LanguageTranslation.shared.getLangString(key: LanguageKey.JOINED)) \(self.formatDate(date: self.contentPartner?.createdDate))"
            return cell
        }else{
            let tableviewCell = UITableViewCell()
            tableviewCell.backgroundColor = .appbackgroundColor()
            return tableviewCell
        }
        
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 0{
            let header = ContentPartnerDetailView(frame: CGRectMake(0, 0, UIScreen.main.bounds.size.width, 230))
            header.backgroundColor = .appbackgroundColor()
            header.companyNameLabel.text = contentPartner?.name
            header.followersVideoDetailsLbl.text = self.partnerViewModel.totalContents > 1 ? "\(self.partnerViewModel.totalContents) \(LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENTS))" : "\(self.partnerViewModel.totalContents) \(LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT))"
            
            let profileImageUrl = contentPartner?.profileImageUrl ?? ""
            if profileImageUrl == "" {
                header.partnerProfileImageview.backgroundColor = UIColor.placeHolderColor()
                header.partnerProfileImageview.image = UIImage(named: "partnerProfile")
                header.partnerProfileImageview.tintColor = UIColor.textColor()
            } else {

                header.partnerProfileImageview.kf.setImage(with: URL(string: profileImageUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {

                        print("Error: \(error)")
                        header.partnerProfileImageview.backgroundColor = UIColor.placeHolderColor()
                        header.partnerProfileImageview.image = UIImage(named: "partnerProfile")
                        header.partnerProfileImageview.tintColor = UIColor.textColor()
                    }else  if image == nil {

                        header.partnerProfileImageview.backgroundColor = UIColor.placeHolderColor()
                        header.partnerProfileImageview.image = UIImage(named: "partnerProfile")
                        header.partnerProfileImageview.tintColor = UIColor.textColor()

                    }
                    else  if image != nil {
                        header.partnerProfileImageview.contentMode = .scaleAspectFill
                        header.partnerProfileImageview.backgroundColor = UIColor.clear

                    }
                })

            }
            
            let coverImageUrl = contentPartner?.coverImageUrl ?? ""
            if coverImageUrl == "" {
                header.coverImageView.backgroundColor = UIColor.placeHolderColor()
                header.coverImageView.image = UIImage(named: "partnerdummyheader")
                header.coverImageView.tintColor = UIColor.textColor()
            } else {

                header.coverImageView.kf.setImage(with: URL(string: coverImageUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {

                        print("Error: \(error)")
                        header.coverImageView.backgroundColor = UIColor.placeHolderColor()
                        header.coverImageView.image = UIImage(named: "partnerdummyheader")
                        header.coverImageView.tintColor = UIColor.textColor()
                    }else  if image == nil {

                        header.coverImageView.backgroundColor = UIColor.placeHolderColor()
                        header.coverImageView.image = UIImage(named: "partnerdummyheader")
                        header.coverImageView.tintColor = UIColor.textColor()

                    }
                    else  if image != nil {
                        header.coverImageView.contentMode = .scaleAspectFill
                        header.coverImageView.backgroundColor = UIColor.clear

                    }
                })

            }
            return header
            
//            let view = self.tableView.dequeueReusableHeaderFooterView(withIdentifier: "ContentPartnerDetailView")  as! ContentPartnerDetailView
//                    return view
        }else{
            let viewHeader = UIView(frame: CGRectMake(0, 0, 200, 50))
            
            let items = [LanguageTranslation.shared.getLangString(key: LanguageKey.ALL), LanguageTranslation.shared.getLangString(key: LanguageKey.ABOUT_US)]
            segmentedControl = UISegmentedControl(items: items)
            segmentedControl.frame = CGRect(x: 10, y: 0, width: viewHeader.bounds.width, height: viewHeader.bounds.height)
            segmentedControl.addTarget(self, action: #selector(self.segmentControlValueChanged), for: .valueChanged)
            segmentedControl.selectedSegmentIndex = selectedSegment
           // segmentedControl.removeBorder()
            segmentedControl.addUnderlineForSelectedSegment()
           // self.addBorder(segmentedControl)
            let lineView = UIView(frame:CGRectMake(0, viewHeader.bounds.height-3, UIScreen.main.bounds.size.width, 1))
            lineView.backgroundColor = UIColor.textColor().withAlphaComponent(0.1)
            viewHeader.addSubview(segmentedControl)
            viewHeader.addSubview(lineView)
            return viewHeader
        }
        
    }
    
    func formatDate(date: String?) -> String{
        var resultString = ""
        if date != nil && date != ""{
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss.S"
            let date = dateFormatter.date(from: date!)
            dateFormatter.dateFormat = "dd MMM yyyy"
            resultString = dateFormatter.string(from: date!)
            print(resultString)
        }
        return resultString
    }
    
    @objc func segmentControlValueChanged(){
        selectedSegment = segmentedControl.selectedSegmentIndex
        segmentedControl.changeUnderlinePosition()
        self.tableView.reloadRows(at: [IndexPath(row: 0, section: 1)], with: .none)
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0{
            return 270
        }
        else{
            return 60
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1{
            return UITableView.automaticDimension
        }else{
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        if section == 0{
           // (view as! UITableViewHeaderFooterView).contentView.backgroundColor = .appbackgroundColor()
        }else{
            view.backgroundColor = .appbackgroundColor()
        }
    }
    
    //    func addBorder(_ uiSegmentControl: UISegmentedControl){
    //        var upperBorder: CALayer = CALayer()
    //        upperBorder.backgroundColor = UIColor.init(red: 255.0, green:255.0, blue: 255.0, alpha: 1.0).cgColor
    //        upperBorder.frame = CGRect(x: 0, y: Int(ceil(uiSegmentControl.subviews[0].bounds.height))-1, width: Int(floor(uiSegmentControl.bounds.width)), height: 1)
    //        uiSegmentControl.layer.addSublayer(upperBorder)
    //
    //        for i in 0..<uiSegmentControl.subviews.count {
    //
    //            if i == uiSegmentControl.selectedSegmentIndex {
    //                upperBorder = CALayer()
    //                upperBorder.backgroundColor = UIColor.buttonColor().cgColor
    //                upperBorder.frame = CGRect(x: i*Int(ceil(uiSegmentControl.subviews[i].bounds.width)), y: Int(ceil(uiSegmentControl.subviews[i].bounds.height))-1, width: Int(floor(uiSegmentControl.subviews[i].bounds.width)), height: 1)
    //                uiSegmentControl.layer.addSublayer(upperBorder)
    //            }
    //        }
    //    }
}

extension UISegmentedControl{
    func removeBorder(){
        let backgroundImage = UIImage.getColoredRectImageWith(color: UIColor.appbackgroundColor().cgColor, andSize: self.bounds.size)
        self.setBackgroundImage(backgroundImage, for: .normal, barMetrics: .default)
        self.setBackgroundImage(backgroundImage, for: .selected, barMetrics: .default)
        self.setBackgroundImage(backgroundImage, for: .highlighted, barMetrics: .default)

        let deviderImage = UIImage.getColoredRectImageWith(color: UIColor.appbackgroundColor().cgColor, andSize: CGSize(width: 1.0, height: self.bounds.size.height))
        self.setDividerImage(deviderImage, forLeftSegmentState: .selected, rightSegmentState: .normal, barMetrics: .default)
        self.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.descriptionTextColor(),NSAttributedString.Key.font: UIDevice.current.userInterfaceIdiom == .pad ? UIFont.lblHeader().withSize(20) : UIFont.lblHeader().withSize(14)], for: .normal)
        self.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.textColor(),NSAttributedString.Key.font: UIDevice.current.userInterfaceIdiom == .pad ? UIFont.lblHeader().withSize(20) : UIFont.lblHeader().withSize(14)], for: .selected)
      
    }

    func addUnderlineForSelectedSegment(){
        removeBorder()
        let underlineWidth: CGFloat = self.bounds.size.width / CGFloat(self.numberOfSegments)
        let underlineHeight: CGFloat = 2.0
        let underlineXPosition = CGFloat(selectedSegmentIndex * Int(underlineWidth))
        let underLineYPosition = self.bounds.size.height - 4.0
        let underlineFrame = CGRect(x: underlineXPosition + 4, y: underLineYPosition, width: underlineWidth, height: underlineHeight)
        let underline = UIView(frame: underlineFrame)
       // underline.backgroundColor = UIColor(red: 67/255, green: 129/255, blue: 244/255, alpha: 1.0)
        underline.backgroundColor = UIColor.buttonColor()
        underline.tag = 1
        self.addSubview(underline)
        
    }

    func changeUnderlinePosition(){
        guard let underline = self.viewWithTag(1) else {return}
        let underlineFinalXPosition = (self.bounds.width / CGFloat(self.numberOfSegments)) * CGFloat(selectedSegmentIndex)
        UIView.animate(withDuration: 0.1, animations: {
            if self.selectedSegmentIndex == 0{
                underline.frame.origin.x = underlineFinalXPosition + 4
            }
            else{
                underline.frame.origin.x = underlineFinalXPosition - 4
            }
        })
    }
    
}

extension UIImage{

    class func getColoredRectImageWith(color: CGColor, andSize size: CGSize) -> UIImage{
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        let graphicsContext = UIGraphicsGetCurrentContext()
        graphicsContext?.setFillColor(color)
        let rectangle = CGRect(x: 0.0, y: 0.0, width: size.width, height: size.height)
        graphicsContext?.fill(rectangle)
        let rectangleImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return rectangleImage!
    }
}

extension PartnerDetailsPageViewController:CellSelectionDelegate{
   func goToShortsPlayer(contentList:ContentList,sectionId:String){}

    func showNoVideoMessage() {
        //no use
    }
    
    func gotoMiniPlayerPage(destination: UIViewController) {
        //No use
    }
    
    func showAlertMessage(msg: String) {
        //No use
    }
    
    func handleChildContentClickForCategoryCell(content: ContentList) {
      //  self.homePageViewModel.playEndLevelChild(content: content)
    }
    
    func gotoDetailsPage(destination: ActionBarNavController) {
        //This is not used in Phoenix
    }
    
    func gotoDetailsPage(destination: UIViewController) {
        if self.appD.topViewController() != destination{
//            playerViewController.isComingFromPIP = false
            destination.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(destination, animated: true)
        }
    }
    
    func handleChildContentClick(index: Int,section: Int) {
//        if let contentDetails = homePageViewModel.featureSectionData[section].sectionContentList?.contentList?[index] {
//            self.homePageViewModel.playEndLevelChild(content: contentDetails)
//        }
    }
}

// MARK: - This delegate method is used to handle the no internet connection
extension PartnerDetailsPageViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
      if Reachability.isConnectedToNetwork() == true {
            self.willStop = false
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.tableView.isScrollEnabled = true
            self.tableView.isUserInteractionEnabled = true
            //After the Internet - Retry Button Tap
            //Call the API if the Selected Index is 0 or Other
            // Shimmer View
            shimmer = ContentPartnerShimmer(frame: self.view.bounds)
            self.view.addSubview(shimmer)
            self.partnerViewModel.getContentList(contentPartner: self.contentPartner ?? ContentPartnerModel(),refreshControllIsrefreshing: self.refreshControll.isRefreshing ?? false)
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
}

extension PartnerDetailsPageViewController : PhoenixAudioPlayerDelegate {
    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
          if MuviTemplate.shared.activeTemplate == .Phoenix {
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
              return
            }
            tabBarController.audioStickyPlayer.isHidden = false
          } else if MuviTemplate.shared.activeTemplate == .Raiden {
            guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
              return
            }
            tabBarController.audioStickyPlayer.isHidden = false
          }
        }
    }
    
    func isAudioPlaying(status: Bool) {
        
    }
    
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
        
    }
}
