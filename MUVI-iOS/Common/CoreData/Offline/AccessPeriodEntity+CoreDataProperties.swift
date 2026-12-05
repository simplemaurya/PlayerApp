//
//  AccessPeriodEntity+CoreDataProperties.swift
//  
//
//  Created by Apple on 21/04/20.
//
//

import Foundation
import CoreData


extension AccessPeriodEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<AccessPeriodEntity> {
        return NSFetchRequest<AccessPeriodEntity>(entityName: "AccessPeriodEntity")
    }

    @NSManaged public var movieStreamUniqueId: String?
    @NSManaged public var createdDate: Double
    @NSManaged public var accessExpiryTime: Double
    @NSManaged public var userId: String?
    @NSManaged public var parentUuid: String?
}
