//
//  AmbienceSoundListModel.swift
//  MUVI-iOS
//
//  Created by Piyush  Naranje on 16/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

protocol AmbienceSoundsDelegate {
    func getSoundListing( isReloading : Bool)
    func setupSoundUI( isReloading : Bool)
    func didTapOnPlay(for sound: ContentList)
    func didTapOnCell(for sound: ContentList)
}

class AmbienceSoundViewModel: AmbienceSoundsDelegate {
    
//    private let ambienceCategoryUuid = "410f46dc4d184820a474cffc3e3fc483"
//    private let ambienceCategoryUuid = "5cf23fd3e3f74beab705d44dbcab49a5"
//    private let ambienceCategoryUuid =  "5e526c34bb704de791a4b5da24e10d91"
    private let ambienceCategoryUuid = "ca6d68df2f40480f8b87feef8a85e961"
    
//    private let ambienceCategoryUuid = "c2d093f0fc11443fb978ba8fbdb490cd"
    let appD = UIApplication.shared.delegate as! AppDelegate
    var ambienceSoundList = [ContentList]()
    var reloadCollectionview: ((Bool) -> ())?
    var reloadCollectionviewWithoutSave : ((Bool) -> ())?
    // MARK: API call
    func getSoundListing( isReloading : Bool) {
        
        let categoryUUID = (self.appD.chillingAmbienceListCatUuid != "") ? self.appD.chillingAmbienceListCatUuid : self.ambienceCategoryUuid
        
        ApiGateway.shared.getContentListByCategory(contentCategoryUuid: categoryUUID, order: "",
                                                      page: 1, onlyParent: false) { (output, page, error) in
            
            if let output = output {

                if let soundContentList = output.contentList?.contentList {
                    self.ambienceSoundList.append(contentsOf: soundContentList)
                    if output.contentList?.contentList?.count ?? 0 != 0{
                        
                        if let objLast = output.contentList?.contentList?.last{
                            self.ambienceSoundList.append(objLast)
                        }
                    }
                    self.ambienceSoundList.reverse()

                    if isReloading{
                        
                        self.setupSoundUI(isReloading: true)
                    }else{
                        self.setupSoundUI(isReloading: false)
                    }
                    
                }
                
            }else{
                print("error")
            }
            
        }
    }
    
    // MARK: Update UI
    func setupSoundUI( isReloading : Bool) {
        if isReloading{
            self.reloadCollectionviewWithoutSave?(true)
        }else{
            
            self.reloadCollectionview?(true)
        }
        
    }
    
    // MARK: Click Action
    func didTapOnPlay(for sound: ContentList) {
        
    }
    
    func didTapOnCell(for sound: ContentList) {
        
    }
}
