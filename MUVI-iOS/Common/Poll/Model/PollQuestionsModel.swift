//
//  PollQuestionsModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 12/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

public class PollQuestionsModel {
    public var optionUuid: String? = nil
    public var optionSeq: String? = nil
    public var optionName: String? = nil
    public var voteCount: String? = nil
    public var percentage: String? = nil
    public var total: String? = nil
    
    public init(){}
    
    //Custom initializer
    public init(optionUuid: String? = nil, optionSeq: String? = nil, optionName: String? = nil, voteCount: String? = nil, percentage: String? = nil, total: String? = nil) {
        self.optionUuid = optionUuid
        self.optionSeq = optionSeq
        self.optionName = optionName
        self.voteCount = voteCount
        self.percentage = percentage
        self.total = total
    }
}
