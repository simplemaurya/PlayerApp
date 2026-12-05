//
//  Utility.swift
//  MUVI-iOS
//
//  Created by Santanu on 13/11/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import Alamofire

enum Store: Equatable {
    
    case muviOneQaMobileTv

    case muviOneDevMobile
    
    case stagingBibhu // Bibhu - Store name
    
    case stagingManab // Manab - Store name
    
    case stagingSaubhagya
    case stagingAbdul
    
    case stagingMeraBharat
    
    case watchduration
    
    case muviTest
    
    case alankrita
    
    case qaTestingTwo6
    
    case eks
    
    case csQaMuviOne
    
    case stagingPruthi
    
    case preprod
    
    case philips
    
    case archanaDev
    
    case pruthiDev
    
    case muvi7Staging
    
    case muvi7MobileTV
    
    case MobileTvMuvi7
  
    case muviAeMobileTV7
    
    case muvi7StagingBeta
    
    case muviTvappsStaging
    
    case flutterwaveStaging
    
    case muviaeonyx
    
    case adapativeStreaming
    
    case muviaeqamobiletv001
    
    case EPGTEST
    
    case TVAppsPhoenix
    
    case MuviaTest
    
    case TestDeeplink
    
    case other(baseUrl: String, appID: String, secretKey: String)
}

enum BaseURL: String {
    case dev = "https://apigateway-dev.allthingsott.com/"

    case staging = "https://apigateway-staging.muvistaging.com/" //"https://apigateway-staging.allthingsott.com/"
    
    case production = "https://apigateway.muvi.com/"
    
    case starrrtApp = "https://starrrtapigateway.muvi.com/"
    
    case thanthiApp = "https://thanthiapi.muvi.com/"
    
    case devStaging = "https://apigateway-dev.muvistaging.com/"
    
    case eks = "https://apigateway-preprod.muvistaging.com/"
}

enum URLForVerifyReceipt: String {
  
    case sandbox = "https://sandbox.itunes.apple.com"
    
    case live = "https://buy.itunes.apple.com"
}

typealias StoreDetaills = (baseUrl: String, appID: String, secretKey: String)


class Utility {
    static let shared: Utility = Utility()
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var appID: String = ""
    var secretKey: String = ""
    var appBaseUrl = ""
    var appDomainName = ""
    var documentUrl = ""
    var authToken = ""
    var kGCKMediaDefaultReceiverApplicationID = ""
    var googleClientId = ""
    var utilityData: UtilityOutPutModel?
    var token = ""
    var termsAndConditions = ""
    var privacyPolicy = ""
    var perPageContent : Int = 0
    var applink = ""
    // Product Key // Used for Onyx
    let productKey: String = "3D28C83C85544F0D9517DD2E7C7EEDAA"
    
    var appStoreProductID = ""
    var appstoreUrl = ""
    
    //App key from appstore for Giant app
    var appKey = "f13526bff83a49b8b0c375ab0a5462f9"
        
    //MARK: Chromecast receiver id
    let castReceiverID = "54B0BE38"

    //MARK: Set Base URL
    var baseUrl = String()
  
    //MARK: Meet Domain
    var meetDomain = String()
   
    //MARK: Select store
    let selectedStore: Store = .stagingSaubhagya
    
    var isStaging: Bool {
        return getStoreDetails(for: selectedStore)
            .baseUrl
            .contains("staging")
    }

    var isProduction: Bool {
        return !isStaging
    }

    private init(){
        if UIDevice.current.userInterfaceIdiom == .pad
        {   
            perPageContent = 30
        }else{
            perPageContent = 18
        }
        setUtiltyData(bundleName: Bundle.main.infoDictionary?["CFBundleName"] as? String ?? "")
    }
//    func setUtiltyData(bundleName : String, postCompleted : @escaping (_ data:UtilityOutPutModel) -> ()){
    
    
    func getStoreDetails(for store: Store) -> StoreDetaills {
        
        switch store {
            
        case .muviOneQaMobileTv:
            return (baseUrl: "https://apigateway.muvi.com/",
                    appID: "047e02ea315b4365982405c744c7df87",
                    secretKey: "44d8bd5fad0f4dddb9474b0bde96c773")

        case .MuviaTest:
            return (baseUrl: "https://apigateway.muvi.com/",
                    appID: "8fb28d87c26248459180386e3680b7c7",
                    secretKey: "3b8997bc362647baa6b9bfc7658def13")

        case .muviOneDevMobile:
              return (baseUrl: "https://apigateway.muvi.com/",
                      appID: "3c70e96a214c4253982ed143c34e133e",
                      secretKey: "90fcc321e9dc437aa0d1c9eb0ac48305")

        case .stagingBibhu:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "fa544d1ed9fb4209a563a467d650ee7b",
                    secretKey: "e8c50bac37244b88ae5d7b8a814ba1f5")
            
        case .stagingManab:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "87794cd4486f4eb484f45d99432f5199",
                    secretKey: "70634ad72b8648b6870ebe122dca3893")
            
        case .stagingSaubhagya:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "40d2e334263045e08f0957a1a5f5564f",
                    secretKey: "9d80de66c8ee4c3e88028d560064c962")
            
        case .stagingAbdul:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "8de795a6c65a4bc1832634248926f216",
                    secretKey: "17673383646957717cca3f2485651089")
            
        case .stagingMeraBharat:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "f684f93b48264f1cae1cd6e4f5dc6183",
                    secretKey: "1172367fe7964128b538cf13876a8aca")
            
        case .watchduration:
            return (baseUrl: "https://apigateway.muvi.com/",
                    appID: "0beda75d2b804139a1162e7a6c850e82",
                    secretKey: "82fbce15355e40dc9f3ce56eb1defcb8")
            
        case .muviTest:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "480540c12fe2495985fecf66a505a5d6",
                    secretKey: "58c39ceda522476ab3de5dc8fcf67154")
            
        case .alankrita:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "6481517af3ad4cbd89905323d0999212",
                    secretKey: "62c9572841bb4ebd8c506fae815a3b73")
            
        case .qaTestingTwo6:
            return (baseUrl: "https://apigateway-dev.muvistaging.com/",
                    appID: "f7d321c7033a4b1a8bd82a72e004bbec",
                    secretKey: "f9d027e9df274721aef4e6e77061c94b")
            
        case .eks:
            return (baseUrl: "https://apigateway-preprod.muvistaging.com/",
                    appID: "9086100eecb649e1b26f2164f8a4b534",
                    secretKey: "27f2bbb9da794b989650ce0bca38aeee")
            
        case .csQaMuviOne:
            return (baseUrl: "https://api.muvi.com/rest/",
                    appID: "6371b40b7d864facb81d6b8b615eb332",
                    secretKey: "b6cb1b700102467790b250161cb8a147")
            
        case .stagingPruthi:
            return (baseUrl: "https://api.muvi.com/rest/",
                    appID: "912bba0f89ba4a44ae628c06cc77ee84",
                    secretKey: "732f11304b494158bd97c7baa25c4852")
            
        case .preprod:
            return (baseUrl: "https://apigateway-preprod.muvistaging.com/",
                    appID: "44ac9742fc5b469e9462cff12013f4b0",
                    secretKey: "ef747c3833fd4b7e921703c9a660dbd3")
            
        case .philips:
            return (baseUrl: "https://philipsgiapi.muvi.com/",
                    appID: "1e340d7b161749c59cde5edfa4679144",
                    secretKey: "b101a28fe0be444e99845ce90aae9f5c")
            
        case .archanaDev:
            return (baseUrl: "https://apigateway-dev.muvistaging.com/",
                    appID: "858ac200a1704f75b4b73d48e6643b4a",
                    secretKey: "48a593cfea3d47ef82b5e6c2cfd2689a")
            
        case .pruthiDev:
            return (baseUrl: "https://apigateway-dev.muvistaging.com/",
                    appID: "d90264ca990b4b98993eaf7d9cdb1a0f",
                    secretKey: "aed6a587c716476c98e66837a1ca1816")
            
            
        case .muvi7Staging:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "1b8923ae029640879f5bdc81208d84a5",
                    secretKey: "175698341468b9707617b25326478804")
            
        case .muvi7MobileTV:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "d06ec5c0b9b94cd9b40b52cc00d482bf",
                    secretKey: "175748650968c11dadb6750686288571")
            
        case .MobileTvMuvi7:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "a7ca583d080446e8bef8b0e83a80b7e7",
                    secretKey: "175982646868e4d22454f65199804748")
          
        case .muviAeMobileTV7:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "a7ca583d080446e8bef8b0e83a80b7e7",
                    secretKey: "175982658368e4d297b02a3576930649")
            
       case .muvi7StagingBeta:
            return (baseUrl: "https://apigateway-beta.muvi.com/",
                    appID: "047e02ea315b4365982405c744c7df87",
                    secretKey: "44d8bd5fad0f4dddb9474b0bde96c773")
            
        case .muviTvappsStaging:
             return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                     appID: "c04b953e52c4410492f44ea6f7629c67",
                     secretKey: "1763532961691d60a19f306971034756")
            
        case .flutterwaveStaging:
             return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                     appID: "2103ea9351aa40a19185728d1f3b4f8a",
                     secretKey: "176476116269301e4a264d2785053273")
            
        case .muviaeonyx:
             return (baseUrl: "https://apigateway.muvi.com/",
                     appID: "9ce586cfe538460596afd45bacda3e4a",
                     secretKey: "17712425436993042f6a049333120395")
            
        case .adapativeStreaming:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "fa466ad9c9334e13bc364988b1e22911",
                    secretKey: "177614245469ddc876a8dd2116153303")
            
        case .muviaeqamobiletv001:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "8b3e37ae0368499ea762fb2fd549e1f0",
                    secretKey: "177701660069eb1f18cb4c0252494108")
            
        case .EPGTEST:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "309c04f8feeb40c294d219f4f5bf10e3",
                    secretKey: "17800387896a193c85e25ac317072690")
            
        case .TVAppsPhoenix:
            return (baseUrl: "https://apigateway.muvi.com/",
                    appID: "39282ead0bfb426aa6954f7f7c23adb8",
                    secretKey: "9f919245c8c04855822ec9ac3480a651")
            
        case .TestDeeplink:
            return (baseUrl: "https://apigateway-staging.muvistaging.com/",
                    appID: "833b2a0327b74055b470aa75c4ef36e6",
                    secretKey: "17945663596af6e8d75983f034324666")
            
        case .other(let otherBaseUrl, let otherAppID, let otherSecretKey):
            return (baseUrl: otherBaseUrl,
                    appID: otherAppID,
                    secretKey: otherSecretKey)
            
        }
    }
    
    func setUtiltyData(bundleName : String) {
        switch bundleName {
        case "Sapphire":
            let currentStore = self.getStoreDetails(for: selectedStore)
            self.appBaseUrl = self.baseUrl
            self.appDomainName = "https://mobilemobplay.muvi.com/"
            self.documentUrl = "https://cms.muvi.com/"
            self.appID = currentStore.appID
            self.secretKey = currentStore.secretKey
            self.token = "eyJ1c2VyX3V1aWQiOiJmYWUzYjUzOGFlMWQ0NmQ3YWQ0OWZiYzUwYmE2NWM3MyIsImV4cCI6MTU5MzQ5NDc2MX0"
            self.authToken = "05292b643417895b82f6f82e207e5c82"
            //"05292b643417895b82f6f82e207e5c82"//"05292b643417895b82f6f82e207e5c82"
            self.kGCKMediaDefaultReceiverApplicationID = castReceiverID
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://muvionemobplay.muvi.com/terms-condition"
            self.privacyPolicy = "https://muvionemobplay.muvi.com/privacy-policy"
            self.appStoreProductID = "muvi-onyx/id1261717441"
          
            if self.selectedStore == .muviOneQaMobileTv {
                self.applink = "muvionemobplay.muvi.com"
            } else if selectedStore == .stagingSaubhagya {
                self.applink = "saubhagya-staging.muvistaging.com"
            } else if selectedStore == .muviaeqamobiletv001 {
                self.applink = "qamobiletv35599staging15-staging.muvistaging.com"
            } else if selectedStore == .TestDeeplink {
                self.applink = "ujjwal738632-staging.muvistaging.com"
            }
            
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Muvi Onyx":
            let currentStore = self.getStoreDetails(for: selectedStore)
            self.appBaseUrl = self.baseUrl
            self.appDomainName = "https://curedemy.muvi.com/"
            self.documentUrl = ""
            self.appID = currentStore.appID
            self.secretKey = currentStore.secretKey
            self.token = ""
            self.authToken = ""
            self.kGCKMediaDefaultReceiverApplicationID = "54B0BE38"
            self.googleClientId = ""
            self.termsAndConditions = "https://muvionemobplay.muvi.com/terms-condition"
            self.privacyPolicy = "https://muvionemobplay.muvi.com/privacy-policy"
            self.applink = "muvionemobplay.muvi.com"
            self.appStoreProductID = "muvi-onyx/id1261717441"
            
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "MyHiLight.Tv":
            self.appBaseUrl = "https://apigateway.muvi.com/"
            // self.appDomainName = "https://mobilemobplay.muvi.com/"
            // self.documentUrl = "https://cms.muvi.com/"
            self.appID = "83015bb20c3c4de3bb24471ad2574d2b"
            self.secretKey = "a0c4b0e62b45488f9f7318c98bd9a34a"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.myhilight.tv/tos"
            self.privacyPolicy = "https://www.myhilight.tv/privacy-policy"
            
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "MecaTVNetwork":
            self.appBaseUrl = "https://apigateway.muvi.com/"
            // self.appDomainName = "https://mobilemobplay.muvi.com/"
            // self.documentUrl = "https://cms.muvi.com/"
            self.appID = "71f44b24170341c1bc4d3e1453aefb73"
            self.secretKey = "1b0ce0e3a319481fb0198bb9a0d34887"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://mecatv.net/"
            self.privacyPolicy = "https://sites.google.com/themecaverse.net/meca-tv-network-privacy-policy/home"
            
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)

        case "Starrrt App":
            self.appBaseUrl = "https://starrrtapigateway.muvi.com/"
            self.appID = "fdc98360d0e3434ba50179571f14ded8"
            self.secretKey = "0a95c7524882454591aa6a0241e82355"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://starrrt.com"
            self.privacyPolicy = "https://vfxtechnologies.muvi.com/privacy-policy"
           
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Lauluhuone":
            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "7948a3b9b7b24864bf682f5c5e636757"
            self.secretKey = "7eb90e04759341178f924d6996d88170"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://joverecoy.muvi.com"
            self.privacyPolicy = "https://lauluhuone.fi/"
           
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "YOADREANNE!":
            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "02feec535bee485ca36dd415fddf7914"
            self.secretKey = "5026293bca6a446f9dc66fd66c77b2c0"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://yoadreanne.com"
            self.privacyPolicy = "https://yoadreanne.com/"
           
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Dambe Warriors":
            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "be8aa456de6044c2888aeaa53db2d43a"
            self.secretKey = "b5e8caf2a71e4ee78b46c6396a6e3a51"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.dambewarriors.com"
            self.privacyPolicy = "https://www.dambewarriors.com"
           
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Rabboni TV":
            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "9a2ff514ca2548d287bafc1670157706"
            self.secretKey = "ccab1e93ebc449c1a5b164f51e62f36e"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.rabbonicentreministries.org.za/privacy-policy/"
            self.privacyPolicy = "https://www.rabbonicentreministries.org.za/privacy-policy/"
           
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Wave CVx":
            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "bd61e96cba104ec78c1b39b44d45e430"
            self.secretKey = "35bc550b11c54293babd36293ba83ad3"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://davidbouchard.muvi.com/"
            self.privacyPolicy = "https://davidbouchard.muvi.com/"
          
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Julius Plus":
            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "9872f4bb055942b1ba10834c96c137e4"
            self.secretKey = "66481268d85e41e582c6e427d30556a4"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "http://www.juliusplus.com"
            self.privacyPolicy = "https://www.juliusplus.com/privacy-policy/"
            
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "IROKOtv":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "96462dc050ea45a6b8b7bef0cc01dae3"
            self.secretKey = "4f196d7cf13f4d6d806e63deecdcbe4c"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://irokotv.com"
            self.privacyPolicy = "https://irokotv.com/privacy-policy/"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Samuh Bhutan":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "5fb7bc4464cb44b889bdefedcfd9bf67"
            self.secretKey = "40342ffb3a2648dca6194c7754353c7d"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.samuhbhutan.com/"
            self.privacyPolicy = "https://www.samuhbhutan.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Curedemy":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "90065f5f6fe442d192e33112e280e5be"
            self.secretKey = "19deccb2febb4990bfa293748f0585fc"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.curedemy.com/"
            self.privacyPolicy = "https://docs.google.com/document/d/1OYm20ggGQVvv1W9zwjDLZbpAAjRyRSi1/edit?usp=sharing&ouid=117889065128430931706&rtpof=true&sd=true"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "TevyNow Network":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "55db05f07a3e4193b2ff40f23bcd358a"
            self.secretKey = "2729759337a34df681f61c0049013157"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.tevynow.com/"
            self.privacyPolicy = "https://www.tevynow.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
            
        case "ThanthiOne" :
            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "f6c628f5201843d687100531316e9f0a"
            self.secretKey = "b16ecb485b9c4c6293d07a71088869c8"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://thanthione.muvi.com/terms-condition"
            self.privacyPolicy = "https://thanthione.muvi.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
        
        
        case "Bloss Africa" :
            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "ae9b2cdb1a16425e803771346db455ee"
            self.secretKey = "0b6d38e170ee484b93ddfd4d3fcb52e5"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.blossafrica.com/terms-condition"
            self.privacyPolicy = "https://www.blossafrica.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Saint Michaels Fight Promotions":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "05dbc93d1c4f47acab970bd4eb494a1e"
            self.secretKey = "c6b282a42ae44e798ee5eb704a2092e1"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.saintmichaelsfightpromotions.com/copyright-statement"
            self.privacyPolicy = "https://www.saintmichaelsfightpromotions.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
        
        case "GO TV":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "7515b31bd60c43928bf89516420c33a9"
            self.secretKey = "fbd4e35f68a24f7f9ec44aa3e9fd3d1a"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.gotv.network/copyright-statement"
            self.privacyPolicy = "https://www.gotv.network/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
            case "BritAsia TV":

                self.appBaseUrl = "https://apigateway.muvi.com/"
                self.appID = "538689073c9f475182ac29634beaaa94"
                self.secretKey = "e844004d133e4633bf2d7faaf40190bb"
                self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
                self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
                self.termsAndConditions = "https://britasia.tv/"
                self.privacyPolicy = "https://britasia.tv/privacy-cookie-policy"
                self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
            case "AFG":

                self.appBaseUrl = "https://apigateway.muvi.com/"
                self.appID = "539c2ce793744a0187c73eba5cf4634b"
                self.secretKey = "cb6619cab65840c785fc8de1ab61169c"
                self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
                self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
                self.termsAndConditions = "https://asiafootballgroup.muvi.com/"
                self.privacyPolicy = "https://asiafootballgroup.muvi.com/"
                self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Red Eye Valley":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "d9d56fcbe0634f6886f5f7f5479ee193"
            self.secretKey = "a0ae752f442b47ce830160f48b6f1d88"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://asiafootballgroup.muvi.com/"
            self.privacyPolicy = "https://asiafootballgroup.muvi.com/"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Almasrah":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "b0699bba5f514b51adf9f86f3c7a9f70"
            self.secretKey = "08c17983d38b4ebcb71a9669e19cb09b"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://almarkaz.muvi.com/"
            self.privacyPolicy = "https://almarkaz.muvi.com/"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Chilling":
            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "9f7e4dc835d846cfbdef887b23b2a1f7"
            self.secretKey = "892963b977f04660aceb6e75d2638ff3"
            
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://www.chillingapp.com/terms-and-condition"
            self.privacyPolicy = "https://chillingapp.com/app/privacyPolicy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "BOM PIC":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "22392c228c4449b9a6b59cdd3cb40800"
            self.secretKey = "c3bdaef013b94f0d868607a29c310a9c"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://bompic.tv/terms-condition"
            self.privacyPolicy = "https://bompic.tv/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Sigma":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "fea835e50a24445eb299ca15cb068e9e"
            self.secretKey = "438a11f34e954d99824697a4cab28f73"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://sigmaseries.com/"
            self.privacyPolicy = "https://sigmaseries.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "BeaconTV":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "d6166f88dcec4ff490ebe35851f8782e"
            self.secretKey = "5b4cae7773114e17a26b7a275b5b73e8"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://streambeacontv.com/terms-condition"
            self.privacyPolicy = "https://streambeacontv.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Vicaflix":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "a5141199ebbb44d1803e41e574c3e281"
            self.secretKey = "cbd08863ca2c4eb9ae5a699276cc8ca5"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://streambeacontv.com/terms-condition"
            self.privacyPolicy = "https://streambeacontv.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Stripes TV":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "73b8db1e3c544614b8c7d188dde7d04b"
            self.secretKey = "1738a72408ea457e8f60db3abb67159f"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://stripestv.com/"
            self.privacyPolicy = "https://stripestv.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "EKEflicks":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "53a827453e8049a0a10457d542b02c08"
            self.secretKey = "d898ad4d5d11412e9aa30ac4e77f2cfe"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://ekeflicks.com/terms-condition"
            self.privacyPolicy = "https://ekeflicks.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Tribe Digital TV":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "6de6bf47ceaa438abead81e666219694"
            self.secretKey = "e8036d3f957d4585bd62c9a95c6f3d4b"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://tribedigitaltv.com/terms-condition"
            self.privacyPolicy = "https://tribedigitaltv.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "VuMeLivePPV":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "691f52b1a7f7410f8c442c498673a0c7"
            self.secretKey = "c716c01821444a6d8a2ef4786f91ac9d"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://stephenthomas.muvi.com/terms-condition"
            self.privacyPolicy = "https://stephenthomas.muvi.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "USHUB TV":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "a905f06fe6bf4bb38c97b2e5b3997ce3"
            self.secretKey = "992a18ec485249aba21209e4be2511fe"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://ushub.muvi.com/terms-condition"
            self.privacyPolicy = "https://ushub.muvi.com/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Doiing":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "e4893e348ec349518e7933929e69eebb"
            self.secretKey = "25251e224502427ba3c72a4975ac43f7"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://arverse.in/terms-condition/"
            self.privacyPolicy = "https://arverse.in/privacy-policy/"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        case "Pica":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "baeaedff164d4ac9afc79a1edbd91e5c"
            self.secretKey = "72bae3a493774089a6e518f9c7668af7"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://arverse.in/terms-condition/"
            self.privacyPolicy = "https://arverse.in/privacy-policy/"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
            
        case "Bear Sense":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "50a3a0c0d11e4b7284983c980d1ad0f2"
            self.secretKey = "a6fdd449750e43c18c69449f98386941"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://bear-sense.com/terms-conditon"
            self.privacyPolicy = "https://lativaplus.com/privacy-policy/"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
            
        case "LATIVA TV":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "7fa51e176fa54187a2cecb567799ba01"
            self.secretKey = "6522bf9b7a8642dd96d930dc5985e595"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://lativaplus.com/terms-condition"
            self.privacyPolicy = "https://bear-sense.com/terms-conditon"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
            
        case "Alhilal SC TV":

            self.appBaseUrl = "https://apigateway.muvi.com/"
            self.appID = "0061e9a61b24444d95fc846b5382a9b2"
            self.secretKey = "f5743f704b2d468ebc69b7d8f4c59511"
            self.kGCKMediaDefaultReceiverApplicationID = "70A0CD61"
            self.googleClientId = "533224852289-knkkpd9fm2v3g1dlnjpabtbdoukdnnbe.apps.googleusercontent.com"
            self.termsAndConditions = "https://alhilalsc.tv/terms-condition"
            self.privacyPolicy = "https://alhilalsc.tv/privacy-policy"
            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
            
        default:
            self.appID = "047e02ea315b4365982405c744c7df87"
            self.secretKey = "44d8bd5fad0f4dddb9474b0bde96c773"
            self.appBaseUrl = "https://mobplay.muvi.com/rest/"
            self.appDomainName = "https://www.muvi.com/"
            self.documentUrl = "https://cms.muvi.com/"
            self.authToken = "25e74a5c88d19c4b57c8138bf47abdf7"
            self.kGCKMediaDefaultReceiverApplicationID = "2812EC5F"
            self.googleClientId = "914358570958-gg6j2onipv6fuqgc1i8u0jpbhejsi7j1.apps.googleusercontent.com"

            self.utilityData = UtilityOutPutModel(appBaseUrl: self.appBaseUrl, appDomainName: self.appDomainName , documentUrl: self.documentUrl, authToken: self.authToken, kGCKMediaDefaultReceiverApplicationID: self.kGCKMediaDefaultReceiverApplicationID, googleClientId: self.googleClientId, termsAndConditions: self.termsAndConditions, privacyPolicy: self.privacyPolicy)
        }
    }
    
    static func setVDFont(fontId: String){
           
           switch fontId {
           case "2":
               VDFont.shared.lightFont = "Roboto-Light"
               VDFont.shared.regularFont = "Roboto-Regular"
           case "3":
               VDFont.shared.lightFont = "Arial-Lgt"
               VDFont.shared.regularFont = "ArialMT"
           case "13":
               VDFont.shared.lightFont = "Oswald-Light"
               VDFont.shared.regularFont = "Oswald-Regular"
           case "15":
               VDFont.shared.lightFont = "CenturyGothic"
               VDFont.shared.regularFont = "CenturyGothic"
           default:
               VDFont.shared.lightFont = "Roboto-Light"
               VDFont.shared.regularFont = "Roboto-Regular"
           }
       }
    
    func fetchCountries() -> [Any]?{
            guard let path = Bundle.main.path(forResource: "CountryCodes", ofType: "json") else {
                print("File not found")
                return nil
            }
            do {
                let jsonData = try Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
                let jsonResult = try JSONSerialization.jsonObject(with: jsonData, options: .mutableContainers) as? [[String:Any]]
                var temp = [Any]()
                for i in jsonResult! {
                    temp.append(i)
                }
                return temp
            } catch let error {
                print(error.localizedDescription)
                return nil
            }
        }
    
    static func getContentLevel(structureUuid: String) -> Int{
        let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
        var allowedLavel = 0
        if let levelConfigData = levelConfigCacheData {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
                let levelConfigHeading = levelConfigData.data?.contentSettings
                levelConfigHeading?.levelStructures?.map({
                    if  $0.structureUuid == structureUuid{
                        allowedLavel = $0.allowedLevel ?? 0
                    }
                })
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return allowedLavel
    }
    
    func getMobileConfig() -> String {
        if Bundle.main.appStoreReceiptURL != nil {
            if let url = Bundle.main.appStoreReceiptURL?.lastPathComponent, url == "sandboxReceipt" {
                return URLForVerifyReceipt.sandbox.rawValue
            }
        }
        
        return URLForVerifyReceipt.live.rawValue
    }
    
    func setBaseUrl(completion: @escaping (String) -> Void) {
        self.baseUrl = getStoreDetails(for: selectedStore).baseUrl
        ApiGateway.shared.getBaseURL(appId: self.appID) { status, baseurl, appstoreurl, meetDomain in
            guard status else {
              if self.baseUrl.contains("staging"){
                   self.meetDomain = "https://meet-staging.muvistaging.com/"
                 }
                 completion(self.baseUrl)
                 return
            }
            
            self.baseUrl = baseurl
            self.appstoreUrl = appstoreurl
            self.meetDomain = meetDomain
            
            if self.meetDomain == "" || self.meetDomain == nil{
                self.meetDomain = "https://meet.muvi.com/"
            }
            completion(baseurl)
            return
          }
    }
    
    func setAppversion() {
        ApiGateway.shared.setAppVersion()
    }
    
    func setAppName() {
        ApiGateway.shared.setAppName()
    }
    
    func setDeviceUuid() {
        ApiGateway.shared.setDeviceUuid()
    }
}
