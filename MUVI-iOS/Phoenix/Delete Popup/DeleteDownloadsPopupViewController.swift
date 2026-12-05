//
//  DeleteDownloadsPopupViewController.swift
//  MUVI-iOS
//
//  Created by Dheeraj Kumar Mani on 23/03/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import AVFoundation

class DeleteDownloadsPopupViewController: UIViewController {

    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var popupViewWidthConstraint: NSLayoutConstraint!
    @IBOutlet weak var deleteButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet var deleteAlertLbl: UILabel!
    @IBOutlet var deleteMsgLbl: UILabel!
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var bulkdownload = BulkDownload()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        self.popupView.backgroundColor = UIColor.tabBarColor() // .appbackgroundColor().lighter()
        
        self.deleteAlertLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_FROM_DOWNLOADS),font: UIFont.lblBold().withSize(14),textColor: UIColor.white,textAlignment: .left)
        self.deleteMsgLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_WONT_BE_ABLE_TO_WATCH_THIS_CONTENT_OFFLINE),font: UIFont.normalText().withSize(14),textColor: UIColor.white,textAlignment: .left)
        self.deleteButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE), for: .normal)
        self.cancelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), for: .normal)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    }

    func deleteContents( downloadedContents: [OfflineDataModel], completion: (() -> Void)?) {
        for currentData in downloadedContents {
            
            if currentData.contentlavel == 3 || currentData.contentlavel == 2 {
                
                for currentSeason in currentData.seasonData ?? [] {
                    CoreDataHelper.deleteModels(currentSeason.episodes?.playerData.streamUniqID ?? "", parentUuid: currentSeason.episodes?.playerData.contentParentUuid ?? "") {
                        
                    }
                    let parentUUID = currentSeason.episodes?.playerData.contentParentUuid ?? ""
                    let streamID = currentSeason.episodes?.playerData.streamUniqID ?? ""
                    self.bulkdownload.deleteBulkDownload(parentuuid: parentUUID, contentuuid: streamID)
                 
                }
                NotificationCenter.default.post(name: Notification.Name(rawValue: "fetchUpdatedData"), object: nil)

            } else {
                self.delete(currentData) {}
            }
            
        }
        completion!()
    }
    
    func deleteContents( downloadedContents: [OfflineSeasonData], completion: (() -> Void)?) {
        let dispatchGroup = DispatchGroup()
            
        for currentSeason in downloadedContents {
            let streamID = currentSeason.episodes?.playerData.streamUniqID ?? ""
            let parentUUID = currentSeason.episodes?.playerData.contentParentUuid ?? ""
            
            // Begin async CoreData deletion
            dispatchGroup.enter()
            CoreDataHelper.deleteModels(streamID, parentUuid: parentUUID) {
                print("$$$ deletePopupVC deleteModels")
                dispatchGroup.leave()
            }
            
            // This is synchronous; safe to call here
            self.bulkdownload.deleteBulkDownload(parentuuid: parentUUID, contentuuid: streamID)
        }
        
        // Notify once all deletions are complete
        dispatchGroup.notify(queue: .main) {
            print("$$$ deletePopupVC end")
            NotificationCenter.default.post(name: Notification.Name(rawValue: "fetchUpdatedData"), object: nil)
            completion?()
        }
    }
    
    func deleteChildContents( _ data: OfflineDataModel, completion: (() -> Void)?) {
        CoreDataHelper.fetchModelsForUniqueId(with: data.playerData.streamUniqID ?? "", parentUuid:  data.playerData.contentParentUuid ?? "") { coredata in
            if coredata != nil {
                if data.playerData.contentTypesID == "5" || data.playerData.contentTypesID == "2" {
                   
                    let dbAudioURL = VideoDetailsEntity.fetchData(with: data.playerData.streamUniqID!, parentUuid:  data.playerData.contentParentUuid ?? "")?.videoURL
                    let currentAudioURL = ((AudioPlayerManager.shared.currentTrack?.avPlayerItem()?.asset as? AVURLAsset)?.url)
                
                  //ContentSupport.shared.closeAudioPlayer()
                  let track = self.appD.currentQueue.filter({$0.movieStreamUniqID == data.playerData.contentUniqID})
                  if track.count > 0 && self.appD.isComingFromOffline{
                    AudioPlayerManager.shared.pause()
                    if MuviTemplate.shared.activeTemplate == .Phoenix {
                      guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                        completion?()
                        return
                      }
                      tabBarController.audioStickyPlayer.isHidden = true
                    }
                    else if MuviTemplate.shared.activeTemplate == .Raiden{
                      guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                        completion?()
                        return
                      }
                      tabBarController.audioStickyPlayer.isHidden = true
                    }
                  }
                } else if data.playerData.contentTypesID == "1",
                          self.appD.pictureInPictureController != nil,
                          self.appD.pictureInPictureController.isPictureInPictureActive {
                    
                    let streamUniqID = data.playerData.streamUniqID!
                    let currentVideoURL = (self.appD.pictureInPictureController.playerLayer.player?.currentItem?.asset as? AVURLAsset)?.url
                    
                    if let didURLContainStreamId = currentVideoURL?.absoluteString.contains(streamUniqID), didURLContainStreamId {
                        
                        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEO_IS_PLAYING_PLEASE_END_VIDEO_TO_DELETE), preferredStyle: .alert)
                        
                        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default) {
                            UIAlertAction in
                           
                        }
                        
                        alertController.addAction(okAction)
                        
                        self.present(alertController, animated: true, completion: nil)
                       
                        completion?()
                        return
                        
                    }
                }
                
                CoreDataHelper.deleteModels(data.playerData.streamUniqID!, parentUuid: data.playerData.contentParentUuid ?? "") {
                    CoreDataHelper.deleteBulkModels(parentUUID: data.playerData.contentParentUuid ?? "", contentUUID: data.playerData.streamUniqID ?? "") {
                        NotificationCenter.default.post(name: Notification.Name(rawValue: "fetchUpdatedData"), object: nil)
                        completion?()
                    }
                }
            }
            else {
                completion?()
            }
        }
    }

    func delete(_ data: OfflineDataModel, completion: @escaping () -> Void) {
        CoreDataHelper.fetchModelsForUniqueId(with: data.playerData.streamUniqID ?? "", parentUuid:  data.playerData.contentParentUuid ?? "") { coredata in
            if coredata != nil {
                if data.playerData.contentTypesID == "5" || data.playerData.contentTypesID == "2" {
                   
                    let dbAudioURL = VideoDetailsEntity.fetchData(with: data.playerData.streamUniqID!, parentUuid:  data.playerData.contentParentUuid ?? "")?.videoURL
                    let currentAudioURL = ((AudioPlayerManager.shared.currentTrack?.avPlayerItem()?.asset as? AVURLAsset)?.url)
                
                  //ContentSupport.shared.closeAudioPlayer()
                  AudioPlayerManager.shared.pause()
                    if MuviTemplate.shared.activeTemplate == .Phoenix {
                        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                            return
                        }
                        tabBarController.audioStickyPlayer.isHidden = true
                    }
                   else if MuviTemplate.shared.activeTemplate == .Raiden{
                        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                            return
                        }
                        tabBarController.audioStickyPlayer.isHidden = true
                    }
                  
                    completion()
                    
                } else if data.playerData.contentTypesID == "1",
                          self.appD.pictureInPictureController != nil,
                          self.appD.pictureInPictureController.isPictureInPictureActive {
                    
                    let streamUniqID = data.playerData.streamUniqID!
                    let currentVideoURL = (self.appD.pictureInPictureController.playerLayer.player?.currentItem?.asset as? AVURLAsset)?.url
                    
                    if let didURLContainStreamId = currentVideoURL?.absoluteString.contains(streamUniqID), didURLContainStreamId {
                        
                        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEO_IS_PLAYING_PLEASE_END_VIDEO_TO_DELETE), preferredStyle: .alert)
                        
                        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default) {
                            UIAlertAction in
                           
                        }
                        
                        alertController.addAction(okAction)
                        
                        self.present(alertController, animated: true, completion: nil)
                        return
                        
                    }
                    
                }
                
                CoreDataHelper.deleteModels(data.playerData.streamUniqID!, parentUuid: data.playerData.contentParentUuid ?? "") {
                    self.bulkdownload.deleteBulkDownload(parentuuid: data.playerData.contentParentUuid ?? "", contentuuid: data.playerData.streamUniqID ?? "")
                    NotificationCenter.default.post(name: Notification.Name(rawValue: "fetchUpdatedData"), object: nil)
                    
                    completion()
                }
                
//                ContentDetailsEntity.deleteData(with: data.playerData.streamUniqID!)
//                self.bulkdownload.deleteBulkDownload(parentUUID: data.playerData.contentParentUuid ?? "", contentUUID: data.playerData.streamUniqID ?? "")
//                NotificationCenter.default.post(name: Notification.Name(rawValue: "fetchUpdatedData"), object: nil)

            }
            else {
                completion()
            }
        }
    }
}

extension UIColor {

    func lighter(by percentage: CGFloat = 15.0) -> UIColor? {
        return self.adjust(by: abs(percentage) )
    }

    func darker(by percentage: CGFloat = 15.0) -> UIColor? {
        return self.adjust(by: -1 * abs(percentage) )
    }

    func adjust(by percentage: CGFloat = 15.0) -> UIColor? {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        if self.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
            return UIColor(red: min(red + percentage/100, 1.0),
                           green: min(green + percentage/100, 1.0),
                           blue: min(blue + percentage/100, 1.0),
                           alpha: alpha)
        } else {
            return nil
        }
    }
}

//extension UIColor {
//    func lighter(by percentage: CGFloat = 0.2) -> UIColor {
//        var r: CGFloat = 0
//        var g: CGFloat = 0
//        var b: CGFloat = 0
//        var a: CGFloat = 0
//
//        guard getRed(&r, green: &g, blue: &b, alpha: &a) else {
//            return self
//        }
//
//        return UIColor(
//            red: min(r + (1 - r) * percentage, 1),
//            green: min(g + (1 - g) * percentage, 1),
//            blue: min(b + (1 - b) * percentage, 1),
//            alpha: a
//        )
//    }
//    func brighter(by percentage: CGFloat = 0.2) -> UIColor {
//        var hue: CGFloat = 0
//        var saturation: CGFloat = 0
//        var brightness: CGFloat = 0
//        var alpha: CGFloat = 0
//
//        guard getHue(&hue,
//                     saturation: &saturation,
//                     brightness: &brightness,
//                     alpha: &alpha) else {
//            return self
//        }
//
//        return UIColor(
//            hue: hue,
//            saturation: saturation,
//            brightness: min(brightness + percentage, 1.0),
//            alpha: alpha
//        )
//    }
//    func darker(by percentage: CGFloat = 0.2) -> UIColor {
//        var r: CGFloat = 0
//        var g: CGFloat = 0
//        var b: CGFloat = 0
//        var a: CGFloat = 0
//
//        guard getRed(&r, green: &g, blue: &b, alpha: &a) else {
//            return self
//        }
//
//        return UIColor(
//            red: max(r * (1 - percentage), 0),
//            green: max(g * (1 - percentage), 0),
//            blue: max(b * (1 - percentage), 0),
//            alpha: a
//        )
//    }
//
//}
