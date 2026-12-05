//
//  CacheData+CoreDataProperties.swift
//  Vishwam.tv
//
//  Created by Muvi on 15/10/20.
//  Copyright © 2020 Muvi. All rights reserved.
//
//

import Foundation
import CoreData


extension CacheData {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CacheData> {
        return NSFetchRequest<CacheData>(entityName: "CacheData")
    }

    @NSManaged public var apiName: String?
    @NSManaged public var cacheInfo: String?

}
