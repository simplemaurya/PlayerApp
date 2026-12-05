//
//  Audio.swift
//  Sapphire
//
//  Created by Anshuman Das on 09/09/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

class Audio {
    static let shared: Audio = Audio()
    init() {}
    
    var isChildAudio: Bool?
    var nextShuffleSet = [Int]()
    var shuffleLoop = [Int]()
    var repeatone: Bool?
    var currentplayer: String = ""
    var miniPlayerIsLoading: Bool?
    var itemSelected : Bool?
    var url: String = ""
}
