//
//  url.swift
//  iOn Sport
//
//  Created by Muvi on 22/07/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
class Subtitle
{
    var url: String
    var code: String
    var language_subtitle_id: String
    var language: String
    
    init(subtitles: SubtitleDetails){
        self.url = subtitles.subtitleUrl ?? ""
        self.code = subtitles.languageCode ?? ""
        self.language_subtitle_id = subtitles.subtitleName ?? ""
        self.language = subtitles.languageType ?? ""
    }
    init(url: String = "", code: String = "", language_subtitle_id: String = "", language: String = ""){
        self.url = url
        self.code = code
        self.language_subtitle_id = language_subtitle_id
        self.language = language
    }

}
