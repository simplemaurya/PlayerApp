//
//  BulkDownloadCount+CoreDataClass.swift
//  
//
//  Created by Anshuman Das on 27/04/25.
//
//

import Foundation
import CoreData

@objc(BulkDownloadCount)
public class BulkDownloadCount: NSManagedObject {
    // Use the context from the AppDelegate
    class var context: NSManagedObjectContext {
        return (UIApplication.shared.delegate as! AppDelegate).bulkPersistentContainer.viewContext
    }
    
    // Insert or Update a BulkDownload object
    func insertOrUpdate(parentUUID: String, totalchild: Double, context: NSManagedObjectContext) {
        let fetchRequest: NSFetchRequest<BulkDownloadCount> = BulkDownloadCount.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "parentuuid == %@", parentUUID)
        
        do {
            if let existingEntity = try context.fetch(fetchRequest).first {
                // Entity exists, update the status
                existingEntity.totalchild = totalchild
            } else {
                // Entity does not exist, insert a new one
                let newEntity = BulkDownload(context: context)
                newEntity.totalchild = totalchild
                newEntity.parentuuid = parentUUID
            }
            // Save changes to context
            try context.save()
        } catch {
            print("Failed to insert or update: \(error)")
        }
    }
}
