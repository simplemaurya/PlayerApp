//
//  VideoDetailsEntity+CoreDataProperties.swift
//  
//
//  Created by Apple on 27/03/20.
//
//

import Foundation
import CoreData


extension VideoDetailsEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<VideoDetailsEntity> {
        return NSFetchRequest<VideoDetailsEntity>(entityName: "VideoDetailsEntity")
    }
    @NSManaged public var bandwidth: String?
    @NSManaged public var movieStreamUniqueId: String?
    @NSManaged public var videoURL: String?
    @NSManaged public var duration: String?
    @NSManaged public var playedLength: String?
    @NSManaged public var fileSize: String?
    @NSManaged public var videoType: String?
    @NSManaged public var licenseToken: String?
    @NSManaged public var userId: String?
    @NSManaged public var parentUuid: String?
}
