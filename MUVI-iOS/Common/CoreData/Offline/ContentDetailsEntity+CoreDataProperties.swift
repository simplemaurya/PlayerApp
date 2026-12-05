//
//  ContentDetailsEntity+CoreDataProperties.swift
//  
//
//  Created by Apple on 06/02/20.
//
//

import Foundation
import CoreData


extension ContentDetailsEntity {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ContentDetailsEntity> {
        return NSFetchRequest<ContentDetailsEntity>(entityName: "ContentDetailsEntity")
    }
    @NSManaged public var downloadStatus: String?
    @NSManaged public var contentName: String?
    @NSManaged public var parentName: String?
    @NSManaged public var movieUniqueId: String?
    @NSManaged public var movieStreamUniqueId: String?
    @NSManaged public var childName: String?
    @NSManaged public var seasonNumber: String?
    @NSManaged public var seasonName: String?
    @NSManaged public var seasonPoster: String?
    @NSManaged public var episodeNumber: String?
    @NSManaged public var isParent: String?
    @NSManaged public var parentPoster: String?
    @NSManaged public var parentBanner: String?
    @NSManaged public var childPoster: String?
    @NSManaged public var chromeCastPoster: String?
    @NSManaged public var parentStory: String?
    @NSManaged public var childStory: String?
    @NSManaged public var contentTypesId: String?
    @NSManaged public var permalink: String?
    @NSManaged public var contentLevel: String?
    @NSManaged public var contentParentUuid: String?
    @NSManaged public var userId: String?
    @NSManaged public var contentRootParentUuid: String?
    @NSManaged public var castDetails: String?
    @NSManaged public var structureUuid: String?
    @NSManaged public var maturityRating: String?
    @NSManaged public var bulkDownload: String?
    @NSManaged public var creationDate: Date?
    @NSManaged public var expiryDate: Date?
    @NSManaged public var addToQueue: Bool
    @NSManaged public var isAdminPlaylist: Bool
    @NSManaged public var isUserPlaylist: Bool
    @NSManaged public var duration: String?
    @NSManaged public var contentCreatedBy: String?
    @NSManaged public var uploadedUserType: String?
}
