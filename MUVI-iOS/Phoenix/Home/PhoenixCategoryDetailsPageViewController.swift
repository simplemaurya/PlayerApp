//
//  PhoenixCategoryDetailsPageViewController.swift
//  MUVI-iOS
//
//  Created by Piyush  Naranje on 27/01/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixCategoryDetailsPageViewController: UIViewController {
    @IBOutlet weak var contentListingCollectionView: UICollectionView!
    
    var homeNewViewModel = HomePageViewModel()
    var categoryUUID : String = "9ad5e7ea77dd43c2a09af13bfb405c61"
    var titleName : String = "VCinema"
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate
    var playerViewController = PhoenixPlayerViewController.shared
    var noContentLabel : UILabel!
    var showNavbar : Bool = false
    //Shimmer view
    var shimmer: ViewallShimmer!
    var categoryConentList = [ContentList]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.initialSetup()
        self.setBackgroundColor()
        self.changeStatusBarStyle()
   
        // Do any additional setup after loading the view.
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
      return statusBarStyle
    }
    
    func initialSetup(){
        
        if self.showNavbar{
            self.configureNavBar()
        }
        //Configure No Content Label
        self.noContentLabel = UILabel(frame: CGRect(x: 0, y: (self.view.frame.size.height/2)-30, width: self.view.frame.size.width, height: 30))
        self.view.addSubview(self.noContentLabel)
        self.noContentLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND)
        self.noContentLabel.font = UIFont.showLabel()
        self.noContentLabel.textColor = UIColor.white
        self.noContentLabel.textAlignment = .center
        self.noContentLabel.isHidden = true
        
        
        //Content Listing Collection View Cell
        self.contentListingCollectionView.register(UINib(nibName: Storyboard.PHOENIX_CONTENTLISTING_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_CONTENTLISTING_COLLECTIONVIEW_CELL)
        self.contentListingCollectionView.backgroundColor = UIColor.clear
        self.contentListingCollectionView.delegate = self
        self.contentListingCollectionView.dataSource = self
        self.shimmer = ViewallShimmer(frame: self.view.bounds)
        self.view.addSubview(shimmer)
        self.shimmer.startShimmeringEffect()
        
        self.setupCallBack()
        
    }
    
    func gotoDetailsPage(destination: UIViewController) {
        if self.appD.topViewController() != destination{
            playerViewController.isComingFromPIP = false
            destination.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(destination, animated: true)
        }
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
        
        if (self.homeNewViewModel.categoryContents.count > 0) {
            self.homeNewViewModel.categoryContents.removeAll()
        }
        if (self.homeNewViewModel.featureSectionData.count > 0){
            self.homeNewViewModel.featureSectionData.removeAll()
        }
        homeNewViewModel.catCurrPage = 1
        homeNewViewModel.catPageContent = 1
        homeNewViewModel.getCategoryWiseContentList(categoryUuid: categoryUUID , refreshControllIsrefreshing: false)

        
        self.homeNewViewModel.shimmeringEffect = { success in
            if success {
                self.shimmer.startShimmeringEffect()
            } else{
                self.shimmer.stopShimmeringEffect()
            }
            
        }
        
        self.homeNewViewModel.reloadTableview = {
            success in

        }
        
        self.homeNewViewModel.showCollectionView = {
            success in
            print("adta")
            if self.homeNewViewModel.featureSectionData.count == 0{
                self.categoryConentList.append(contentsOf: self.homeNewViewModel.categoryContents)
            }else{
                for ivalue in self.homeNewViewModel.featureSectionData{
                    self.categoryConentList.append(contentsOf: ivalue.sectionContentList?.contentList! ?? [ContentList]() )
                }
                
            }
            
            self.contentListingCollectionView.reloadData()
        }
        
    }
    
}

extension PhoenixCategoryDetailsPageViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.categoryConentList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        return configCategoryContentsCell(collectionView, cellForItemAt: indexPath)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
       
        if self.categoryConentList.count > 0 {
            var returnSize = false
            for i in self.categoryConentList {
                if let _ = i.posters?.mobileApps?[0].fileUrl
                    {
                        returnSize = true
                        break
                    }
            }
            if returnSize{
                    let cellSize = CellSize.shared.getPortrateCellSize()
                    let width = cellSize.width
                    let height = cellSize.height
                    return CGSize(width: width, height: height);
            }
        }
     
        return .zero
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        self.appD.multipartUUIDDict.removeAll()
        
        let selectedContent = self.categoryConentList[indexPath.item]

        var navigationData = Navigation.Model(content: selectedContent )
        navigationData.allowedLevel = getContentLevel(structureUuid: selectedContent.structureUuid ?? "")

        //MARK:  Selected content is from mini feature list
        
//        if self.homeViewModel.featureSectionData[indexPath.section].isMiniFeature == 1 {
//            self.openMinisPlayer(for: indexPath)
//            return
//        }
                
        self.checkAndNavigate(with: navigationData, for: indexPath.item)
        
    }
    
    func checkAndNavigate(with navigationData: Navigation.Model?, for index: Int) {
        
        if let isPlaylist = navigationData?.isPlaylist, isPlaylist == 1 {
            
            self.checkForPlaylistContents(with: navigationData)
            
        } else if navigationData?.contentTypeId == 1 || navigationData?.contentTypeId == 4 || navigationData?.contentTypeId == 8{

            self.checkForVideoContents(with: navigationData)
            
        } else if navigationData?.contentTypeId == 2 {
            
            self.checkForAudioContents(with: navigationData, for: index)
        }else if navigationData?.contentTypeId == 6 {
            
            self.checkForDocumentContents(with: navigationData)
        }

    }
    
    
    func checkForPlaylistContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.contentTypeId == 1 { // For Video Playlist
            
            if let viewController = Navigation.shared.videoPlaylistVC(for: navigationData) as PhoenixVideoPlaylistViewController? {
                self.gotoDetailsPage(destination: viewController)
            }
            
        } else if navigationData?.contentTypeId == 2 { // For Audio Playlist
            
            if let viewController = Navigation.shared.audioPlaylistVC(for: navigationData) as PhoenixAudioPlayListViewController? {
                self.gotoDetailsPage(destination: viewController)
            }
        }else if navigationData?.contentTypeId == 6 { // For Document Playlist
            
            if let viewController = Navigation.shared.documentPlaylistVC(for: navigationData) as PhoenixDocumentPlayListViewContoller? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
        }
        
    }
    
    func checkForVideoContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Video
            
            if let viewController = Navigation.shared.singlePartVideoDetailsVC(for: navigationData) as PhoenixDetailsPageViewController? {
                self.gotoDetailsPage(destination: viewController)
            }
            
        } else if navigationData?.allowedLevel == 2 || navigationData?.allowedLevel == 3 { // For Multi Part Video
            
            if let viewController = Navigation.shared.multiPartVideoDetailsVC(for: navigationData) as PhoenixMultipartDetailsViewController? {
                self.gotoDetailsPage(destination: viewController)
            }
            
        }
        
    }
    
    func checkForAudioContents(with navigationData: Navigation.Model?, for index: Int) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Video
            
            if let viewController = Navigation.shared.singlePartAudioDetailsVC(for: navigationData) as PhoenixAudioDetailsPageViewController? {
                self.gotoDetailsPage(destination: viewController)
            }
            
        } else if navigationData?.contentUuid != navigationData?.contentParentUuid,
                    navigationData?.contentUuid != navigationData?.rootParentUuid,
                  Navigation.shared.isEndLevelChildToPlay(isParentRoot: navigationData?.contentParentUuid == navigationData?.rootParentUuid,
                                                          with: navigationData?.allowedLevel ?? 0){ // For End Level Audio Contents
            
//            delegateDetailsPage?.handleChildContentClick(index: index, section: currentSection)
            
        } else { // For Single Part Audio
            
            if let viewController = Navigation.shared.multiPartAudioDetailsVC(for: navigationData) as PhoenixMultipartAudioDetailsViewController? {
                self.gotoDetailsPage(destination: viewController)
            }
            
        }
        
    }

    func checkForDocumentContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Document
            
            if let viewController = Navigation.shared.documentDetailsVC(for: navigationData) as PhoenixDocumentDetailsViewController? {
                self.gotoDetailsPage(destination: viewController)
            }
            
        } else if navigationData?.allowedLevel == 2 || navigationData?.allowedLevel == 3 { // For Multi Part Video
            
            if let viewController = Navigation.shared.multipartDocumentDetailsVC(for: navigationData) as PhoenixMultipartDocumentDetailsViewController? {
                self.gotoDetailsPage(destination: viewController)
            }
            
        }
        
    }
    
    
    func isContentInPartnerRow(index: Int,contentData:[ContentList]) -> Bool {
        let isPortrait = CellSize.shared.checkPortrait(imageUrl: contentData[0].posters?.mobileApps?[0].fileUrl ?? "")
        let numberOfItemsInRow = (UIDevice.current.userInterfaceIdiom == .pad) ? (isPortrait ? 5: 3) : (isPortrait ? 3: 2)
        let row = index/numberOfItemsInRow

        var indexArray: [Int] = []
        
        for number in 0...contentData.count-1 {
            if number/numberOfItemsInRow == row {
                indexArray.append(number)
            }
        }

        var partnerAvailable = false
        
        for myIndex in indexArray {
            partnerAvailable = isPartnerRow(index: myIndex,contentData: contentData) || partnerAvailable
        }

        return partnerAvailable
    }
    
    func isPartnerRow(index: Int,contentData:[ContentList]) -> Bool {
        guard index < contentData.count else { return false }
        if contentData[index].userType == UDKey.ROLE_PARTNER && UserDefaults.standard.string(forKey: "partner_portal") == "1" { return true }
        return false
    }
    
    func configCategoryContentsCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> PhoenixContentListingCollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_CONTENTLISTING_COLLECTIONVIEW_CELL, for: indexPath) as! PhoenixContentListingCollectionViewCell
        let contentList = self.categoryConentList
        cell.contentPartnerDetailView.tag = indexPath.row
        if self.isContentInPartnerRow(index: indexPath.item,contentData: contentList ?? []) {
            cell.contentPartnerDetailView.isHidden = false
            if contentList[indexPath.item].userType == UDKey.ROLE_PARTNER{
                cell.contentPartnerDetailView.subviews.forEach({$0.isHidden = false})
            }else{
                cell.contentPartnerDetailView.subviews.forEach({$0.isHidden = true})
            }
            
            }
        else{
                cell.contentPartnerDetailView.isHidden = true
            }
       // cell.contentPartnerDetailView.isHidden = !(self.contentList[indexPath.item].userType == UDKey.ROLE_PARTNER && UserDefaults.standard.string(forKey: "partner_portal") == "1")
//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.partnerViewTapped(_:)))
//        cell.contentPartnerDetailView.addGestureRecognizer(tapGesture)
        
        let contentPartner =  self.appD.partnerDetailArr.filter{$0.userUuid == contentList[indexPath.item].contentCreatedBy}
        if contentPartner.count > 0{
            cell.contentpartnerName.text = contentPartner[0].name
            
            let profileImageUrl = contentPartner[0].profileImageUrl ?? ""
            if profileImageUrl == "" {
                cell.partnerImageView.backgroundColor = UIColor.placeHolderColor()
                cell.partnerImageView.image = UIImage(named: "partnerProfile")
                cell.partnerImageView.tintColor = UIColor.textColor()
            } else {

                cell.partnerImageView.kf.setImage(with: URL(string: profileImageUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {

                        print("Error: \(error)")
                        cell.partnerImageView.backgroundColor = UIColor.placeHolderColor()
                        cell.partnerImageView.image = UIImage(named: "partnerProfile")
                        cell.partnerImageView.tintColor = UIColor.textColor()
                    }else  if image == nil {

                        cell.partnerImageView.backgroundColor = UIColor.placeHolderColor()
                        cell.partnerImageView.image = UIImage(named: "partnerProfile")
                        cell.partnerImageView.tintColor = UIColor.textColor()

                    }
                    else  if image != nil {
                        cell.partnerImageView.contentMode = .scaleAspectFill
                        cell.partnerImageView.backgroundColor = UIColor.clear

                    }
                })

            }
        }
        cell.viewLabel.isHidden = true
        
        if contentList[indexPath.item].isParent == 0  && contentList[indexPath.item].contentParentUuid != nil && contentList[indexPath.item].contentAssetType == 2 {
            cell.playIcon.isHidden = false
        } else {
            cell.playIcon.isHidden = true
        }
       // cell.backgroundColor = UIColor.gray
        cell.layer.cornerRadius = 4.0
        cell.clipsToBounds = true
        cell.layer.masksToBounds = true
        cell.contentList = contentList[indexPath.item]
        return cell
    }
    
    func openMinisPlayer(for indexPath: IndexPath) {
        
        if self.categoryConentList[indexPath.item].videoDetails?.fileUrl == nil || self.categoryConentList[indexPath.item].videoDetails?.fileUrl == "" {
//            delegateDetailsPage?.showNoVideoMessage()
            return
        }
        
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINI_PLAYER_VIEW_CONTROLLER) as! MiniPlayViewController
        destination.minisList = []
        destination.fromHomeVC = true
        destination.movieUniqueId = self.categoryConentList[indexPath.item].contentUuid ?? ""
        destination.selectedIndex = indexPath.item
        destination.noscroll = false
        destination.modalPresentationStyle = .fullScreen
//        delegateDetailsPage?.gotoMiniPlayerPage(destination: destination)
        
    }
    
    
}
