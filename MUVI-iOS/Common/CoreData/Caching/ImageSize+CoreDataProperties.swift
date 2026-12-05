//
//  ImageSize+CoreDataProperties.swift
//  Vishwam.tv
//
//  Created by Muvi on 20/10/20.
//  Copyright © 2020 Muvi. All rights reserved.
//
//

import Foundation
import CoreData


extension ImageSize {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ImageSize> {
        return NSFetchRequest<ImageSize>(entityName: "ImageSize")
    }

    @NSManaged public var apiName: String?
    @NSManaged public var imageWidth: Float
    @NSManaged public var imageHeight: Float

}
