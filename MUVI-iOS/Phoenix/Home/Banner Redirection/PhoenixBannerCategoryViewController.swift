//
//  PhoenixBannerCateogryViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 10/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixBannerCategoryViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    var titleName:String = ""
    var categoryUuid = ""
    var selectedCategoryIndex = 0
    var shimmer: ViewallShimmer!
    var refreshControll : UIRefreshControl = UIRefreshControl()
    let homePageViewModel = HomePageViewModel()
    var playerViewController = PhoenixPlayerViewController.shared
    var xOffsets: [IndexPath: CGFloat] = [:]
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate
    var fromShorts = false

    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableView.register(
            UINib(nibName: Storyboard.PHOENIX_CATEGORY_CONTENTLIST_CELL, bundle: nil),
            forCellReuseIdentifier: Storyboard.PHOENIX_CATEGORY_CONTENTLIST_CELL
        )
        self.tableView.register(
            UINib(nibName: Storyboard.PHOENIX_BANNER_CATEGORY_TABLE_VIEW_CELL, bundle: nil),
            forCellReuseIdentifier: Storyboard.PHOENIX_BANNER_CATEGORY_TABLE_VIEW_CELL
        )

        self.setBackgroundColor()
        self.changeStatusBarStyle()
        self.setupCallBack()
        self.initialSetup()
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
          tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
      return statusBarStyle
    }
    
    func initialSetup(){
        self.homePageViewModel.fromShorts = fromShorts
        shimmer = ViewallShimmer(frame: self.view.bounds,fromShorts:self.fromShorts)
        self.view.addSubview(shimmer)
        self.tableView.backgroundColor = .clear
        // Add Refresh Control to Table View
        if #available(iOS 10.0, *) {
            tableView.refreshControl = refreshControll
        } else {
            tableView.addSubview(refreshControll)
        }
        
        // Configure Refresh Control
        self.refreshControll.addTarget(self, action: #selector(refreshHomePageData), for: .valueChanged)
        refreshControll.tintColor = UIColor.buttonColor()
        
        if #available(iOS 15.0, *) {
              tableView.sectionHeaderTopPadding = 0
         }

        if (self.homePageViewModel.categoryContents.count > 0) {
            self.homePageViewModel.categoryContents.removeAll()
        }
        if (self.homePageViewModel.featureSectionData.count > 0){
            self.homePageViewModel.featureSectionData.removeAll()
        }
        homePageViewModel.catCurrPage = 1
        homePageViewModel.catPageContent = 1
        
        tableView.infiniteScrollIndicatorMargin = 0
        // Set custom trigger offset
        tableView.infiniteScrollTriggerOffset = 500
        tableView.addInfiniteScroll { [weak self] (tableView) -> Void in
            self?.homePageViewModel.getCategoryWiseContentList(categoryUuid: self?.categoryUuid ?? "", refreshControllIsrefreshing: self?.refreshControll.isRefreshing ?? false)
        }
        // load initial data
        tableView.beginInfiniteScroll(false)
        self.tableView.isUserInteractionEnabled = true
        self.configureNavBar()
    }
    
    func changeStatusBarStyle(){
      switch appD.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
      }
      setNeedsStatusBarAppearanceUpdate()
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
    
    //MARK: - Back Action
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    func setupCallBack(){
        //MARK: - Reload Home Table View
        homePageViewModel.reloadTableview = { success in
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }

        //MARK: - Start and Stop Activity Indicator
        homePageViewModel.showActivityIndicator = { suceess in
            if suceess {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        self.homePageViewModel.shimmeringEffect = { success in
            if success {
                self.shimmer.startShimmeringEffect()
            } else{
                self.shimmer.stopShimmeringEffect()
            }
            
        }
        
        //MARK: - Finish Infinite Scroll Call Back
        self.homePageViewModel.finishInfiniteScroll = { success in
            self.tableView.finishInfiniteScroll()
        }
    }
    
    //MARK: Button Action
    @objc func secHeaderButtonTapped(sender: UIButton) {
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
            let contentListingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CONTENT_LISTING_VIEW_CONTROLLER) as! PhoenixContentListingViewController
            contentListingVC.permalink = sender.accessibilityLabel
            contentListingVC.call = "1"
            contentListingVC.selectedIndex = 1
            
          if self.homePageViewModel.featureSectionData[sender.tag].isMiniFeature == 1 || self.fromShorts{
                contentListingVC.isMiniFeature = 1
            }
            else {
                contentListingVC.isMiniFeature = 0
            }
    
            contentListingVC.titleName = self.homePageViewModel.featureSectionData[sender.tag].featureSectionName ?? ""
            contentListingVC.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(contentListingVC, animated: true)

        }
        
    }
    
    //MARK: - Pull to refresh function Table View
    @objc func refreshHomePageData(){
        print("pull to refresh")
        refreshControll.beginRefreshing()

        self.homePageViewModel.catPerPage = 10
        self.homePageViewModel.catCurrPage = 1
        self.homePageViewModel.catPerPageContent = 18
        self.homePageViewModel.catPageContent = 1
        tableView.addInfiniteScroll {(tableView) -> Void in
//            if self.selectedCategoryIndex == 0 {
//                self.homePageViewModel.contentList(refreshControllIsrefreshing: self.refreshControll.isRefreshing )
//            } else {
                self.homePageViewModel.getCategoryWiseContentList(categoryUuid: self.categoryUuid ?? "", refreshControllIsrefreshing: self.refreshControll.isRefreshing )
//            }
        }
        tableView.beginInfiniteScroll(true)
        self.tableView.isUserInteractionEnabled = true
    }
}

//MARK: - Table View Home Page
extension PhoenixBannerCategoryViewController:UITableViewDelegate,UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        print("featureSectionData count", self.homePageViewModel.featureSectionData.count)
        return self.homePageViewModel.featureSectionData.count+1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section != 0 || section != 1 {
            return getSectionTitle(tableView, viewForHeaderInSection: section)
        }
        return UIView()
    }
    
  func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
    if (section == 0){
      return 0
    } else {
      if self.homePageViewModel.featureSectionData.count > 0 && (self.homePageViewModel.featureSectionData[section-1].sectionContentList?.contentList?.count) ?? 0 > 0{
        return ((self.homePageViewModel.featureSectionData[section-1].cellSize.height) > 0.0) ? 36 : 0
      }else{
        return 0
      }

    }
  }

    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
       if indexPath.section == 0 {
            return configCategoryContentCell(tableView, cellForRowAt: indexPath)
        } else {
            return configFeatureSectionCell(tableView, cellForRowAt: indexPath)
        }
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
         if indexPath.section == 0 {
            if ((self.homePageViewModel.categoryContents).count == 0){
                return 0
            } else {
                return UITableView.automaticDimension
            }
        } else {
          if self.homePageViewModel.featureSectionData.count > 0 && (self.homePageViewModel.featureSectionData[indexPath.section-1].sectionContentList?.contentList?.count) ?? 0 > 0 {
            return self.homePageViewModel.featureSectionData[indexPath.section-1].cellSize.height + 20
          }else{
            return 0
          }

        }
    }

    func tableView(_ tableView: UITableView, didEndDisplaying cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        xOffsets[indexPath] = 0.0
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        (cell as? PhoenixFeatureSectionCell)?.collectionView.contentOffset.x = xOffsets[indexPath] ?? 0
    }
    
    //MARK: TableView cell configuration functions
    
    //MARK: - Feature Section Cell
    func configFeatureSectionCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixBannerCategoryTableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_BANNER_CATEGORY_TABLE_VIEW_CELL, for: indexPath) as! PhoenixBannerCategoryTableViewCell
        cell.selectionStyle = .none
       
        cell.collectionView.tag = indexPath.section
        if self.homePageViewModel.featureSectionData.count >= (indexPath.section){
            cell.fillData(sectionData: self.homePageViewModel.featureSectionData[indexPath.section-1])
            cell.delegateDetailsPage = self
            cell.currentSection = (indexPath.section)
        
        }
        return cell
    }
    
    //MARK: - Category Section Cell
    func configCategoryContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)-> PhoenixCategoryContentListTableViewCell {
        tableView.register(
            UINib(nibName: Storyboard.PHOENIX_CATEGORY_CONTENTLIST_CELL, bundle: nil),
            forCellReuseIdentifier: Storyboard.PHOENIX_CATEGORY_CONTENTLIST_CELL
        )
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_CATEGORY_CONTENTLIST_CELL, for: indexPath) as! PhoenixCategoryContentListTableViewCell
        cell.permalink = self.categoryUuid
        cell.delegateDetailsPage = self
        cell.contentList = self.homePageViewModel.categoryContents
        cell.fromShorts = self.fromShorts
        cell.backgroundColor = UIColor.clear
        return cell
    }
    
    //MARK: - Section Title
    func getSectionTitle(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView{
      if self.homePageViewModel.featureSectionData.count > 0 && (self.homePageViewModel.featureSectionData[section-1].sectionContentList?.contentList?.count) ?? 0 > 0 {
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 36))
        let headerLabel = UILabel()
        let headerButton = UIButton()
        headerView.addSubview(headerLabel)
        headerView.addSubview(headerButton)

        headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 8, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 12, leftConstant: 20, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)


        headerView.backgroundColor = .clear
        headerLabel.text = self.homePageViewModel.featureSectionData[section-1].featureSectionName ?? ""
        headerLabel.textColor = UIColor.textColor()
        headerLabel.accessibilityIdentifier = String(describing: section)

        if UIDevice.current.userInterfaceIdiom == .pad{
            headerLabel.font = UIFont.lblHeader().withSize(20)
        }else{
            headerLabel.font = UIFont.lblHeader().withSize(14)
        }

        headerButton.tag = section - 1
          headerButton.accessibilityIdentifier = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.VIEWALL))\(section-1)"
        headerLabel.accessibilityIdentifier = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.SECTION_TITLE))\(section-1)"
        headerButton.accessibilityLabel = self.homePageViewModel.featureSectionData[section-1].featureSectionUuid
        headerButton.titleLabel!.font =  UIFont.btnTitleLabel()
        headerButton.clipsToBounds = true
        headerButton.backgroundColor = UIColor.clear
        headerButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)

        //View All Button Icon Image
        let viewAllOriginalImg = UIImage(named: "Icon_viewall")
        let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
        headerButton.setImage(viewAllTintedImage , for: .normal)
        headerButton.tintColor = UIColor.textColor()
        headerButton.imageEdgeInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
        headerButton.imageView?.contentMode = .scaleAspectFill

        //Show the Icon if the Content List is Greater than 10
          let totalCountForSection = self.homePageViewModel.featureSectionData[section-1].sectionContentList?.pageInfo?.totalCount ?? 0
          let totalContentForEachSection = self.homePageViewModel.featureSectionData[section-1].sectionContentList?.contentList?.count ?? 0
          if max(totalCountForSection, totalContentForEachSection) > 10 {
            headerButton.isHidden = false
          } else {
            headerButton.isHidden = true
          }
        
        headerButton.accessibilityIdentifier = "\(section-1)"
            headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
        headerView.backgroundColor = .appbackgroundColor()
        return headerView
      } else {
        return UIView()
      }
    }
}

//MARK: - Cell Section Delegate for Clicked Action
extension PhoenixBannerCategoryViewController: CellSelectionDelegate {
   func goToShortsPlayer(contentList:ContentList,sectionId:String){
     let shortsInputModel = ShortsInputModel(context: contentList)
     shortsInputModel.screen = .CATEGORY
     shortsInputModel.contentParentUuid = sectionId
     ShortsPlayerManager.shared.validatePlayerNavigation(self, input: shortsInputModel, sectionUuid: sectionId)
   }
  
    func handleChildContentClickForCategoryCell(content: Muvi6APISDK.ContentList) {
        self.homePageViewModel.playEndLevelChild(content: content)
    }
    
    func gotoDetailsPage(destination: ActionBarNavController) {
        //This is not used in Phoenix
    }
    
    func showAlertMessage(msg: String) {
        let alertController = UIAlertController(title: msg, message: "", preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style:.cancel) {
            UIAlertAction in
        }
        alertController.addAction(okAction)
        self.present(alertController, animated: true, completion: nil)
    }
    
    func showNoVideoMessage() {
        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_URL_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
    }
    
    func gotoMiniPlayerPage(destination: UIViewController) {
        destination.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(destination, animated: true)
    }
    
    func gotoDetailsPage(destination: UIViewController) {
        if self.appD.topViewController() != destination{
            playerViewController.isComingFromPIP = false
            destination.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(destination, animated: true)
        }
    }
    
    func handleChildContentClick(index: Int,section: Int) {
        if let contentDetails = homePageViewModel.featureSectionData[section].sectionContentList?.contentList?[index] {
            self.homePageViewModel.playEndLevelChild(content: contentDetails)
        }
    }
    @objc func showAlertForLaterPublish(){
        var video_not_published = LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_VIDEO_IS_NOT_PUBLISHED_YET)
        var ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: video_not_published, preferredStyle: .alert)
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
        }
        // Add the actions
        alertController.addAction(okAction)
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
}
