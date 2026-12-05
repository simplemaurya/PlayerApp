//
//  MediaPlayedHistoryViewModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 20/01/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import UIKit

public class MediaPlayedHistoryViewModel {
    let appD = UIApplication.shared.delegate as! AppDelegate
    var offsetNumber = 1;
    var limitNo = 10

    var mainArray = [NSArray]()
    var objectC = Controller()
    var titles = [WatchHistoryViewModel]()
    var contentListArray: [Content] = [Content]()
    var content_types_id:String!
    var permalink: String!
    var count:Int = 1
    var call:String!
    var titleName:String!
    var willStopLoading: Bool = false
    private(set) var isLoadingHistory = false
    var geneList: String = ""
    var orderlist: String = "lastupload"
    var sortedBy:Int = 0
    var movieID: String!
    var movieName: String!
    var posterImage:String!
    var movieGenre:String!
    var permaLink:String!
    var desc:String!
    var displayName:String!
    var videoURL:String!
    var is_Episode:Bool!
    var isSorting:Bool = false
    var country:String!
    var taskID:Int!
    var connection:NSURLConnection!
    var length:Int!
    var startTime:Date!
    var internetSpeed:Double!
    var ip:String!
    var selectedTabIndex = 0;
    var index:Int = 0
    var embedUrl:String!
    var limit:String! = "10"
    var story:String!
    var is_episode:String!
    var muvi_uniq_id:String!
    var movie_stream_uniq_id:String!
    var is_advance:Int!
    var is_ppv:Int!
    var thirdparty_url:String!
    var itemCount:Int!
    var video_duration:String!
    var release_date:String!
    var controler = Muvi6ApiController()
    var licenseUrl:String!
    var isPPV:Bool = false
    var movieUrl:String!
    var played_length:String = ""
    var isResume = false
    var trailerData: MuviPlayerModel?
    var PPVData: PPVCheckModel?
    var rootParentUuid = ""
    var contentParentUuid = ""
    var selectedContentUuid = ""
    var contentName = ""
    var contentLevel = Int()
    var contentType = 0
    var structureUuid = ""
    var Isparent = ""
    var videoData: MuviPlayerModel?
    var isAuthorized: Int = 0
    var isUserSubscribed: Bool?
    var showPaymentPageAlert: Bool = true

    //Call Backs
    //CALL BACK FOR THE SEARCH VC
    var setSearchData : (([WatchHistoryViewModel]) -> ())?
    var finishInfiniteScroll: ((Bool) -> ())?
    var noInternet: ((Bool) -> ())?
    var reloadTableView : ((Bool, Int)-> ())?
    var showAlert: ((UIAlertController) -> ())?
    var showActivityIndicator: ((Bool)-> ())?
    var makeToastForHistory : ((String, Bool)-> ())?
    var showAudioMiniView: ((Bool)-> ())?
    var goToLoginPage: ((Bool) -> ())?
    var showNoDataAlert : ((Bool, String)-> ())?
    var gotoYoutubePlayer : ((Bool)-> ())?
    var playerViewControllerForVideo: ((MuviPlayerModel)-> ())?
    var gotoHtmlPlayer: ((Bool)-> ())?
    var sendToPaymentViewController: ((String) -> ())?
    var showPaymentAlertAction: ((UIAlertController) -> ())?
    var showDeafultAlert: ((String) -> ())?
    var watchHistoryCleared: ((Bool)-> ())?

    /// showWatchHistory: func for SearchContent Search
    /// - Parameter _offset: String
    /// - Parameter  _limit: Error
    /// - Returns: Void

    func showWatchHistory(_offset: Int, _limit: Int){
        guard !self.isLoadingHistory else { return }
        guard _offset == 1 || !self.willStopLoading else {
            self.finishInfiniteScroll?(true)
            return
        }
        if _offset == 1 {
            self.willStopLoading = false
        }

        guard Reachability.isConnectedToNetwork() else {
            self.showActivityIndicator?(false)
            self.finishInfiniteScroll?(true)
            self.noInternet?(true)
            return
        }

        self.isLoadingHistory = true
        ApiGateway.shared.getMediaPlayedHistory(page: _offset, perPage: _limit) { output, error in
            DispatchQueue.main.async {
                defer {
                    self.isLoadingHistory = false
                    self.showActivityIndicator?(false)
                    self.finishInfiniteScroll?(true)
                }
                guard let history = output?.mediaPlayedHistory else {
                    self.makeToastForHistory?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND), self.titles.isEmpty)
                    return
                }

                let page = history.contentList?.map {
                    WatchHistoryViewModel(watchHistoryModel: $0)
                } ?? []
                if _offset == 1 {
                    self.titles.removeAll()
                }
                self.titles.append(contentsOf: page)
                // Advance only after success so a failed page can be retried.
                self.offsetNumber = _offset
                let totalCount = history.pageInfo?.totalCount ?? self.titles.count
                self.willStopLoading = page.isEmpty || self.titles.count >= totalCount
                self.makeToastForHistory?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND), self.titles.isEmpty)
                self.reloadTableView?(true, totalCount)
            }
        }
    }

  //MARK: - Clear Watch History
    func clearWatchHistory(){
        if Reachability.isConnectedToNetwork() == true {
            self.showActivityIndicator?(true)
            ApiGateway.shared.clearWatchHistory { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        self.showActivityIndicator?(false)
                        if let msg = output.data?.message {
                            self.makeToastForHistory?(msg, true)
                        }
                        self.watchHistoryCleared?(true)
                    } else if let _ = error {
                        self.showActivityIndicator?(false)
                    }
                }
            }
        }
    }

  /*
  func playWatchHistoryVideo(contentList : WatchHistoryViewModel){
    self.getContentParentsDetails(contentList)
    if Reachability.isConnectedToNetwork() == true {
      let defaults = UserDefaults.standard
      if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
          self.getVideoDetails(contentUuid: contentList.permalink ?? "")
          return
      } else {
        if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
            ProgressIndicator.shared.show()
            self.movieID = contentList.permalink ?? ""
            self.muvi_uniq_id = contentList.permalink ?? ""
            self.contentName = contentList.name ?? ""
            self.isPPVSuncsFunc(contentUuid: contentList.permalink ?? "")
            return
        }
        else{
            self.goToLoginPage?(true)
        }
      }
    }
  }

  //MARK: - Check before playing a content PPV
  func isPPVSuncsFunc(contentUuid: String){
    if Reachability.isConnectedToNetwork() == true {
          var user_id = ""
          if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
              user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
          }
          else {
              if let c = UserDefaults.standard.object(forKey: "id"){
                  user_id = c as! String
              }
              else{
                  return
              }
          }
          var purchaseType = "show"
          if self.content_types_id == "3"{
              purchaseType = "episode"
          }
          let contentAuthorizationInput = ContentAuthorizationInput.init(userUuid: user_id, contentUuid: contentUuid, languageCode: "en", countryCode: "IN")
          let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
          self.showActivityIndicator?(true)
          //MARK: Check if content authorized or not
          ApiGateway.shared.getIsContentAuthorizedDataTask(contentAuthorizationInput, token: token) { (result) in
              DispatchQueue.main.async {
                  switch result {
                  case .success(let output, let response):
                      self.showActivityIndicator?(false)
                      self.isAuthorized = output.data?.isContentAuthorized?.authorized ?? 0
                      //MARK: If conetnt authorized, get details of the content
                      if self.isAuthorized == 1{
                        self.getVideoDetails(contentUuid: contentUuid)
                      }
                      //MARK: If content not authorized get payment details
                      else if self.isAuthorized == 0 || self.isAuthorized == 2 {
                          let monetizationMethods = output.data?.isContentAuthorized?.monetizationDetailsList?[0].monetizationMethods
                          self.isSubscriptionEnable(monetizationMethods: monetizationMethods)
                      }
                  case .failure(let error):
                      self.showActivityIndicator?(false)
                      if let con = UserDefaults.standard.string(forKey: "error_data_fetching"){
                        self.makeToastForHistory?(con,true)
                      }
                      else {
                          self.makeToastForHistory?("Error in data fetching. Please try again.", true)
                      }
                      break
                  }
              }
          }
      }
      else {
          self.showActivityIndicator?(false)
          self.noInternet?(true)
      }
  }

  //MARK: - Get subscription details
  func isSubscriptionEnable(monetizationMethods : [MonetizationMethods]?){
      var countryCode = "IN"
      if UserDefaults.standard.value(forKey: "country_code") != nil {
          countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
      }
      let isSubscriptionEnableInput = SubscriptionEnabledInput.init(userUuid: UserDefaults.standard.string(forKey: "id") ?? "", languageCode: "", countryCode: countryCode, outputString: DataModel.isSubscriptionEnabled)
      let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""

      self.showActivityIndicator?(true)
      ApiGateway.shared.getIsSubscriptionEnabledDataTask(isSubscriptionEnableInput, token: token) { (result) in
          DispatchQueue.main.async {
              switch result {
              case .success(let output, let response):
                  self.showActivityIndicator?(false)
                  print(response)
                  self.isUserSubscribed = output.data?.isSubscriptionEnabled?.isUserSubscribed ?? false

                  if self.isUserSubscribed ?? false {
                      defaults.set("true", forKey: "subscribed")
                  }else{
                      defaults.set("false", forKey: "subscribed")
                  }
                  self.appD.subscriptionPlans.removeAll()
                  self.appD.subscribedPPVPlans.removeAll()
                  self.appD.unsubscribedPPVPlans.removeAll()
                  if monetizationMethods?.count ?? 0 > 0{
                      for methods in monetizationMethods! {
                          if methods.monetizationCode ?? "" == "subscription"{
                              self.getPurchaseDetailsSubscription(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.", code: 0)
                              return
                          }
                          else if methods.monetizationCode ?? "" == "ppv" {
                              self.callppvListApi()
                          }
                      }
                  }
              case .failure(let error):
                  print("MonetizationDetails error :::: \(error.errorDescription)")
                  self.showActivityIndicator?(false)
                  break
              }
          }
      }
  }
  //MARK:  - getPurchaseDetailsSubscription
  func getPurchaseDetailsSubscription(title:String, desc:String,code:Int){
      self.showActivityIndicator?(true)
      var countryCode = "IN"
      if UserDefaults.standard.value(forKey: "country_code") != nil {
          countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
      }
      let planListInput = SubscriptionPlansInput(page: 1, perPage: 100, account_type: 3, device_type: 3, countryCode: countryCode, outputString: DataModel.subscriptionPlans)
      let token =  ApiGateway.shared.getAccessTokenFromDefaults()
      self.showActivityIndicator?(true)
      ApiGateway.shared.getSubScriptionPlansDataTask(planListInput, token: token) { (result) in
          DispatchQueue.main.async {
              switch result {
              case .success(let output, let response):
                  self.showActivityIndicator?(false)
                  self.appD.subscriptionPlans.removeAll()
                  SubscriptionService.shared.externalIds.removeAll()
                  let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                      PlanListModel(planList: $0)
                  })
                  self.appD.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())
                  let externalIds = output.subscriptionPlans?.subscriptionPlansList?.flatMap({ return
                      $0.externalPlanId
                  })
                  if externalIds != nil {
                      SubscriptionService.shared.externalIds = externalIds ?? []
                  }
                  else {
                      SubscriptionService.shared.externalIds = []
                  }

                  print("$$$$ SubscriptionService externalIds :: \(SubscriptionService.shared.externalIds)")
                  print("$$$$ SubscriptionPlans :: \(self.appD.subscriptionPlans)")

                  //MARK: Get ppv list
                  self.callppvListApi()

              case.failure(let error):
                  print("SubScriptionPlans error :::: \(error.errorDescription)")
                  self.showActivityIndicator?(false)
                  self.showPurchaseAlert(code: error.errorCode)
                  // self.getPurchaseDetailsSubscription()
                  break
              }
          }
      }
  }

  //MARK: - Show Purchase Alert
  func showPurchaseAlert(code: Int){
      if(code == 425){
          self.showDeafultAlert?(UserDefaults.standard.string(forKey:"activate_subscription_watch_video") ?? "You are not authorized to view this content.Please activate your subscription to watch video.")
      }
      if(self.PPVData?.code == 426){
          self.showDeafultAlert?(UserDefaults.standard.string(forKey: "activate_subscription_watch_video") ?? "You are not authorized to view this content.Please activate your subscription to watch video.")
      }
      if(self.PPVData?.code == 427){

          self.showDeafultAlert?(UserDefaults.standard.string(forKey: "content_not_available_in_your_country") ?? "This video is not allowed to play in your country.")
      }
      if(self.PPVData?.code == 428){

          self.showDeafultAlert?(UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching") ?? "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content.")
      }
      if(self.PPVData?.code == 431){
      }
      if self.PPVData?.code! == 430 || self.PPVData?.code! == 811 {
          self.showDeafultAlert?(UserDefaults.standard.string(forKey: "activate_subscription_watch_video") ?? "You are not authorized to view this content.")
      }
  }

  //MARK:  - Call PPV API
  func callppvListApi(){
      var countryCode = "IN"
      if UserDefaults.standard.value(forKey: "country_code") != nil {
          countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
      }

      let ppvPlanListInput : PpvPlanListInput!

      if self.Isparent == "0" || self.Isparent == "" {
          ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id, contentType: 1, isSubscribed: self.isUserSubscribed ?? false, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
      } else{
          ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.rootParentUuid, contentType: 2, isSubscribed: self.isUserSubscribed ?? false, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
      }

      let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
      self.showActivityIndicator?(true)
      ApiGateway.shared.getppvPlansDataTask(ppvPlanListInput, token: token){ (result) in
          DispatchQueue.main.async {
              switch result {
              case .success(let output, let response):
                  self.showActivityIndicator?(false)
                  self.appD.unsubscribedPPVPlans.removeAll()
                  self.appD.subscribedPPVPlans.removeAll()
                  let ppvPlanList:[PpvPlansList] = (output.ppvPlans?.ppvPlansList)!
                  if self.Isparent == "0" || self.Isparent == "" {
                      for ppvPlan in ppvPlanList{
                          let unsubscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 0}
                          let subscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 1}
                          var subscribedPlanArr = [PPVPlanListModel]()
                          var unSubscribedPlanArr = [PPVPlanListModel]()

                          if unsubscribePpvPlans!.count > 0{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_unsub"

                              let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: unsubscribePpvPlans![0].pricingUuid!, price_for_content: unsubscribePpvPlans![0].price!, is_show: 0, currency_id: "", country_code: unsubscribePpvPlans![0].countryCode!, currency_code: unsubscribePpvPlans![0].currencyCode!, currency_symbol: unsubscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: unsubscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_unsub" : "")
                              unSubscribedPlanArr.append(unSubPpvPlan)
                          }

                          if subscribePpvPlans!.count > 0{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_sub"

                              let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: subscribePpvPlans![0].pricingUuid!, price_for_content: subscribePpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subscribePpvPlans![0].countryCode!, currency_code: subscribePpvPlans![0].currencyCode!, currency_symbol: subscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid!: "",planLevel: subscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_sub" : "")
                              subscribedPlanArr.append(subPpvPlan)
                          }

                          if subscribedPlanArr.count > 0{
                              self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                          }
                          if unSubscribedPlanArr.count > 0{
                              self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                          }
                      }
                  }

                  if self.Isparent == "1"{
                      let levelDict = self.callContentSettingsAPI()

                      for ppvPlan in ppvPlanList{
                          let parentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 0}
                          let parentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 1}
                          let subParentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 0}
                          let subParentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 1}
                          let childUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 0}
                          let childSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 1}

                          var subscribedPlanArr = [PPVPlanListModel]()
                          var unSubscribedPlanArr = [PPVPlanListModel]()

                          if parentUnsubPpvPlans!.count > 0 && levelDict[0] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_unsub"

                              let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentUnsubPpvPlans![0].pricingUuid!, price_for_content: parentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: parentUnsubPpvPlans![0].countryCode!, currency_code: parentUnsubPpvPlans![0].currencyCode!, currency_symbol: parentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_show_unsub" : "")
                              unSubscribedPlanArr.append(unSubPpvPlan)
                          }

                          if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_sub"

                              let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_show_sub" : "")
                              subscribedPlanArr.append(subPpvPlan)
                          }

                          if subParentUnsubPpvPlans!.count > 0 && levelDict[1] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_unsub"

                              let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentUnsubPpvPlans![0].pricingUuid!, price_for_content: subParentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: subParentUnsubPpvPlans![0].countryCode!, currency_code: subParentUnsubPpvPlans![0].currencyCode!, currency_symbol: subParentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_season_unsub" : "")
                              unSubscribedPlanArr.append(unSubPpvPlan)
                          }

                          if subParentSubPpvPlans!.count > 0 && levelDict[1] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_sub"

                              let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentSubPpvPlans![0].pricingUuid!, price_for_content: subParentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subParentSubPpvPlans![0].countryCode!, currency_code: subParentSubPpvPlans![0].currencyCode!, currency_symbol: subParentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_season_sub" : "")
                              subscribedPlanArr.append(subPpvPlan)
                          }

                          if childUnsubPpvPlans!.count > 0 && levelDict[2] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_unsub"

                              let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childUnsubPpvPlans![0].pricingUuid!, price_for_content: childUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: childUnsubPpvPlans![0].countryCode!, currency_code: childUnsubPpvPlans![0].currencyCode!, currency_symbol: childUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_episode_unsub" : "")
                              unSubscribedPlanArr.append(unSubPpvPlan)
                          }

                          if childSubPpvPlans!.count > 0 && levelDict[2] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_sub"

                              let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childSubPpvPlans![0].pricingUuid!, price_for_content: childSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: childSubPpvPlans![0].countryCode!, currency_code: childSubPpvPlans![0].currencyCode!, currency_symbol: childSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_episode_sub" : "")
                              subscribedPlanArr.append(subPpvPlan)
                          }

                          if subscribedPlanArr.count > 0{
                              self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                          }

                          if unSubscribedPlanArr.count > 0{
                              self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                          }
                      }
                  }

                  print("$$$$$$$$ ExternalIds :: \(SubscriptionService.shared.externalIds)")

                  self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.")

              case .failure(let error):
                  print("MonetizationDetails error :::: \(error.errorDescription)")
                  self.showActivityIndicator?(false)
                  break
              }
          }
      }
  }

  //MARK: - Send To Payment Page
  func sendTopaymentPage(title:String, desc:String){
      self.showPaymentPageAlert = false
      let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
      var purchaseButtonTitle = "Purchase"
      var btnok:String = "Ok"

      if let con =  UserDefaults.standard.string(forKey: "purchase"){
          purchaseButtonTitle = con
      }

      if let con = UserDefaults.standard.string(forKey:"btn_ok"){
          btnok = con
      }

      let alertController = UIAlertController(title: title, message: desc,preferredStyle: .alert)
      alertController.addAction(UIAlertAction(title: purchaseButtonTitle, style: .default, handler: { (alert: UIAlertAction!) in
          self.appD.selectedContentUUID = self.muvi_uniq_id
          self.appD.muvi_id = self.muvi_uniq_id
          self.appD.stream_unique_id = ""
          self.appD.contentName = self.contentName
          self.sendToPaymentViewController?("")
      }))

      let cancelAction = UIAlertAction(title: btnok, style: .cancel) {  UIAlertAction in
          NSLog("Cancel Pressed")
          self.showPaymentPageAlert = true
          self.appD.selectedRelatedChildAod = false
      }

      alertController.addAction(cancelAction)
      self.showPaymentAlertAction?(alertController)
  }

  //MARK: - Call Content Setting API
  func callContentSettingsAPI() -> [Int:String]{
      var levelDict = [Int:String]()
      let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
      if let levelConfigData = levelConfigCacheData  {
          do {
              let decoder = JSONDecoder()
               decoder.keyDecodingStrategy = .convertFromSnakeCase
               let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
              let levelConfigHeading = levelConfigData.data?.contentSettings
              for i in 0..<(levelConfigHeading?.levelStructures!.count)!{
                  let levelStructures = levelConfigHeading?.levelStructures![i]
                  if self.structureUuid == levelStructures?.structureUuid{
                      for j in 0..<(levelStructures?.levelStructureDetail?.count)!{
                          print("level number ::\(levelStructures?.levelStructureDetail?[j].levelName)")
                             levelDict[(levelStructures?.levelStructureDetail?[j].level)!] = levelStructures?.levelStructureDetail?[j].levelName
                      }
                  }
              }
          } catch let myJSONError {
              print(myJSONError)
          }
      }
      return levelDict
  }


  //MARK: - Get Video Details
  func getVideoDetails(contentUuid: String){
    if Reachability.isConnectedToNetwork() == true {
          ApiGateway.shared.getVideoMediaDetails(muvi_uniq_id ?? "") { (output, error) in
              if let output = output {
                  MuviPIPVideoPlayer.shared.destroy()
                  AudioPlayerManager.shared.pause()
                  if output.data?.mediaDetails?.contentAssetType == 2 {
                    /*
                      //Audio
                      let audioModel = output.data?.mediaDetails.map({ return
                          AudioPlayerModel(mediadetails: $0)
                      })
                      audioModel?.contentUniqID = self.muvi_uniq_id
                      self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                    */
                    print("Audio Content")
                  } else {
                      //Video
                      let contentData = output.data?.mediaDetails.map({ return
                          MuviPlayerModel(mediadetails: $0)
                      })
                      contentData?.contentUniqID = contentUuid
                      self.videoData = contentData
                      self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                      self.movieUrl = self.videoData?.hls_url
                      self.played_length = (self.videoData?.played_length) ?? ""
                      self.isResume = true
                      if self.videoData?.thirdparty_url != "" {
                          if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {
                              self.gotoYoutubePlayer?(true)
                          }
                          else if(self.videoData?.thirdparty_url?.hasPrefix("http://player"))! {
                              self.gotoHtmlPlayer?(true)
                          }
                          else {
                              //Show the Alert if the Video Not supported or error in playing the 3rd Party Video URL
                              //Show The Alert if No Content Found
                              var noContentText = "This video can't be played!"
                              var alertText = "Error"
                              if let con = UserDefaults.standard.string(forKey: "play_all_thirdparty_video_msg"){
                                  noContentText = con
                              }
                              if let con = UserDefaults.standard.string(forKey: "alert"){
                                  alertText = con
                              }

                              var btnOkText:String = "Ok"

                              if let con = UserDefaults.standard.string(forKey:"btn_ok"){
                                  btnOkText = con
                              }

                              let alertController = self.noContentAlertController(alertText, noContentText, btnOkText)
                              self.showAlert?(alertController)
                          }
                      }
                      else {
                          let playerData = self.videoData
                          playerData?.parentContentName = self.movieName
                          playerData?.childContentName = self.movieName
                          self.playerViewControllerForVideo?(playerData ?? MuviPlayerModel())
                      }
                  }
              }
              else {
                  //Error in Video Details
                  print("Error In Video Details.")
              }
          }
    } else {
      self.noInternet?(true)
    }
  }

  //MARK: - Custom Alertcontroller for alert Popup
  func noContentAlertController(_ alertText: String, _ noContentText: String, _ btnOkText: String ) -> UIAlertController {
      let alertController = UIAlertController(title: alertText, message: noContentText, preferredStyle: .alert)
      let okAction = UIAlertAction(title: btnOkText, style: .default)
      alertController.addAction(okAction)
      return alertController
  }


  //MARK: Get content parent details
  func getContentParentsDetails(_ contentDetails: WatchHistoryViewModel) {
      self.rootParentUuid.removeAll()
      self.contentParentUuid.removeAll()
      self.selectedContentUuid.removeAll()
      self.structureUuid.removeAll()
      self.contentName.removeAll()
      self.Isparent.removeAll()
      self.contentLevel = 0

      //MARK: For multi part 3 level content
    if contentDetails.contentLevel == 2 {
          self.rootParentUuid = contentDetails.rootParentUuid ?? ""
          self.contentParentUuid = contentDetails.contentParentUuid ?? ""
          self.selectedContentUuid = contentDetails.permalink ?? ""
          self.structureUuid = contentDetails.structureUuid ?? ""
          self.contentName = contentDetails.name ?? ""
          self.Isparent = "1"
          self.contentLevel = 2
      }
      //MARK: For multi part 2 level content
      else if contentDetails.contentLevel == 1 {
          self.rootParentUuid = contentDetails.rootParentUuid ?? ""
          self.contentParentUuid = contentDetails.contentParentUuid ?? ""
          self.selectedContentUuid = contentDetails.permalink ?? ""
          self.structureUuid = contentDetails.structureUuid ?? ""
          self.contentName = contentDetails.name ?? ""
          self.Isparent = "1"
          self.contentLevel = 1
      }
      //MARK: For single part content
      else if contentDetails.contentLevel == 0 {
          self.rootParentUuid = contentDetails.rootParentUuid ?? ""
          self.selectedContentUuid = contentDetails.permalink ?? ""
        self.contentName = contentDetails.name ?? ""
          self.Isparent = "0"
          self.contentLevel = 0
      }
  }
   */
}

