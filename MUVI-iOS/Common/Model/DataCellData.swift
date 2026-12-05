//
//  DataCellData.swift
//  OfflineDemo
//
//  Created by Muvi Entertainment on 02/12/16.
//  Copyright © 2016 Muvi. All rights reserved.
//

import Foundation
class DataCellData
{
    var fileName:String!
    var filePath:String!
    // var fileImage:String!
    // var fileDuration:String!
    init(fileName:String, filePath:String)
    {
        self.filePath = filePath
        self.fileName = fileName
        // self.fileImage = fileImage
        // self.fileDuration = fileDuration
    }
}
