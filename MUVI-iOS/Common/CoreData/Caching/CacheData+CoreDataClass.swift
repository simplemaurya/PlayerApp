//
//  CacheData+CoreDataClass.swift
//  Vishwam.tv
//
//  Created by Muvi on 15/10/20.
//  Copyright © 2020 Muvi. All rights reserved.
//
//

import Foundation
import CoreData

@objc(CacheData)
public class CacheData: NSManagedObject {
    
    class var context : NSManagedObjectContext{
        return CacheOperation.standard.persistentContainer.viewContext
    }
    
    public class func saveCacheData(with name: String, cacheJson: NSDictionary){
        do {
            
            let data1 =  try JSONSerialization.data(withJSONObject: cacheJson, options: JSONSerialization.WritingOptions.prettyPrinted) // first of all convert json to the data
            let cacheInfoString = String(data: data1, encoding: String.Encoding.utf8) // the data will be converted to
            
            if hasCacheData(with: name) {
                // update
                updateData(with: name, cacheInfoString: cacheInfoString!)
            } else {
                
                let cacheEntity = NSEntityDescription.insertNewObject(forEntityName: "CacheData", into: context) as! CacheData
                cacheEntity.apiName = name
                cacheEntity.cacheInfo = cacheInfoString
            }
        } catch let myJSONError {
            print(myJSONError)
        }
        
        context.saveContext()
    }
    
    public class func hasCacheData(with name: String) -> Bool {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CacheData")
        fetchRequest.predicate = NSPredicate(format: "apiName == %@", name)

        do{
            let cacheData = try context.fetch(fetchRequest) as! [CacheData]
            
            if cacheData.count > 0 {
                return true
            }
        }catch{
            print("Error in Data fetching")
        }
        
        return false
    }
    
    public class func getCacheData(with name: String) -> Data! {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CacheData")
        fetchRequest.predicate = NSPredicate(format: "apiName == %@", name)
        do{
            let cacheData = try context.fetch(fetchRequest) as! [CacheData]
            
            if cacheData.count > 0 {
                let string = cacheData[0].cacheInfo ?? ""
                let dataObj = string.data(using: .utf8)

                guard let data = dataObj else { return nil }
                return data
            }
            
        }catch{
            print("Error in Data fetching")
        }
        return nil
    }
        
    
    fileprivate class func updateData(with name: String, cacheInfoString: String){
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CacheData")
        do{
            if let result = try context.fetch(fetchRequest) as? [CacheData] {
                for object in result {
                    if object.apiName == name {
                        object.cacheInfo = cacheInfoString
                    }
                }
            }
            context.saveContext()
        }
        catch{
            print("Error in Data fetching")
        }
    }
    
//    public class func deleteData(with data: CurrentDownloadEntityModel, isDownloadCompleted: Bool = false) {
//
//        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.CurrentDownloadEntity.value)
//        do{
//            if let result = try context.fetch(fetchRequest) as? [CurrentDownloadEntity] {
//                for object in result {
//                    if object.movieStreamUniqueId == data.contentDetails?.movieStreamUniqueId {
//                        context.delete(object)
//                        if !isDownloadCompleted{
//                            if let contentData = data.contentDetails{
//                                ContentDetailsEntity.deleteData(with: contentData.movieStreamUniqueId ?? "")
//                            }
//                        }
//
//                    }
//                }
//            }
//
//            context.saveContext()
//        }
//        catch{
//            print("Error in Data fetching")
//        }
//    }
    
    public class func deleteAll() {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "CacheData")
        let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        do {
            try context.execute(batchDeleteRequest)
            
        } catch {
            print("Detele all data in \("Current cache Details") error :", error)
        }
        
        context.saveContext()
    }
    
    public class func deleteData(apiName: String) {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "CacheData")

        do{
            if let result = try context.fetch(fetchRequest) as? [CacheData] {
                for object in result {
                    if object.apiName == apiName {
                        context.delete(object)
                    }
                }
            }
            context.saveContext()
        }
        catch{
            print("Error in Data fetching")
        }
    }
    
}
