//
//  PollsViewModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 05/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

public class PollsViewModel {
    
    // Singleton instance
    static let shared = PollsViewModel()
    
    //App Delegate
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    var totalPollCounts: Int = 0
    var contentUuid: String = ""
    var category: [String] = [String]()
    var currentContentList: ContentList = ContentList()
    
    var newPollData : [GetPollsInfoModel] = [GetPollsInfoModel]()
    
    //Submit Response Data
    var submitOptionsData : [SubmitOptionsInfo] = [SubmitOptionsInfo]()
    
    //Call Backs
    var showProgressIndicator : ((Bool)-> ())?
    var makeToast: ((String) -> ())?
    
    func getAllPollsData(contentId: String, categoryArray: [String], completion: @escaping (Bool) -> Void){
        if Reachability.isConnectedToNetwork() == true {
            
            print("The Category UUID::: \(categoryArray) and Content UUID:::: \(contentId)")
            //Check the Category Array is Empty or Not
            if categoryArray.isEmpty {
                completion(false)
                return
            }
            
            ApiGateway.shared.getPollsDataForContent(content: contentId, category: categoryArray) { (output, error) in
                if let error = error {
                    // Handle the error, e.g., show an alert to the user
                    print("Failed to get polls data: \(error.localizedDescription)")
                    completion(false)
                    return
                }
                
                guard let output = output else {
                    print("No data received from API")
                    completion(false)
                    return
                }
                
                if let pollsData = output.data?.poll {
                    print("Poll Found:::: \(pollsData)")
                    self.newPollData = pollsData.map { poll in
                        GetPollsInfoModel(
                            poll_uuid: poll.pollUuid ?? "",
                            questionName: poll.questionName ?? "",
                            options: poll.options?.map { option in
                                PollQuestionsModel(
                                    optionUuid: option.optionUuid,
                                    optionSeq: option.optionSeq,
                                    optionName: option.optionName
                                )
                            }
                        )
                    }
                    print("Poll Data Count:::: ")
                    completion(self.newPollData.count > 0)
                } else {
                    completion(false)
                }
            }
        } else {
            completion(false)
        }
    }
    
    
    func submitPollResponse(poll_uuid: String, option_uuid: String, completion: @escaping (Bool) -> Void){
        if Reachability.isConnectedToNetwork() == true {
            self.showProgressIndicator?(true)
            
            ApiGateway.shared.submitPollsDataForContent(poll_uuid: poll_uuid, option_uuid: option_uuid, contentUUID: contentUuid, categories: category) { (output, error) in
                
                self.showProgressIndicator?(false)
                
                if let error = error {
                    self.makeToast?(error.errorDescription)
                    // Check for a specific error code and take appropriate action
                    if error.errorCode == 16014 {
                        if let pollIndex = self.newPollData.firstIndex(where: { $0.poll_uuid == poll_uuid }) {
                            self.newPollData[pollIndex].isAlreadySubmitted = true
                        }
                    }
                    
                    completion(false)
                    return
                }
                
                guard let output = output else {
                    self.makeToast?(error?.errorDescription ?? "")
                    completion(false)
                    return
                }
                
                self.handlePollSubmissionResponse(response: output)
                completion(true)
                return
            }
        } else {
            completion(false)
        }
    }
    
    func handlePollSubmissionResponse(response: SubmitPollsResponseOutputResponse) {
        guard let poll = response.data?.poll,
              let pollUuid = poll.pollUuid,
              let optionsArray = response.data?.options, let totalCountString = response.data?.total else {
            print("Invalid response format")
            return
        }
        
        if let pollIndex = self.newPollData.firstIndex(where: { $0.poll_uuid == pollUuid }) {
            var updatedOptions = [PollQuestionsModel]()
            for optionDict in optionsArray {
                let option = PollQuestionsModel(optionUuid: optionDict.optionUuid ?? "", optionSeq: optionDict.optionSeq ?? "", optionName: optionDict.optionName ?? "", voteCount: optionDict.voteCount ?? "", percentage: optionDict.percentage ?? "", total: totalCountString)
                updatedOptions.append(option)
            }
            self.newPollData[pollIndex].isResultUpdated = true
            self.newPollData[pollIndex].options = updatedOptions
        }
    }
}
