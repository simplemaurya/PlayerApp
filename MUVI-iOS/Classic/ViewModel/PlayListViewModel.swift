//
//  PlayListViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 20/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation

struct PlayListViewModel {
    
  var list_name:String = ""
  var list_id:String = ""
  var playlist_poster:String = ""
  var total_content:String = ""
  var genre:String = ""

  init(playListModel: playlistModel) {
    self.list_name = playListModel.list_name
    self.list_id = playListModel.list_id
    self.playlist_poster = playListModel.playlist_poster
    self.total_content = playListModel.total_content
    if playListModel.total_content == "1" || playListModel.total_content == "0"
    {
        self.genre = playListModel.total_content + " " + UserDefaults.standard.string(forKey: "track")!
    }
    else
    {
        self.genre = playListModel.total_content + " " + UserDefaults.standard.string(forKey: "track")!
    }

  }
}
