//
//  PhoenixMyFavouritesViewController.swift
//  Vishwam.tv
//
//  Created by Soubhagya on 07/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixMyFavouritesViewController: UIViewController {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var myFavouritesCollectionView: UICollectionView!
    @IBOutlet weak var noFavouriteContentLabel: UILabel!

    //It is used for no internet connection
    var noInternetView : PhoenixNoInternetView!
    
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    //Favourite Model
    let favouriteModel  = FavouritesViewModel()

    let appD = UIApplication.shared.delegate as! AppDelegate

    //Shimmer view
    var shimmer: ViewallShimmer!
    
    //Pagination
    var favoriteTotalCount = 0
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
        self.noFavouriteContentLabel.isHidden = true
        if self.favouriteModel.favouriteContents.isEmpty {
            self.favouriteModel.offsetNumber = 1
            self.favouriteModel.showFavouritesContents()
        } else {
            self.favouriteModel.showFavouritesContents(refreshingLoadedContent: true)
        }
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

      self.noFavouriteContentLabel.isHidden = true
        self.noFavouriteContentLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND)
      self.noFavouriteContentLabel.textColor = UIColor.textColor()
      self.noFavouriteContentLabel.backgroundColor = UIColor.clear
      self.noFavouriteContentLabel.font = UIFont.lblNormal().withSize(17)

        //My Favourite CollectionView
        self.myFavouritesCollectionView.delegate = self
        self.myFavouritesCollectionView.dataSource = self
        self.myFavouritesCollectionView.backgroundColor = .clear
        self.myFavouritesCollectionView.register(UINib(nibName: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL)
        //ProgressIndicator.shared.show()

        self.myFavouritesCollectionView.register(LoadingFooterView.self,  forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "LoadingFooter")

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
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.MY_FAVOURITES), for: .normal)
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
        self.favouriteModel.reloadTableView = { success, totalcount in
            if success {
                self.favoriteTotalCount = totalcount
                self.hasMoreData = self.favouriteModel.favouriteContents.count < totalcount
                UIView.performWithoutAnimation {
                    self.myFavouritesCollectionView.reloadData()
                }
            }
        }
        
        self.favouriteModel.showActivityIndicator = { success in
            if success {
              self.shimmer.startShimmeringEffect()
            } else {
              self.shimmer.stopShimmeringEffect()
            }
        }
        
        self.favouriteModel.showNoDataAlert = { success, message in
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

      self.favouriteModel.showNoContentMsg = { success in
        if success {
          self.noFavouriteContentLabel.isHidden = false
          self.favouriteModel.favouriteContents.removeAll()
          self.myFavouritesCollectionView.reloadData()
        } else {
          self.noFavouriteContentLabel.isHidden = true
        }
      }

        self.favouriteModel.showNoInternetView = { success in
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
    }
}

extension PhoenixMyFavouritesViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.favouriteModel.favouriteContents.count
    }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    guard let myFavouriteCell = myFavouritesCollectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL, for: indexPath) as? PhoenixSearchResultCollectionViewCell else {
      return UICollectionViewCell()
    }
    myFavouriteCell.relatedContentCell = self.favouriteModel.favouriteContents[indexPath.row].contentDetails
    let posterUrl = self.favouriteModel.favouriteContents[indexPath.row].contentDetails?.posters?.mobileApps?.first?.fileUrl?.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) ?? ""
    if posterUrl == "" {
      myFavouriteCell.searchResultContentPoster.image = nil
      myFavouriteCell.searchResultContentPoster.backgroundColor = UIColor.gray
        if self.appD.targetName == Target.BritAsiaTV {
            myFavouriteCell.searchResultContentPoster.contentMode = .scaleToFill
        } else {
            myFavouriteCell.searchResultContentPoster.contentMode = .scaleAspectFill
        }
      myFavouriteCell.searchResultContentPoster.layer.cornerRadius = 4.0
      myFavouriteCell.layer.masksToBounds = true
    } else {
      myFavouriteCell.searchResultContentPoster.kf.setImage(with: URL(string: posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
        myFavouriteCell.searchResultContentPoster.backgroundColor = UIColor.gray
          if self.appD.targetName == Target.BritAsiaTV {
              myFavouriteCell.searchResultContentPoster.contentMode = .scaleToFill
          } else {
              myFavouriteCell.searchResultContentPoster.contentMode = .scaleAspectFill
          }
        myFavouriteCell.searchResultContentPoster.layer.cornerRadius = 4.0
        myFavouriteCell.layer.masksToBounds = true
      })
    }
    myFavouriteCell.backgroundColor = UIColor.clear
    myFavouriteCell.layer.masksToBounds = true
    myFavouriteCell.clipsToBounds = true
   
    return myFavouriteCell
  }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        guard MuviTemplate.shared.activeTemplate != .Raiden else {
            let cellSize = CellSize.shared.getLandscapeCellSize()
            return CGSize(width: cellSize.width, height: cellSize.height + 50)
        }
//        if let posters = self.favouriteModel.favouriteContents[0].contentDetails?.posters?.mobileApps?[0].fileUrl {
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
      guard favouriteModel.favouriteContents.indices.contains(indexPath.item),
            favouriteModel.favouriteContents[indexPath.item].contentDetails != nil else {
          return
      }

      let contentTypeId = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentAssetType
      let ugcType = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.ugcType
      
      let allowedLabel = getContentLevel(structureUuid: self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.structureUuid ?? "")

      if (contentTypeId == 1 && ugcType == 2 ) {
        if let selectedContent = self.favouriteModel.favouriteContents[indexPath.item].contentDetails{
          let contentList = ContentList(favourite: selectedContent)
          let shortsInputModel = ShortsInputModel(context: contentList)
          shortsInputModel.showChild = true
          shortsInputModel.screen = .MY_FAVORITE
          ShortsPlayerManager.shared.validatePlayerNavigation(self, input: shortsInputModel, sectionUuid: "")
          return
        }
      }
      
        //Single Part Video
      if ((contentTypeId == 1 || contentTypeId == 4 || contentTypeId == 8 ) && allowedLabel == 0 ) {
          if MuviTemplate.shared.activeTemplate == .Phoenix {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixDetailsPageViewController
            viewController.permalink = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentUuid ?? ""
            viewController.contentType = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentAssetType ?? 1
            viewController.name = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentName ?? ""
            viewController.poster = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.posters?.mobileApps?.first?.fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            viewController.isComingFromSettings = true
            self.navigationController?.pushViewController(viewController, animated: true)
          }
          else if MuviTemplate.shared.activeTemplate == .Raiden {
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_VOD_VC) as! RaidenSinglePartVideoViewController
            viewController.permalink = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentUuid ?? ""
            viewController.name = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentName ?? ""
            viewController.contentType = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentAssetType ?? 1
            viewController.poster = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.posters?.mobileApps?.first?.fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            viewController.isComingFromSettings = true
            self.navigationController?.pushViewController(viewController, animated: true)
          }
        } else if contentTypeId == 1 && (allowedLabel == 2 || allowedLabel == 3) {
            self.goToMultipartVideo(content: self.favouriteModel.favouriteContents[indexPath.item], levelContent: allowedLabel)
        }
        else if contentTypeId == 2 && allowedLabel == 0 {
          if MuviTemplate.shared.activeTemplate == .Phoenix {
            //Audio Single Part
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIO_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixAudioDetailsPageViewController
            viewController.permalink = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentUuid ?? ""
            viewController.name = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentName ?? ""
            viewController.poster = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.posters?.mobileApps?.first?.fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
          } else if MuviTemplate.shared.activeTemplate == .Raiden {
            //Audio Single Part
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_AOD_VC) as! RaidenSinglepartAudioViewController
            viewController.permalink = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentUuid ?? ""
            viewController.name = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentName ?? ""
            viewController.poster = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.posters?.mobileApps?.first?.fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
          }
        } else if contentTypeId == 2 && (allowedLabel == 2 || allowedLabel == 3 ) {
          self.goToMultipartAudio(content: self.favouriteModel.favouriteContents[indexPath.item], levelContent: allowedLabel)
        }
        //MARK: DOCUMENT SINGLE PART
        else if (contentTypeId == 6 && allowedLabel == 0){
            if MuviTemplate.shared.activeTemplate == .Phoenix {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(
                    withIdentifier: Storyboard.PHOENIX_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixDocumentDetailsViewController
                viewController.permalink = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentUuid ?? ""
                viewController.name = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentName ?? ""
                viewController.poster = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.posters?.mobileApps?.first?.fileUrl ?? ""
                viewController.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(viewController, animated: true)
            }else if MuviTemplate.shared.activeTemplate == .Raiden {
                let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(
                    withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_DOC_VC) as! RaidenSinglePartDocumentViewController
                viewController.permalink = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentUuid ?? ""
                viewController.name = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.contentName ?? ""
                viewController.poster = self.favouriteModel.favouriteContents[indexPath.item].contentDetails?.posters?.mobileApps?.first?.fileUrl ?? ""
                viewController.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(viewController, animated: true)
            }
        }
        //MARK: DOCUMENT MULTI PART
        else if (contentTypeId == 6 && allowedLabel == 2 ) || (contentTypeId == 6 && allowedLabel == 3 ){
            self.goToMultipartDocument(content: self.favouriteModel.favouriteContents[indexPath.item], levelContent: allowedLabel)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let footer = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "LoadingFooter", for: indexPath) as! LoadingFooterView
        return footer
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForFooterInSection section: Int) -> CGSize {
        return hasMoreData ? CGSize(width: collectionView.frame.width, height: 50) : .zero
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        let lastIndex = self.favouriteModel.favouriteContents.count - 1
        
        if indexPath.row == lastIndex {
            if #available(iOS 13.0, *) {
                print("$$$ viewFavourites", self.favouriteModel.favouriteContents.count, self.favoriteTotalCount)
                if self.favoriteTotalCount > self.favouriteModel.favouriteContents.count && !self.favouriteModel.apiIsCalling {
                    self.favouriteModel.offsetNumber = self.favouriteModel.offsetNumber + 1
                    self.favouriteModel.showFavouritesContents()
                    self.hasMoreData = true
                }
                else {
                    self.hasMoreData = false
                }
              collectionView.collectionViewLayout.invalidateLayout()
            }
        }
    }
}

extension PhoenixMyFavouritesViewController : NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
            }
            self.favouriteModel.showFavouritesContents(
                refreshingLoadedContent: !self.favouriteModel.favouriteContents.isEmpty
            )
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

extension PhoenixMyFavouritesViewController {
 func goToMultipartDocument(content:ContentFavouriteList, levelContent: Int){
     if MuviTemplate.shared.activeTemplate == .Phoenix {
         let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
         let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_MULTIPART_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartDocumentDetailsViewController
         viewController.permalink = content.contentDetails?.contentUuid ?? ""
         viewController.contentName = content.contentDetails?.contentName ?? ""
         viewController.structureUuid = content.contentDetails?.structureUuid ?? ""
         if levelContent == 2, content.contentDetails?.contentParentUuid ?? "" == ""{
             viewController.contentParentUuid = content.contentDetails?.rootParentUuid ?? ""
         } else {
             viewController.contentParentUuid = content.contentDetails?.contentParentUuid ?? ""
         }
         viewController.rootParentUuid = content.contentDetails?.rootParentUuid ?? ""
         viewController.path = content.contentDetails?.path ?? ""
         viewController.poster = content.contentDetails?.posters?.mobileApps?.first?.fileUrl ?? ""
         
         if levelContent == 2 {
             viewController.mainParentUuid = content.contentDetails?.contentUuid ?? ""
         }
         viewController.hidesBottomBarWhenPushed = true
         self.navigationController?.pushViewController(viewController, animated: true)
     }else if MuviTemplate.shared.activeTemplate == .Raiden {
         let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
         let viewController = storyboard.instantiateViewController(
             withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_DOC_VC) as! RaidenMultiPartDocumentViewController
         viewController.permalink = content.contentDetails?.contentUuid ?? ""
         viewController.contentName = content.contentDetails?.contentName ?? ""
         viewController.structureUuid = content.contentDetails?.structureUuid ?? ""
         if levelContent == 2, content.contentDetails?.contentParentUuid ?? "" == ""{
             viewController.contentParentUuid = content.contentDetails?.rootParentUuid ?? ""
         } else {
             viewController.contentParentUuid = content.contentDetails?.contentParentUuid ?? ""
         }
         viewController.rootParentUuid = content.contentDetails?.rootParentUuid ?? ""
         viewController.path = content.contentDetails?.path ?? ""
         viewController.poster = content.contentDetails?.posters?.mobileApps?.first?.fileUrl ?? ""
         
         if levelContent == 2 {
             viewController.mainParentUuid = content.contentDetails?.contentUuid ?? ""
         }
         viewController.hidesBottomBarWhenPushed = true
         self.navigationController?.pushViewController(viewController, animated: true)
     }
  }

  func goToMultipartVideo(content: ContentFavouriteList, levelContent: Int){
    if MuviTemplate.shared.activeTemplate == .Phoenix {
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController
      viewController.permalink = content.contentDetails?.contentUuid ?? ""
      viewController.contentName = content.contentDetails?.contentName ?? ""
      viewController.structureUuid = content.contentDetails?.structureUuid ?? ""
      if levelContent == 2 {
        if (content.contentDetails?.contentParentUuid ?? "" == ""){
          viewController.contentParentUuid = content.contentDetails?.rootParentUuid ?? ""
        }else{
            viewController.contentParentUuid = content.contentDetails?.contentParentUuid ?? ""
        }
        viewController.mainParentUuid = content.contentDetails?.contentUuid ?? ""
      }
      viewController.rootParentUuid = content.contentDetails?.rootParentUuid ?? ""
      viewController.path = content.contentDetails?.path ?? ""
      viewController.poster = content.contentDetails?.banners?.mobileApps?.first?.fileUrl ?? ""
      viewController.isComingFromSettings = true
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
    else if MuviTemplate.shared.activeTemplate == .Raiden {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
      viewController.permalink = content.contentDetails?.contentUuid ?? ""
      viewController.contentName = content.contentDetails?.contentName ?? ""
      viewController.structureUuid = content.contentDetails?.structureUuid ?? ""
      if levelContent == 2 {
        if (content.contentDetails?.contentParentUuid ?? "" == ""){
          viewController.contentParentUuid = content.contentDetails?.rootParentUuid ?? ""
        }else{
            viewController.contentParentUuid = content.contentDetails?.contentParentUuid ?? ""
        }
        viewController.mainParentUuid = content.contentDetails?.contentUuid ?? ""
      }
      viewController.rootParentUuid = content.contentDetails?.rootParentUuid ?? ""
      viewController.path = content.contentDetails?.path ?? ""
      viewController.poster = content.contentDetails?.banners?.mobileApps?.first?.fileUrl ?? ""
      viewController.isComingFromSettings = true
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
  }

  func goToMultipartAudio(content: ContentFavouriteList, levelContent: Int){
    if MuviTemplate.shared.activeTemplate == .Phoenix {
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_AUDIO_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartAudioDetailsViewController
      viewController.permalink = content.contentDetails?.contentUuid ?? ""
      viewController.contentName = content.contentDetails?.contentName ?? ""
      viewController.poster = content.contentDetails?.banners?.mobileApps?.first?.fileUrl ?? ""
      viewController.structureUuid = content.contentDetails?.structureUuid ?? ""
      viewController.contentParentUuid = content.contentDetails?.contentParentUuid ?? ""
      viewController.rootParentUuid = content.contentDetails?.rootParentUuid ?? ""
      viewController.path = content.contentDetails?.path ?? ""
      if levelContent == 3 {
          viewController.isSeason = true
      }
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
    else if MuviTemplate.shared.activeTemplate == .Raiden {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
      viewController.permalink = content.contentDetails?.contentUuid ?? ""
      viewController.contentName = content.contentDetails?.contentName ?? ""
      viewController.poster = content.contentDetails?.banners?.mobileApps?.first?.fileUrl ?? ""
      viewController.structureUuid = content.contentDetails?.structureUuid ?? ""
      viewController.contentParentUuid = content.contentDetails?.contentParentUuid ?? ""
      viewController.rootParentUuid = content.contentDetails?.rootParentUuid ?? ""
      viewController.path = content.contentDetails?.path ?? ""
      if levelContent == 3 {
          viewController.isSeason = true
      }
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
  }
}

class LoadingFooterView: UICollectionReusableView {
    let spinner = UIActivityIndicatorView(style: .medium)

    override init(frame: CGRect) {
        super.init(frame: frame)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        addSubview(spinner)

        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])

        spinner.startAnimating()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
