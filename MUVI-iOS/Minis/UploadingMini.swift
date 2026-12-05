//
//  UploadingMini.swift
//  Sapphire
//
//  Created by Anshuman Das on 27/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import CoreData
import Alamofire

class UploadingMini {
        
    private init() {}
    
    // MARK: - Properties

    static var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    // MARK: - Core Data stack
    
    static var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
        */
        let container = NSPersistentContainer(name: "MiniVideo")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                 
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    static func saveContext () {
        let context = self.persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    public class func isMiniExist(with movieUniqueId: String) -> Bool {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "UploadingVideo")

        do {
            let uploadingMinis = try context.fetch(fetchRequest) as! [UploadingVideo]
            let foundUploadingMinis = uploadingMinis.filter { $0.contentUniqueId == movieUniqueId }
            
            if foundUploadingMinis.count > 0 {
                return true
            }
            
        } catch {
            print("Error in Data fetching")
        }
        
        return false
    }
    
    public class func addMinisVideo(with fileUrl: URL, metadata: miniMetaDataStruct){
        
        if isMiniExist(with: metadata.content_uuid) {
            updateMinisVideo(with: metadata.content_uuid, fileUrl: fileUrl, contentName: metadata.content_name)
        }
        else {
            let uploadingVideo = NSEntityDescription.insertNewObject(forEntityName: "UploadingVideo", into: context) as! UploadingVideo
            uploadingVideo.contentCategoryUuid = metadata.content_category_uuid
            uploadingVideo.contentDescription = metadata.content_desc
            uploadingVideo.contentName = metadata.content_name
            uploadingVideo.contentTemplateUuid = metadata.content_template_uuid
            uploadingVideo.contentUniqueId = metadata.content_uuid
            uploadingVideo.fileUrl = fileUrl
        }
        
        saveContext()
    }
    
    private class func updateMinisVideo(with movieUniqueId: String, fileUrl: URL, contentName: String){
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "UploadingVideo")
        do {
            if let uploadingVideos = try context.fetch(fetchRequest) as? [UploadingVideo] {
                for uploadingVideo in uploadingVideos {
                    if uploadingVideo.contentUniqueId == movieUniqueId {
                        uploadingVideo.contentName = contentName
                        uploadingVideo.fileUrl = fileUrl
                    }
                }
            }
            saveContext()
        }
        catch{
            print("Error in Data fetching")
        }
    }
    
    public class func getFirstMinisVideo() -> UploadingVideo? {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "UploadingVideo")

        do{
            let result = try context.fetch(fetchRequest) as! [UploadingVideo]
            return result.first
            
        } catch {
            print("Error in Data fetching")
        }
        return nil
    }
    
    public class func getAllMinisUploadingVideos() -> [UploadingVideo]? {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "UploadingVideo")

        do{
            let uploadingVideos = try context.fetch(fetchRequest) as! [UploadingVideo]
            return uploadingVideos
            
        } catch {
            print("Error in Data fetching")
        }
        return nil
    }
    
    public class func deleteUploadedMinisVideo(with movieUniqueId: String) {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "UploadingVideo")
        do {
            if let result = try context.fetch(fetchRequest) as? [UploadingVideo] {
                for object in result {
                    if object.contentUniqueId == movieUniqueId {
                        context.delete(object)
                    }
                }
            }
            saveContext()
            
        } catch {
            print("Error in Data fetching")
        }

    }
    

}
