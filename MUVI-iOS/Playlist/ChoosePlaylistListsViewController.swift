//
//  ChoosePlaylistListsViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 14/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import Foundation


class ChoosePlaylistListsViewController: UIViewController {
    
    @IBOutlet weak var choosePlaylistTableView: UITableView!
    @IBOutlet weak var doneButton: UIButton!
    @IBOutlet private weak var doneButtonBottomConstraint: NSLayoutConstraint!

    private var miniPlayerVisibilityObservation: NSKeyValueObservation?

    private var audioMiniPlayer: UIView? {
        if let tabBar = tabBarController as? PhoenixTabbarViewController {
            return tabBar.audioStickyPlayer
        }
        if let tabBar = tabBarController as? RaidenTabbarViewController {
            return tabBar.audioStickyPlayer
        }
        return nil
    }
  
    //View Model
    let playlistViewModel = MyPlaylistListsViewModel()
    
    
    //It is used for no internet connection
    var noInternetView : PhoenixNoInternetView!
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    let appD = UIApplication.shared.delegate as! AppDelegate
    var selectedPlaylistType: Int = 2 // 0 - Audio and 1 - Video
    var selectedPlaylistItem: PlaylistItem?
    
    //Playlist UUID for Map
    var selectedMappedVideosPlaylistList: [String] = [String]() {
        didSet {
            self.updateDoneButtonState()
        }
    }
    var selectedMappedAudiosPlaylistList: [String] = [String]() {
        didSet {
            self.updateDoneButtonState()
        }
    }
    
    var contentUuid: String = ""
    var isComingFromPlayerVc: Bool = false
    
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
        updateDoneButtonBottomSpacing()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateDoneButtonBottomSpacing()
    }

    private func observeMiniPlayerVisibility() {
        guard miniPlayerVisibilityObservation == nil, let player = audioMiniPlayer else { return }
        miniPlayerVisibilityObservation = player.observe(\.isHidden, options: [.initial, .new]) { [weak self] _, _ in
            DispatchQueue.main.async { [weak self] in
                self?.updateDoneButtonBottomSpacing()
            }
        }
    }

    private func updateDoneButtonBottomSpacing() {
        var spacing: CGFloat = 0
        if let player = audioMiniPlayer, !player.isHidden, player.superview != nil {
            let playerFrame = player.convert(player.bounds, to: view)
            let safeAreaBottom = view.safeAreaLayoutGuide.layoutFrame.maxY
            if playerFrame.intersects(view.bounds), playerFrame.minY < safeAreaBottom {
                spacing = safeAreaBottom - playerFrame.minY + 12
            }
        }
        if doneButtonBottomConstraint.constant != spacing {
            doneButtonBottomConstraint.constant = spacing
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
       super.viewWillDisappear(animated)
       self.updateAudioMiniViewForProfile()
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
        self.updateAudioMiniViewForProfile()
        observeMiniPlayerVisibility()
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
        
        //Table View
        self.playlistViewModel.videoPlaylistLists.removeAll()
        self.playlistViewModel.audioPlaylistLists.removeAll()
        
        self.choosePlaylistTableView.infiniteScrollIndicatorMargin = 0
        self.choosePlaylistTableView.infiniteScrollTriggerOffset = 500
        self.choosePlaylistTableView.addInfiniteScroll { [weak self] (tableView) -> Void in
            if self?.selectedPlaylistType == 1 {
                self?.playlistViewModel.page = 1
                self?.playlistViewModel.getVideoPlaylistLists()
            } else {
                self?.playlistViewModel.page = 1
                self?.playlistViewModel.getAudioAllPlaylistLists()
            }
        }
        self.choosePlaylistTableView.beginInfiniteScroll(false)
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
        self.setupCallBacks()
        
        self.doneButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DONE), font: .lblBold().withSize(16) ,textColor: .textColor(), backgroundColor: .buttonColor(), isEnabled: false)
        self.doneButton.layer.cornerRadius = 5
        self.doneButton.addTarget(self, action: #selector(self.doneButtonAction(sender:)), for: .touchUpInside)
        self.doneButton.alpha = 0.3
    }
    
    //MARK: - Set Up Table View
    func setupTableView(){
        self.choosePlaylistTableView.backgroundColor = .clear
        self.choosePlaylistTableView.delegate = self
        self.choosePlaylistTableView.separatorStyle = .none
        self.choosePlaylistTableView.showsVerticalScrollIndicator = false
        self.choosePlaylistTableView.showsHorizontalScrollIndicator = false
        self.choosePlaylistTableView.dataSource = self
        if #available(iOS 15.0, *) {
            self.choosePlaylistTableView.sectionHeaderTopPadding = 0
        }
        self.choosePlaylistTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.choosePlaylistTableView.frame.width, height: 0))
        self.choosePlaylistTableView.rowHeight = UITableView.automaticDimension
        
        self.choosePlaylistTableView.showsVerticalScrollIndicator = false
        self.choosePlaylistTableView.showsHorizontalScrollIndicator = false
        
        //Register Cells
        PlayListStoryboardManager.registerTableViewCell(PlayListStoryboardManager.TableViewCellIdentifier.AudioNewPlaylistCreateTableViewCell, in: self.choosePlaylistTableView)
        PlayListStoryboardManager.registerTableViewCell(PlayListStoryboardManager.TableViewCellIdentifier.ChoosePlaylistContentListsTableViewCell, in: self.choosePlaylistTableView)
        PlayListStoryboardManager.registerTableViewCell(PlayListStoryboardManager.TableViewCellIdentifier.VideoPlayListCreateTableViewCell, in: self.choosePlaylistTableView)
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
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CHOOSE_PLAYLIST), for: .normal)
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
            self.choosePlaylistTableView.reloadData()
        }
        
        self.playlistViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        self.playlistViewModel.makeToast = { message in
          UIApplication.shared.keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        self.playlistViewModel.playlistMappedSuccess = { success in
            if success {
                self.navigationController?.popViewController(animated: true)
            }
        }
        
        self.playlistViewModel.finishInfiniteScroll = { success in
            if success {
                self.choosePlaylistTableView.finishInfiniteScroll()
            }
        }
    }
}

extension ChoosePlaylistListsViewController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if self.selectedPlaylistType == 1 {
            return (self.playlistViewModel.videoPlaylistLists.count + 1)
        } else {
            return (self.playlistViewModel.audioPlaylistLists.count + 1)
        }
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        if self.selectedPlaylistType == 1 {
            if indexPath.row == 0 {
                return configCreateVideolaylistCell(tableView, cellForRowAt: indexPath)
            } else {
                return configContentPlaylistCell(tableView, cellForRowAt: indexPath)
            }
        } else {
            if indexPath.row == 0 {
                return configCreateAudioPlaylistCell(tableView, cellForRowAt: indexPath)
            } else {
                return configContentPlaylistCell(tableView, cellForRowAt: indexPath)
            }
        }
        return cell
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
        vc.isComingFromChoosePlaylistPage = true
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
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
        vc.isComingFromChoosePlaylistPage = true
        vc.selectedPlaylistType = 1
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    //MARK:  Config Create Video Playlist Cell
    func configContentPlaylistCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> ChoosePlaylistContentListsTableViewCell {
        
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .ChoosePlaylistContentListsTableViewCell, for: indexPath) as! ChoosePlaylistContentListsTableViewCell
        
        cell.backgroundColor = UIColor.clear
        cell.clipsToBounds = true
        cell.contentMode = .left
        
        var playlistData : PlaylistItem?
        
        if self.selectedPlaylistType == 1 {
            playlistData = self.playlistViewModel.videoPlaylistLists[indexPath.row - 1]
        } else {
            playlistData = self.playlistViewModel.audioPlaylistLists[indexPath.row - 1]
        }
        
        //Menu Button
        cell.playlistMenuButton.tag = indexPath.row - 1
        cell.playlistMenuButton.addTarget(self, action: #selector(self.playlistMenuButtonClicked(sender:)), for: .touchUpInside)
        cell.playlistMenuButton.tintColor = .textColor()
        
        cell.playlistNameLabel.text = playlistData?.playlistName ?? ""
        if let playlistCreationDate = playlistData?.playlistCreatedDate {
            cell.playlistCreatedDateLabel.text = ContentSupport.shared.formattedDateString(from: playlistCreationDate)
        }
        
        if let playlistsContents = playlistData?.contentList {
            
            /*
             if var currentText = cell.playlistCreatedDateLabel.text {
                 currentText.append(" • \(playlistsContents.count) \(self.selectedPlaylistType == 1 ? LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEOS) : LanguageTranslation.shared.getLangString(key: LanguageKey.TRACKS))")
                 cell.playlistCreatedDateLabel.text = currentText
             }
             */
            
            //Contents
            if playlistsContents.count > 0 {
                if let firstContentPoster = playlistsContents[0].posters?.mobileApps?[0].fileUrl {
                    cell.playlistPosterImage.kf.setImage(with: URL(string: firstContentPoster))
                    cell.playlistPosterImage.contentMode = .scaleAspectFill
                } else {
                    if self.selectedPlaylistType == 1 {
                        cell.playlistPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")?.withRenderingMode(.alwaysTemplate)
                        cell.playlistPosterImage.tintColor = .textColor()
                        cell.playlistPosterImage.contentMode = .center
                    } else {
                        cell.playlistPosterImage.image = UIImage(named: "playlistDefaultAudioImage")?.withRenderingMode(.alwaysTemplate)
                        cell.playlistPosterImage.tintColor = .textColor()
                        cell.playlistPosterImage.contentMode = .center
                    }
                }
            } else {
                if self.selectedPlaylistType == 1 {
                    cell.playlistPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")?.withRenderingMode(.alwaysTemplate)
                    cell.playlistPosterImage.tintColor = .textColor()
                    cell.playlistPosterImage.contentMode = .center
                } else {
                    cell.playlistPosterImage.image = UIImage(named: "playlistDefaultAudioImage")?.withRenderingMode(.alwaysTemplate)
                    cell.playlistPosterImage.tintColor = .textColor()
                    cell.playlistPosterImage.contentMode = .center
                }
            }
        } else {
            if self.selectedPlaylistType == 1 {
                cell.playlistPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")?.withRenderingMode(.alwaysTemplate)
                cell.playlistPosterImage.tintColor = .textColor()
                cell.playlistPosterImage.contentMode = .center
            } else {
                cell.playlistPosterImage.image = UIImage(named: "playlistDefaultAudioImage")?.withRenderingMode(.alwaysTemplate)
                cell.playlistPosterImage.tintColor = .textColor()
                cell.playlistPosterImage.contentMode = .center
            }
        }
        
        //Set Width Contstant of the Poster
        if self.selectedPlaylistType == 1 {
            if MuviTemplate.shared.activeTemplate == .Raiden {
                let cellSize = CellSize.shared.getLandscapeCellSize()
                cell.posterWidthConstraint.constant = cellSize.width
                cell.posterHeightConstraint.constant = cellSize.height
                cell.setNeedsLayout()
            } else {
                let cellSize = CellSize.shared.getPortrateCellSize()
                cell.posterWidthConstraint.constant = cellSize.width
                cell.posterHeightConstraint.constant = cellSize.height
                cell.setNeedsLayout()
            }
        } else {
            cell.posterWidthConstraint.constant = 64
            cell.posterHeightConstraint.constant = 64
            cell.setNeedsLayout()
        }
        
        if self.selectedPlaylistType == 1 {
            if self.selectedMappedVideosPlaylistList.contains(playlistData?.playlistUuid ?? "") {
                cell.playlistMenuButton.setImage(UIImage(named: "icon_tick"), for: .normal)
                cell.playlistMenuButton.layer.cornerRadius = cell.playlistMenuButton.frame.height/2
                cell.playlistMenuButton.backgroundColor = .buttonColor()
                cell.playlistMenuButton.tintColor = .textColor()
            } else {
                cell.playlistMenuButton.setImage(UIImage(named: "choosePlaylistUnselectIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
                cell.playlistMenuButton.tintColor = .descriptionTextColor()
                cell.playlistMenuButton.backgroundColor = .clear
            }
        } else {
            if self.selectedMappedAudiosPlaylistList.contains(playlistData?.playlistUuid ?? "") {
                cell.playlistMenuButton.setImage(UIImage(named: "icon_tick"), for: .normal)
                cell.playlistMenuButton.layer.cornerRadius = cell.playlistMenuButton.frame.height/2
                cell.playlistMenuButton.backgroundColor = .buttonColor()
                cell.playlistMenuButton.tintColor = .textColor()
            } else {
                cell.playlistMenuButton.setImage(UIImage(named: "choosePlaylistUnselectIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
                cell.playlistMenuButton.backgroundColor = .clear
                cell.playlistMenuButton.tintColor = .descriptionTextColor()
            }
        }
       
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if self.selectedPlaylistType == 1 {
            if indexPath.row != 0 {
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
    
    
    @objc func playlistMenuButtonClicked(sender: UIButton){
        let index = sender.tag
        if self.selectedPlaylistType == 1 {
            guard index < self.playlistViewModel.videoPlaylistLists.count else {
                return
            }
            self.selectedPlaylistItem = self.playlistViewModel.videoPlaylistLists[index]
            if let contentIndex = self.selectedMappedVideosPlaylistList.firstIndex(of: self.selectedPlaylistItem?.playlistUuid ?? "") {
                self.selectedMappedVideosPlaylistList.remove(at: contentIndex)
            } else {
                self.selectedMappedVideosPlaylistList.append(self.selectedPlaylistItem?.playlistUuid ?? "")
            }
        } else {
            guard index < self.playlistViewModel.audioPlaylistLists.count else {
                return
            }
            self.selectedPlaylistItem = self.playlistViewModel.audioPlaylistLists[index]
            if let contentIndex = self.selectedMappedAudiosPlaylistList.firstIndex(of: self.selectedPlaylistItem?.playlistUuid ?? "") {
                self.selectedMappedAudiosPlaylistList.remove(at: contentIndex)
            } else {
                self.selectedMappedAudiosPlaylistList.append(self.selectedPlaylistItem?.playlistUuid ?? "")
            }
        }
        self.choosePlaylistTableView.reloadData()
    }
    
    //MARK: - Update Done Button State
    private func updateDoneButtonState() {
        let isEnabled = !self.selectedMappedAudiosPlaylistList.isEmpty || !self.selectedMappedVideosPlaylistList.isEmpty
        self.doneButton.isEnabled = isEnabled
        self.doneButton.alpha = isEnabled ? 1.0 : 0.3
    }
    
    
    //MARK: - Done Button Action
    @objc func doneButtonAction(sender: UIButton){
        if self.selectedPlaylistType == 1 {
            if self.selectedMappedVideosPlaylistList.isEmpty {
                return
            } else {
                //Call API for Video Mapped
                self.playlistViewModel.mappedMultiplePlaylists(playlistArray: self.selectedMappedVideosPlaylistList, contentUuid: self.contentUuid)
            }
        } else {
            if self.selectedMappedAudiosPlaylistList.isEmpty {
                return
            } else {
                //Call API For Audio
                self.playlistViewModel.mappedMultiplePlaylists(playlistArray: self.selectedMappedAudiosPlaylistList, contentUuid: self.contentUuid)
            }
        }
    }
}
