//
//  SubtitleDetailsEntity+CoreDataProperties.swift
//  
//
//  Created by Apple on 06/02/20.
//
//

import Foundation
import CoreData


extension SubtitleDetailsEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<SubtitleDetailsEntity> {
        return NSFetchRequest<SubtitleDetailsEntity>(entityName: "SubtitleDetailsEntity")
    }
    
    @NSManaged public var languageType: String?
    @NSManaged public var movieStreamUniqueId: String?
    @NSManaged public var subtitleName: String?
    @NSManaged public var subtitleLangCode: String?
    @NSManaged public var subtitleURL: String?
    @NSManaged public var parentUuid: String?
}
