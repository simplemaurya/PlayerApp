//
//  MyUploadsViewModel.swift
//  Sapphire
//
//  Created by Anshuman Das on 05/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import Muvi6APISDK

class MyUploadsViewModel {
    
    var allMinisList: ((Bool, [AllMinisList], String)-> ())?
    var deleteMini: ((Bool, String, Int, String)-> ())?
    var videoUploaded: ((Bool)-> ())?
    var uploadingVideosList = [UploadingVideo]()
    var queueVideo: (([UploadingVideo])-> ())?
    var showNoInternetView : ((Bool)-> ())?
    var totalcount = 0
    
    //MARK: Get all minis list
    func getMinisList(page: Int = 1, showIndicator: Bool = true) {
        if showIndicator {
            ProgressIndicator.shared.show()
        }
        
        if Reachability.isConnectedToNetwork() == true {
            
            var minisContentList = [AllMinisList]()
            
            let minisListInputParameter = MinisListInput(ugc_content_type: 2, page: page)
            
            ApiGateway.shared.getMinisContentList(
                input: minisListInputParameter
            ) { output, error in
                
                ProgressIndicator.shared.hide()
                
                DispatchQueue.main.async {
                    if let output = output {
                        if output.code == 200 {
                            
                            self.totalcount = output.data?.contentList?.pageInfo?.totalCount ?? 0
                            
                            if output.data?.contentList?.contentList != nil {
                                if output.data?.contentList?.contentList?.count ?? 0 > 0 {
                                    
                                    output.data?.contentList?.contentList?.compactMap({ contentListData in
                                        let minisContentDetails = contentListData
                                        minisContentList.append(minisContentDetails)
                                    })
                                    
                                    self.allMinisList?(true, minisContentList, "")
                                    return
                                }
                            }
                            
                            self.allMinisList?(false, minisContentList, "")
                            return
                        }
                        
                        self.allMinisList?(false, minisContentList, "")
                        return
                        
                    } else {
                        self.allMinisList?(false, minisContentList, "\(String(describing: error))")
                    }
                }
            }
        }
        
        else {
            ProgressIndicator.shared.hide()
            self.showNoInternetView?(true)
        }
    }
    
    //MARK: Delete selected mini
    func deleteMiniContent(contentuuid: String, deletingContentTag: Int) {
        ProgressIndicator.shared.show()
        
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        let inputParameter:DeleteMiniInput = DeleteMiniInput(content_uuid: contentuuid)
        
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.deleteMiniContent(
                input: inputParameter
            ) { output, error in
                
                ProgressIndicator.shared.hide()
                
                DispatchQueue.main.async {
                    if let output = output {
                        if output.code == 200 {
                            self.deleteMini?(true, output.message ?? LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_DELETED_SUCCESSFULLY), deletingContentTag, "")
                            return
                        }
                        
                        self.deleteMini?(false, output.message ?? "Deletion was unsuccessful", -1, "")
                        
                    } else if let error = error {
                        let errorCode = error.errorCode.stringValue
                        if errorCode == "1306" {
                            self.deleteMini?(false, LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_ALREADY_REMOVED), deletingContentTag, errorCode)
                        }
                        else {
                            self.deleteMini?(false, "\(error)", -1, "")
                        }
                    }
                }
            }
        }
        
        else {
            ProgressIndicator.shared.hide()
            self.showNoInternetView?(true)
        }
    }
    
    //MARK: Upload and update mini
    func uploadVideo(videoUrl: URL, miniData: miniMetaDataStruct) {
        var mini_MetaData = miniData
        
        DispatchQueue.global(qos: .background).async {
            //MARK: Add Mini to queue
            UploadingMini.addMinisVideo(with: videoUrl, metadata: mini_MetaData)

            //MARK: Upload Mini Video Url
            self.uploadMiniVideoUrl(contentuuid: mini_MetaData.content_uuid, videofile: videoUrl) { success, minimetadata  in
                
                if success {
                    mini_MetaData.file_uuid = minimetadata?.file_uuid ?? ""
                    mini_MetaData.file_name = minimetadata?.file_name ?? ""

                    //MARK: Update Mini
                    self.updateMiniMetaDataAndVideoUrl(minimetadata: mini_MetaData) { success in
                        
                        if success {
                            //MARK: Delete uploaded mini from queue
                            UploadingMini.deleteUploadedMinisVideo(with: mini_MetaData.content_uuid)
                         
                            //MARK: Remove uploaded file from filemanager
                            ///self.removeUploadedFile(url: videoUrl)
                            let getDocDirectory = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
                            let documentDirectory = URL(fileURLWithPath: getDocDirectory)
                            print("\(documentDirectory)/MinisOutputVideo-\(mini_MetaData.content_uuid).mp4")
                            let existingminiurl = "\(documentDirectory)/MinisOutputVideo-\(mini_MetaData.content_uuid).mp4"
                            
                            do {
                                try FileManager.default.removeItem(at: URL(string: existingminiurl)!)
                            }
                            catch {}
                            
                            //MARK: Update UI
                            NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "video_upload_progress_failed"), object: nil)
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "video_upload_progress"), object: self, userInfo: ["progress":"success","contentuuid":mini_MetaData.content_uuid])
                        }
                        else {
                            NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "video_upload_progress"), object: nil)
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "video_upload_progress_failed"), object: self, userInfo: ["failed":"true","contentuuid":mini_MetaData.content_uuid])
                            self.videoUploaded?(false)
                        }
                    }
                }
                else {
                    self.videoUploaded?(false)
                }
            }
        }
    }
    
    func removeUploadedFile(url: URL) {
        DispatchQueue.main.async {
            // Remove existing file
            do {
                try FileManager.default.removeItem(at: url)
            }
            catch {
                print("Not able to remove url")
            }
        }
    }
    
    //MARK: Upload Mini video url
    func uploadMiniVideoUrl(contentuuid: String, videofile: URL, completion: @escaping (_ success: Bool,_ minidata: miniMetaDataStruct?) -> Void) {
        if Reachability.isConnectedToNetwork() == true {
            ///"https://apigateway-staging.allthingsott.com/upload-asset"
            let url = URL(string: MuviAPISDK.uploadMiniURL)!
            var request = URLRequest(url: url)
            
            let boundary = "Boundary-\(UUID().uuidString)"
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            
            //        let videoData: Data?
            //        do {
            //            videoData = try Data(contentsOf: videofile, options: Data.ReadingOptions.alwaysMapped)
            //        } catch _ {
            //            videoData = nil
            //            return
            //        }
            
            let parameters = [
                "file_type":"video",
                "app_token":":app_token",
                "product_key":":product_key",
                "store_key":":store_key",
                "upload_source": "CMS",
                "files": videofile
            ] as [String : Any]
            
            let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
            let jwtToken = "Bearer " + token
            
            let headers : Alamofire.HTTPHeaders = [
                "cache-control" : "no-cache",
                "Accept-Language" : "en",
                "Connection" : "close",
                "Authorization" : jwtToken
            ]
            
            var miniVideoUrl:URL!
            
            let path = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
            let documentDirectory = URL(fileURLWithPath: path)
            var updateVideoUrl = path.appending("/\(videofile.lastPathComponent)")
            updateVideoUrl = "file://\(updateVideoUrl)"
            miniVideoUrl = URL(string: updateVideoUrl)
            
            if miniVideoUrl == nil {
                completion(false, nil)
                return
            }
            
            Alamofire.upload(
                multipartFormData: { multipartFormData in
                    multipartFormData.append(("video".data(using: .utf8) ?? "video".data(using: .utf8))!, withName: "file_type")
                    multipartFormData.append((":app_token".data(using: .utf8) ?? ":app_token".data(using: .utf8))!, withName: "app_token")
                    multipartFormData.append((":product_key".data(using: .utf8) ?? ":product_key".data(using: .utf8))!, withName: "product_key")
                    multipartFormData.append((":store_key".data(using: .utf8) ?? ":store_key".data(using: .utf8))!, withName: "store_key")
                    multipartFormData.append(miniVideoUrl, withName: "files", fileName: "miniID.mp4", mimeType: "video/mp4")
                    
                    print(multipartFormData)
                },
                usingThreshold: .max,
                to: url,
                method: .post,
                headers: headers,
                encodingCompletion: { (encodingResult) in
                    print("$$ upload encodingResult :", encodingResult)
                    
                    switch encodingResult {
                        
                    case .success(let upload, _, _):
                        upload.responseJSON { response in
                            
                            print("$$ upload response :", response.result)
                            if response.result.isSuccess {
                                
                                do {
                                    let decoder = JSONDecoder()
                                    decoder.keyDecodingStrategy = .convertFromSnakeCase
                                    let parseData = try decoder.decode(UploadMiniVideoOutput.self, from: response.data!)
                                    
                                    print("$$ upload parseData :", parseData)
                                    
                                    if parseData.data[0] != nil {
                                        var miniMetaData = miniMetaDataStruct()
                                        
                                        let fileuuid = parseData.data[0]?.fileUuid
                                        miniMetaData.file_uuid = fileuuid ?? ""
                                        
                                        let filename = parseData.data[0]?.fileName
                                        miniMetaData.file_name = filename ?? ""
                                        
                                        ///NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "video_upload_progress_failed"), object: nil)
                                        ///NotificationCenter.default.post(name: NSNotification.Name(rawValue: "video_upload_progress"), object: self, userInfo: ["progress":"success","contentuuid":contentuuid])
                                        
                                        completion(true, miniMetaData)
                                        return
                                    }
                                    
                                    completion(false, nil)
                                    return
                                }
                                catch {
                                    NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "video_upload_progress"), object: nil)
                                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "video_upload_progress_failed"), object: self, userInfo: ["failed":"true","contentuuid":contentuuid])
                                    
                                    completion(false, nil)
                                    return
                                }
                            }
                            
                            else {
                                NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "video_upload_progress"), object: nil)
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "video_upload_progress_failed"), object: self, userInfo: ["failed":"true","contentuuid":contentuuid])
                                
                                completion(false, nil)
                                return
                            }
                        }
                        
                        upload.uploadProgress { progress in
                            print("progress status is ssuuc prg")
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "video_upload_progress"), object: self, userInfo: ["progress":progress.fractionCompleted,"contentuuid":contentuuid])
                        }
                        
                    case .failure(_):
                        print("progress status is  failed")
                        completion(false, nil)
                        
                    default:
                        completion(false, nil)
                        
                    }
                }
            )
        }
        
        else {
            ProgressIndicator.shared.hide()
            self.showNoInternetView?(true)
        }
    }
    
    //MARK: Map Mini metadata with video url
    func updateMiniMetaDataAndVideoUrl(minimetadata: miniMetaDataStruct, completion: @escaping (_ success: Bool) -> Void) {
        
        let inputParameters: UpdateMiniInput = UpdateMiniInput(content_uuid: minimetadata.content_uuid, content_name: minimetadata.content_name, content_desc: minimetadata.content_desc, content_category_uuid: minimetadata.content_category_uuid, content_asset_type: minimetadata.content_asset_type, content_template_uuid: minimetadata.content_template_uuid, content_sub_category_uuid: minimetadata.content_subcategory_uuid, content_asset_uuid: minimetadata.file_uuid)
        
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.updateMiniContentInfo(
                input: inputParameters
            ) { output, error in
                DispatchQueue.main.async {
                    
                    if let output = output {
                        if output.code == 200 {
                            completion(true)
                            return
                        }
                        
                        completion(false)
                        return
                        
                    }else {
                        completion(false)
                    }
                }
            }
        }
        
        else {
            ProgressIndicator.shared.hide()
            self.showNoInternetView?(true)
        }
    }
    
    func getMinisFromQueue() {
        guard let pendingUploadingVideos = UploadingMini.getAllMinisUploadingVideos() else { return }
        self.uploadingVideosList.removeAll()
        self.uploadingVideosList.append(contentsOf: pendingUploadingVideos)
        print(self.uploadingVideosList)
        
        self.queueVideo?(self.uploadingVideosList)
        return
    }
    
    func checkPendingMinisTaskStartUpload() {
        guard let pendingUploadingVideos = UploadingMini.getAllMinisUploadingVideos() else { return }
        self.uploadingVideosList.removeAll()
        self.uploadingVideosList.append(contentsOf: pendingUploadingVideos)
        print(self.uploadingVideosList)
        
        self.queueVideo?(self.uploadingVideosList)
        return
        
        //let backgroundQueue = DispatchQueue(label: "requests")
        //let semaphore = DispatchSemaphore(value: 1)
        
        /*
        backgroundQueue.async {
            var requestNumber = 1
            
            for uploadingVideo in self.uploadingVideosList {
                semaphore.wait()
                
                if let movieUniqueId = uploadingVideo.movieUniqueId, let fileUrl = uploadingVideo.fileUrl {
                    let userDetails = User()
                    let paramDict: Parameters = [
                        User.CodingKeys.userId.rawValue: userDetails.userId,
                        User.CodingKeys.langCode.rawValue: userDetails.langCode,
                        User.CodingKeys.deviceType.rawValue: userDetails.deviceType,
                        User.CodingKeys.country.rawValue: userDetails.country,
                        Mini.CodingKeys.movieUniqueId.rawValue: movieUniqueId
                    ]
            
                    self.uploadingMiniMovieUniqueId = movieUniqueId
                    UserDefaults.standard.removeObject(forKey: "uploading_movie_unique_id")
                    UserDefaults.standard.set(movieUniqueId, forKey: "uploading_movie_unique_id")
                    UserDefaults.standard.synchronize()
                    self.isVideosUploading = true
            
                    self.uploadMiniWS(paramDict, fileUrl: uploadingVideo.fileUrl, fileName: movieUniqueId) { success, currentMini in
                        self.uploadingMiniMovieUniqueId = nil
                        UserDefaults.standard.removeObject(forKey: "uploading_movie_unique_id")
                        UserDefaults.standard.synchronize()
                        self.isVideosUploading = false
                        self.getUploadingMiniIndexAndReload()
                        UploadingMini.deleteUploadedMinisVideo(with: movieUniqueId)
                        semaphore.signal()
            
                        guard success else { return }
            
                        let content = UNMutableNotificationContent()
                        content.title = "Minis: " + (uploadingVideo.contentName ?? "")
                        content.body = UserDefaults.standard.string(forKey:"video_progress_complete_msg") ?? "Video uploading is completed"

                        let request = UNNotificationRequest(identifier: "minisVideo", content: content, trigger: nil)
                        UNUserNotificationCenter.current().add(request) { error in // called when message has been sent
                           debugPrint("Error: \(error)")
                        }

                        do {
                            try FileManager.default.removeItem(at: fileUrl)
                        } catch{}
                    }
                }
            }
        }
        */
    }
}

