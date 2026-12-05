//
//  MiniPlayerDetails.swift
//  Sapphire
//
//  Created by Anshuman Das on 19/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import CoreData
import Alamofire

class MiniPlayerDetails {
        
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

        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "MiniPlayerList")

        do {
            let miniPlayerList = try context.fetch(fetchRequest) as! [MiniPlayerList]
            let foundMiniPlayerList = miniPlayerList.filter { $0.contentUuid == movieUniqueId }

            if foundMiniPlayerList.count > 0 {
                return true
            }

        } catch {
            print("Error in Data fetching")
        }

        return false
    }

    public class func addMinisVideo(with miniPlayerData: MiniPlayerStruct?){
        if miniPlayerData != nil {
            if isMiniExist(with: miniPlayerData?.contentUuid ?? "") {
                updateMinisVideo(with: miniPlayerData)
            }
            else {
                let miniPlayerList = NSEntityDescription.insertNewObject(forEntityName: "MiniPlayerList", into: context) as! MiniPlayerList
                miniPlayerList.contentUuid = miniPlayerData?.contentUuid
                miniPlayerList.contentTitle = miniPlayerData?.contentName
                miniPlayerList.contentDescription = miniPlayerData?.contentDesc
                miniPlayerList.videoUrl = miniPlayerData?.contentVideoURL
                miniPlayerList.contentPoster = miniPlayerData?.contentPosterImage
            }
            
            saveContext()
        }
    }

    private class func updateMinisVideo(with miniPlayerData: MiniPlayerStruct?){

        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "MiniPlayerList")
        do {
            if let miniPlayerList = try context.fetch(fetchRequest) as? [MiniPlayerList] {
                for miniPlayerList in miniPlayerList {
                    if miniPlayerList.contentUuid == miniPlayerData?.contentUuid {
                        miniPlayerList.contentTitle = miniPlayerData?.contentName
                        miniPlayerList.contentDescription = miniPlayerData?.contentDesc
                        miniPlayerList.videoUrl = miniPlayerData?.contentVideoURL
                        miniPlayerList.contentPoster = miniPlayerData?.contentPosterImage
                    }
                }
            }
            saveContext()
        }
        catch{
            print("Error in Data fetching")
        }
    }

    public class func getAllMiniPlayerLists() -> [MiniPlayerList]? {
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "MiniPlayerList")

        do{
            let miniPlayerList = try context.fetch(fetchRequest) as! [MiniPlayerList]
            return miniPlayerList

        } catch {
            print("Error in Data fetching")
        }
        return nil
    }
    
//    public class func getFirstMinisVideo() -> MiniPlayerList? {
//        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "MiniPlayerList")
//
//        do{
//            let result = try context.fetch(fetchRequest) as! [MiniPlayerList]
//            return result.first
//
//        } catch {
//            print("Error in Data fetching")
//        }
//        return nil
//    }
    
//
//    public class func deleteUploadedMinisVideo(with movieUniqueId: String) {
//
//        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "MiniPlayerList")
//        do {
//            if let result = try context.fetch(fetchRequest) as? [MiniPlayerList] {
//                for object in result {
//                    if object.contentUuid == movieUniqueId {
//                        context.delete(object)
//                    }
//                }
//            }
//            saveContext()
//
//        } catch {
//            print("Error in Data fetching")
//        }
//
//    }

}
