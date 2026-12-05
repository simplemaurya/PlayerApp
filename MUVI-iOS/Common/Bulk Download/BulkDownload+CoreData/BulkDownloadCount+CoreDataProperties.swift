//
//  BulkDownloadCount+CoreDataProperties.swift
//  
//
//  Created by Anshuman Das on 27/04/25.
//
//

import Foundation
import CoreData


extension BulkDownloadCount {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<BulkDownloadCount> {
        return NSFetchRequest<BulkDownloadCount>(entityName: "BulkDownloadCount")
    }

    @NSManaged public var totalchild: Double
    @NSManaged public var parentuuid: String?
    @NSManaged public var userid: String?
}
