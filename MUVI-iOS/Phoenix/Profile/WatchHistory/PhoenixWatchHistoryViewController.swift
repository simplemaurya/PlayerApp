//
//  PhenixWatchHistoryViewController.swift
//  Vishwam.tv
//
//  Created by Soubhagya on 07/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import AVFoundation
import MuviPlayer

class PhoenixWatchHistoryViewController: UIViewController {
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var watchHistoryTableView: UITableView!
    @IBOutlet weak var noWatchHistoryLabel: UILabel!

    //It is used for no internet connection
    var noInternetView : PhoenixNoInternetView!
    
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    
    //Media Played History Model
    let watchHistoryModel = MediaPlayedHistoryViewModel()
    let appD = UIApplication.shared.delegate as! AppDelegate
    //var playerViewController = NonDRMOfflineViewController.shared
    var playerViewController = PhoenixPlayerViewController.shared
    var name : String = ""
    var isFullScreen: Bool = true
    var watchHistoryTotalCount = 0

    //MARK: - LifeCycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.setupCallBacks()
        self.initialSetup()
        self.changeStatusBarStyle()
        self.playerViewController.playerDelagte = self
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
      UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
      UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
      UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
      self.updateTabbarStickyPlayerView()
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
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.updateAudioMiniViewForProfile()
    }
    
    //MARK: - Initial Setup
    private func initialSetup(){
        self.configureNavbar()
        self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)

      self.noWatchHistoryLabel.isHidden = true
        self.noWatchHistoryLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND)
      self.noWatchHistoryLabel.textColor = UIColor.textColor()
      self.noWatchHistoryLabel.backgroundColor = UIColor.clear
      self.noWatchHistoryLabel.font = UIFont.lblNormal().withSize(17)
        
        //MARK: - Table View
        self.watchHistoryTableView.delegate = self
        self.watchHistoryTableView.dataSource = self
      self.watchHistoryTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.watchHistoryTableView.frame.width, height: 0))
      self.watchHistoryTableView.estimatedRowHeight = 44.0
      self.watchHistoryTableView.rowHeight = UITableView.automaticDimension
        self.watchHistoryTableView.register(UINib(nibName: Storyboard.PHOENIX_WATCHHISTORY_TABLEVIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_WATCHHISTORY_TABLEVIEW_CELL)
        self.watchHistoryTableView.register(UINib(nibName: Storyboard.PHOENIX_CLEAR_WATCHHISTORY_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_CLEAR_WATCHHISTORY_CELL)
        self.watchHistoryTableView.backgroundColor = UIColor.clear
        ProgressIndicator.shared.show()
        self.watchHistoryModel.showWatchHistory(_offset: self.watchHistoryModel.offsetNumber, _limit: self.watchHistoryModel.limitNo)
    }
    
    //MARK: - Setup Call Backs
    func setupCallBacks(){
        watchHistoryModel.finishInfiniteScroll = { [weak self] _ in
            self?.watchHistoryTableView.tableFooterView = nil
        }
        watchHistoryModel.showActivityIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }

      watchHistoryModel.makeToastForHistory = { msg, success in
        if success == true {
          self.noWatchHistoryLabel.isHidden = false
        } else {
          self.noWatchHistoryLabel.isHidden = true
        }
      }
        
        watchHistoryModel.reloadTableView = { success, totalCount in
            if success {
                DispatchQueue.main.async {
                    self.watchHistoryTotalCount = totalCount
                    self.watchHistoryTableView.reloadData()
                }
            }
        }

        watchHistoryModel.watchHistoryCleared = { success in
          if success == true {
            self.watchHistoryModel.offsetNumber = 1
            self.watchHistoryModel.willStopLoading = false
            self.watchHistoryTotalCount = 0
            self.watchHistoryModel.titles.removeAll()
            self.watchHistoryTableView.reloadData()
              self.watchHistoryModel.showWatchHistory(_offset: self.watchHistoryModel.offsetNumber, _limit: self.watchHistoryModel.limitNo)
          }
        }
        
        watchHistoryModel.showNoDataAlert = { success, message in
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

        //MARK: - show DeafultAlert
      watchHistoryModel.showDeafultAlert = { message in
         // self.alertUtility.showAlertDefault(vc: self, message: message)
      }

      //MARK: - send To PaymentViewController
      watchHistoryModel.sendToPaymentViewController = { output in
          //MARK: - Send to Phoenix Payment VC
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
          let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
          paymentVc.page = output
          paymentVc.isMultipartContent = false

          if self.watchHistoryModel.contentLevel == 2 {
              self.appD.selectedContentUUID = self.watchHistoryModel.rootParentUuid
              paymentVc.multiPartContentUUIDs.append(self.watchHistoryModel.rootParentUuid)
              paymentVc.multiPartContentUUIDs.append(self.watchHistoryModel.contentParentUuid)
              paymentVc.multiPartContentUUIDs.append(self.watchHistoryModel.selectedContentUuid)
              paymentVc.isMultipartContent = true
          }
          else if self.watchHistoryModel.contentLevel == 1 {
              self.appD.selectedContentUUID = self.watchHistoryModel.rootParentUuid
              paymentVc.multiPartContentUUIDs.append(self.watchHistoryModel.rootParentUuid)
              paymentVc.multiPartContentUUIDs.append(self.watchHistoryModel.selectedContentUuid)
              paymentVc.isMultipartContent = true
          }
          paymentVc.hidesBottomBarWhenPushed = true
          self.navigationController?.pushViewController(paymentVc, animated: true)
      }

      //MARK: - Show PaymentAlert Action
      watchHistoryModel.showPaymentAlertAction = { alert in
          self.present(alert, animated: true, completion: nil)
      }



      //MARK: - Go To Youtube Player
      watchHistoryModel.gotoYoutubePlayer = { success in
          if success {
              let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
              let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
              let navCon:UINavigationController = UINavigationController(rootViewController: destination)
            destination.thirdparty_url = self.watchHistoryModel.videoData?.thirdparty_url
              navCon.modalPresentationStyle = .fullScreen
              self.present(navCon, animated: true, completion: nil)
          }
      }

      //MARK: - Go To HTML Player
      watchHistoryModel.gotoHtmlPlayer = { success in
          if success {
              let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
              let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer

              vc.titleNav = "HTML Player"
            vc.movieUrl = self.watchHistoryModel.videoData?.thirdparty_url
              let navigationController = UINavigationController(rootViewController: vc)
              navigationController.modalPresentationStyle = .fullScreen
              self.present(navigationController, animated: true, completion: nil)
          }
      }

      watchHistoryModel.playerViewControllerForVideo = { playerData in
        if playerData.licenseUrl == "" {
          //NON DRM

        } else {
          //DRM
        }
      }

      self.watchHistoryModel.noInternet = { success in
          if success {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
          }
      }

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
        self.navigationController?.navigationBar.backgroundColor = .clear
        self.setBackgroundColor()
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.WATCH_HISTORY), for: .normal)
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
}

extension PhoenixWatchHistoryViewController: UITableViewDelegate, UITableViewDataSource {
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
      if watchHistoryModel.titles.isEmpty {
          return 0
      }
      return watchHistoryModel.titles.count + 1
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    if indexPath.row == tableView.numberOfRows(inSection: 0) - 1 {
      //Clear Button Cell
      guard let clearWatchHistoryCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_CLEAR_WATCHHISTORY_CELL, for: indexPath) as? PhoenixClearWatchHistoryTableViewCell else {
        return UITableViewCell()
      }
      clearWatchHistoryCell.clearWatchHistoryButton.addTarget(self, action: #selector(self.clearwatchHistory), for: .primaryActionTriggered)
      clearWatchHistoryCell.backgroundColor = UIColor.clear
      clearWatchHistoryCell.clipsToBounds = true
      if self.watchHistoryModel.titles.count > 0 && self.watchHistoryModel.willStopLoading {
        clearWatchHistoryCell.clearWatchHistoryButton.isHidden = false
      } else {
        clearWatchHistoryCell.clearWatchHistoryButton.isHidden = true
      }
      return clearWatchHistoryCell
    } else {
      guard let watchHistoryCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_WATCHHISTORY_TABLEVIEW_CELL, for: indexPath) as? PhoenixWatchHistoryTableViewCell else {
        return UITableViewCell()
      }
      watchHistoryCell.backgroundColor = UIColor.clear
      watchHistoryCell.watchHistoryModel = self.watchHistoryModel.titles[indexPath.row]
        if MuviTemplate.shared.activeTemplate == .Raiden {
            let cellSize = CellSize.shared.getLandscapeCellSize()
            watchHistoryCell.posterWidthConstraints.constant = cellSize.width
            watchHistoryCell.posterHeightConstraints.constant = cellSize.height
            watchHistoryCell.setNeedsLayout()
        }
//        } else if let posters = self.watchHistoryModel.titles[0].poster_url {
//        let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: posters)
//        let height = cellSize.height
//        let width = cellSize.width
//        watchHistoryCell.posterWidthConstraints.constant = width
//        watchHistoryCell.posterHeightConstraints.constant = height
//        watchHistoryCell.setNeedsLayout()
//      } 
        else {
        let cellSize = CellSize.shared.getPortrateCellSize()
        let height = cellSize.height
        let width = cellSize.width
        watchHistoryCell.posterWidthConstraints.constant = width
        watchHistoryCell.posterHeightConstraints.constant = height
        watchHistoryCell.setNeedsLayout()
      }
      return watchHistoryCell
    }
  }
  func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
    if indexPath.row != tableView.numberOfRows(inSection: 0) - 1 {
        
        guard MuviTemplate.shared.activeTemplate != .Raiden else {
            return CellSize.shared.getLandscapeCellSize().height
        }
//      if let posters = self.watchHistoryModel.titles[0].poster_url {
//        let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: posters)
//        let height = cellSize.height
//        return height + 12
//      } else {
        let cellSize = CellSize.shared.getPortrateCellSize()
        let height = cellSize.height
        return height
 //     }
    } else {
      return 100
    }
  }
  func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    if indexPath.row != tableView.numberOfRows(inSection: 0) - 1 {
      let contentTypeId = self.watchHistoryModel.titles[indexPath.item].contentAssetType
      let ugcType = self.watchHistoryModel.titles[indexPath.item].ugcType
      
      let allowedLevel = getContentLevel(structureUuid: self.watchHistoryModel.titles[indexPath.item].structureUuid ?? "")
      
      
      if (contentTypeId == 1 && ugcType == 2 ) {
          let selectedContent = self.watchHistoryModel.titles[indexPath.item]
         // let contentList = ContentList(media: selectedContent)
          let shortsInputModel = ShortsInputModel(context: selectedContent)
          shortsInputModel.showChild = true
        shortsInputModel.screen = .WATCH_HISTORY
          ShortsPlayerManager.shared.validatePlayerNavigation(self, input: shortsInputModel, sectionUuid: "")
          return
      }

      if (contentTypeId == 1 || contentTypeId == 4 || contentTypeId == 8 ) && allowedLevel == 0{
        if MuviTemplate.shared.activeTemplate == .Phoenix {
          //Single Part - VOD
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixDetailsPageViewController
          viewController.permalink = self.watchHistoryModel.titles[indexPath.item].permalink ?? ""
          viewController.contentType = self.watchHistoryModel.titles[indexPath.item].contentAssetType ?? 1
          viewController.name = self.watchHistoryModel.titles[indexPath.item].name ?? ""
          viewController.poster = self.watchHistoryModel.titles[indexPath.item].poster_url ?? ""
          viewController.hidesBottomBarWhenPushed = true
          viewController.isComingFromSettings = true
          self.navigationController?.pushViewController(viewController, animated: true)
        }
        else if MuviTemplate.shared.activeTemplate == .Raiden {
          //Single Part - VOD
          let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_VOD_VC) as! RaidenSinglePartVideoViewController
          viewController.permalink = self.watchHistoryModel.titles[indexPath.item].permalink ?? ""
          viewController.name = self.watchHistoryModel.titles[indexPath.item].name ?? ""
          viewController.contentType = self.watchHistoryModel.titles[indexPath.item].contentAssetType ?? 1

          viewController.poster = self.watchHistoryModel.titles[indexPath.item].poster_url ?? ""
          viewController.hidesBottomBarWhenPushed = true
          viewController.isComingFromSettings = true
          self.navigationController?.pushViewController(viewController, animated: true)
        }
      } else if contentTypeId == 1 && (allowedLevel == 2 || allowedLevel == 3 ){
        self.goToMultipartVod(content: self.watchHistoryModel.titles[indexPath.item], contentLevel: allowedLevel)
      }else if (contentTypeId == 7) {
        //MARK: - Channel Content List
        self.goToChannelPage(content: self.watchHistoryModel.titles[indexPath.item], contentLevel: allowedLevel)
      }
    }
  }

  //MARK: - Clear Watch History Cell
    @objc func clearwatchHistory(){
        let actionSheetController: UIAlertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.ARE_YOU_SURE_YOU_WANT_TO_CLEAR_WATCH_HISTORY), preferredStyle: .alert)
        
        //Create and add the Cancel action
        let cancelAction: UIAlertAction = UIAlertAction(title:  LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), style: .cancel) { action -> Void in
            //Do some stuff
        }
        actionSheetController.addAction(cancelAction)
        
        let nextAction: UIAlertAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CLEAR), style: .default) { action -> Void in
            self.watchHistoryModel.clearWatchHistory()
            self.watchHistoryTableView.tableFooterView?.isHidden = true
        }
        
        actionSheetController.addAction(nextAction)
        self.present(actionSheetController, animated: true, completion: nil)
    }
    
    //MARK: Pagination
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let lastIndex = self.watchHistoryModel.titles.count
        guard indexPath.row == lastIndex,
              lastIndex > 0,
              !self.watchHistoryModel.isLoadingHistory,
              !self.watchHistoryModel.willStopLoading,
              self.watchHistoryTotalCount > lastIndex else { return }

        let spinner = NVActivityIndicatorView(frame: CGRect(x: 0, y: 20, width: tableView.bounds.width, height: 20))
        spinner.type = .circleStrokeSpin
        spinner.color = UIColor.buttonColor()
        spinner.startAnimating()

        let footerView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 44))
        footerView.addSubview(spinner)
        tableView.tableFooterView = footerView
        self.watchHistoryModel.showWatchHistory(_offset: self.watchHistoryModel.offsetNumber + 1, _limit: self.watchHistoryModel.limitNo)
    }
    
}

extension PhoenixWatchHistoryViewController : NoInternetConnectionViewDelegate {
  func refreshCurrentViewController(sender: UIButton) {
    self.watchHistoryModel.offsetNumber = 1
    if self.isInternetAvailable {
      if self.noInternetView != nil {
        self.noInternetView.isHidden = true
      }
        self.watchHistoryModel.showWatchHistory(_offset: self.watchHistoryModel.offsetNumber, _limit: self.watchHistoryModel.limitNo)
    } else {
      if self.noInternetView != nil{
        self.noInternetView.isHidden = false
      }
    }
  }

  func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
    self.isInternetAvailable = isInternetAvailable
  }
}

extension PhoenixWatchHistoryViewController : PlayerDelegate {
    func pauseAd() {
        
    }
    
    func adPlayCompleted() {
        
    }
    
    func previoutButtonTapped(media: MediaQueueModel) {
        
    }
    
    func nextButtonTapped(media: MediaQueueModel , isAutoplay: Bool) {
        
    }
    
  func fullscreenButtonTapped(isFullScreen: Bool, isVideoVertical: Bool, item: MuviPlayer.MuviPlayerItem?) {

  }

  func playbackDidEnd() {
    
  }

  func backButtonTabbed() {
    UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
    UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
    UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
    self.watchHistoryTableView.reloadData()
  }
}

extension PhoenixWatchHistoryViewController {
  func goToMultipartVod(content: WatchHistoryViewModel, contentLevel: Int){
    if MuviTemplate.shared.activeTemplate == .Phoenix {
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController
      viewController.permalink = content.permalink ?? ""
      viewController.contentName = content.name ?? ""
      viewController.structureUuid = content.structureUuid ?? ""
      viewController.rootParentUuid = content.rootParentUuid ?? ""
      viewController.path = content.path ?? ""
      viewController.poster = content.poster_url ?? ""

      if contentLevel == 2 {
        if ( content.contentParentUuid ?? "" == ""){
          viewController.contentParentUuid = content.rootParentUuid ?? ""
        }else{
          viewController.contentParentUuid = content.contentParentUuid ?? ""
        }
        viewController.mainParentUuid = content.permalink ?? ""
        if content.permalink != content.rootParentUuid {
          viewController.watchHistoryChildUuid = content.permalink
        }
      }

      viewController.hidesBottomBarWhenPushed = true
      viewController.isComingFromSettings = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
    else if MuviTemplate.shared.activeTemplate == .Raiden {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
      viewController.permalink = content.permalink ?? ""
      viewController.contentName = content.name ?? ""
      viewController.structureUuid = content.structureUuid ?? ""
      viewController.rootParentUuid = content.rootParentUuid ?? ""
      viewController.path = content.path ?? ""
      viewController.poster = content.poster_url ?? ""

      if contentLevel == 2 {
        if ( content.contentParentUuid ?? "" == ""){
          viewController.contentParentUuid = content.rootParentUuid ?? ""
        }else{
          viewController.contentParentUuid = content.contentParentUuid ?? ""
        }
        viewController.mainParentUuid = content.permalink ?? ""
        if content.permalink != content.rootParentUuid {
          viewController.watchHistoryChildUuid = content.permalink
        }
      }

      viewController.hidesBottomBarWhenPushed = true
      viewController.isComingFromSettings = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
  }
  
  func goToChannelPage(content: WatchHistoryViewModel, contentLevel: Int){
    if MuviTemplate.shared.activeTemplate == .Phoenix {
      let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsPageViewController, from: .EPG) as! EPGDetailsPageViewController
      viewController.permalink = content.permalink ?? ""
      viewController.contentName = content.name ?? ""
      viewController.poster = content.poster_url ?? ""
      viewController.banner = content.poster_url ?? ""
      if let data = self.appD.channelDetails {
          viewController.channelDetails = data
      }
      viewController.hidesBottomBarWhenPushed = true
     // viewController.isComingFromSettings = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
    else if MuviTemplate.shared.activeTemplate == .Raiden {
      let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsRaidenViewController, from: .EPG) as! EPGDetailsRaidenViewController
      viewController.permalink = content.permalink ?? ""
      viewController.contentName = content.name ?? ""
      viewController.poster = content.poster_url ?? ""
      viewController.banner = content.poster_url ?? ""
      if let data = self.appD.channelDetails {
          viewController.channelDetails = data
      }
      viewController.hidesBottomBarWhenPushed = true
     // viewController.isComingFromSettings = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
  }
  
}
