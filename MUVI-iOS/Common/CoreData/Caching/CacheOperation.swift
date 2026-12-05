//
//  CacheOperation.swift
//  MUVI-iOS
//
//  Created by Muvi on 15/10/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit
import CoreData

class CacheOperation: NSObject {
    
    // MARK: - Properties
    public static let standard = CacheOperation()
     
    // Initialization
    private override init() {

    }
    
    lazy var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
        */
        let container = NSPersistentContainer(name: "CachingModel")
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

    func saveContext () {
        let context = persistentContainer.viewContext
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
    
    
    ////////////
    
    public enum cacheAPIName: String {
        case FeatureContentsList, ContentDetails, ContentList, categoryWiseContentList, castDetails, relatedContent, childList, levelConfig, vdResponce, getPartners, getConfig, channelList, ShortsFeatureContentsList
        var value : String {
            switch self {
            case .FeatureContentsList: return "FeatureContentsList"
            case .ShortsFeatureContentsList: return "ShortsFeatureContentsList"
            case .ContentDetails: return "ContentDetails"
            case .ContentList: return "ContentList"
            case .categoryWiseContentList: return "categoryWiseContentList"
            case .castDetails: return "castDetails"
            case .relatedContent: return "relatedContent"
            case .childList: return "childList"
            case .levelConfig: return "levelConfig"
            case .vdResponce: return "vdResponce"
            case .getPartners: return "getPartners"
            case .getConfig: return "getConfig"
            case .channelList: return "channelList"
            }
        }
    }

}
