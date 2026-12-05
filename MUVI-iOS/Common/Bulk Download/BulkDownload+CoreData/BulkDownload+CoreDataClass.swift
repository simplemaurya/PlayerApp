//
//  BulkDownload+CoreDataClass.swift
//  
//
//  Created by Anshuman Das on 27/04/25.
//
//

import Foundation
import CoreData
import UIKit


@objc(BulkDownload) class BulkDownload: NSManagedObject {
    
    
    // Use the context from the AppDelegate
    class var context: NSManagedObjectContext {
        return (UIApplication.shared.delegate as! AppDelegate).bulkPersistentContainer.viewContext
    }
    
    // Insert or Update a BulkDownload object
    func insertOrUpdate(status: String, parentUUID: String, contentUUID: String, context: NSManagedObjectContext) {
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        
        let fetchRequest: NSFetchRequest<BulkDownload> = BulkDownload.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "contentuuid == %@ AND parentuuid == %@ AND userid == %@", contentUUID, parentUUID, currentUserId)
        
        do {
            if let existingEntity = try context.fetch(fetchRequest).first {
                // Entity exists, update the status
                existingEntity.state = status
            } else {
                // Entity does not exist, insert a new one
                let newEntity = BulkDownload(context: context)
                newEntity.state = status
                newEntity.parentuuid = parentUUID
                newEntity.contentuuid = contentUUID
                newEntity.userid = currentUserId
            }
            // Save changes to context
            try context.save()
        } catch {
            print("Failed to insert or update: \(error)")
        }
    }
    
    // Insert or update in background thread
    func insertUpdateModels(status: String, parentUUID: String, contentUUID: String, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).bulkPersistentContainer
        
        persistentContainer.performBackgroundTask { context in
            self.insertOrUpdate(status: status, parentUUID: parentUUID, contentUUID: contentUUID, context: context)
            DispatchQueue.main.async {
                completion?()
            }
        }
    }
    
    // Get the download status for a parent content
    func getParentDownloadStatus(parentUUID: String) -> Int {
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
       
        let fetchRequest: NSFetchRequest<BulkDownload> = BulkDownload.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "parentuuid == %@ AND userid == %@", parentUUID, currentUserId)
        
        do {
            let result = try BulkDownload.context.fetch(fetchRequest)
            let totalchild = result.count
               
            if totalchild > 0 {
                let downloadState = result.map { Int($0.state ?? "0") ?? 0 }
                if downloadState.count > 0 && downloadState.allSatisfy({ $0 == 2 }) {
                    return 2
                } else {
                    return 1
                }
            }
            else {
                return 1
            }
            
        } catch {
            print("❌ Fetch error: \(error)")
            return 1
        }
    }
    
    // Get not downloaded contents
    func getNotDownloadContents(parentUUID: String, contentUUID: String) -> Bool {
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        
        let fetchRequest: NSFetchRequest<BulkDownload> = BulkDownload.fetchRequest()
        print("getNotDownloadContents \(contentUUID), \(parentUUID), \(currentUserId)")
        fetchRequest.predicate = NSPredicate(format: "contentuuid == %@ AND parentuuid == %@ AND userid == %@", contentUUID, parentUUID, currentUserId)
        
        do {
            let result = try BulkDownload.context.fetch(fetchRequest)
          print("getNotDownloadContents 11 \(result.count)")
            if let data = result.first {
              print("getNotDownloadContents 22 \(data.contentuuid) \(data.state)")
              if data.state != "2" && data.state != "1"{
                  return true
                }
                else {
                    return false
                }
            }
            else {
                return true
            }
        } catch {
            print("❌ Fetch error: \(error)")
            return false
        }
    }
    
    // Check download status for a parent content in background thread
    func getNotDownloadContentsModels(parentUUID: String, contentUUID: String, completion: @escaping (Bool) -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).bulkPersistentContainer
        
        persistentContainer.performBackgroundTask { context in
            let result = self.getNotDownloadContents(parentUUID: parentUUID, contentUUID: contentUUID)
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
    
    // Check download status for a parent content in background thread
    func downloadStatusModels(parentUUID: String, completion: @escaping (Int) -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).bulkPersistentContainer
        
        persistentContainer.performBackgroundTask { context in
            let result = self.getParentDownloadStatus(parentUUID: parentUUID)
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
    
    func insertOrUpdateChildCount(parentUUID: String, totalChild: Double, context: NSManagedObjectContext) {
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        
        let fetchRequest: NSFetchRequest<BulkDownloadCount> = BulkDownloadCount.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "parentuuid == %@ AND userid == %@", parentUUID, currentUserId)
        
        do {
            if let existingEntity = try context.fetch(fetchRequest).first {
                // Entity exists, update the status
                existingEntity.totalchild = totalChild
            } else {
                // Entity does not exist, insert a new one
                let newEntity = BulkDownloadCount(context: context)
                newEntity.totalchild = totalChild
                newEntity.parentuuid = parentUUID
            }
            // Save changes to context
            try context.save()
        } catch {
            print("Failed to insert or update: \(error)")
        }
    }
    
    // Check download status for a parent content in background thread
    func insertOrUpdateChildModels(parentUUID: String, totalChild: Double, completion: @escaping () -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).bulkPersistentContainer
        
        persistentContainer.performBackgroundTask { context in
            self.insertOrUpdateChildCount(parentUUID: parentUUID, totalChild: totalChild, context: context)
            DispatchQueue.main.async {
                completion()
            }
        }
    }
    
    func isBulkDownloadStarted(for parentUUID: String, isPlaylist: Bool = false, totalchild: Int = 0, context: NSManagedObjectContext) -> Bool {
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        
        let countFetchRequest: NSFetchRequest<BulkDownloadCount> = BulkDownloadCount.fetchRequest()
        countFetchRequest.predicate = NSPredicate(format: "parentuuid == %@ AND userid == %@", parentUUID, currentUserId)
        
        do {
            let results = try context.fetch(countFetchRequest)
            print("Fetched count: \(results.count)")
            
            if let bulkDownloadCount = try context.fetch(countFetchRequest).first {
                let expectedChildCount:Int = Int(bulkDownloadCount.totalchild)
                
                let downloadFetchRequest: NSFetchRequest<BulkDownload> = BulkDownload.fetchRequest()
                downloadFetchRequest.predicate = NSPredicate(format: "parentuuid == %@ AND userid == %@", parentUUID, currentUserId)
                let totalChild = try context.fetch(downloadFetchRequest).count
                
                //New content added
                if isPlaylist && totalchild > totalChild {
                    return false
                }
                
                if totalChild == expectedChildCount {
                    return true
                }
                else {
                    return false
                }
                
            } else {
                return false
            }
        } catch {
            return false
        }
    }
   
    func isBulkDownloadStartedModels(parentUUID: String, isPlaylist: Bool = false, totalchild: Int = 0, completion: @escaping (Bool) -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).bulkPersistentContainer
        
        persistentContainer.performBackgroundTask { context in
            let result = self.isBulkDownloadStarted(for: parentUUID, isPlaylist: isPlaylist, totalchild: totalchild, context: context)
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
    
    func deleteBulkDownload(parentuuid: String, contentuuid: String, context: NSManagedObjectContext? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).bulkPersistentContainer
       
        persistentContainer.performBackgroundTask { context in
            let fetchRequest: NSFetchRequest<BulkDownload> = BulkDownload.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "contentuuid == %@ AND parentuuid == %@", contentuuid, parentuuid)
            
            do {
                let results = try context.fetch(fetchRequest)
                for object in results {
                    context.delete(object)
                }
                try context.save()
            } catch {
                print("Failed to delete BulkDownload: \(error)")
            }
        }
    }
    
    

}
