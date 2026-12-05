//
//  PhoenixShortsViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 17/10/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenShortsViewController: UIViewController {

    @IBOutlet weak var shortsCategoryCollectionView: UICollectionView!
    @IBOutlet weak var tableView: UITableView!
    var shimmer: HomeShimmer?
    let appD = UIApplication.shared.delegate as! AppDelegate
    var shortsViewModel = ShortsViewModel()
    var refreshControll : UIRefreshControl = UIRefreshControl()
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var bannerView:AACarousel!
    var pullToRefresh = false
    var xOffsets: [IndexPath: CGFloat] = [:]

    
      override func viewDidLoad() {
          super.viewDidLoad()
          initialSetup()
          setCallBacks()
      }
    
    override func viewWillAppear(_ animated: Bool) {
  //    self.shortsViewModel.currentPage = 1
  //    self.shortsViewModel.loadAllContentDetails()
    }
     
    //MARK: - Initial Setup Function
    func initialSetup(){
    
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.setBackgroundColor()
        self.navigationItem.leftBarButtonItem = self.setShortsNavigation(title: VDHomePageData.shared.shortsPageTitle)
      
        self.navigationItem.removeBarButtonGlass()
        
        self.changeStatusBarStyle()
      
        tableView.delegate = self
        tableView.dataSource = self
      
        self.shortsCategoryCollectionView.backgroundColor = UIColor.appbackgroundColor()
        shortsCategoryCollectionView.delegate = self
        shortsCategoryCollectionView.dataSource = self
      
        self.tableView.backgroundColor = .clear
        if #available(iOS 15.0, *) {
            self.tableView.sectionHeaderTopPadding = 0
            self.tableView.sectionFooterHeight = 0
            self.tableView.estimatedSectionHeaderHeight = 0
            self.tableView.estimatedSectionFooterHeight = 0
         }
        self.appD.currentWindowPIP = UIApplication.shared.keyWindow
        
        // Add Refresh Control to Table View
        if #available(iOS 10.0, *) {
            tableView.refreshControl = refreshControll
        } else {
            tableView.addSubview(refreshControll)
        }
        
        // Configure Refresh Control
        self.refreshControll.addTarget(self, action: #selector(refreshHomePageData), for: .valueChanged)
        refreshControll.tintColor = UIColor.buttonColor()
        self.appD.myBannerUrl.removeAll()

        shortsViewModel.loadAllContentDetails()
      
        if tableView.responds(to: #selector(getter: UIView.layoutMargins)) {
            tableView.estimatedRowHeight = 144.5
            tableView.rowHeight = UITableView.automaticDimension
        }
        
        
        // Shimmer View - create only once
        if shimmer == nil {
            let homeShimmer = HomeShimmer(frame: self.view.bounds)
            homeShimmer.translatesAutoresizingMaskIntoConstraints = false
            self.shimmer = homeShimmer
            self.view.addSubview(homeShimmer)
            NSLayoutConstraint.activate([
                homeShimmer.topAnchor.constraint(equalTo: self.view.topAnchor),
                homeShimmer.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
                homeShimmer.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
                homeShimmer.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor)
            ])
        }
         
        tableView.infiniteScrollIndicatorMargin = 0
        // Set custom trigger offset
        tableView.infiniteScrollTriggerOffset = 500
        tableView.addInfiniteScroll { [weak self] (tableView) -> Void in
          guard let self else {
              tableView.finishInfiniteScroll()
              return
          }
          
          self.shortsViewModel.getFeatureContentsList {}
            
        }
        // load initial data
        tableView.beginInfiniteScroll(false)
        self.tableView.isUserInteractionEnabled = true
        
        self.shortsCategoryCollectionView.register(UINib(nibName: StoryboardRaiden.RAIDEN_SHORTS_CATEGORY_CELL, bundle: nil), forCellWithReuseIdentifier: StoryboardRaiden.RAIDEN_SHORTS_CATEGORY_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_SHORTS_BANNER_TV_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_SHORTS_BANNER_TV_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_FEATURE_SECTIONCELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_FEATURE_SECTIONCELL)
       
    }
    
    //MARK: - Call Backs For Shorts Page
    func setCallBacks(){
      
      //MARK: - Reload Shorts Table View
      shortsViewModel.reloadTableview = { success in
        DispatchQueue.main.async {
          self.tableView.reloadData()
        }
      }
      
      shortsViewModel.reloadCollectionView = { success in
        DispatchQueue.main.async {
          self.shortsCategoryCollectionView.reloadData()
        }
      }
      
      //MARK: - Start and Stop Activity Indicator
      shortsViewModel.showActivityIndicator = { suceess in
          DispatchQueue.main.async {
              if suceess {
                  ProgressIndicator.shared.show()
                  self.tabBarController?.tabBar.isUserInteractionEnabled = false
              } else {
                  hideOverlay()
                  ProgressIndicator.shared.hide()
                  self.tabBarController?.tabBar.isUserInteractionEnabled = true
              }
          }
      }
      
      //MARK: - Show and Hide Shimmer Call Back
      shortsViewModel.shimmeringEffect = { success in
          if success {
              self.shimmer?.startShimmeringEffect()
          } else{
              self.shimmer?.stopShimmeringEffect()
          }
      }
      
      //MARK: - End Refresh
      shortsViewModel.endRefreshing = { success in
          self.refreshControll.endRefreshing()
          if self.pullToRefresh{
            self.pullToRefresh = false
            self.tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: true)
          }
          
      }
      
  //    //MARK: - Category Collection View Reload Call Back
  //    shortsViewModel.reloadCategoryCollectionView = { success in
  //        self.collectionviewCategoryMenu.reloadData()
  //    }
      
      //MARK: - Finish Infinite Scroll Call Back
      shortsViewModel.finishInfiniteScroll = { success in
          self.tableView.finishInfiniteScroll()
      }
      
    }
    
    @objc func refreshHomePageData(){
        print("pull to refresh")
        refreshControll.beginRefreshing()
        self.shortsViewModel.currentPage = 1
        
       self.pullToRefresh = true
      
        tableView.addInfiniteScroll { [weak self] (tableView) -> Void in
          self?.shortsViewModel.getFeatureContentsList {}
            
        }
        tableView.beginInfiniteScroll(true)
        self.tableView.isUserInteractionEnabled = true
    }
    
    func changeStatusBarStyle(){
      switch appD.themeType {
          case 0: statusBarStyle = .lightContent
          case 1: statusBarStyle = .default
          default: break
      }
      setNeedsStatusBarAppearanceUpdate()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
      return statusBarStyle
    }

  }

  //MARK: - Table View Home Page
  extension RaidenShortsViewController:UITableViewDelegate,UITableViewDataSource{
      func numberOfSections(in tableView: UITableView) -> Int {
          print("featureSectionData count", self.shortsViewModel.featureSectionData.count)
          return self.shortsViewModel.featureSectionData.count + 1
      }
      func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
          return 1
      }
      func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
          if section == 0{
              return UIView()
          }
          return getSectionTitle(tableView, viewForHeaderInSection: section)
      }
      
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
      if (section == 0){
        return 0
      } else {
        if self.shortsViewModel.featureSectionData.count > 0 && (self.shortsViewModel.featureSectionData[section-1].sectionContentList?.contentList?.count) ?? 0 > 0{
          return ((self.shortsViewModel.featureSectionData[section - 1].cellSize.height) > 0.0) ? 36 : 0
        }else{
          return 0
        }

      }
    }
      
      func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
          if indexPath.section == 0{
              return configBannerCell(tableView, cellForRowAt: indexPath)
          } else {
              return configFeatureSectionCell(tableView, cellForRowAt: indexPath)
          }
      }
      
      
      func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
          if indexPath.section == 0 {
            if #available(iOS 13.0, *) {
              return (self.view.window?.windowScene?.screen.bounds.width ?? 0) * VDHomePageData.shared.shortsBannerAspectRatio
            } else {
              return UIScreen.main.bounds.width * VDHomePageData.shared.shortsBannerAspectRatio
            }
          }
           else {
            if self.shortsViewModel.featureSectionData.count > 0 && (self.shortsViewModel.featureSectionData[indexPath.section-1].sectionContentList?.contentList?.count) ?? 0 > 0 {
              return self.shortsViewModel.featureSectionData[indexPath.section - 1].cellSize.height + 20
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
      //MARK: - Banner Cell
      func configBannerCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixShortsBannerTableViewCell{
          let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_SHORTS_BANNER_TV_CELL, for: indexPath) as! PhoenixShortsBannerTableViewCell
          self.bannerView = cell.bannerImageView
          loadBanner(bannerView: cell.bannerImageView, pageIndicatorCollection: cell.collectionViewBannerIndicator, bannerTopView: cell.bannerTopView)
          return cell
      }
    
      //MARK: - Load Banner Carasoul
      func loadBanner(bannerView:AACarousel, pageIndicatorCollection:UICollectionView, bannerTopView: UIView){
          bannerView.delegate = self
          
          pageIndicatorCollection.reloadData()
          
          
          // Banner Redirection
          bannerTopView.isHidden = true
          let bannerDetails:[VDBannerDetailsModel] = VDHomePageData.shared.shortsBannerDataModel
          let bannerImages = bannerDetails.map({ data in data.file_url })
          bannerView.bannerDetails = bannerDetails
          
          if bannerDetails.count > 1 {
              bannerView.isHidden = false
              bannerView.setCarouselData(paths: bannerImages, describedTitle:[], isAutoScroll: true, timer: 5.0, defaultImage: "", buttonTitle: [])
              
              //Optional method
              bannerView.setCarouselOpaque(describedTitle: false, pageIndicator: true)
              bannerView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.buttonColor(), describedTitleColor: UIColor.bannerTextColor(), layerColor: UIColor.black.withAlphaComponent(0.7))
          }
          else if bannerDetails.count > 0{
              bannerView.isHidden = false
              bannerView.setCarouselData(paths: bannerImages, describedTitle: [], isAutoScroll: false, timer: 5.0, defaultImage: "",buttonTitle: [])
              
              //optional method
              bannerView.setCarouselOpaque( describedTitle: false, pageIndicator: true)
              bannerView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.buttonColor(), describedTitleColor: UIColor.bannerTextColor(), layerColor: UIColor.black.withAlphaComponent(0.7))
              
          }
          else {
              bannerView.isHidden = true
              bannerTopView.isHidden = false
              bannerTopView.backgroundColor = UIColor(hex: "#808080", alpha: 1.0)
          }
      }
    
      //MARK: - Feature Section Cell
      func configFeatureSectionCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixFeatureSectionCell{
          let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_FEATURE_SECTIONCELL, for: indexPath) as! PhoenixFeatureSectionCell
          cell.selectionStyle = .none
          cell.fromShorts = true
          cell.collectionView.tag = indexPath.section
          if self.shortsViewModel.featureSectionData.count >= (indexPath.section - 1){
              cell.fillData(sectionData: self.shortsViewModel.featureSectionData[indexPath.section-1])
              cell.delegateDetailsPage = self
              cell.currentSection = (indexPath.section-1)
            
          }
          return cell
      }
      
      //MARK: - Section Title
      func getSectionTitle(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView{
          let index = section - 1
          if index >= 0, index < self.shortsViewModel.featureSectionData.count,
             (self.shortsViewModel.featureSectionData[index].sectionContentList?.contentList?.count ?? 0) > 0 {
           
          let headerView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 36))
          let headerLabel = UILabel()
          let headerButton = UIButton()
          headerView.addSubview(headerLabel)
          headerView.addSubview(headerButton)

          headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 8, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
          headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 12, leftConstant: 20, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)


          headerView.backgroundColor = .clear
            headerLabel.text = self.shortsViewModel.featureSectionData[section-1].featureSectionName?.safeDisplay ?? ""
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
          headerButton.accessibilityLabel = self.shortsViewModel.featureSectionData[section-1].featureSectionUuid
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
         
          let totalCountForSection = self.shortsViewModel.featureSectionData[section-1].sectionContentList?.pageInfo?.totalCount ?? 0
          let totalContentForEachSection = self.shortsViewModel.featureSectionData[section-1].sectionContentList?.contentList?.count ?? 0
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
    
    //MARK: Button Action
    @objc func secHeaderButtonTapped(sender: UIButton) {
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
            let contentListingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CONTENT_LISTING_VIEW_CONTROLLER) as! PhoenixContentListingViewController
            contentListingVC.permalink = sender.accessibilityLabel
            contentListingVC.call = "1"
            contentListingVC.recentlyWatchedSection = (self.shortsViewModel.featureSectionData[sender.tag].featureCriteriaUuid == self.shortsViewModel.recentWatchFeatureSectionId)
          
            contentListingVC.isMiniFeature = 1
            
            contentListingVC.titleName = self.shortsViewModel.featureSectionData[sender.tag].featureSectionName?.safeDisplay ?? ""
            contentListingVC.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(contentListingVC, animated: true)

        }
        
    }
  }

  //MARK: - Cell Section Delegate for Clicked Action
  extension RaidenShortsViewController: CellSelectionDelegate {
      
      func handleChildContentClickForCategoryCell(content: Muvi6APISDK.ContentList) {}
      
      func gotoDetailsPage(destination: ActionBarNavController) { }
      
      func showAlertMessage(msg: String) {
          let alertController = UIAlertController(title: msg, message: "", preferredStyle: .alert)
          let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style:.cancel) {
              UIAlertAction in
          }
          alertController.addAction(okAction)
          self.present(alertController, animated: true, completion: nil)
      }
      
      func showNoVideoMessage() {
          self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
      }
      
      func gotoMiniPlayerPage(destination: UIViewController) {}
      
      func goToShortsPlayer(contentList:ContentList,sectionId:String) {
        let shortsInputModel = ShortsInputModel(context: contentList)
        shortsInputModel.screen = .HOME
        shortsInputModel.contentParentUuid = sectionId
        ShortsPlayerManager.shared.validatePlayerNavigation(self, input: shortsInputModel, sectionUuid: sectionId)
      }
   
      func gotoDetailsPage(destination: UIViewController) {}
      
      func handleChildContentClick(index: Int,section: Int) {}
     
  }

  extension RaidenShortsViewController:UICollectionViewDelegate,UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
      
      func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
          return self.shortsViewModel.categoryList.count
      }
      func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
          return configRaidenHomeCategoryCell(collectionView, cellForItemAt: indexPath)
      }
      
      func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.navigateToCategoryPage(categoryUuid: self.shortsViewModel.categoryList[indexPath.item].categoryUuid ?? "")
      }
    
      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
          let itemSize = (self.shortsViewModel.categoryList[indexPath.row].categoryName ?? "").size(withAttributes: [
                  NSAttributedString.Key.font : UIFont.normalText()
              ])
          return CGSize(width: (itemSize.width) + 50, height: 35)
      }
      
      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
          return 0
      }
      
      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
          return 0
      }
      
      
      //MARK: CollectionView configuration functions
      func configRaidenHomeCategoryCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> RaidenShortsCategoryCell{
          let cell = collectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_SHORTS_CATEGORY_CELL, for: indexPath) as! RaidenShortsCategoryCell
          cell.lblCategoryName.layer.cornerRadius = 16
          cell.lblCategoryName.layer.masksToBounds = true
          cell.lblCategoryName.baselineAdjustment = .alignCenters
     
        let backgroundColor = UIColor.clear
        let font = UIFont.normalText().withSize(12.0)
        let categoryName = (self.shortsViewModel.categoryList[indexPath.row].categoryName ?? "").uppercased()
        
        cell.lblCategoryName.setLabelDefaultProperty(text: categoryName,
                                                   font: font,textAlignment: .center,
                                                   backgroundColor: backgroundColor)
        if indexPath.row != self.shortsViewModel.categoryList.count-1{
            cell.seperatorView.isHidden = false
            cell.seperatorView.backgroundColor = UIColor.textColor()
        }else{
            cell.seperatorView.isHidden = true
        }

        return cell
      }
  }

  extension RaidenShortsViewController:AACarouselDelegate{
    func didSelectCarouselView(_ view: AACarousel, _ index: Int) {}
    
    func callBackFirstDisplayView(_ imageView: UIImageView, _ url: [String], _ index: Int) {
      imageView.kf.setImage(with: URL(string: url[index]),
                            placeholder: UIImage(),
                            options: [.transition(.fade(1))],
                            progressBlock: nil, completionHandler: nil)
    }
    
    func downloadImages(_ url: String, _ index: Int) {
      guard let url = URL(string: url) else {
          print("❌ Kingfisher Invalid URL: \(url)")
          return
      }
      
      let imageView = UIImageView()
      imageView.kf.setImage(with: url,
                            placeholder: UIImage(),
                            options: [.transition(.fade(1))],
                            progressBlock: nil,
                            completionHandler: { (downloadImage, error, cacheType, url) in
          
          if let image = downloadImage {
              self.bannerView.images[index] = image
          } else if let error = error {
              print("❌ Kingfisher error: \(error.localizedDescription)")
          }
          
      })
    }
    
    func didSelectButtonOnBanner(_ view: AACarousel, _ index: Int) {}
    
    func bannerAction(index: Int, bannerType: VDType) {
          let bannerData = VDHomePageData.shared.shortsBannerDataModel
          if bannerData[index].banner_link_type == VDBannerType.CONTENT.rawValue && !bannerData[index].banner_link_content_uuid.isEmpty {
              if bannerData[index].banner_link_content_asset_type == "1" && bannerData[index].banner_link_structure_uuid.isEmpty {
                 self.navigateToPlayerPage(contentUuid: bannerData[index].banner_link_content_uuid)
              }
              else if bannerData[index].banner_link_content_asset_type == "1" && !bannerData[index].banner_link_structure_uuid.isEmpty {
                self.navigateToPlayerPage(contentUuid: bannerData[index].banner_link_content_uuid, structureUuid: bannerData[index].banner_link_structure_uuid,rootParentUuid: bannerData[index].banner_link_root_parent_uuid, isParent: bannerData[index].banner_is_parent,contentLevel:bannerData[index].banner_link_content_level)
              }
          }
          else if bannerData[index].banner_link_type == VDBannerType.CATEGORY.rawValue && !bannerData[index].banner_link_category_uuid.isEmpty{
            self.navigateToCategoryPage(categoryUuid: bannerData[index].banner_link_category_uuid)

          }
    }
    
    func navigateToCategoryPage(categoryUuid:String){
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_HOME, bundle: nil)
        let bannerCategoryVC = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_BANNER_CATEGORY_VIEW_CONTROLLER) as! RaidenBannerCategoryViewController
         bannerCategoryVC.categoryUuid = categoryUuid
         bannerCategoryVC.fromShorts = true

        if let categoryIndex = shortsViewModel.categoryList.firstIndex(where: {$0.categoryUuid == categoryUuid}){
            bannerCategoryVC.titleName = self.shortsViewModel.categoryList[categoryIndex].categoryName ?? ""
            
            bannerCategoryVC.selectedCategoryIndex = categoryIndex
        }
        
        bannerCategoryVC.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(bannerCategoryVC, animated: true)
    }
    
    func navigateToPlayerPage(contentUuid: String, structureUuid: String = "",rootParentUuid: String = "",isParent:String = "0",contentLevel: Int = 0) {
      
      let shortsInputModel = ShortsInputModel()
      shortsInputModel.contentUuid = contentUuid
      shortsInputModel.contentLevel = contentLevel
      shortsInputModel.isParent = Int(isParent)
      shortsInputModel.screen = .HOME
      ShortsPlayerManager.shared.validatePlayerNavigation(self, input: shortsInputModel, sectionUuid: "")
    }
  }
