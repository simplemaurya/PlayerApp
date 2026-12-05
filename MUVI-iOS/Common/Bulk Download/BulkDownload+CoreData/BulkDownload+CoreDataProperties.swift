//
//  BulkDownload+CoreDataProperties.swift
//  
//
//  Created by Anshuman Das on 27/04/25.
//
//

import Foundation
import CoreData


extension BulkDownload {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<BulkDownload> {
        return NSFetchRequest<BulkDownload>(entityName: "BulkDownload")
    }

    @NSManaged public var parentuuid: String?
    @NSManaged public var contentuuid: String?
    @NSManaged public var state: String?
    @NSManaged public var totalchild: Double
    @NSManaged public var userid: String?
}
