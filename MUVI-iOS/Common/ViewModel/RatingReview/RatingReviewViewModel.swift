//
//  RatingReviewViewModel.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 30/08/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class RatingReviewViewModel{
    var totalContents : Int = 0
    
    var reviewPosted: ((Bool) -> ())?
    var endRefreshing: ((Bool) -> ())?
    var finishInfiniteScroll: ((Bool) -> ())?
    var showAlert: ((String) -> ())?
    var makeToast: ((String) -> ())?
    var noInternet: ((Bool) -> ())?
    var showActivityIndicator: ((Bool)-> ())?
    
    var currentPage = 1
    var reviewListingArr = [ContentReviewsList]()
    //Call Back Functions
    var reloadTableView: ((Bool)-> ())?
    var showProgressIndicator: ((Bool)-> ())?
    var listingApiCalled:Bool = false
    var showToastMessage: ((String)->())?
    var hidePostCell:Bool = true
    var postedReview:Bool = false
    
    func postReview(userUuid:String,contentUuid:String,rating:Int,review:String){
        if Reachability.isConnectedToNetwork() == true {
            callPostReviewAPI(userUuid: userUuid, contentUuid: contentUuid, rating: rating, review: review)
 
        }
        else{
            //Show The No Internet Page
        }
        
    }
    
    func callPostReviewAPI(userUuid:String,contentUuid:String,rating:Int,review:String){
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        let comment = review != "Message" ? review : ""
        self.showProgressIndicator?(true)
        ApiGateway.shared.postReview(userUuid: userUuid, contentUuid: contentUuid, rating: rating, comment: comment, postCompleted: { output, error in
            self.showProgressIndicator?(false)
            if let output = output {
                self.makeToast?( output.message ?? "")
                self.reviewPosted?(true)                
            }
            else {
                self.makeToast?(error?.errorDescription ?? "")
            }
        })
    }
    
    func callReviewListingAPI(contentUuid:String,contentName:String){
        self.showProgressIndicator?(true)
        self.currentPage = postedReview ? 1 : self.currentPage
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        let userUuid = UserDefaults.standard.string(forKey: "id") ?? ""
        self.endRefreshing?(true)
        ApiGateway.shared.reviewListing(contentUuid: contentUuid, contentName: contentName, page: currentPage, perPage: 100) { output, error, page in
            
            self.showProgressIndicator?(false)
            self.endRefreshing?(true)           
            self.finishInfiniteScroll?(true)
            self.listingApiCalled = true
            if let output = output {
                var reviewListing: [ContentReviewsList] = output.data?.contentReviewsList?.contentReviewsList ?? [ContentReviewsList]()
                if page == 1{
                    self.reviewListingArr.removeAll()
                }
                if page == self.currentPage {
                  self.reviewListingArr.append(contentsOf: reviewListing)
                  let alreadyRatedUser = self.reviewListingArr.filter({$0.endUserUuid == userUuid})
                    if alreadyRatedUser.count > 0{
                        self.hidePostCell = true
                        print(alreadyRatedUser)
                    }else{
                        self.hidePostCell = false
                    }
                  self.reviewListingArr = self.reviewListingArr.filter { !($0.isDisabled ?? false) }
                  self.currentPage += 1
                  self.reloadTableView?(true)
                  self.finishInfiniteScroll?(true)
                }
            }
            else {
                self.reloadTableView?(true)
                self.finishInfiniteScroll?(true)
            }
        }
    }
}
