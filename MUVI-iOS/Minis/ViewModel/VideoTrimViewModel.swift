//
//  VideoTrimViewModel.swift
//  Sapphire
//
//  Created by Anshuman Das on 27/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import UserNotifications
import Muvi6APISDK

class VideoTrimViewModel {
    
    var subCategoryList: ((Bool, [categoryListData], [subCategoryListData])-> ())?
    var showAlertUtility: ((String)-> ())?
    var showNotification: ((String)-> ())?
    var showUploadSuccessPage: ((Bool, URL, miniMetaDataStruct)-> ())?
    var videoUploaded: ((Bool)-> ())?
    var miniMetaData = miniMetaDataStruct()
    var uploadingVideosList = [UploadingVideo]()
    var showNoInternetView : ((Bool)-> ())?
    
    //MARK: Get parent and child categories list from api
    func getCategoryList(miniStatus: Bool) {
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        var categoryListInputParameter = CategoryListInput()
        categoryListInputParameter.isMini = miniStatus
        categoryListInputParameter.languageCode = LanguageTranslation.shared.getLangCode()
        
        ApiGateway.shared.getCategoryList(
          isMini: miniStatus
        ) { output, error in
            ProgressIndicator.shared.hide()
            
            DispatchQueue.main.async {
                
                var categoryDataList = [categoryListData]()
                var subcategoryDataList = [subCategoryListData]()
                
                if let output = output {
                    if output.code == 200 {
                        if output.data?.categoryList?.categoryList != nil {
                            if output.data?.categoryList?.categoryList!.count ?? 0 > 0 {
                                
                                let _ = output.data?.categoryList?.categoryList?.compactMap({ categoryListData in
                                    if categoryListData.categoryName == "Mini" {
                                        categoryDataList.append(categoryListData)
                                        let _ = categoryListData.subCategory?.compactMap({ subCategoryListData in
                                            subcategoryDataList.append(subCategoryListData)
                                        })
                                    }
                                })
                                
                                self.subCategoryList?(true, categoryDataList, subcategoryDataList)
                            }
                        }
                        
                        self.subCategoryList?(false, categoryDataList, subcategoryDataList)
                    }
                    
                    self.subCategoryList?(false, categoryDataList, subcategoryDataList)
                    
                } else {
                    self.subCategoryList?(false, categoryDataList, subcategoryDataList)
                }
            }
        }
    }
    // MARK: 1
    //MARK: Upload Mini metadata
    func uploadMiniMetaData(title: String, description: String, categoryId: String, subCategoryId: String, videoUrl: URL) {
        ProgressIndicator.shared.show()
        
        if Reachability.isConnectedToNetwork() == true {
            //MARK: Get Template UUID
            getTemplateUUID(template_name: "MINI") {success in
                guard success == true else {
                    ProgressIndicator.shared.hide()
                    return
                }
                
                guard UserDefaults.standard.value(forKey: "template_uuid") != nil else {
                    ProgressIndicator.shared.hide()
                    return
                }
                
                let contentTemplateUUID = UserDefaults.standard.value(forKey: "template_uuid") as? String
                let contentCategoryUUID = categoryId
                var contentSubCategoryUUID = subCategoryId
                
                self.miniMetaData.content_template_uuid = contentTemplateUUID ?? ""
                self.miniMetaData.content_category_uuid = contentCategoryUUID
                self.miniMetaData.content_subcategory_uuid = contentSubCategoryUUID
                
                //MARK: Save mini mete data
                self.saveMiniContent(title: title, description: description, contentCategoryUuid: contentCategoryUUID, contentSubCategoryUuid: contentSubCategoryUUID, contentTemplateUuid: contentTemplateUUID ?? "", videoUrl: videoUrl) { success,minimetadata  in
                    
                    guard success == true else {
                        ProgressIndicator.shared.hide()
                        self.showUploadSuccessPage?(false, videoUrl, self.miniMetaData)
                        return
                    }
                    
                    ProgressIndicator.shared.hide()
                    
                    if minimetadata?.content_uuid.isEmpty == false {
                        self.miniMetaData.content_uuid = minimetadata?.content_uuid ?? ""
                        self.miniMetaData.content_name = minimetadata?.content_name ?? ""
                        self.miniMetaData.content_desc = minimetadata?.content_desc ?? ""
                        self.miniMetaData.content_asset_type = minimetadata?.content_asset_type ?? 1
                        
                        //Update video url with contentuuid
                        var destUrl:URL!
                        do {
                            let path = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
                            let documentDirectory = URL(fileURLWithPath: path)
                            let originPath = documentDirectory.appendingPathComponent("MinisOutputVideo-miniID.mp4")
                            destUrl = documentDirectory.appendingPathComponent("MinisOutputVideo-\(self.miniMetaData.content_uuid).mp4")
                            try FileManager.default.moveItem(at: originPath, to: destUrl)
                        } catch {
                            print(error)
                        }
                        
                        self.showUploadSuccessPage?(true, destUrl, self.miniMetaData)
                    }
                }
            }
        }
        
        else {
            ProgressIndicator.shared.hide()
            self.showNoInternetView?(true)
        }
    }
    
    // MARK: 2
    //MARK: Get Template UUID from TemplateList Api
    func getTemplateUUID(template_name: String, completion: @escaping (_ success: Bool) -> Void) {
        let templateInputParameter: TemplateListInput = TemplateListInput(templateName: template_name)
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        
        ApiGateway.shared.getTemplateList(
            input: templateInputParameter
        ) { output, error in
            DispatchQueue.main.async {
                
                if let output = output {
                    if output.code == 200 {
                        if output.data?.templateList?.count ?? 0 > 0 {
                            let templateUUID = output.data?.templateList?[0].templateUuid
                            UserDefaults.standard.set(templateUUID, forKey: "template_uuid")
                        }
                        completion(true)
                        return
                    }
                    
                    completion(false)
                    
                } else {
                    completion(false)
                }
            }
        }
    }
    
    // MARK: 3
    //MARK: Save Mini meta data
    func saveMiniContent(title: String, description: String, contentCategoryUuid: String, contentSubCategoryUuid: String, contentTemplateUuid: String, videoUrl: URL, completion: @escaping (_ success: Bool,_ minidata: miniMetaDataStruct?) -> Void) {

        let inputParameters: SaveMiniContentInfoInput = SaveMiniContentInfoInput(contentName: title, contentPermalink: "", contentDesc: description, contentCategoryUuid: contentCategoryUuid, contentAssetType: "1", contentSubCategoryUuid: contentSubCategoryUuid, contentTemplateUuid: contentTemplateUuid, userType: "", contentCreatedBy: "", ugcType: 2)
        
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.saveMiniContentInfo(
                input: inputParameters
            ) { output, error in
                DispatchQueue.main.async {
                    
                    if let output = output {
                        if output.code == 200 {
                            var miniMetaData = miniMetaDataStruct()
                            miniMetaData.content_uuid = output.data?.contentUuid ?? ""
                            miniMetaData.content_name = output.data?.contentName ?? ""
                            miniMetaData.content_desc = output.data?.contentDesc ?? ""
                            miniMetaData.content_asset_type = output.data?.contentAssetType ?? 1
                            miniMetaData.content_category_uuid = output.data?.contentCategoryUuid ?? ""
                            miniMetaData.content_template_uuid = output.data?.contentTemplateUuid ?? ""
                            
                            completion(true, miniMetaData)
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
    
    //MARK: Map Mini metadata with video url
    func updateMiniMetaDataAndVideoUrl(minimetadata: miniMetaDataStruct, completion: @escaping (_ success: Bool) -> Void) {
        if Reachability.isConnectedToNetwork() == true {
            let inputParameters: UpdateMiniInput = UpdateMiniInput(content_uuid: minimetadata.content_uuid, content_name: minimetadata.content_name, content_desc: minimetadata.content_desc, content_category_uuid: minimetadata.content_category_uuid, content_asset_type: minimetadata.content_asset_type, content_template_uuid: minimetadata.content_template_uuid, content_sub_category_uuid: minimetadata.content_subcategory_uuid, content_asset_uuid: minimetadata.file_uuid)
            print("update mini inputParameters", inputParameters)
            
            ApiGateway.shared.updateMiniContentInfo(
                input: inputParameters
            ) { output, error in
                DispatchQueue.main.async {
                    
                    if let output = output {
                        if output.code == 200 {
                            var _ = miniMetaDataStruct()
                            completion(true)
                        }
                        
                        completion(false)
                        
                    } else {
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
}
