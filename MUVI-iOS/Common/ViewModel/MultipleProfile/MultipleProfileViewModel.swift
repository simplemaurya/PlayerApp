//
//  MultipleProfileViewModel.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 26/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class MultipleProfileViewModel{
    var noInternetView: ((Bool) -> ())?
    var noInternet : ((Bool)-> ())?
    var showToastWithMessage: ((String,Bool) -> ())?
    var reloadCollectionview: ((Bool) -> ())?
    var reloadTableview: ((Bool) -> ())?
    var gotoHomePage: ((Bool) -> ())?
    var showToastMessage: ((String)->())?
    var profileList = [ProfileListModel]()
    var maturityList = [MaturityListModel]()
    var avatarList = [AvatarListModel]()
    var showMaturity : ((Bool) -> ())?
    var showAlert: ((UIAlertController) -> ())?
    var showProgressIndicator : ((Bool)-> ())?
    
    let appd = UIApplication.shared.delegate as! AppDelegate
    
    func getProfileList(){
        if Reachability.isConnectedToNetwork() == true {
            self.noInternetView?(true)
            self.showProgressIndicator?(true)
            //=========
            ApiGateway.shared.getProfileList() { (output, error) in
                if output != nil {
                   
                    self.profileList = (output?.getProfileList?.map({
                        return ProfileListModel(profileList: $0)
                    }))!

                    self.getPolicyRules { _ in
                        self.showProgressIndicator?(false)
                        self.reloadCollectionview?(true)
                    }
                } else {
                    self.showProgressIndicator?(false)
                }
            }
            
        } else {
            noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
//    MARK: - Get Policy Details
    func getPolicyRules(completionHandler: @escaping (Bool) -> Void) {
        // Call API only if Multiple Profile is enabled
        guard UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1" else {
            return
        }
        
        ApiGateway.shared.getPolicyRules { output, error in
            defer {
                completionHandler(true)
            }
            
            guard let policyRules = output?.data?.userPolicyRules?.policyRuleList else {
                print(error?.localizedDescription ?? "Failed to fetch policy rules")
                return
            }
            
            // Find profile_limit and update UserDefaults
            for rule in policyRules {
                if let adPolicy = rule.policyRuleEntityDTO?.first(where: { $0.labelCode == "ads" }) {
                    UserDefaults.standard.set(adPolicy.labelValue, forKey: UDKey.AD_POLICY)
                }
                
                if let profileLimitEntity = rule.policyRuleEntityDTO?.first(where: { $0.labelCode == "profile_limit" }) {
                    UserDefaults.standard.set(profileLimitEntity.labelValue, forKey: UDKey.LIMIT_PROFILE)
                }
            }
        }
    }
    
    func getMaturityList(){
        if Reachability.isConnectedToNetwork() == true {
            self.noInternetView?(true)
            self.showProgressIndicator?(true)
            //=========
            ApiGateway.shared.getContentMaturityList() { (output, error) in
                self.showProgressIndicator?(false)
                if output != nil {
                   
                    self.maturityList = (output?.data?.maturityRatings?.map({
                        return MaturityListModel(maturityList: $0)
                    }))!
                    self.showMaturity?(true)
                    self.reloadTableview?(true)
                } else {
                    
                }
            }
            
        } else {
            noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    func getProfileImage(){
        if Reachability.isConnectedToNetwork() == true {
            self.noInternetView?(true)
            self.showProgressIndicator?(true)
            //=========
            ApiGateway.shared.getProfileImage() { (output, error) in
                self.showProgressIndicator?(false)
                if output != nil {
                   
                    self.avatarList = (output?.data?.avatartList?.map({
                        return AvatarListModel(avatarList: $0)
                    }))!
                    self.reloadCollectionview?(true)
                } else {
                    
                }
            }
            
        } else {
            noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    func deleteProfile(endUserId:String){
            let alertController: UIAlertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_PROFILE_WARNING), message: LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_PROFILE_MESSAGE), preferredStyle: .alert)
            
            //Create and add the Cancel action
            let cancelAction: UIAlertAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), style: .cancel) { action -> Void in
                //Do some stuff
            }
           alertController.addAction(cancelAction)
            
            let deleteAction: UIAlertAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE), style: .destructive) { action -> Void in
                var isInternetAvailable = false
                isInternetAvailable = Reachability.isConnectedToNetwork()
                if isInternetAvailable == true {
                    self.deleteProfileAction(endUserId: endUserId)
                }
            }
            alertController.addAction(deleteAction)
            self.showAlert?(alertController)
        
            return
    }
    
    func deleteProfileAction(endUserId:String){
        if Reachability.isConnectedToNetwork() == true {
            self.noInternetView?(true)
            self.showProgressIndicator?(true)
            //=========
            ApiGateway.shared.deleteProfile(enduserProfileUuid: endUserId) { (output, error) in
                self.showProgressIndicator?(false)
                if output != nil {
                    self.showToastWithMessage?(output?.message ?? "",true)
                } else {
                    self.showToastWithMessage?(error?.errorDescription ?? "",false)
                }
            }
            
        } else {
            noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    private func validatedProfileName(_ name: String) -> String? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            showToastWithMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_HINT), false)
            return nil
        }

        // Allow letters (including combining marks), numbers and spaces.
        let pattern = "^[\\p{L}\\p{N}][\\p{L}\\p{M}\\p{N} ]*$"
        guard trimmedName.range(of: pattern, options: .regularExpression) != nil else {
            showToastWithMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.VAILID_NAME_HIT), false)
            return nil
        }
        return trimmedName
    }

    func addProfile(profileName:String,avatarUuid:String,enduserMaturityRatingUuid:String,enduserMaturityMinAge:String, profileData:ProfileListModel?, selectedAvatarData: AvatarListModel){
        guard let profileName = validatedProfileName(profileName) else { return }
        if Reachability.isConnectedToNetwork() == true {
            self.noInternetView?(true)
            self.showProgressIndicator?(true)
            //=========
            ApiGateway.shared.addProfile(profileName: profileName, avatarUuid: avatarUuid, enduserMaturityRatingUuid: enduserMaturityRatingUuid, enduserMaturityRatingMinAge: enduserMaturityMinAge) { (output, error) in
                self.showProgressIndicator?(false)
                if output != nil {
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: profileData?.profileName ?? "")
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: profileData?.userEmail ?? "")
                    UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: selectedAvatarData.avatarUrl ?? "")

                    self.showToastWithMessage?(output?.message ?? "",true)
                } else {
                    self.showToastWithMessage?(error?.errorDescription ?? "",false)
                }
            }
            
        } else {
            noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    func updateProfile(profileName:String,avatarUuid:String,enduserMaturityRatingUuid:String,enduserProfileUuid:String, enduserMaturityRatingMinAge:Int, profileData:ProfileListModel?, selectedAvatarData: AvatarListModel){
        guard let profileName = validatedProfileName(profileName) else { return }
        if Reachability.isConnectedToNetwork() == true {
            self.noInternetView?(true)
            self.showProgressIndicator?(true)
            //=========
            ApiGateway.shared.updateProfile(profileName: profileName, avatarUuid: avatarUuid, enduserMaturityRatingUuid: enduserMaturityRatingUuid, enduserProfileUuid: enduserProfileUuid, enduserMaturityRatingMinAge: enduserMaturityRatingMinAge) { (output, error) in
                self.showProgressIndicator?(false)
                if output != nil {
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: profileData?.profileName ?? "")
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: profileData?.userEmail ?? "")
                    UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: selectedAvatarData.avatarUrl ?? "")

                    self.showToastWithMessage?(output?.message ?? "",true)
                } else {
                    self.showToastWithMessage?(error?.errorDescription ?? "",false)
                }
            }
            
        } else {
            noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    func getProfileTokenDetail(enduserProfileUuid:String,enduserMaturityRatingUuid:String,enduserMaturityRatingMinAge:Int){
        
        self.appd.userMaturityAge = enduserMaturityRatingMinAge
        
        if Reachability.isConnectedToNetwork() == true {
            self.noInternetView?(true)
            self.showProgressIndicator?(true)
            //=========
            ApiGateway.shared.getProfileTokenDetail(enduserProfileUuid: enduserProfileUuid, enduserMaturityRatingUuid: enduserMaturityRatingUuid, enduserMaturityRatingMinAge:enduserMaturityRatingMinAge) { (output, error) in
                self.showProgressIndicator?(false)
                if output != nil {
                    self.gotoHomePage?(true)
                    ContentDetailsEntity.deleteInvalidData()
                    CacheData.deleteAll()
                    ContentSupport.shared.getLevelConfig()
                    ContentSupport.shared.closeAudioPlayer()
                    ContentSupport.shared.closeAudioPlayer()
                } else {
                    self.showToastWithMessage?(error?.errorDescription ?? "",false)
                }
            }
            
        } else {
            noInternetView?(false)
            self.noInternet?(true)
        }
    }
}
