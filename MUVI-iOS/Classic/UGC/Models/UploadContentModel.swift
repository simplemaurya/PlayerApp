//
//  UploadContentModel.swift
//  MUVI-iOS
//
//  Created by Santanu on 17/10/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
struct UploadContentListData: Codable {
    var code: Int?
    var status: Int?
    var item_count: String?
    var movieList: [ContentY]?
}
struct ContentY: Codable {
    var content_category_id: String?
    var banner_url: String?
    var movie_stream_uniq_id: String?
    var movie_id: String?
    var movie_stream_id : String?
    var muvi_uniq_id: String?
    var permalink: String?
    var ppv_plan_id: String?
    var name: String?
    var full_movie:String?
    var story:String?
    //var genre:[String]?
    var release_date:String?
    var content_types_id:String?
    var is_converted:String?
    var poster_url:String?
    var is_ppv:Int?
    var video_duration: String?
    //var is_episode:String?
    var embeddedUrl:String?
    var description: String?
    var content_publish_status: Int?
    var lang_code: String?
    var language: String?
}
