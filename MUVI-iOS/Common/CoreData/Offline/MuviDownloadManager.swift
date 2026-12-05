//
//  MuviDownloadManager.swift
//  MUVI-iOS
//
//  Created by Apple on 06/02/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
import Alamofire
import UserNotifications
#if !targetEnvironment(simulator)
import PallyConFPSSDK
import AVFoundation
#endif

let SITE_ID = "XFQI"
let SITE_KEY = "Exca8vG1uYsedRXxd4WfazftemZy0obx"

let USER_ID = "LICENSETOKEN"


class MuviDownloadManager: NSObject{
  
    private var downloadTask: AVAssetDownloadTask!
    private var config: URLSessionConfiguration!
    private var downloadSession: AVAssetDownloadURLSession!
    private override init(){
        super.init()
        config = URLSessionConfiguration.background(withIdentifier: "\(Bundle.main.bundleIdentifier!).background")
        downloadSession = AVAssetDownloadURLSession(configuration: config, assetDownloadDelegate: self, delegateQueue: OperationQueue.main)
    }
    private var appD = UIApplication.shared.delegate as! AppDelegate
    private var controller = Controller()
    public static let shared    = MuviDownloadManager()
    public var delegate: MuviDownloadManagerDelegate?
    var objectC = Controller()
   
    var bulkdownload = BulkDownload()
    var contentDeleted : Bool = false
    private var restoredDownloadUserId: String?
    private var isRestoringDownloads = false
    private var activeDownloadTasks = Set<AVAssetDownloadTask>()  // To track active tasks
    private var alamofireSession = Alamofire.SessionManager.default.session
    var aodDownloadCompleted = false
    
    fileprivate var downloadManager: DownloadManager?
    #if !targetEnvironment(simulator)
    fileprivate var drmDownloadTask: DownloadTask?
    #endif
    
    fileprivate var currentDRMContentID = ""
    fileprivate var currentDRMParentUuid = ""
    
    #if !targetEnvironment(simulator)
    lazy var pallyConFPSSDK: PallyConFPSSDK? = {
        do {
            return try PallyConFPSSDK(siteId: SITE_ID, siteKey: SITE_KEY, fpsLicenseDelegate: self)
        } catch PallyConSDKException.DatabaseProcessError(let message) {
            print("PallyConFPSSDK initilize failed.\n\(message)")
        } catch {
            print("Error: \(error).\nUnkown Error")
        }
        
        return nil
    }()
    #endif
        
    /// <#Description#>
    /// - Parameters:
    ///   - data: Content Details Data
    ///   - isPoster: Indicator for Poster or Banner. Default value false,
    ///   - contentLavel: Content lavel
    ///   - posterLabel : 0 - parent, 1 - season, 2 - child/episode
    fileprivate func downloadImage(data: ContentDetailsEntityModel, imageURL: String ,isPoster: Bool = false, contentLavel: Int = 0, posterLabel:Int){
        
        guard let url = URL(string: imageURL) else{
            print("Not a downloadable URL")
            return
        }
        
        let destination: DownloadRequest.DownloadFileDestination = { _, _ in
            let documentsURL = DownloadDirectory.images!
            let fileName = ((data.movieStreamUniqueId ?? "") + (data.contentParentUuid ?? "") + url.lastPathComponent)
            let filePath = NSString(string: fileName)
            let uniqueFileName = MuviDownloadUtility.getUniqueFileNameWithPath(filePath)
            let fileURL = documentsURL.appendingPathComponent(uniqueFileName as String)
            
            return (fileURL, [.removePreviousFile, .createIntermediateDirectories])
        }
        
        
        
        Alamofire.download(url, to: destination)
            .response { (defaultDownloadResponse) in
                
                if defaultDownloadResponse.response?.statusCode == 200 {
                    var contentDetailsData = data
                    if !isPoster{
                        contentDetailsData.parentBanner = defaultDownloadResponse.destinationURL?.lastPathComponent
                        ///ContentDetailsEntity.updateData(with: contentDetailsData, fieldNames: [.parentBanner])
                        CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.parentBanner])
                    }
                    else{
                        if contentLavel == 3 || contentLavel == 2{
                            if posterLabel == 0{
                                contentDetailsData.parentPoster = defaultDownloadResponse.destinationURL?.lastPathComponent
                                ///ContentDetailsEntity.updateData(with: contentDetailsData, fieldNames: [.parentPoster])
                                CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.parentPoster])
                            }else if posterLabel == 1{
                                contentDetailsData.seasonPoster = defaultDownloadResponse.destinationURL?.lastPathComponent
                                ///ContentDetailsEntity.updateData(with: contentDetailsData, fieldNames: [.seasonPoster])
                                CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.seasonPoster])
                            }else{
                                contentDetailsData.childPoster = defaultDownloadResponse.destinationURL?.lastPathComponent
                                ///ContentDetailsEntity.updateData(with: contentDetailsData, fieldNames: [.childPoster])
                                CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.childPoster])
                            }
                        }else{
                            contentDetailsData.parentPoster = defaultDownloadResponse.destinationURL?.lastPathComponent
                            ///ContentDetailsEntity.updateData(with: contentDetailsData, fieldNames: [.parentPoster])
                            CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.parentPoster])
                        }
                    }
                }
            }
    }
    
    
    fileprivate func downloadSubtitles(data: ContentDetailsEntityModel, subtitleData: SubtitleDetailsEntityModel){
        let subtitle_URL = subtitleData.subtitleURL?.replacingOccurrences(of: " ", with: "%20")
        
        guard let subtitleUrl = URL(string: subtitle_URL ?? "")else{
            print("Not a Subtitle URL")
            return
        }
        
        let destination: DownloadRequest.DownloadFileDestination = { _, _ in
            let documentsURL = DownloadDirectory.subtitles!
            let fileName = subtitleUrl.lastPathComponent
            let filePath = NSString(string: fileName)
            let uniqueFileName = MuviDownloadUtility.getUniqueFileNameWithPath(filePath)
            let fileURL = documentsURL.appendingPathComponent(uniqueFileName as String)
            return (fileURL, [.removePreviousFile, .createIntermediateDirectories])
        }
        
        //subtitleData.subtitleURL ?? ""
        guard let url = URL(string: subtitle_URL ?? "") else{
            print("Not a downloadable URL")
            return
        }
        
        Alamofire.download(url, to: destination)
            .response { (defaultDownloadResponse) in
                
                if defaultDownloadResponse.response?.statusCode == 200 {
                    
                    var subtitleDetailsData = SubtitleDetailsEntityModel()
                    subtitleDetailsData.movieStreamUniqueId = data.movieStreamUniqueId
                    subtitleDetailsData.subtitleName = subtitleData.subtitleName
                    subtitleDetailsData.subtitleLangCode = subtitleData.subtitleLangCode
                    subtitleDetailsData.subtitleURL = defaultDownloadResponse.destinationURL?.lastPathComponent
                    SubtitleDetailsEntity.updateData(with: subtitleDetailsData)
                    
                }
            }
    }
    
    fileprivate func fetchLicenseToken(data: ContentDetailsEntityModel,token: String, fileName: String, bandwidth: String){
        
        let parameters = [
            "authToken"         : self.appD.authToken,
            "stream_uniq_id"    : data.movieStreamUniqueId ?? "",
            "user_id"           : UserDefaults.standard.string(forKey: "id") ?? "",
            "license_type"      : "2",
            "drm_provider"      : "2"
        ]
        ApiGateway.shared.getVideoMediaDetails(data.movieStreamUniqueId ?? "") { (output, error) in
            if let output = output {
                guard let customMetaData = self.getQueryStringParameter(url: output.data?.mediaDetails?.licenseOffline?.fairPlay ?? "", param: "pallycon-customdata-v2") else{
                            return
                   
                        }
                self.downloadDRMVideo(data: data, token: customMetaData, fileName: fileName, bandwidth: bandwidth)
            }else{}
        }
    }
    fileprivate func getQueryStringParameter(url: String, param: String) -> String? {
          guard let url = URLComponents(string: url) else { return nil }
          return url.queryItems?.first(where: { $0.name == param })?.value
        }
    fileprivate func downloadDRMVideo(data: ContentDetailsEntityModel,token: String, fileName: String, bandwidth: String){
        #if !targetEnvironment(simulator)
        do {
            guard let contentURL = URL(string: fileName) else{
                print("Error in Video URL. Please try again")
                return
            }
            self.drmDownloadTask = nil
            
            CoreDataHelper.fetchDownloadData { [self] downloaddata in
                if var currentDownloadElement = downloaddata.filter({ (currentDownloadData) -> Bool in
                    return (currentDownloadData.contentDetails?.movieStreamUniqueId == data.movieStreamUniqueId && currentDownloadData.contentDetails?.contentParentUuid == data.contentParentUuid)
                }).first{
                    currentDownloadElement.downloadStatus = DownloadStatus.downloading
                    CoreDataHelper.updateDownloadModel(currentDownloadElement) {
                        let urlAsset = AVURLAsset(url: contentURL)
                        self.currentDRMParentUuid = data.contentParentUuid ?? ""
                        self.drmDownloadTask = self.pallyConFPSSDK?.createDownloadTask(url: urlAsset.url, userId: USER_ID, contentId: data.movieStreamUniqueId ?? "", token: token,downloadOptions: bandwidth, downloadDelegate: self)
                        self.drmDownloadTask!.resume()
                    }
                    ///CurrentDownloadEntity.updateData(with: currentDownloadElement)
                }
            }
            
            
            
//            if var currentDownloadElement = CurrentDownloadEntity.fetchData().filter({ (currentDownloadData) -> Bool in
//                return currentDownloadData.contentDetails?.movieStreamUniqueId == data.movieStreamUniqueId
//            }).first{
//                currentDownloadElement.downloadStatus = DownloadStatus.downloading
//                CurrentDownloadEntity.updateData(with: currentDownloadElement)
//            }
//            
//            let urlAsset = AVURLAsset(url: contentURL)
//            
//            print("New Download will Start: \(data.movieStreamUniqueId ?? "nil")")
//            drmDownloadTask = pallyConFPSSDK?.createDownloadTask(url: urlAsset.url, userId: USER_ID, contentId: data.movieStreamUniqueId ?? "", token: token,downloadOptions: bandwidth, downloadDelegate: self)
//            drmDownloadTask!.resume()
        } catch(let message) {
            print("PallyConFPSSDK initialize failed.\n\(message)")
        }
        #endif
    }
    
    func cancelDownload(){
        print("Download cancell called")
        DispatchQueue.main.async {
            self.alamofireSession.getTasksWithCompletionHandler { (sessionDataTask, uploadData, downloadData) in
                sessionDataTask.forEach { $0.cancel() }
                uploadData.forEach { $0.cancel() }
                downloadData.forEach { $0.cancel() }
            }
            
            self.downloadManager?.cancel()
            self.downloadManager?.suspend()
            self.downloadTask?.suspend()
            self.downloadTask?.cancel()
            self.downloadTask = nil
        }
        
        CoreDataHelper.fetchDownloadData { downloaddata in
          print("Cancel Download \(downloaddata.count)")
            #if !targetEnvironment(simulator)
            if let _ = self.drmDownloadTask{
                self.drmDownloadTask?.cancel()
                self.drmDownloadTask = nil
                
                let currentContent = downloaddata.filter { (currentContentEntity) -> Bool in
                    return currentContentEntity.contentDetails?.movieStreamUniqueId == self.currentDRMContentID
                }
                ///currentContent.forEach({CurrentDownloadEntity.deleteData(with: $0)})
                currentContent.forEach({CoreDataHelper.deleteDownloadModel($0)})
            }
            #endif
            
            //Add delay to refresh data in downloadchildvc
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
              print("Cancel Download called from cancel function")
                self.checkForNextDownload()
            }
        }
    }
    
    //self.downloadCompleteNotification(data: data, message: "Your video has been downloaded successfully.")

    
    fileprivate func downloadCompleteNotification(data: ContentDetailsEntityModel, message: String) {
        DispatchQueue.main.async {
            let content = UNMutableNotificationContent()
            content.title = (data.contentLevel == 0) ? data.parentName ?? "" : data.childName ?? ""
            content.body = message
            content.sound = UNNotificationSound.default
            content.threadIdentifier = data.movieUniqueId ?? ""
            if #available(iOS 12.0, *) {
                content.summaryArgument  = data.parentName ?? ""
            }
            let trigger = UNTimeIntervalNotificationTrigger.init(timeInterval: 2.0, repeats: false)
            let request = UNNotificationRequest(identifier:"downloadsuccess\(data.movieStreamUniqueId ?? "")", content: content, trigger: trigger)
            UNUserNotificationCenter.current().delegate = self
            UNUserNotificationCenter.current().add(request){(error) in
                if (error != nil){
                    print(error?.localizedDescription as Any)
                }
            }
        }
    }
    
    func gotoPhoenixDownloads() {
        if ((self.appD.topViewController() as? PhoenixMyDownloadViewController) != nil){
            return
        }
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
            let downloadVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MYDOWNLOAD_VIEWCONTROLLER) as! PhoenixMyDownloadViewController
            downloadVc.hidesBottomBarWhenPushed = true
            self.appD.topViewController()?.navigationController?.pushViewController(downloadVc, animated: true)
        }
    }
    
    func gotoRaidenDownloads() {
        if ((self.appD.topViewController() as? RaidenMyDownloadViewController) != nil){
            return
        }
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_PROFILE, bundle: nil)
            let downloadVc = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MYDOWNLOAD_VC) as! RaidenMyDownloadViewController
            downloadVc.hidesBottomBarWhenPushed = true
            self.appD.topViewController()?.navigationController?.pushViewController(downloadVc, animated: true)
        }
    }
    
    func gotoDownload(){
        guard !self.appD.airplayConnected else {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if MuviTemplate.shared.activeTemplate == .Raiden {
            guard appD.topViewController()?.isKind(of: RaidenMyDownloadViewController.self) == false else { return }
            guard appD.topViewController()?.isKind(of: RaidenDownloadsChildViewController.self) == false else {
                appD.topViewController()?.navigationController?.popViewController(animated: false)
                return
            }
            self.gotoRaidenDownloads()
            
        } else {
            guard appD.topViewController()?.isKind(of: PhoenixMyDownloadViewController.self) == false else { return }
            guard appD.topViewController()?.isKind(of: PhoenixDownloadsChildViewController.self) == false else {
                appD.topViewController()?.navigationController?.popViewController(animated: false)
                return
            }
            self.gotoPhoenixDownloads()
        }
    }
}

protocol MuviDownloadManagerDelegate{
//    func muviDownloadManager(downloadManager: DownloadManager, progress: Progress, content: CurrentDownloadEntityModel)
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel)
}

//extension MuviDownloadManagerDelegate{
//    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel){}
//}

typealias DownloadManager = Alamofire.Request

extension MuviDownloadManager: UNUserNotificationCenterDelegate{
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        if notification.request.identifier.starts(with: "downloadsuccess"){
            
            completionHandler( [.alert,.sound,.badge])
            
        }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        if UserDefaults.standard.string(forKey: "id") != nil{
            self.gotoDownload()
        }
    }
}

#if !targetEnvironment(simulator)
extension MuviDownloadManager: PallyConFPSLicenseDelegate{
    func fpsLicenseDidSuccessAcquiring(contentId: String) {
        print(#function, "contentId: \(contentId)")
    }
    
    func fpsLicense(contentId: String, didFailWithError error: Error) {
        print(#function, "contentId: \(contentId)", "Error: \(error.localizedDescription)")
    }
}
#endif

#if !targetEnvironment(simulator)
extension MuviDownloadManager: PallyConFPSDownloadDelegate{
    func downloadContent(_ contentId: String, didStartDownloadWithAsset asset: AVURLAsset, subtitleDisplayName: String) {
        print(#function)
        print("\(contentId), \(asset), \(subtitleDisplayName)")
    }
    
    func downloadContent(_ contentId: String, didStopWithError error: Error?) {
        print(#function)
        print("###Download Cancelled: \(contentId), \(error?.localizedDescription)")
        
    }
    
    func downloadContent(_ contentId: String, didFinishDownloadingTo location: URL) {
        self.contentDeleted = false
        
        CoreDataHelper.fetchDownloadModelsForUniqueId(with: contentId, parentUuid: self.currentDRMParentUuid) { downloaddata in
            self.currentDRMParentUuid = ""
            
            if let currentDownloadData = downloaddata, let currentContentDetails = currentDownloadData.contentDetails {
            
                CoreDataHelper.deleteDownloadModel(currentDownloadData, isDownloadCompleted: true) {
                    
                    CoreDataHelper.fetchVideoForUniqueId(with: currentDownloadData.contentDetails?.movieStreamUniqueId ?? "", parentUuid: currentDownloadData.contentDetails?.contentParentUuid ?? "") { videodata in
                        if var videoDetailsData = videodata {
                            videoDetailsData.videoURL = location.relativePath
                            videoDetailsData.fileSize = String(MuviDownloadUtility.homeDirectoryURL.appendingPathComponent(location.relativePath).fileSize ?? 0)
                            CoreDataHelper.updateVideoModels(videoDetailsData, fieldNames: [.all])
                        }
                        
                        CoreDataHelper.fetchModelsForUniqueId(with: currentDownloadData.contentDetails?.movieStreamUniqueId ?? "", parentUuid: currentDownloadData.contentDetails?.contentParentUuid ?? "") { coredata in
                            if var contentDetailsData = coredata {
                                contentDetailsData.downloadStatus = DownloadStatus.downloaded
                                contentDetailsData.expiryDate = self.getExpiryDate()
                              CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.downloadStatus,.expiryDate]) {
                                    if let _ = self.drmDownloadTask{
                                        self.delegate?.muviDownloadManager(progress: 1.0, content: currentDownloadData)
                                    }
                                ApiGateway.shared.loggerForDownload(contentUuid: currentDownloadData.contentDetails?.movieStreamUniqueId ?? "", contentName: currentDownloadData.contentDetails?.contentName ?? "", contentParentUuid: currentDownloadData.contentDetails?.contentParentUuid ?? "", contentType: 1, mediaType: 1, uploadedUserType: currentDownloadData.contentDetails?.uploadedUserType ?? "", contentCreatedby: currentDownloadData.contentDetails?.contentCreatedBy ?? "") { response, error in
                                  print(response)
                                }
                                    self.bulkdownload.insertUpdateModels(status: "2", parentUUID: currentDownloadData.contentDetails?.contentParentUuid ?? "", contentUUID: currentDownloadData.contentDetails?.movieStreamUniqueId ?? "")
                                    self.downloadCompleteNotification(data: currentContentDetails, message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_VIDEO_DOWNLOADED))
                                    self.checkForNextDownload()
                                }
                            }
                            else {
                                if let _ = self.drmDownloadTask{
                                    self.delegate?.muviDownloadManager(progress: 1.0, content: currentDownloadData)
                                }
                              ApiGateway.shared.loggerForDownload(contentUuid: currentDownloadData.contentDetails?.movieStreamUniqueId ?? "", contentName: currentDownloadData.contentDetails?.contentName ?? "", contentParentUuid: currentDownloadData.contentDetails?.contentParentUuid ?? "", contentType: 1, mediaType: 1, uploadedUserType: currentDownloadData.contentDetails?.uploadedUserType ?? "", contentCreatedby: currentDownloadData.contentDetails?.contentCreatedBy ?? "") { response, error in
                                print(response)
                              }
                                self.bulkdownload.insertUpdateModels(status: "2", parentUUID: currentDownloadData.contentDetails?.contentParentUuid ?? "", contentUUID: currentDownloadData.contentDetails?.movieStreamUniqueId ?? "")
                                self.downloadCompleteNotification(data: currentContentDetails, message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_VIDEO_DOWNLOADED))
                                self.checkForNextDownload()
                            }
                        }
                    }
                }
            }
        }
    }
    
    func downloadContent(_ contentId: String, didLoad timeRange: CMTimeRange, totalTimeRangesLoaded loadedTimeRanges: [NSValue], timeRangeExpectedToLoad: CMTimeRange) {
        
        currentDRMContentID = contentId
        var percentComplete = 0.0
        for value in loadedTimeRanges {
            let loadedTimeRange : CMTimeRange = value.timeRangeValue
            percentComplete += CMTimeGetSeconds(loadedTimeRange.duration) / CMTimeGetSeconds(timeRangeExpectedToLoad.duration)
        }
        
        if let _ = self.drmDownloadTask {
            CoreDataHelper.fetchDownloadData { downloaddata in
                if let currentData = downloaddata.first {
                    if contentId == (currentData.contentDetails?.movieStreamUniqueId ?? ""){
                        self.delegate?.muviDownloadManager(progress: Float(percentComplete), content: currentData)
                    }
                }
                else {
                    return
                }
            }
        }
        else {
            return
        }
        
        
//        guard let _ = self.drmDownloadTask, let currentData = CurrentDownloadEntity.fetchData().first else {
//            print("Could not find the download content")
//            return
//        }
//        if contentId == (currentData.contentDetails?.movieStreamUniqueId ?? ""){
//            delegate?.muviDownloadManager(progress: Float(percentComplete), content: currentData)
//        }
//        print("Progress: \(contentId) => \(currentData.contentDetails?.movieStreamUniqueId ?? "nil") => \(percentComplete)")
    }

}
#endif
//MARK: - Manage downloading
extension MuviDownloadManager {
    
    func addDownloadTask(data: ContentDetailsEntityModel, videoUrl: String, subtitleData: [SubtitleDetailsEntityModel] = [SubtitleDetailsEntityModel](), videoDuration: String, fileSize: String, licenseToken: String = "", bandwidth: String = "") {
        
        let  video_Url = videoUrl.replacingOccurrences(of: " ", with: "%20")
        guard let currentVideoURL = URL(string: video_Url) else{//videoUrl
            return
        }
        
        let videoURLExtension = currentVideoURL.pathExtension
        var videoType = ""
        switch videoURLExtension {
        case "mp3","wav":
            videoType = VideoType.audio
        case "doc","xlsx","pdf","pptx":
            videoType = VideoType.document
        case "m3u8":
            if licenseToken != ""{
                videoType = VideoType.drm
            }else{
                videoType = VideoType.nonDRM
            }
        default:
            print("Not Found")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            //Check any content is currently downloading
            CoreDataHelper.fetchDownloadData { downloaddata in
                let downloadStatus = downloaddata.count > 0 ? DownloadStatus.pending : DownloadStatus.downloading

                CoreDataHelper.saveModels(data) {
                    
                    CoreDataHelper.saveDownloadModel(CurrentDownloadEntityModel(contentDetails: data, downloadStatus: downloadStatus)) {
                        // This completion block is called *after* try ctx.save() finishes
                        let videoData = VideoDetailsEntityModel(movieStreamUniqueId: data.movieStreamUniqueId ?? "", videoURL: video_Url, playedLength: "0.0", duration: videoDuration, fileSize: fileSize, videoType: videoType, licenseToken: licenseToken, bandwidth: bandwidth, userId: UserDefaults.standard.string(forKey: "id") ?? "", parentUuid: data.contentParentUuid ?? "")
                        
                        CoreDataHelper.saveVideoModels(videoData) {
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                for subtitle in subtitleData{
                                    if subtitle.subtitleName?.lowercased() != "off"{
                                        let data = SubtitleDetailsEntityModel(movieStreamUniqueId: data.movieStreamUniqueId ?? "", subtitleName: subtitle.subtitleName ?? "", subtitleLangCode: subtitle.subtitleLangCode ?? "", subtitleURL: subtitle.subtitleURL ?? "", languageType: subtitle.languageType ?? "", parentUuid: data.contentParentUuid ?? "")
                                        SubtitleDetailsEntity.saveData(with: data)
                                    }
                                }
                                
                                if downloadStatus == DownloadStatus.downloading{
                                    self.checkForNextDownload()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    /// Rebuild transfer entries from the durable content queue once per signed-in launch.
    func restoreInterruptedDownloads() {
        DispatchQueue.main.async {
            guard self.appD.isOfflineDownloadEnabled,
                  Reachability.isConnectedToNetwork(),
                  let userId = UserDefaults.standard.string(forKey: "id"), !userId.isEmpty,
                  UserDefaults.standard.string(forKey: "Keylogin") != nil,
                  self.restoredDownloadUserId != userId, !self.isRestoringDownloads else { return }
            if UserDefaults.standard.bool(forKey: "download_only_wifi"),
               Reachability()?.connection != .wifi { return }

            self.isRestoringDownloads = true
            CoreDataHelper.fetchData { contents in
                let unfinished = contents.filter {
                    $0.downloadStatus == DownloadStatus.downloading || $0.downloadStatus == DownloadStatus.pending
                }
                self.restoreDownloadEntries(unfinished, index: 0, userId: userId, succeeded: true) { succeeded in
                    self.isRestoringDownloads = false
                    guard UserDefaults.standard.string(forKey: "id") == userId else { return }
                    if succeeded { self.restoredDownloadUserId = userId }

                    // Reattach surviving background HLS tasks instead of starting duplicates.
                    self.downloadSession.getAllTasks { tasks in
                        DispatchQueue.main.async {
                            guard UserDefaults.standard.string(forKey: "id") == userId else { return }
                            let activeTasks = tasks.compactMap { $0 as? AVAssetDownloadTask }.filter {
                                $0.state == .running || $0.state == .suspended
                            }
                            for task in activeTasks {
                                self.activeDownloadTasks.insert(task)
                                self.downloadTask = task
                                task.resume()
                            }
                            if activeTasks.isEmpty,
                               self.downloadManager?.task?.state != .running,
                               self.currentDRMParentUuid.isEmpty {
                                self.checkForNextDownload()
                            }
                        }
                    }
                }
            }
        }
    }

    private func restoreDownloadEntries(_ contents: [ContentDetailsEntityModel], index: Int, userId: String, succeeded: Bool, completion: @escaping (Bool) -> Void) {
        guard UserDefaults.standard.string(forKey: "id") == userId else { completion(false); return }
        guard index < contents.count else { completion(succeeded); return }
        let content = contents[index]
        let next: (Bool) -> Void = { restored in
            self.restoreDownloadEntries(contents, index: index + 1, userId: userId, succeeded: succeeded && restored, completion: completion)
        }
        CoreDataHelper.fetchVideoForUniqueId(with: content.movieStreamUniqueId ?? "", parentUuid: content.contentParentUuid ?? "") { media in
            if let media = media, let url = URL(string: media.videoURL ?? ""),
               url.scheme == "https" || url.scheme == "http" {
                self.restoreTransferEntry(content, completion: next)
            } else {
                // Bulk items can be saved before their media-detail requests have run.
                self.restoreDownloadMedia(content) { restored in
                    if restored { self.restoreTransferEntry(content, completion: next) }
                    else { next(false) }
                }
            }
        }
    }

    private func restoreTransferEntry(_ content: ContentDetailsEntityModel, completion: @escaping (Bool) -> Void) {
        // Recheck the durable entry in case the user cancelled it during media lookup.
        CoreDataHelper.fetchModelsForUniqueId(with: content.movieStreamUniqueId ?? "", parentUuid: content.contentParentUuid ?? "") { saved in
            guard var saved = saved, saved.userId == UserDefaults.standard.string(forKey: "id"),
                  saved.downloadStatus != DownloadStatus.downloaded else { completion(true); return }
            saved.bulkDownload = "false"
            CoreDataHelper.fetchDownloadModelsForUniqueId(with: saved.movieStreamUniqueId ?? "", parentUuid: saved.contentParentUuid ?? "") { existing in
                if existing != nil { completion(true); return }
                CoreDataHelper.saveDownloadModel(CurrentDownloadEntityModel(contentDetails: saved, downloadStatus: DownloadStatus.pending)) {
                    completion(true)
                }
            }
        }
    }

    private func restoreDownloadMedia(_ content: ContentDetailsEntityModel, completion: @escaping (Bool) -> Void) {
        guard Reachability.isConnectedToNetwork() else { completion(false); return }
        ApiGateway.shared.getVideoMediaDetails(content.movieStreamUniqueId ?? "") { output, error in
            DispatchQueue.main.async {
                guard let details = output?.data?.mediaDetails,
                      content.userId == UserDefaults.standard.string(forKey: "id") else { completion(false); return }
                var url = ""
                var licenseToken = ""
                var bandwidth = ""
                var fileSize = "0"
                var type = VideoType.audio
                if details.contentAssetType == 2 {
                    url = details.audioDetails?.fileUrl ?? ""
                } else if details.contentAssetType == 1 {
                    let video = MuviPlayerModel(mediadetails: details)
                    var resolutions = video.videoResolution?.map { videoDetails(resolution: $0.resolution ?? "", url: $0.url ?? "") } ?? []
                    if !(video.licenseUrl ?? "").isEmpty {
                        resolutions = M3U8Parser.parse(url: video.hls_url ?? "")
                    }
                    let quality = resolutions.isEmpty ? nil : BulkDownloadSingleton.shared.getDownloadQualityForChild(videodetails: resolutions).1
                    url = quality?.url ?? video.videoUrl ?? ""
                    if url.isEmpty { url = video.hls_url ?? "" }
                    licenseToken = video.drmTokenForOffline ?? ""
                    bandwidth = quality?.bandWidth ?? ""
                    fileSize = quality?.videoSize ?? "0"
                    if URL(string: url)?.pathExtension == "m3u8" {
                        type = licenseToken.isEmpty ? VideoType.nonDRM : VideoType.drm
                    } else { type = "" }
                    for subtitle in video.subtitleData ?? [] {
                        let data = SubtitleDetailsEntityModel(movieStreamUniqueId: content.movieStreamUniqueId ?? "", subtitleName: subtitle.subtitleName ?? "", subtitleLangCode: subtitle.languageCode ?? "", subtitleURL: subtitle.subtitleUrl ?? "", languageType: subtitle.languageType ?? "", parentUuid: content.contentParentUuid ?? "")
                        SubtitleDetailsEntity.saveData(with: data)
                    }
                }
                guard let remoteURL = URL(string: url), remoteURL.scheme == "https" || remoteURL.scheme == "http" else {
                    completion(false)
                    return
                }
                let media = VideoDetailsEntityModel(movieStreamUniqueId: content.movieStreamUniqueId ?? "", videoURL: url, playedLength: "0.0", duration: content.duration ?? "0:00", fileSize: fileSize, videoType: type, licenseToken: licenseToken, bandwidth: bandwidth, userId: content.userId ?? "", parentUuid: content.contentParentUuid ?? "")
                CoreDataHelper.fetchVideoForUniqueId(with: content.movieStreamUniqueId ?? "", parentUuid: content.contentParentUuid ?? "") { existing in
                    if existing != nil {
                        CoreDataHelper.updateVideoModels(media, fieldNames: [.all]) { completion(true) }
                    } else {
                        CoreDataHelper.saveVideoModels(media) { completion(true) }
                    }
                }
            }
        }
    }

    fileprivate func checkForNextDownload(){
        self.contentDeleted = false
        CoreDataHelper.fetchDownloadData { downloads in
            guard var current = downloads.first, let content = current.contentDetails else { return }
            CoreDataHelper.fetchModelsForUniqueId(with: content.movieStreamUniqueId ?? "", parentUuid: content.contentParentUuid ?? "") { saved in
                guard let saved = saved, saved.downloadStatus != DownloadStatus.downloaded else {
                    // A stale completed entry must not block the rest of the queue.
                    CoreDataHelper.deleteDownloadModel(current, isDownloadCompleted: true) { self.checkForNextDownload() }
                    return
                }
                CoreDataHelper.fetchVideoForUniqueId(with: saved.movieStreamUniqueId ?? "", parentUuid: saved.contentParentUuid ?? "") { media in
                    guard let media = media, let url = URL(string: media.videoURL ?? ""),
                          url.scheme == "http" || url.scheme == "https" else {
                        // Keep its content record for recovery, but let prepared items proceed.
                        CoreDataHelper.deleteDownloadModel(current, isDownloadCompleted: true) { self.checkForNextDownload() }
                        return
                    }
                    let subtitles = SubtitleDetailsEntity.fetchData().filter {
                        $0.movieStreamUniqueId == saved.movieStreamUniqueId && $0.parentUuid == saved.contentParentUuid
                    }
                    current.downloadStatus = DownloadStatus.downloading
                    CoreDataHelper.updateDownloadModel(current) {
                        self.download(data: saved, videoUrl: media.videoURL ?? "", subtitleData: subtitles, licenseToken: media.licenseToken ?? "", bandwidth: media.bandwidth ?? "")
                    }
                }
            }
        }
    }

    fileprivate func download(data: ContentDetailsEntityModel, videoUrl: String, subtitleData: [SubtitleDetailsEntityModel] = [SubtitleDetailsEntityModel](), licenseToken: String = "", bandwidth: String = "") {
        let  video_Url = videoUrl.replacingOccurrences(of: " ", with: "%20")
        guard let downloadURL = URL(string: video_Url) else{
            return
        }
        
        CoreDataHelper.saveModels(data) {
            if data.contentLevel == 3{
                self.downloadImage(data: data, imageURL: data.childPoster ?? "", isPoster: true, contentLavel: 3, posterLabel: 2)
                self.downloadImage(data: data, imageURL: data.seasonPoster ?? "", isPoster: true, contentLavel: 3, posterLabel: 1)
                self.downloadImage(data: data, imageURL: data.parentPoster ?? "", isPoster: true, contentLavel: 3, posterLabel: 0)
            }else if data.contentLevel == 2{
                self.downloadImage(data: data, imageURL: data.childPoster ?? "", isPoster: true, contentLavel: 2, posterLabel: 2)
                self.downloadImage(data: data, imageURL: data.seasonPoster ?? "", isPoster: true, contentLavel: 2, posterLabel: 1)
                self.downloadImage(data: data, imageURL: data.parentPoster ?? "", isPoster: true, contentLavel: 3, posterLabel: 0)
            }else{
                self.downloadImage(data: data, imageURL: data.parentPoster ?? "", isPoster: true, posterLabel: 0)
            }
            
            for subtitle in subtitleData{
                self.downloadSubtitles(data: data, subtitleData: subtitle)
            }
            
            if licenseToken != ""{
                self.fetchLicenseToken(data: data, token: licenseToken, fileName: video_Url, bandwidth: bandwidth)
            }else{
                CoreDataHelper.fetchVideoForUniqueId(with: data.movieStreamUniqueId ?? "", parentUuid: data.contentParentUuid ?? "") { videodata in
                    if videodata?.videoType == VideoType.nonDRM {
                        self.setupAssetDownload(downloadURL, title: data.movieStreamUniqueId!, bandWidth: Int64(bandwidth) ?? 0)
                    }
                    else {
                        self.downloadVideo(data: data, url: downloadURL)
                    }
                }
            }
        }
    }
    
  func getExpiryDate() -> Date{
    let now = Date()
    var expiryDate = Date()
    let accessPeriodHours = UserDefaults.standard.string(forKey: LanguageTranslation.shared.getLangString(key: UDKey.ACCESS_PERIOD))
    let accessPeriod = Int(accessPeriodHours ?? "720")!/24
    if let futureDate = Calendar.current.date(byAdding: .day, value:accessPeriod , to: now) {
      expiryDate = futureDate
    }
    print("++++FutureDate:\(expiryDate)")
    return expiryDate
   }
  
    func setupAssetDownload(_ url: URL,title: String, bandWidth: Int64) {
        let options = [AVURLAssetAllowsCellularAccessKey: true]
        let asset = AVURLAsset(url: url, options: options)
        downloadTask = downloadSession.makeAssetDownloadTask(asset: asset,
                                                             assetTitle: title,
                                                             assetArtworkData: nil,
                                                             options: [AVAssetDownloadTaskMinimumRequiredMediaBitrateKey: bandWidth])
        activeDownloadTasks.insert(downloadTask) // Add to active tasks
        downloadTask?.resume()
    }
}

//MARK: - Manage video downloading
extension MuviDownloadManager: AVAssetDownloadDelegate {
    
    //Step: 1
    func urlSession(_ session: URLSession, assetDownloadTask: AVAssetDownloadTask, didLoad timeRange: CMTimeRange, totalTimeRangesLoaded loadedTimeRanges: [NSValue], timeRangeExpectedToLoad: CMTimeRange) {
        var percentComplete = 0.0
        for value in loadedTimeRanges {
            let loadedTimeRange = value.timeRangeValue
            percentComplete += loadedTimeRange.duration.seconds / timeRangeExpectedToLoad.duration.seconds
        }
        
        CoreDataHelper.fetchDownloadData { downloaddata in
            if downloaddata.count > 0 {
                self.delegate?.muviDownloadManager(progress: Float(percentComplete), content: downloaddata[0])
                print("$$$ ### progress -", percentComplete, downloaddata[0].contentDetails?.childName)
                if Float(percentComplete) == 1.0{
                    self.contentDeleted = false
                    
                    let currentCompletedDownload = downloaddata[0]
                    
                    CoreDataHelper.fetchModelsForUniqueId(with: currentCompletedDownload.contentDetails?.movieStreamUniqueId ?? "", parentUuid: currentCompletedDownload.contentDetails?.contentParentUuid ?? "") { coredata in
                        if var contentDetailsData = coredata {
                            contentDetailsData.downloadStatus = DownloadStatus.downloaded
                            contentDetailsData.expiryDate = self.getExpiryDate()
                          CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.downloadStatus,.expiryDate]) {
                            ApiGateway.shared.loggerForDownload(contentUuid: currentCompletedDownload.contentDetails?.movieStreamUniqueId ?? "", contentName: currentCompletedDownload.contentDetails?.contentName ?? "", contentParentUuid: currentCompletedDownload.contentDetails?.contentParentUuid ?? "", contentType: 1, mediaType: 1, uploadedUserType: currentCompletedDownload.contentDetails?.uploadedUserType ?? "", contentCreatedby: currentCompletedDownload.contentDetails?.contentCreatedBy ?? "") { response, error in
                              print(response)
                            }
                                self.bulkdownload.insertUpdateModels(status: "2", parentUUID: downloaddata[0].contentDetails!.contentParentUuid ?? "", contentUUID: downloaddata[0].contentDetails!.movieStreamUniqueId ?? "")
                                self.downloadCompleteNotification(data: downloaddata[0].contentDetails!, message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_VIDEO_DOWNLOADED))
                            }
                        }
                        else {
                            self.bulkdownload.insertUpdateModels(status: "2", parentUUID: currentCompletedDownload.contentDetails?.contentParentUuid ?? "", contentUUID: currentCompletedDownload.contentDetails?.movieStreamUniqueId ?? "")
                            self.downloadCompleteNotification(data: downloaddata[0].contentDetails!, message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_VIDEO_DOWNLOADED))
                        }}}}}
    }
    
    //Step: 2 - If download is success
    fileprivate func downloadSuccessAction(videoPath: String){
        CoreDataHelper.fetchDownloadData { downloaddata in
            if let data = downloaddata.first,!self.contentDeleted{
                
                CoreDataHelper.deleteDownloadModel(data, isDownloadCompleted: true) {
                  self.contentDeleted = true
            
                    CoreDataHelper.fetchVideoForUniqueId(with: data.contentDetails?.movieStreamUniqueId ?? "", parentUuid: data.contentDetails?.contentParentUuid ?? "") { videodata in
                        guard var videoDetailsData = videodata else{
                            self.checkForNextDownload()
                            return
                        }
                        
                        videoDetailsData.videoURL = videoPath
                        videoDetailsData.fileSize = String(MuviDownloadUtility.homeDirectoryURL.appendingPathComponent(videoPath).fileSize ?? 0)
                        
                        CoreDataHelper.updateVideoModels(videoDetailsData, fieldNames: [.all]) {
                            
                            CoreDataHelper.fetchModelsForUniqueId(with: data.contentDetails?.movieStreamUniqueId ?? "", parentUuid: data.contentDetails?.contentParentUuid ?? "") { coredata in
                                if var downloadingContent = coredata {
                                    downloadingContent.downloadStatus = DownloadStatus.downloaded
                                   
                                  downloadingContent.expiryDate = self.getExpiryDate()
                                  
                                  CoreDataHelper.updateModels(downloadingContent, fieldNames: [.downloadStatus,.expiryDate]) {
                                        if let _ = self.downloadTask{
//                                          ApiGateway.shared.loggerForDownload(contentUuid: data.contentDetails?.movieStreamUniqueId ?? "", contentName: data.contentDetails?.contentName ?? "", contentParentUuid: data.contentDetails?.contentParentUuid ?? "", contentType: 1, mediaType: 1, uploadedUserType: data.contentDetails?.uploadedUserType ?? "", contentCreatedby: data.contentDetails?.contentCreatedBy ?? "") { response, error in
//                                            print(response)
//                                          }
                                            self.bulkdownload.insertUpdateModels(status: "2", parentUUID: data.contentDetails?.contentParentUuid ?? "", contentUUID: data.contentDetails?.movieStreamUniqueId ?? "")
                                            self.delegate?.muviDownloadManager(progress: 1.0, content: data)
                                        }
                                        self.checkForNextDownload()//1
                                    }
                                }
                                else {
                                    if let _ = self.downloadTask{
                                      ApiGateway.shared.loggerForDownload(contentUuid: data.contentDetails?.movieStreamUniqueId ?? "", contentName: data.contentDetails?.contentName ?? "", contentParentUuid: data.contentDetails?.contentParentUuid ?? "", contentType: 1, mediaType: 1, uploadedUserType: data.contentDetails?.uploadedUserType ?? "", contentCreatedby: data.contentDetails?.contentCreatedBy ?? "") { response, error in
                                        print(response)
                                      }
                                        self.bulkdownload.insertUpdateModels(status: "2", parentUUID: data.contentDetails?.contentParentUuid ?? "", contentUUID: data.contentDetails?.movieStreamUniqueId ?? "")
                                        self.delegate?.muviDownloadManager(progress: 1.0, content: data)
                                    }
                                    
                                    self.checkForNextDownload()
                                }}}}}}}
    }
    
    //Step: 2 - If download is failure
    func downloadFailureAction() {
        CoreDataHelper.fetchDownloadData { downloaddata in
          print("Cancel Download Failure \(downloaddata.count)")
            if let data = downloaddata.first,!self.contentDeleted {
              
                CoreDataHelper.deleteDownloadModel(data, isDownloadCompleted: true) {
                    self.contentDeleted = true
                    self.checkForNextDownload()
                    self.delegate?.muviDownloadManager(progress: 1.0, content: data)
                }
            }
        }
    }
    
    //Step: 3
    func urlSession(_ session: URLSession, assetDownloadTask: AVAssetDownloadTask, didFinishDownloadingTo location: URL) {
        self.downloadSuccessAction(videoPath: location.relativePath)
    }
    
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        self.downloadSuccessAction(videoPath: location.relativePath)
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard error == nil else {
            self.downloadFailureAction()
            
            if let downloadTask = task as? AVAssetDownloadTask {
                activeDownloadTasks.remove(downloadTask)
            }
            
            return
        }
        
        guard task is AVAssetDownloadTask else { return }
    }
    
    // Check if video content is downloading
    func isVideoContentDownloading() -> Bool {
        return !activeDownloadTasks.isEmpty
    }
    
    func isAnyContentDownloading() -> Bool {
        if isVideoContentDownloading() {
            print("Video is downlaoding")
        }
        return true
    }
}

//MARK: - Manage Audio downloading
extension MuviDownloadManager {
    
    fileprivate func downloadVideo(data: ContentDetailsEntityModel, url: URL){
        self.aodDownloadCompleted = false
        
        CoreDataHelper.fetchDownloadData { downloaddata in
            
            if var currentDownloadElement = downloaddata.filter({ (currentDownloadData) -> Bool in
                return (currentDownloadData.contentDetails?.movieStreamUniqueId == data.movieStreamUniqueId && currentDownloadData.contentDetails?.contentParentUuid == data.contentParentUuid)
            }).first{
                currentDownloadElement.downloadStatus = DownloadStatus.downloading
                
                CoreDataHelper.updateDownloadModel(currentDownloadElement) {
                    
                    CoreDataHelper.updateModels(data, fieldNames: [.downloadStatus]) {
                        let destination: DownloadRequest.DownloadFileDestination = { _, _ in
                            let documentsURL = DownloadDirectory.videos!
                            var fileExtension = ""
                            if let contentParentUuid = data.contentParentUuid, !contentParentUuid.isEmpty {
                                fileExtension = "\(data.contentParentUuid ?? "")" + "-" + url.lastPathComponent
                            }
                            else {
                                fileExtension = url.lastPathComponent
                            }
                            let filePath = NSString(string: (fileExtension))
                          if data.contentTypesId == "6"{
                              let uniqueFileName = (data.contentName ?? "") + "." + (fileExtension.pathExtension ?? "")
                              let fileURL = documentsURL.appendingPathComponent(uniqueFileName as String)
                              
                              return (fileURL, [.removePreviousFile, .createIntermediateDirectories])
                          }else{
                            let uniqueFileName = MuviDownloadUtility.getUniqueFileNameWithPath(filePath)
                            let fileURL = documentsURL.appendingPathComponent(uniqueFileName as String)
                            return (fileURL, [.removePreviousFile, .createIntermediateDirectories])
                          }
                        }
                        
                        self.downloadManager = Alamofire.download(url, to: destination).downloadProgress(closure: { (progress) in
                            if downloaddata.count > 0{
                                if (downloaddata[0].contentDetails?.movieStreamUniqueId != data.movieStreamUniqueId && downloaddata[0].contentDetails?.contentParentUuid != data.contentParentUuid){
                                    self.downloadManager?.cancel()
                                    self.downloadManager?.suspend()
                                    
                                    self.alamofireSession.getTasksWithCompletionHandler { (sessionDataTask, uploadData, downloadData) in
                                        sessionDataTask.forEach { $0.cancel() }
                                        uploadData.forEach { $0.cancel() }
                                        downloadData.forEach { $0.cancel() }
                                    }
                                }
                                else{
                                    if self.aodDownloadCompleted {
                                       return
                                   }
                                    
                                   if data.contentTypesId != "6"{
                                       self.delegate?.muviDownloadManager(progress: Float(progress.fractionCompleted), content: downloaddata[0])
                                       print("$$$ ### progress -", progress.fractionCompleted, downloaddata[0].contentDetails?.childName)
                                    }
                                    if progress.fractionCompleted == 1.0{
                                        self.aodDownloadCompleted = true
                                        let currentCompletedDownload = downloaddata[0]
                                        
                                        CoreDataHelper.fetchModelsForUniqueId(with: currentCompletedDownload.contentDetails?.movieStreamUniqueId ?? "", parentUuid: currentCompletedDownload.contentDetails?.contentParentUuid ?? "") { coredata in
                                            if var contentDetailsData = coredata {
                                                contentDetailsData.downloadStatus = DownloadStatus.downloaded
                                                
                                              contentDetailsData.expiryDate = self.getExpiryDate()
                                              
                                              CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.downloadStatus,.expiryDate]) {
                                                    self.bulkdownload.insertUpdateModels(status: "2", parentUUID: contentDetailsData.contentParentUuid ?? "", contentUUID: contentDetailsData.movieStreamUniqueId ?? "")
                                                  if data.contentTypesId == "2"{
                                                    ApiGateway.shared.loggerForDownload(contentUuid: currentCompletedDownload.contentDetails?.movieStreamUniqueId ?? "", contentName: currentCompletedDownload.contentDetails?.contentName ?? "", contentParentUuid: currentCompletedDownload.contentDetails?.contentParentUuid ?? "", contentType: 2, mediaType: 1, uploadedUserType: currentCompletedDownload.contentDetails?.uploadedUserType ?? "", contentCreatedby: currentCompletedDownload.contentDetails?.contentCreatedBy ?? "") { response, error in
                                                      print(response)
                                                    }
                                                    self.downloadCompleteNotification(data: data, message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_AUDIO_DOWNLOADED))
                                                  }
                                                }
                                            }
                                            else {
                                                self.bulkdownload.insertUpdateModels(status: "2", parentUUID: currentCompletedDownload.contentDetails?.contentParentUuid ?? "", contentUUID: currentCompletedDownload.contentDetails?.movieStreamUniqueId ?? "")
                                              ApiGateway.shared.loggerForDownload(contentUuid: currentCompletedDownload.contentDetails?.movieStreamUniqueId ?? "", contentName: currentCompletedDownload.contentDetails?.contentName ?? "", contentParentUuid: currentCompletedDownload.contentDetails?.contentParentUuid ?? "", contentType: 2, mediaType: 1, uploadedUserType: currentCompletedDownload.contentDetails?.uploadedUserType ?? "", contentCreatedby: currentCompletedDownload.contentDetails?.contentCreatedBy ?? "") { response, error in
                                                print(response)
                                              }
                                                self.downloadCompleteNotification(data: data, message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_AUDIO_DOWNLOADED))
                                            }
                                        }
                                    }
                                }
                                
                            }else{
                                self.downloadManager?.cancel()
                                self.downloadManager?.suspend()
                                
                                self.alamofireSession.getTasksWithCompletionHandler { (sessionDataTask, uploadData, downloadData) in
                                    sessionDataTask.forEach { $0.cancel() }
                                    uploadData.forEach { $0.cancel() }
                                    downloadData.forEach { $0.cancel() }
                                }
                            }
                        }).response { (defaultDownloadResponse) in
                          
                            if defaultDownloadResponse.response?.statusCode == 200 {
                                let currentDownloadData = CurrentDownloadEntityModel(contentDetails: data, downloadStatus: "")
                                
                                CoreDataHelper.deleteDownloadModel(currentDownloadData, isDownloadCompleted: true) {
                                    
                                    CoreDataHelper.fetchVideoForUniqueId(with: data.movieStreamUniqueId ?? "", parentUuid: data.contentParentUuid ?? "") { videodata in
                                        if var videoDetailsData = videodata {
                                            if data.contentTypesId == "2"{
                                                videoDetailsData.videoURL = defaultDownloadResponse.destinationURL?.lastPathComponent
                                            }else{
                                                videoDetailsData.videoURL = defaultDownloadResponse.destinationURL?.lastPathComponent
                                            }
                                          
                                            CoreDataHelper.updateVideoModels(videoDetailsData, fieldNames: [.all]) {
                                                
                                                CoreDataHelper.fetchModelsForUniqueId(with: data.movieStreamUniqueId ?? "", parentUuid: data.contentParentUuid ?? "") { coredata in
                                                if var contentDetailsData = coredata {
                                                        contentDetailsData.downloadStatus = DownloadStatus.downloaded
                                                  
                                                  contentDetailsData.expiryDate = self.getExpiryDate()
                                                  
                                                  CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.downloadStatus,.expiryDate]) {
                                                  if data.contentTypesId == "6"{
                                                    self.delegate?.muviDownloadManager(progress: Float(1.0), content: downloaddata[0])
                                                    ApiGateway.shared.loggerForDownload(contentUuid: contentDetailsData.movieStreamUniqueId ?? "", contentName: contentDetailsData.contentName ?? "", contentParentUuid: contentDetailsData.contentParentUuid ?? "", contentType: 6, mediaType: 3, uploadedUserType: contentDetailsData.uploadedUserType ?? "", contentCreatedby: contentDetailsData.contentCreatedBy ?? "") { response, error in
                                                      print(response)
                                                    }
                                                    self.downloadCompleteNotification(data: data, message:LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_DOCUMENT_DOWNLOADED))
                                                        }
                                                     
                                                        self.checkForNextDownload()
                                                      }
                                                    }
                                                    else {
                                                        self.checkForNextDownload()
                                                    }
                }}}}}}
                            else {
                                let currentDownloadData = CurrentDownloadEntityModel(contentDetails: data, downloadStatus: "")
                                
                                CoreDataHelper.deleteDownloadModel(currentDownloadData, isDownloadCompleted: true) {
                                    
                                    CoreDataHelper.fetchVideoForUniqueId(with: data.movieStreamUniqueId ?? "", parentUuid: data.contentParentUuid ?? "") { videodata in
                                        if var videoDetailsData = videodata {
                                            if data.contentTypesId == "2"{
                                                videoDetailsData.videoURL = ""
                                            }else{
                                                videoDetailsData.videoURL = ""
                                            }
                                            
                                            CoreDataHelper.updateVideoModels(videoDetailsData, fieldNames: [.all]) {
                                                
                                                CoreDataHelper.fetchModelsForUniqueId(with: data.movieStreamUniqueId ?? "", parentUuid: data.contentParentUuid ?? "") { coredata in
                                                    if var contentDetailsData = coredata {
                                                        contentDetailsData.downloadStatus = DownloadStatus.downloaded
                                                      
                                                       contentDetailsData.expiryDate = self.getExpiryDate()
                                                      
                                                      CoreDataHelper.updateModels(contentDetailsData, fieldNames: [.downloadStatus,.expiryDate]) {
                                                            self.checkForNextDownload()
                                                        }
                                                    }
                                                    else {
                                                        self.checkForNextDownload()
                                                    }
                }}}}}}
                }}}}}
    }
}
