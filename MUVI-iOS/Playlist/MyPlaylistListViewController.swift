//
//  MyPlaylistListViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 03/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import Foundation

class MyPlaylistListViewController: UIViewController, SelectContentType {
    
 
    //Top View
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var topViewStackView: UIStackView!
    @IBOutlet weak var audioTopView: UIView!
    @IBOutlet weak var videoTopView: UIView!
    @IBOutlet weak var videoPlaylistButton: UIButton!
    @IBOutlet weak var videoTopBorderView: UIView!
    @IBOutlet weak var videoHeaderLabel: UILabel!
    @IBOutlet weak var audioHeaderLabel: UILabel!
    @IBOutlet weak var audioTopButton: UIButton!
    @IBOutlet weak var audioTopBorderView: UIView!
    @IBOutlet weak var audioPlaylistTableView: UITableView!
    @IBOutlet weak var videoPlaylistTableView: UITableView!
    
    
    //View Model
    let playlistViewModel = MyPlaylistListsViewModel()
    
    
    //It is used for no internet connection
    var noInternetView : PhoenixNoInternetView!
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    var selectedPlaylistType: Int = 2 // 0 - Audio and 1 - Video
    var selectedPlaylistItem: PlaylistItem?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        self.configureNavbar()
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
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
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
        
        if self.selectedPlaylistType == 2 {
            self.videoPlaylistTableView.isHidden = true
            self.audioPlaylistTableView.isHidden = false
        } else {
            self.videoPlaylistTableView.isHidden = false
            self.audioPlaylistTableView.isHidden = true
        }
        self.playlistViewModel.videoPlaylistLists.removeAll()
        self.playlistViewModel.audioPlaylistLists.removeAll()
        
        //Video Table View
        self.videoPlaylistTableView.infiniteScrollIndicatorMargin = 0
        self.videoPlaylistTableView.infiniteScrollTriggerOffset = 500
        self.videoPlaylistTableView.addInfiniteScroll { [weak self] (tableView) -> Void in
            self?.playlistViewModel.page = 1
            self?.playlistViewModel.getVideoPlaylistLists()
        }
        self.videoPlaylistTableView.beginInfiniteScroll(false)
        
        //Audio Table View
        self.audioPlaylistTableView.infiniteScrollTriggerOffset = 500
        self.audioPlaylistTableView.infiniteScrollIndicatorMargin = 0
        self.audioPlaylistTableView.addInfiniteScroll { [weak self] (tableView) -> Void in
            self?.playlistViewModel.page = 1
            self?.playlistViewModel.getAudioAllPlaylistLists()
        }
        self.audioPlaylistTableView.beginInfiniteScroll(false)
        self.updateAudioMiniViewForProfile()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.updateAudioMiniViewForProfile()
    }
    
    //MARK: - Initial Setup For the View
    private func initialSetup(){
        self.setBackgroundColor()
        self.configureNavbar()
        self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        //self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.setupTableView()
        self.setupHeaderUI()
        self.setupCallBacks()
    }
    
    //MARK: - Set Up Table View
    func setupTableView(){
        self.videoPlaylistTableView.backgroundColor = .clear
        self.audioPlaylistTableView.backgroundColor = .clear
        
        self.audioPlaylistTableView.delegate = self
        self.videoPlaylistTableView.delegate = self
        self.audioPlaylistTableView.separatorStyle = .none
        self.videoPlaylistTableView.separatorStyle = .none
        self.audioPlaylistTableView.dataSource = self
        self.videoPlaylistTableView.dataSource = self
        if #available(iOS 15.0, *) {
            self.videoPlaylistTableView.sectionHeaderTopPadding = 0
            self.audioPlaylistTableView.sectionHeaderTopPadding = 0
         }
        self.videoPlaylistTableView.showsVerticalScrollIndicator = false
        self.videoPlaylistTableView.showsHorizontalScrollIndicator = false
        self.audioPlaylistTableView.showsVerticalScrollIndicator = false
        self.audioPlaylistTableView.showsHorizontalScrollIndicator = false
        

        
        self.audioPlaylistTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.audioPlaylistTableView.frame.width, height: 0))
        self.videoPlaylistTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.videoPlaylistTableView.frame.width, height: 0))
        
        self.audioPlaylistTableView.rowHeight = UITableView.automaticDimension
        self.videoPlaylistTableView.rowHeight = UITableView.automaticDimension
      
        //Register Cells
        PlayListStoryboardManager.registerTableViewCell(PlayListStoryboardManager.TableViewCellIdentifier.AudioNewPlaylistCreateTableViewCell, in: self.audioPlaylistTableView)
        PlayListStoryboardManager.registerTableViewCell(PlayListStoryboardManager.TableViewCellIdentifier.AudioPlaylistContentTableViewCell, in: self.audioPlaylistTableView)
        PlayListStoryboardManager.registerTableViewCell(PlayListStoryboardManager.TableViewCellIdentifier.VideoPlaylistContentTableViewCell, in: self.videoPlaylistTableView)
        PlayListStoryboardManager.registerTableViewCell(PlayListStoryboardManager.TableViewCellIdentifier.VideoPlayListCreateTableViewCell, in: self.videoPlaylistTableView)
    }
    
    
    //MARK: - Set up Top HeaderView
    func setupHeaderUI(){
        self.topView.backgroundColor = .clear
        self.audioTopView.backgroundColor = .clear
        self.videoTopView.backgroundColor = .clear
        self.audioTopButton.backgroundColor = .clear
        self.audioHeaderLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIO), font: UIFont.lblBold().withSize(14), textColor: .textColor(), textAlignment: .center)
        self.videoHeaderLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEO), font: UIFont.lblBold().withSize(14), textColor: .textColor(), textAlignment: .center)
        
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            self.audioTopBorderView.isHidden = true
            self.videoTopBorderView.isHidden = true
            self.videoTopView.layer.cornerRadius = self.videoTopView.frame.height / 2
            self.audioTopView.layer.cornerRadius = self.audioTopView.frame.height / 2
            if self.selectedPlaylistType == 2 {
                self.audioTopView.backgroundColor = .buttonColor()
                self.videoTopView.backgroundColor = .placeHolderColor()
                self.audioHeaderLabel.textColor = .textColor()
                self.videoHeaderLabel.textColor = .textColor()
            } else {
                self.audioTopView.backgroundColor = .placeHolderColor()
                self.videoTopView.backgroundColor = .buttonColor()
                self.audioHeaderLabel.textColor = .textColor()
                self.videoHeaderLabel.textColor = .textColor()
            }
        } else {
            
            self.audioTopBorderView.isHidden = false
            self.videoTopBorderView.isHidden = false
            
            if self.selectedPlaylistType == 2 {
                self.audioTopBorderView.backgroundColor = .buttonColor()
                self.videoTopBorderView.backgroundColor = .clear
                self.videoHeaderLabel.textColor = .descriptionTextColor()
            } else {
                self.audioTopBorderView.backgroundColor = .clear
                self.videoTopBorderView.backgroundColor = .buttonColor()
            }
            
        }
    
        self.audioTopButton.addTarget(self, action: #selector(self.audioPlaylistButtonAction), for: .touchUpInside)
        self.videoPlaylistButton.addTarget(self, action: #selector(self.videoPlaylistButtonAction), for: .touchUpInside)
    }
    
    @objc func videoPlaylistButtonAction(){
        self.selectedPlaylistType = 1
        self.playlistViewModel.page = 1
        self.playlistViewModel.videoPlaylistLists.removeAll()
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            self.audioTopView.backgroundColor = .placeHolderColor()
            self.videoTopView.backgroundColor = .buttonColor()
        } else {
            self.audioTopBorderView.backgroundColor = .clear
            self.audioHeaderLabel.textColor = .descriptionTextColor()
            self.videoHeaderLabel.textColor = .textColor()
            self.videoTopBorderView.backgroundColor = .buttonColor()
        }
        self.playlistViewModel.getVideoPlaylistLists()
        self.videoPlaylistTableView.isHidden = false
        self.audioPlaylistTableView.isHidden = true
    }
    
    @objc func audioPlaylistButtonAction(){
        self.selectedPlaylistType = 2
        self.playlistViewModel.page = 1
        self.playlistViewModel.audioPlaylistLists.removeAll()
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            self.audioTopView.backgroundColor = .buttonColor()
            self.videoTopView.backgroundColor = .placeHolderColor()
        } else {
            self.audioTopBorderView.backgroundColor = .buttonColor()
            self.videoTopBorderView.backgroundColor = .clear
            self.audioHeaderLabel.textColor = .textColor()
            self.videoHeaderLabel.textColor = .descriptionTextColor()
        }
        self.playlistViewModel.getAudioAllPlaylistLists()
        self.videoPlaylistTableView.isHidden = true
        self.audioPlaylistTableView.isHidden = false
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
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.MY_PLAYLIST), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    private func setupCallBacks(){
        self.playlistViewModel.reloadTableview = { success in
            if self.selectedPlaylistType == 2 {
                self.audioPlaylistTableView.reloadData()
            } else {
                self.videoPlaylistTableView.reloadData()
            }
        }
        
        self.playlistViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        self.playlistViewModel.deletePlaylistScuccess = { success in
            if success {
                if self.selectedPlaylistType == 2 {
                    self.playlistViewModel.page = 1
                    self.playlistViewModel.getAudioAllPlaylistLists()
                } else {
                    self.playlistViewModel.page = 1
                    self.playlistViewModel.getVideoPlaylistLists()
                }
            }
        }
        
        self.playlistViewModel.makeToast = { message in
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        self.playlistViewModel.finishInfiniteScroll = { success in
            if success {
                self.audioPlaylistTableView.finishInfiniteScroll()
                self.videoPlaylistTableView.finishInfiniteScroll()
            }
        }
    }
}

extension MyPlaylistListViewController : UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == self.audioPlaylistTableView {
            if section == 0 {
                return 1
            } else {
                return self.playlistViewModel.audioPlaylistLists.count
            }
        } else {
            if section == 0 {
                return 1
            } else {
                return self.playlistViewModel.videoPlaylistLists.count
            }
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == self.audioPlaylistTableView {
            if indexPath.section == 0 {
                return self.configCreateAudioPlaylistCell(tableView, cellForRowAt: indexPath)
            } else {
                return self.configContentAudioPlaylistCell(tableView, cellForRowAt: indexPath)
            }
        } else {
            if indexPath.section == 0 {
                return self.configCreateVideolaylistCell(tableView, cellForRowAt: indexPath)
            } else {
                return self.configContentVideoPlaylistCell(tableView, cellForRowAt: indexPath)
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if tableView == self.videoPlaylistTableView {
            if indexPath.section != 0 {
                guard MuviTemplate.shared.activeTemplate != .Raiden else {
                    return CellSize.shared.getLandscapeCellSize().height + 10
                }
                let cellSize = CellSize.shared.getPortrateCellSize()
                let height = cellSize.height
                return height + 10
            } else {
                return 80
            }
        } else {
            return 80
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if  tableView == self.audioPlaylistTableView {
            if indexPath.section == 0 {
                return
            } else {
                self.selectedPlaylistItem = self.playlistViewModel.audioPlaylistLists[indexPath.row]
                if MuviTemplate.shared.activeTemplate == .Raiden {
                    self.goToRaidenAudioPlaylistDetailsPage(permalink: self.selectedPlaylistItem?.playlistUuid ?? "")
                } else {
                    self.goToAudioPlaylistDetailsPage(permalink: self.selectedPlaylistItem?.playlistUuid ?? "")
                }
            }
        } else {
            if indexPath.section == 0 {
                return
            } else {
                self.selectedPlaylistItem = self.playlistViewModel.videoPlaylistLists[indexPath.row]
                if MuviTemplate.shared.activeTemplate == .Raiden {
                    self.goToRaidenVideoPlaylistDetailsPage(permalink: self.selectedPlaylistItem?.playlistUuid ?? "")
                } else {
                    self.goToVideoPlaylistDetailsPage(permalink: self.selectedPlaylistItem?.playlistUuid ?? "")
                }
            }
        }
    }
    
    func goToRaidenAudioPlaylistDetailsPage(permalink: String){
        let vc = PlayListStoryboardManager.instantiateViewController(.RaidenAudioUserPlaylistViewController, from: .Playlist) as! RaidenAudioUserPlaylistViewController
        
        vc.permalink = permalink
        vc.albumCreationDate = self.selectedPlaylistItem?.playlistCreatedDate ?? ""
        vc.albumName = self.selectedPlaylistItem?.playlistName ?? ""
        vc.playlistUuid = self.selectedPlaylistItem?.playlistUuid ?? ""
        vc.userPlaylistData = self.selectedPlaylistItem
        if let contentData = self.selectedPlaylistItem?.contentList {
            vc.albumCount = contentData.count
            if contentData.count > 0 {
                if let firstContentPoster = contentData[0].posters?.mobileApps?[0].fileUrl {
                    vc.poster = firstContentPoster
                }
            }
        }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    func goToAudioPlaylistDetailsPage(permalink: String){
        let vc = PlayListStoryboardManager.instantiateViewController(.AudioUserPlaylistDeatilsViewController, from: .Playlist) as! AudioUserPlaylistDeatilsViewController
        
        vc.permalink = permalink
        vc.albumCreationDate = self.selectedPlaylistItem?.playlistCreatedDate ?? ""
        vc.albumName = self.selectedPlaylistItem?.playlistName ?? ""
        vc.playlistUuid = self.selectedPlaylistItem?.playlistUuid ?? ""
        vc.userPlaylistData = self.selectedPlaylistItem
        if let contentData = self.selectedPlaylistItem?.contentList {
            vc.albumCount = contentData.count
            if contentData.count > 0 {
                if let firstContentPoster = contentData[0].posters?.mobileApps?[0].fileUrl {
                    vc.poster = firstContentPoster
                }
            }
        }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    func goToVideoPlaylistDetailsPage(permalink: String){
        let vc = PlayListStoryboardManager.instantiateViewController(.VideoUserPlaylistDetailsViewController, from: .Playlist) as! VideoUserPlaylistDetailsViewController
        
        vc.permalink = permalink
        vc.albumCreationDate = self.selectedPlaylistItem?.playlistCreatedDate ?? ""
        vc.albumName = self.selectedPlaylistItem?.playlistName ?? ""
        vc.playlistUuid = self.selectedPlaylistItem?.playlistUuid ?? ""
        vc.userPlaylistData = self.selectedPlaylistItem
        if let contentData = self.selectedPlaylistItem?.contentList {
            vc.albumCount = contentData.count
            if contentData.count > 0 {
                if let firstContentPoster = contentData[0].posters?.mobileApps?[0].fileUrl {
                    vc.poster = firstContentPoster
                }
            }
        }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func goToRaidenVideoPlaylistDetailsPage(permalink: String){
        let vc = PlayListStoryboardManager.instantiateViewController(.RaidenVideoUserPlaylistViewController, from: .Playlist) as! RaidenVideoUserPlaylistViewController
        
        vc.permalink = permalink
        vc.albumCreationDate = self.selectedPlaylistItem?.playlistCreatedDate ?? ""
        vc.albumName = self.selectedPlaylistItem?.playlistName ?? ""
        vc.playlistUuid = self.selectedPlaylistItem?.playlistUuid ?? ""
        vc.userPlaylistData = self.selectedPlaylistItem
        if let contentData = self.selectedPlaylistItem?.contentList {
            vc.albumCount = contentData.count
            if contentData.count > 0 {
                if let firstContentPoster = contentData[0].posters?.mobileApps?[0].fileUrl {
                    vc.poster = firstContentPoster
                }
            }
        }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    //MARK:  Config Create Audio Playlist Cell
    func configCreateAudioPlaylistCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> AudioNewPlaylistCreateTableViewCell {
        
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: PlayListStoryboardManager.TableViewCellIdentifier.AudioNewPlaylistCreateTableViewCell, for: indexPath) as! AudioNewPlaylistCreateTableViewCell
        cell.backgroundColor = UIColor.clear
        cell.clipsToBounds = true
        cell.contentMode = .left
        
        // Create Playlist Button Action
        cell.plusButton.addTarget(self, action: #selector(self.createAudioplaylist), for: .touchUpInside)
        
        return cell
    }
    
    //Audio Create
    @objc func createAudioplaylist(){
        let vc = PlayListStoryboardManager.instantiateViewController(PlayListStoryboardManager.ViewControllerIdentifier.CreateMyPlaylistsViewController, from: .Playlist) as! CreateMyPlaylistsViewController
        vc.selectedPlaylistType = 2
        vc.isComingFromChoosePlaylistPage = false
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    //MARK:  Config Create Audio Playlist Cell
    func configContentAudioPlaylistCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> AudioPlaylistContentTableViewCell {
        
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: PlayListStoryboardManager.TableViewCellIdentifier.AudioPlaylistContentTableViewCell, for: indexPath) as! AudioPlaylistContentTableViewCell
        cell.backgroundColor = UIColor.clear
        cell.clipsToBounds = true
        cell.contentMode = .left
        
        // Check if indexPath.row is within bounds of audioPlaylistLists array
        guard indexPath.row < self.playlistViewModel.audioPlaylistLists.count else {
            print("Index out of range")
            return cell
        }
        
        let playlistData = self.playlistViewModel.audioPlaylistLists[indexPath.row]
        
        //Menu Button
        cell.playlistMenuButton.tag = indexPath.row
        cell.playlistMenuButton.addTarget(self, action: #selector(self.playlistMenuButtonClicked(sender:)), for: .touchUpInside)
        cell.playlistMenuButton.tintColor = .textColor()
        
        cell.playlistNameLabel.text = playlistData.playlistName ?? ""
        if let playlistCreationDate = playlistData.playlistCreatedDate {
            cell.playlistCreatedDateLabel.text = ContentSupport.shared.formattedDateString(from: playlistCreationDate)
        }
        
        if let playlistsContents = playlistData.contentList {
           
            /*
             if var currentText = cell.playlistCreatedDateLabel.text {
                 currentText.append(" • \(playlistsContents.count) Tracks")
                 cell.playlistCreatedDateLabel.text = currentText
             }
             */
            
            if playlistsContents.count > 0 {
                if let firstContentPoster = playlistsContents[0].posters?.mobileApps?[0].fileUrl {
                    cell.playlistPosterImage.kf.setImage(with: URL(string: firstContentPoster))
                    cell.playlistPosterImage.contentMode = .scaleAspectFill
                } else {
                    cell.playlistPosterImage.image = UIImage(named: "playlistDefaultAudioImage")?.withRenderingMode(.alwaysTemplate)
                    cell.playlistPosterImage.tintColor = .textColor()
                    cell.playlistPosterImage.contentMode = .center
                }
            } else {
                cell.playlistPosterImage.image = UIImage(named: "playlistDefaultAudioImage")?.withRenderingMode(.alwaysTemplate)
                cell.playlistPosterImage.tintColor = .textColor()
                cell.playlistPosterImage.contentMode = .center
            }
        } else {
            cell.playlistPosterImage.image = UIImage(named: "playlistDefaultAudioImage")?.withRenderingMode(.alwaysTemplate)
            cell.playlistPosterImage.tintColor = .textColor()
            cell.playlistPosterImage.contentMode = .center
        }
        
        return cell
    }
    
    //MARK:  Config Create Video Playlist Cell
    func configCreateVideolaylistCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> VideoPlayListCreateTableViewCell {
        
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: PlayListStoryboardManager.TableViewCellIdentifier.VideoPlayListCreateTableViewCell, for: indexPath) as! VideoPlayListCreateTableViewCell
        cell.backgroundColor = UIColor.clear
        cell.clipsToBounds = true
        cell.contentMode = .left
        
        // Create Playlist Button Action
        cell.plusButton.addTarget(self, action: #selector(self.createVideoplaylist), for: .touchUpInside)
        
        return cell
    }
    
    //Video Create
    @objc func createVideoplaylist(){
        let vc = PlayListStoryboardManager.instantiateViewController(PlayListStoryboardManager.ViewControllerIdentifier.CreateMyPlaylistsViewController, from: .Playlist) as! CreateMyPlaylistsViewController
        vc.isEditPlaylist = false
        vc.isComingFromChoosePlaylistPage = false
        vc.selectedPlaylistType = 1
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    //MARK:  Config Create Video Playlist Cell
    func configContentVideoPlaylistCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> VideoPlaylistContentTableViewCell {
        
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: PlayListStoryboardManager.TableViewCellIdentifier.VideoPlaylistContentTableViewCell, for: indexPath) as! VideoPlaylistContentTableViewCell
        cell.backgroundColor = UIColor.clear
        cell.contentMode = .left
        cell.clipsToBounds = true
        
        // Check if indexPath.row is within bounds of videoPlaylistLists array
        guard indexPath.row < self.playlistViewModel.videoPlaylistLists.count else {
            print("Index out of range")
            return cell
        }
        
        let playlistData = self.playlistViewModel.videoPlaylistLists[indexPath.row]
        
        //Menu Button
        cell.playlistMenuButton.tag = indexPath.row
        cell.playlistMenuButton.addTarget(self, action: #selector(self.playlistMenuButtonClicked(sender:)), for: .touchUpInside)
        cell.playlistMenuButton.tintColor = .textColor()
        
        cell.playlistNameLabel.text = playlistData.playlistName ?? ""
        if let playlistCreationDate = playlistData.playlistCreatedDate {
            cell.playlistCreatedDateLabel.text = ContentSupport.shared.formattedDateString(from: playlistCreationDate)
        }
        
        if let playlistsContents = playlistData.contentList {
            
            /*
             if var currentText = cell.playlistCreatedDateLabel.text {
                 currentText.append(" • \(playlistsContents.count) Videos")
                 cell.playlistCreatedDateLabel.text = currentText
             }
             */
            
            if playlistsContents.count > 0 {
                if let firstContentPoster = playlistsContents[0].posters?.mobileApps?[0].fileUrl {
                    cell.playlistPosterImage.kf.setImage(with: URL(string: firstContentPoster))
                    cell.playlistPosterImage.contentMode = .scaleAspectFill
                } else {
                    cell.playlistPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")?.withRenderingMode(.alwaysTemplate)
                    cell.playlistPosterImage.tintColor = .textColor()
                    cell.playlistPosterImage.contentMode = .center
                }
            } else {
                cell.playlistPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")?.withRenderingMode(.alwaysTemplate)
                cell.playlistPosterImage.tintColor = .textColor()
                cell.playlistPosterImage.contentMode = .center
            }
        } else {
            cell.playlistPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")?.withRenderingMode(.alwaysTemplate)
            cell.playlistPosterImage.tintColor = .textColor()
            cell.playlistPosterImage.contentMode = .center
        }
        
        return cell
    }
    
    @objc func playlistMenuButtonClicked(sender: UIButton){
        let index = sender.tag
        let vc = PlayListStoryboardManager.instantiateViewController(.EditMyPlaylistSheetViewController, from: .Playlist) as! EditMyPlaylistSheetViewController
        
        vc.contentType = self.selectedPlaylistType
        if self.selectedPlaylistType == 1 {
            guard index < self.playlistViewModel.videoPlaylistLists.count else {
                return
            }
            self.selectedPlaylistItem = self.playlistViewModel.videoPlaylistLists[index]
            vc.playlistItemData = self.playlistViewModel.videoPlaylistLists[index]
        } else {
            guard index < self.playlistViewModel.audioPlaylistLists.count else {
                return
            }
            self.selectedPlaylistItem = self.playlistViewModel.audioPlaylistLists[index]
            vc.playlistItemData = self.playlistViewModel.audioPlaylistLists[index]
        }
        vc.modalPresentationStyle = .overFullScreen
        vc.delegate = self
        self.present(vc, animated: true)
    }
    
    func selectedType(type: Int, contentUuid: String) {
        if type == 1 {
            guard let item = self.selectedPlaylistItem else {
                return
            }
            self.goToEditPlaylistVC(playlistItem: item)
        } else {
            guard let item = self.selectedPlaylistItem else {
                return
            }
            self.showDeletePlaylistAlert(playlistItem: item)
        }
    }
    
    func goToEditPlaylistVC(playlistItem: PlaylistItem){
        let vc = PlayListStoryboardManager.instantiateViewController(.CreateMyPlaylistsViewController, from: .Playlist) as! CreateMyPlaylistsViewController
        vc.isEditPlaylist = true
        vc.isComingFromChoosePlaylistPage = false
        vc.playlistName = playlistItem.playlistName ?? ""
        vc.playlistId = playlistItem.playlistUuid ?? ""
        vc.selectedPlaylistType = self.selectedPlaylistType
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func showDeletePlaylistAlert(playlistItem: PlaylistItem){
        let actionSheetController: UIAlertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_PLAYLIST_ALERT)) \(playlistItem.playlistName ?? "")?", preferredStyle: .alert)
        
        //Create and add the Cancel action
        let cancelAction: UIAlertAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), style: .cancel) { action -> Void in
            //Do some stuff
        }
        actionSheetController.addAction(cancelAction)
        
        let nextAction: UIAlertAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE), style: .default) { action -> Void in
          //Delete Playlist Action
          self.playlistViewModel.deleteUserPlaylist(playlistUuid: playlistItem.playlistUuid ?? "")
        }
        actionSheetController.addAction(nextAction)
        self.present(actionSheetController, animated: true, completion: nil)
    }
}
