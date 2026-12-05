//
//  MiniPlayViewController.swift
//  Sapphire
//
//  Created by Anshuman Das on 20/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import AVKit
import AVFoundation
import Muvi6APISDK

typealias Parameters = [String: String]

class MiniPlayViewController: UIViewController, NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
                self.minisCollectionView.isHidden = false
                self.backButton.isHidden = false
                self.getMinisQueueAndSetupPlayer(movieUniqueId ?? "")
            }
        }
    }

    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
      self.isInternetAvailable = isInternetAvailable
    }
    
    @IBOutlet weak var minisCollectionView: UICollectionView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var muteButton: UIButton!
    @IBOutlet weak var topBarHeightConstraint: NSLayoutConstraint!
    
    @IBOutlet var backBtnView: UIView!
    
    var currentPlayingCell: MiniPlayCollectionViewCell? = nil
    var selectedIndex: Int? = 0
    var isFirstTime: Bool = true
    var wasPlaying: Bool = false
    var isDescriptionExpanded: Bool = false
    var minisList: [MiniPlayerStruct] = []
    var movieUniqueId: String!
    var isVideoLiked: Bool = false
    var backActionPerformed = false
    var fromHomeVC = false
    var miniPlayerModel = MiniPlayerViewModel()
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate
    var currentMiniIndex = 0
//    var isMuted = false
    var noscroll:Bool!
    var noInternetView : PhoenixNoInternetView!
    var isInternetAvailable: Bool = false
    var currentContentUuid : String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        AudioPlayerManager.shared.pause()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.backButton.setImage(UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.backButton.tintColor = UIColor.white
        self.muteButton.tintColor = UIColor.textColor()
        self.changeStatusBarStyle()
        self.backButton.isHidden = false
        self.backBtnView.layer.cornerRadius = self.backBtnView.frame.height/2
        self.backBtnView.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        self.setupCallBack()
        self.minisCollectionView.contentInsetAdjustmentBehavior = .never
        self.minisCollectionView.scrollsToTop = false
        if noscroll {
            self.minisCollectionView.isScrollEnabled = false
        }
        else {
            self.minisCollectionView.isScrollEnabled = true
        }
        self.title = ""
        self.topBarHeightConstraint.constant = topbarHeight
        self.muteButton.isHidden = true
        
        if UIApplication.shared.keyWindow != nil {
          let appWindow =  UIApplication.shared.keyWindow!
          self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            self.view.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        
        currentContentUuid = movieUniqueId ?? ""
        self.getMinisQueueAndSetupPlayer(movieUniqueId ?? "")
        
        NotificationCenter.default.addObserver(self, selector: #selector(playPausePlayer), name:Notification.Name(rawValue: "playPauseMinisPlayer"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(pausePlayer), name:Notification.Name(rawValue: "pauseMinisPlayer"), object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        self.navigationController?.isNavigationBarHidden = true
        if self.appD.miniIsMuted {
            self.muteButton.setImage(UIImage(named: "minis_volume_off"), for: .normal)
        }
        else {
            self.muteButton.setImage(UIImage(named: "minis_volume_on"), for: .normal)
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.playPausePlayer()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if backActionPerformed{
            if self.currentPlayingCell?.player != nil{
                self.pausePlayer()
                self.currentPlayingCell?.player = nil
            }
            self.minisCollectionView.reloadData()
        }
            
        self.pausePlayer()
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
    
    @IBAction func backbtnAction(_ sender: UIButton) {
        self.backActionPerformed = true
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func muteBtnAction(_ sender: UIButton) {
        let indexPath = IndexPath.init(row: currentMiniIndex, section: 0)
        let cell = self.minisCollectionView.cellForItem(at: indexPath) as! MiniPlayCollectionViewCell
        
        if cell.player?.isMuted == true {
            cell.player?.isMuted = false
            self.appD.miniIsMuted = false
           // self.isMuted = false
            self.muteButton.setImage(UIImage(named: "minis_volume_on"), for: .normal)
        }
        else {
            cell.player?.isMuted = true
          //  self.isMuted = true
            self.appD.miniIsMuted = true
            self.muteButton.setImage(UIImage(named: "minis_volume_off"), for: .normal)
        }
    }
}

extension MiniPlayViewController {
    func setupCallBack() {
        self.miniPlayerModel.minisQueue = { status, minidataqueue in
            if status {
                
                self.selectedIndex = 0
               
                var allMini = [MiniPlayerStruct]()
                
                if self.minisList.count > 0 {
                    for i in 0...self.minisList.count-1 {
                        let eachMini = self.minisList[i]
                        allMini.append(eachMini)
                    }
                    
                    if minidataqueue?.count ?? 0 > 1 {
                        self.selectedIndex = self.minisList.count
                    }
                    else {
                        //No new mini content
                        return
                    }
                }
               
                if minidataqueue?.count ?? 0 > 0 {
                    for i in 0...(minidataqueue?.count ?? 0)-1 {
                        let eachMini = minidataqueue![i]
                        var containsMini = false
                        
                        if allMini.count > 0 {
                            for j in 0...allMini.count - 1 {
                                if eachMini.contentUuid == allMini[j].contentUuid {
                                    containsMini = true
                                }
                            }
                        }
                        
                        if !containsMini {
                            allMini.append(eachMini)
                        }
                    }
                }
                
                self.minisList = allMini
                print("allMiniList ", self.minisList.count, self.selectedIndex ?? 0)
               
                self.isFirstTime = true
                
                DispatchQueue.main.async {
                    var needToReload: Bool = false
                    if self.minisList.count > 0 && self.minisList.count > self.selectedIndex ?? 0{
                        needToReload = true
                    }
                    guard needToReload == true else { return }
                    self.minisCollectionView.isHidden = false
                    self.minisCollectionView.reloadData()
                    self.minisCollectionView.scrollToItem(at: IndexPath(item: self.selectedIndex ?? 0, section: 0), at: [], animated: false)
                }
            }
            else {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        
        self.miniPlayerModel.showNoInternetView = { success in
            if success {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                    self.minisCollectionView.isHidden = true
                    self.backButton.isHidden = true
                }
            } else {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = true
                    self.minisCollectionView.isHidden = false
                    self.backButton.isHidden = false
                }
            }
        }
    }
    
    func getMinisQueueAndSetupPlayer(_ contentUuid: String) {
        miniPlayerModel.getMinisMediaQueue(content_uuid: contentUuid)
    }
}

extension MiniPlayViewController {
    @objc func playPausePlayer() {
        if wasPlaying == true {
            self.currentPlayingCell?.player?.play()
            wasPlaying = false
        }
    }
    
    @objc func pausePlayer() {
        if self.currentPlayingCell?.player?.isPlaying == true {
            wasPlaying = true
        }
        self.currentPlayingCell?.player?.pause()
    }
    
   
    override public func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        
        if keyPath == "timeControlStatus", let change = change, let newValue = change[NSKeyValueChangeKey.newKey] as? Int, let oldValue = change[NSKeyValueChangeKey.oldKey] as? Int {
            let oldStatus = AVPlayer.TimeControlStatus(rawValue: oldValue)
            let newStatus = AVPlayer.TimeControlStatus(rawValue: newValue)
            if newStatus != oldStatus {
                DispatchQueue.main.async {[weak self] in
                    if newStatus == .playing || newStatus == .paused {
                        self?.muteButton.isHidden = false
                        if self?.appD.miniIsMuted == true {
                            self?.currentPlayingCell?.player?.isMuted = true
                        } else {
                            self?.currentPlayingCell?.player?.isMuted = false
                        }
                        self?.currentPlayingCell?.actIndicator.stopAnimating()
                    } else {
                        self?.currentPlayingCell?.actIndicator.startAnimating()
                    }
                }
            }
        }
        
        let playbackLikelyToKeepUp = self.currentPlayingCell?.player?.currentItem?.isPlaybackLikelyToKeepUp
        
        if playbackLikelyToKeepUp == false {
            self.currentPlayingCell?.actIndicator.startAnimating()
        } else {
            self.muteButton.isHidden = false
            if self.appD.miniIsMuted {
                self.currentPlayingCell?.player?.isMuted = true
            } else {
                self.currentPlayingCell?.player?.isMuted = false
            }
            self.currentPlayingCell?.actIndicator.stopAnimating()
        }
    }
    
    func addObserverToCurrentPlayingCell() {
        NotificationCenter.default.addObserver(self, selector: #selector(playerDidFinishPlaying), name: .AVPlayerItemDidPlayToEndTime, object: currentPlayingCell?.player?.currentItem)
        currentPlayingCell?.player?.addObserver(self, forKeyPath: "timeControlStatus", options: [.old, .new], context: nil)
    }
    
    func removeObserverFromCurrentPlayingCell() {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.AVPlayerItemDidPlayToEndTime, object: currentPlayingCell?.player?.currentItem)
        
        if currentPlayingCell?.player?.observationInfo != nil {
            // currentPlayingCell?.player?.removeObserver(self, forKeyPath: "timeControlStatus", context: nil)
        }
    }
    
    @objc func playerDidFinishPlaying(_ notification: NSNotification) {
        //MARK: Seek the player to start and play again
        currentPlayingCell?.player?.seek(to: .zero)
        currentPlayingCell?.player?.play()
    }
}

extension MiniPlayViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return minisList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MiniPlayCollectionViewCell", for: indexPath) as! MiniPlayCollectionViewCell
        cell.delegate = self
        //MARK: get current mini from list
        let currentMini = self.minisList[indexPath.item]
        
        //MARK: Setup player cell
        cell.setupUI(currentMini)
        cell.goToLogin = {
            self.goToLoginVC()
        }
        if cell.player != nil {
            cell.player = nil
        }
        
        if currentMini.contentVideoURL != "" {
            cell.player = AVPlayer(url: URL(string: currentMini.contentVideoURL)!)
        }
        /*
        else {
            let noVideoAlert = UIAlertController(title: "Alert", message: "Video is not available.", preferredStyle: .alert)
            let okAction = UIAlertAction(title: "Ok", style: .default)
            noVideoAlert.addAction(okAction)
            self.present(noVideoAlert, animated: true)
        }
        */
        
        //MARK: Setup player layer and add to playerContainerView as a subView
        if cell.playerContainerView.playerLayer != nil {
            cell.playerContainerView.playerLayer?.removeFromSuperlayer()
            cell.playerContainerView.playerLayer = nil
        }
        
        let playerLayer = AVPlayerLayer(player: cell.player)
        playerLayer.frame = cell.playerContainerView.bounds
        playerLayer.videoGravity = .resizeAspect//.resizeAspectFill
        playerLayer.layoutIfNeeded()
        cell.playerContainerView.layer.addSublayer(playerLayer)
        cell.playerContainerView.playerLayer = playerLayer
        cell.playerContainerView.frame.size.width = UIScreen.main.bounds.size.width
        cell.playerContainerViewWidthConstraint.constant = UIScreen.main.bounds.size.width
        let gradient = CAGradientLayer()
        gradient.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: cell.playerContainerView.bounds.height)
        let startColor = UIColor.clear
        let endColor = UIColor.black
        gradient.colors = [startColor.cgColor, endColor.cgColor]
        cell.playerContainerView.layer.addSublayer(gradient)
        
        // For the first time, add player observers and play the video
        if isFirstTime && indexPath.row == selectedIndex {
            cell.player?.play()
            currentPlayingCell = cell
            self.addObserverToCurrentPlayingCell()
            isFirstTime = false
        }
        
        if self.appD.miniIsMuted {
            cell.player?.isMuted = true
        }
        else {
            cell.player?.isMuted = false
        }
        
        ///let firstLetter = currentMini.contentName.prefix(1)
        //cell.profileLbl.text = "U"
        
        //MARK: CMS driven login & registration
        if UserDefaults.standard.string(forKey: "require_registration") != "1" {
            cell.likeDislikeStackView.isHidden = true
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        let currentPlayingMini: MiniPlayerStruct = minisList[indexPath.row]
        let movieUniqueId = currentPlayingMini.contentUuid
       
        if movieUniqueId != "" {
//            if indexPath.row == 0 {
//                //self.getMinisQueueAndSetupPlayer(movieUniqueId, queueFlag: .prev)
//            } else if indexPath.row != 0 && indexPath.row == minisList.count - 1 {
//               //self.getMinisQueueAndSetupPlayer(movieUniqueId, queueFlag: .next)
//            }
            
            //MARK: Scrolled to last mini
//            if indexPath.row == minisList.count-1 {
//                self.getMinisQueueAndSetupPlayer(self.minisList[indexPath.row].contentUuid)
//            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return UIScreen.main.bounds.size
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if currentPlayingCell?.player != nil {
            // currentPlayingCell?.player?.pause()
        }
        
        let visibleRect = CGRect(origin: minisCollectionView.contentOffset, size: minisCollectionView.bounds.size)
        let visiblePoint = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
        
        // Get visible indexpath
        let visibleIndexPath = minisCollectionView.indexPathForItem(at: visiblePoint)
      
        if visibleIndexPath != nil {
            let currentVisibleCell = self.minisCollectionView.cellForItem(at: visibleIndexPath!) as? MiniPlayCollectionViewCell

            if !(currentPlayingCell?.player?.isPlaying ?? true) && !(currentVisibleCell?.player?.isPlaying ?? true){
                currentPlayingCell?.player?.play()
            }
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let visibleRect = CGRect(origin: minisCollectionView.contentOffset, size: minisCollectionView.bounds.size)
        let visiblePoint = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
        
        // Get visible indexpath
        let visibleIndexPath = minisCollectionView.indexPathForItem(at: visiblePoint)
        
        // Get Visible cell
        let currentVisibleCell = self.minisCollectionView.cellForItem(at: visibleIndexPath!) as? MiniPlayCollectionViewCell
        
        // Compare if old player cell and new player cell are same
        guard currentPlayingCell != currentVisibleCell else {
            currentVisibleCell?.player?.play()
            
            if visibleIndexPath?.item ?? 0 == self.minisList.count-1 {
                self.getMinisQueueAndSetupPlayer(self.minisList[visibleIndexPath!.item].contentUuid)
            }
            
            return
        }
        
        // Remove old player cell
        if currentPlayingCell?.player != nil {
            currentPlayingCell?.player?.pause()
            currentPlayingCell?.player?.seek(to: .zero)
    
            if let isExpanded = currentPlayingCell?.isDescriptionExpanded, isExpanded == true {
                currentPlayingCell?.manageDescription(currentPlayingCell!.isDescriptionExpanded)
            }
            
            self.removeObserverFromCurrentPlayingCell()
            currentPlayingCell = nil
        }

        // Add new player cell
        currentPlayingCell = currentVisibleCell
        currentPlayingCell?.player?.seek(to: .zero)
        currentPlayingCell?.player?.play()

        self.currentMiniIndex = visibleIndexPath!.item
        self.currentContentUuid = self.minisList[currentMiniIndex].contentUuid
        self.backButton.isHidden = false
        self.addObserverToCurrentPlayingCell()
        
    }
}

extension UIViewController {
    var topbarHeight: CGFloat {
        let topInset = UIApplication.shared.keyWindow?.safeAreaInsets.top ?? 0.0
        return (self.navigationController?.navigationBar.frame.height ?? 0.0) + (topInset == 0.0 ? 20.0 : topInset)
    }
}

extension MiniPlayViewController: MiniPlayCollecitonViewDelegate{
    func likeDislikeTapped(like_status: Int) {
        if like_status == 1{
            self.minisList[currentMiniIndex].totalLikesCount = (self.minisList[currentMiniIndex].totalLikesCount ?? 0) + 1
            self.minisList[currentMiniIndex].likeStatus = 1
        }else if like_status == 2 && self.minisList[currentMiniIndex].likeStatus == 1{
            self.minisList[currentMiniIndex].totalLikesCount = (self.minisList[currentMiniIndex].totalLikesCount ?? 0) - 1
            self.minisList[currentMiniIndex].likeStatus = 2
        }else if like_status == 2{
            self.minisList[currentMiniIndex].likeStatus = 2
        }else if like_status == 0 && self.minisList[currentMiniIndex].likeStatus == 1{
            self.minisList[currentMiniIndex].totalLikesCount = (self.minisList[currentMiniIndex].totalLikesCount ?? 0) - 1
            self.minisList[currentMiniIndex].likeStatus = 0
        }
        self.miniPlayerModel.likeMinis(content_uuid: currentContentUuid, like_status: like_status)
    }
    
    func stopCurrentPlayer(){
        RaidenPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
        self.appD.currentAudioPlayingId = ""
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
    
    func goToLoginVC(){
        self.stopCurrentPlayer()
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
}
