//
//  GetPollsInfoModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 12/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

public class GetPollsInfoModel {
    public var poll_uuid: String? = nil
    public var questionName: String? = nil
    public var options: [PollQuestionsModel]? = nil
    public var isResultUpdated: Bool = false
    public var isAlreadySubmitted: Bool = false
    
    public init(){}
    
    //Custom initializer
    public init(poll_uuid: String? = nil, questionName: String? = nil, options: [PollQuestionsModel]? = nil) {
        self.poll_uuid = poll_uuid
        self.questionName = questionName
        self.options = options
    }
}
