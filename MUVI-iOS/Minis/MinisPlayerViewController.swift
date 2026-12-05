//
//  MinisPlayerViewController.swift
//  Sapphire
//
//  Created by Anshuman Das on 12/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import AVFoundation

class MinisPlayerViewController: UIViewController {

    @IBOutlet var tableView: UITableView!
    @IBOutlet var backBtn: UIButton!
    @IBOutlet var soundBtn: UIButton!
    
    var testing = [
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4"]
    
    var testingimg = [
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/BigBuckBunny.jpg",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ElephantsDream.jpg",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4",
    "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4"]
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate

    var miniPlayerModel = MiniPlayerViewModel()
    
    //MARK: Player
    var minisPlayer: AVPlayer? = AVPlayer()
    var playerLayer: AVPlayerLayer? = AVPlayerLayer()
    private var minisPlayerQueue: AVQueuePlayer?
    var initialplay = true
    
    var noPlayerSound = false
    
    var currentMiniIndex = 0
    var playVideo = false
    
    //MARK: Mini Player Data
    var miniPlayerQueue = [MiniPlayerStruct?]()
    var selectedMiniPlayerData: MiniPlayerStruct?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpUI()
        self.setUpTableView()
        self.setupCallBack()
        self.changeStatusBarStyle()
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.tableView.isHidden = true
        ProgressIndicator.shared.show()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        print("========>>>>> selected mini:", self.selectedMiniPlayerData?.contentName)
        miniPlayerModel.getMinisMediaQueue(content_uuid: selectedMiniPlayerData?.contentUuid ?? "")
    }
    
    // MARK: - Setup UI
    fileprivate func setUpUI() {
        self.backBtn.tintColor = UIColor.textColor()
        self.soundBtn.tintColor = UIColor.textColor()
        self.backBtn.addTarget(self, action: #selector(backBtnAction), for: .touchUpInside)
        self.soundBtn.addTarget(self, action: #selector(soundBtnAction), for: .touchUpInside)
    }
    
    // MARK: - Setup Table View
    fileprivate func setUpTableView() {
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.isPagingEnabled = true
        self.tableView.backgroundColor = .appbackgroundColor()
        self.tableView.register(UINib(nibName: MinisStoryBoard.MINIS_PLAYER_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: MinisStoryBoard.MINIS_PLAYER_TABLE_VIEW_CELL)
        
        // self.tableView.isPagingEnabled = false
        // self.tableView.isScrollEnabled = false
        
        self.tableView.rowHeight = UIScreen.main.bounds.height
        self.tableView.estimatedRowHeight = UIScreen.main.bounds.height
        self.tableView.separatorStyle = .none
        self.tableView.isPagingEnabled = true
        self.tableView.bounces = false
        self.tableView.estimatedSectionHeaderHeight = CGFloat.leastNormalMagnitude
        self.tableView.sectionHeaderHeight = CGFloat.leastNormalMagnitude
        self.tableView.estimatedSectionFooterHeight = CGFloat.leastNormalMagnitude
        self.tableView.sectionFooterHeight = CGFloat.leastNormalMagnitude
        self.tableView.contentInsetAdjustmentBehavior = .never
           
    }
    
    func setupCallBack() {
        self.miniPlayerModel.minisQueue = { status, minidataqueue in
            if status {
                let allMiniPlayerData = MiniPlayerDetails.getAllMiniPlayerLists()
                
                if allMiniPlayerData?.count ?? 0 > 0 {
                    
                    self.miniPlayerQueue.removeAll()
                    self.miniPlayerQueue = minidataqueue ?? []
                    
                    for i in 0...self.miniPlayerQueue.count-1 {
                        print("========>>>>> ", self.miniPlayerQueue[i]?.contentName)
                    }
                    
                    /************/
                    var itemslist = [AVPlayerItem]()
                    for i in 0...self.miniPlayerQueue.count-1 {
                        let item1 = AVPlayerItem(url:  URL(string: self.miniPlayerQueue[i]?.contentVideoURL ?? "")!)
                        itemslist.append(item1)
                    }
                    
                    self.minisPlayerQueue = AVQueuePlayer(items: itemslist)
                    /*************/
                    
                    self.tableView.layoutSubviews()
                    self.tableView.isHidden = false
                    self.tableView.reloadData()
                    ProgressIndicator.shared.hide()
                    self.viewDidLayoutSubviews()
                }
            }
            else {
                self.tableView.isHidden = true
                ProgressIndicator.shared.hide()
                self.view.makeToast(message: "No Data Available", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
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
    
    @objc func backBtnAction() {
        self.minisPlayer?.pause()
        self.minisPlayer = nil
        dismissViewController()
    }
    
    @objc func soundBtnAction() {
        if minisPlayer != nil {
            if minisPlayer!.isMuted {
                minisPlayer!.isMuted = false
                self.soundBtn.setImage(UIImage(named: "minis_volume_on"), for: .normal)
            }
            else {
                minisPlayer!.isMuted = true
                self.soundBtn.setImage(UIImage(named: "minis_volume_off"), for: .normal)
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        print("========>>>>>  viewDidLayoutSubviews currentMiniIndex", self.currentMiniIndex)
        
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MinisPlayerTableViewCell {
            cell.playerView.frame = cell.playerView.layer.bounds
            self.view.layoutIfNeeded()
        }
    }
}

//MARK: - UITableView
extension MinisPlayerViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return miniPlayerQueue.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return self.tableView.frame.height
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: MinisPlayerTableViewCell = tableView.dequeueReusableCell(withIdentifier: MinisStoryBoard.MINIS_PLAYER_TABLE_VIEW_CELL, for: indexPath) as! MinisPlayerTableViewCell

        cell.minisplayerDelegate = self

        /***************************************Minis Player View** ************************************/
        
        guard initialplay == true else {
            return cell
        }
        
        initialplay = false
        
        guard miniPlayerQueue[indexPath.row]?.contentVideoURL != nil else {
            return cell
        }

        var minisURL = URL(string: miniPlayerQueue[indexPath.row]!.contentVideoURL)!
        minisPlayer?.pause()
        minisPlayer = nil
        minisPlayer?.replaceCurrentItem(with: nil)
        minisPlayer = AVPlayer(url: minisURL)
        if (minisPlayer?.rate != 0 && minisPlayer?.error == nil) {
           print("vod playing")
        }
        playerLayer = AVPlayerLayer(player: minisPlayer)
        //playerLayer?.videoGravity = .resizeAspectFill
        playerLayer?.frame = cell.playerView.layer.bounds
        cell.playerView.layer.addSublayer(playerLayer!)
        minisPlayer?.play()

        minisPlayer?.addObserver(self, forKeyPath: "rate", options: NSKeyValueObservingOptions(rawValue: NSKeyValueObservingOptions.new.rawValue | NSKeyValueObservingOptions.old.rawValue), context: nil)

        minisPlayer?.addObserver(self, forKeyPath: "timeControlStatus", options: NSKeyValueObservingOptions(rawValue: NSKeyValueObservingOptions.new.rawValue | NSKeyValueObservingOptions.old.rawValue), context: nil)

        minisPlayer?.addObserver(self, forKeyPath: "status", options: NSKeyValueObservingOptions(rawValue: NSKeyValueObservingOptions.new.rawValue | NSKeyValueObservingOptions.old.rawValue), context: nil)

        /****************************************Name and Description** *************************************/
        cell.nameLbl.text = "\(miniPlayerQueue[indexPath.row]?.contentName) ----- \(indexPath.row)"
        cell.descriptionLbl.text = miniPlayerQueue[indexPath.row]?.contentDesc
        cell.descriptionLblTxt = miniPlayerQueue[indexPath.row]?.contentDesc ?? ""
        let firstLetter = miniPlayerQueue[indexPath.row]?.contentName.prefix(1)
        cell.profileNameLbl.text = "\(firstLetter ?? "")".uppercased()
      
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        print("========>>>>> currentMiniIndex display", indexPath.row)
    }

    func tableView(_ tableView: UITableView, didEndDisplaying cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        print("========>>>>> currentMiniIndex didEndDisplaying", indexPath.row)
    
    }
}

// MARK: - ScrollView
extension MinisPlayerViewController: UIScrollViewDelegate {
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
    }

    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        for cell in self.tableView.visibleCells {
            if let row = self.tableView.indexPath(for: cell)?.item {
                print("========>>>>>  :: currentMiniIndex", self.currentMiniIndex, row)
                initialplay = true
                
                self.tableView.reloadRows(at: [IndexPath(row: row, section: 0)], with: .none)
                self.viewDidLayoutSubviews()
                self.tableView.layoutSubviews()
             }
        }
    }
}

//MARK: - Minis Player Delegate
extension MinisPlayerViewController: MinisPlayerDelegate {
    func updatelikeStatus(index: Int, likeStatus: String, likeCount: String) {
    }
    
    func updatedislikeStatus(index: Int, dislikeStatus: String, dislikeCount: String) {
    }
    
    func followStatus(index: Int, followStatus: String, followersCount: String) {
    }
}

//MARK: AVPlayer
extension MinisPlayerViewController {
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        print("---------->>> >>> observeValue")
        if object as AnyObject? === minisPlayer {
            if keyPath == "status" {
                print("---------->>> >>> status")
                if minisPlayer?.status == .readyToPlay {
                    minisPlayer?.play()
                }
            } else if keyPath == "timeControlStatus" {
                print("---------->>> >>> timeControlStatus")
                if #available(iOS 10.0, *) {
                    if minisPlayer?.timeControlStatus == .playing {
//                        self.tableView.isHidden = false
//                        ProgressIndicator.shared.hide()
                    }
                }
            } else if keyPath == "rate" {
                print("---------->>> >>> rate")
                if minisPlayer?.rate ?? 0 == 0 {
//                    self.minisPlayer = nil
//                    dismissViewController()
                }
            }
        }
    }

}
