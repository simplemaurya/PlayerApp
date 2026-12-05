//
//  LanguageListModel.swift
//  MUVI-iOS
//
//  Created by Muvi 2017 on 27/03/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation

struct LanguageListData: Decodable {
    var code: Int?
    var default_lang: String?
    var lang_list: [LangListModel]?
}

struct LangListModel: Decodable {
    var code: String?
    var language: String?
}

struct MenuListData: Decodable {
    var menu_items: [MenuListModel]?
    var code: Int?
}
struct MenuListModel: Decodable {
    var permalink: String?
    var title: String?
    var child: [MenuListChild]?
    var link_type: String?
}
struct MenuListChild: Decodable {
    var link_type: String?
    var title: String?
    var permalink: String?
    
}
