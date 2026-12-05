//
//  MiniPlayerViewModel.swift
//  Sapphire
//
//  Created by Anshuman Das on 17/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import Muvi6APISDK

class MiniPlayerViewModel {
    
    var allMinisList: ((Bool, [AllMinisList], String)-> ())?
    var deleteMini: ((Bool, String, Int)-> ())?
    var videoUploaded: ((Bool)-> ())?
    var uploadingVideosList = [UploadingVideo]()
    var minisQueue: ((Bool, [MiniPlayerStruct]?)-> ())?
    var showNoInternetView : ((Bool)-> ())?
    
    func getMinisMediaQueue(content_uuid: String) {
        //MARK: Get all minis list
        getMinisMediaQueueApi(content_uuid: content_uuid) { [self] success, miniplayerlist in
            if success {

                //MARK: Add minis to coredata
                if miniplayerlist != nil {
                    for i in 0...(miniplayerlist?.count ?? 0)-1 {
                        MiniPlayerDetails.addMinisVideo(with: miniplayerlist?[i])
                    }
                    
                    self.minisQueue?(true, miniplayerlist)
                    return
                }
                
                self.minisQueue?(false, nil)
                return
            }
            else {
                self.minisQueue?(false, nil)
                return
            }
        }
    }
    
    func getMinisMediaQueueApi(content_uuid: String, completion: @escaping (_ success: Bool,_ miniplayerlist: [MiniPlayerStruct]?) -> Void) {
        if Reachability.isConnectedToNetwork() == true {
            let inputParameter:MiniQueueInput = MiniQueueInput(content_uuid: content_uuid)
            
            ApiGateway.shared.getMiniQueue(input: inputParameter) { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        if output.code == 200 {
                            
                            var miniPlayerStructList = [MiniPlayerStruct]()
                            let _ = output.data?.minisMediaQueue?.contentList?.compactMap({ minidata in
                                var miniPlayerStruct = MiniPlayerStruct()
                                miniPlayerStruct.contentUuid = minidata.contentUuid ?? ""
                                miniPlayerStruct.contentName = minidata.contentName ?? ""
                                miniPlayerStruct.contentDesc = minidata.contentDesc ?? ""
                                miniPlayerStruct.contentPosterImage = minidata.posters?.mobileApps?[0].fileUrl ?? ""
                                miniPlayerStruct.contentVideoURL = minidata.videoDetails?.fileUrl ?? ""
                                miniPlayerStruct.totalLikesCount = minidata.totalLikesCount
                                miniPlayerStruct.likeStatus = minidata.likeStatus
                                miniPlayerStruct.endUserDetails = minidata.endUserDetails
                                miniPlayerStructList.append(miniPlayerStruct)
                            })
                            
                            completion(true, miniPlayerStructList)
                            return
                        }
                        
                        completion(false, nil)
                        return
                        
                    } else {
                        completion(false, nil)
                    }
                }
            }
        }
        
        else {
            ProgressIndicator.shared.hide()
            self.showNoInternetView?(true)
        }
    }
    
    func likeMinis(content_uuid: String,like_status:Int){
        let inputParameter = LikeMinisInput(content_uuid: content_uuid, like_status: like_status)
        ApiGateway.shared.likeMinis(input: inputParameter) { _, _ in }
    }
}
