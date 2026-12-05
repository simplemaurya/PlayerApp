//
//  GetAppHomeFeaureModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 24/05/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation

struct HomePageMainData: Codable {
    
    let code: Int?
    let status:  String?
    let banner_section_list:  [BannerSection]?
    let banner_text: String?
    let is_featured: Int?
    let section_count: Int?
    let section_name: [SectionName]?
}

struct BannerSection: Codable {
    let image_path: String?
    let banner_url: String?
    let banner_permalink: String?
    let banner_type: String?
    let other_sub_type: String?
    let web_link: String?
    let banner_text: String?
    let button_text: String?
    let button_type: Int?
    let content_types_id: String?
    let title: String?
}

struct SectionName: Codable {
    
//    let studio_id: String?
//    let language_id: String?
    let title: String?
    let section_id: String?
    let section_type: String?
   // let total: String?
    let data: [ContentData]?
    
}
struct ContentData: Codable {
   
    var permalink: String?
    var name: String?
    var content_types_id:String?
    var poster_url:String?
    var is_episode:String?
    var movie_stream_uniq_id:String?
    var muvi_uniq_id:String?
    var is_converted:String?
    var is_media_published:Int?
    //var isFreeContent:String?
    var season_no:String?
    var is_play_list:String?
    var list_id:String?
    var play_list_type:String?
    var season_permalink:String?
}






