//
//  PollInfoModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 29/10/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
class PollInfoModel {
    
    var poll_type: String = ""
    var poll_id: String = ""
    var question: String = ""
    var answers: [AnswerModel] = [AnswerModel]()
    var selectedAnswer: SelectedOptionModel = SelectedOptionModel()
    var titTle: String = ""
    var imageUrl: String = ""
    var Link: String = ""
   
    init(poll_type: String, poll_id: String, question: String,answers: [AnswerModel],titTle:String,imageUrl: String,Link: String, selectedAnswer: SelectedOptionModel = SelectedOptionModel())
    {
        self.poll_type = poll_type
        self.poll_id = poll_id
        self.question = question
        self.answers = answers
        self.titTle = titTle
        self.imageUrl = imageUrl
        self.Link = Link
        self.selectedAnswer = selectedAnswer

    }
    init() {}
    
}

class SelectedOptionModel{
    var option_id:String = ""
    var option:String = ""
    init(option_id:String, option:String){
        self.option_id = option_id
        self.option = option
    }
    init(){}
    
}
