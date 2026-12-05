//
//  HackerNewsStory.swift
//  InfiniteScrollViewDemoSwift
//
//  Created by pronebird on 4/15/18.
//  Copyright © 2018 pronebird. All rights reserved.
//

import Foundation

struct HomePageData: Codable {
    
    var banner_section_list:  [BannerSection]?
    var title: String?
    var section_id: String?
    var section_type: String?
    var contentDataCount: Int?
    var contentData: [ContentData]?
    var contentImageWidth: CGFloat?
    var contentImageHeight: CGFloat?
    
    init(contentData: [ContentData], banner_section_list: [BannerSection], title: String, section_id: String, section_type: String, contentDataCount: Int, contentImageHeight: CGFloat, contentImageWidth: CGFloat) {
        
        self.contentData = contentData
        self.banner_section_list = banner_section_list
        self.title = title
        self.section_id = section_id
        self.section_type = section_type
        self.contentDataCount = contentDataCount
        self.contentImageWidth = contentImageWidth
        self.contentImageHeight = contentImageHeight
    }
}
