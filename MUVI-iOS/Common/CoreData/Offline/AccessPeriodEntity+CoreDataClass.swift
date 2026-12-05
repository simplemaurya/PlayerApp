//
//  AccessPeriodEntity+CoreDataClass.swift
//  
//
//  Created by Apple on 21/04/20.
//
//

import Foundation
import CoreData

@objc(AccessPeriodEntity)
public class AccessPeriodEntity: NSManagedObject {
    
    class var context : NSManagedObjectContext{
        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }
    
    public class func saveData(with data: AccessPeriodEntityModel){
        
        let contentdData = NSEntityDescription.insertNewObject(forEntityName: EntityNames.AccessPeriodEntity.value, into: context) as! AccessPeriodEntity
        contentdData.movieStreamUniqueId    = data.movieStreamUniqueId
        contentdData.createdDate            = data.createdDate
        contentdData.accessExpiryTime       = data.accessExpiryTime
        contentdData.userId                 = data.userId
        context.saveContext()
        
    }
    
    public class func fetchData() -> [AccessPeriodEntityModel]{
        var contentDetailsData = [AccessPeriodEntityModel]()
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.AccessPeriodEntity.value)
        do{
            let contentData = try context.fetch(fetchRequest) as! [AccessPeriodEntity]
            let _ = contentData.map {
                
                let contentData = AccessPeriodEntityModel(movieStreamUniqueId: $0.movieStreamUniqueId ?? "", createdDate: $0.createdDate ?? 0, accessExpiryTime: $0.accessExpiryTime ?? 0, userId: $0.userId ?? "")
                if $0.userId == UserDefaults.standard.string(forKey: "id") {
                    contentDetailsData.append(contentData)
                }
            }
  
        }catch{
            print("Error in Data fetching")
        }
        return contentDetailsData
    }
    
    public class func fetchData(with movieStreamUniqId: String) -> AccessPeriodEntityModel?{
        
        let contentData = fetchData()
        if contentData.count > 0{
            let content = contentData.first(where: {$0.movieStreamUniqueId == movieStreamUniqId})
            return content
        }else{
            return nil
        }
        
    }
    
    public class func updateData(with data: AccessPeriodEntityModel){
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.AccessPeriodEntity.value)
        do{
            if let result = try context.fetch(fetchRequest) as? [AccessPeriodEntity] {
                for object in result {
                    if object.movieStreamUniqueId == data.movieStreamUniqueId {
                        object.accessExpiryTime   = data.accessExpiryTime
                        object.createdDate        = data.createdDate
                        object.userId             = data.userId
                    }
                }
            }
            
            context.saveContext()
        }
        catch{
            print("Error in Data fetching")
        }
        
    }
    
    public class func deleteData(with data: AccessPeriodEntityModel) {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.AccessPeriodEntity.value)
        do{
            if let result = try context.fetch(fetchRequest) as? [AccessPeriodEntity] {
                for object in result {
                    if object.movieStreamUniqueId == data.movieStreamUniqueId {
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
    
//    public class func deleteData(with movieStreamUniqId: String) {
//        
//        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.AccessPeriodEntity.value)
//        do{
//            if let result = try context.fetch(fetchRequest) as? [AccessPeriodEntity] {
//                for object in result {
//                    if object.movieStreamUniqueId == movieStreamUniqId {
//                        context.delete(object)
//                    }
//                }
//            }
//            
//            context.saveContext()
//        }
//        catch{
//            print("Error in Data fetching")
//        }
//        
//    }
    
    public class func deleteData(with movieStreamUniqId: String, parentUuid: String, context: NSManagedObjectContext? = nil) {
        let ctx = context ?? self.context
       
        ctx.perform {
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.AccessPeriodEntity.value)
            do{
                if let result = try ctx.fetch(fetchRequest) as? [AccessPeriodEntity] {
                    for object in result {
                        if object.movieStreamUniqueId == movieStreamUniqId && object.parentUuid == parentUuid {
                            ctx.delete(object)
                        }
                    }
                }
                
                try ctx.save()
            }
            catch{
                print("Error in Data fetching")
            }
        }
    }

}

public struct AccessPeriodEntityModel{
    var movieStreamUniqueId: String?
    var createdDate: Double
    var accessExpiryTime: Double
    var userId: String
    
    init(){
        self.movieStreamUniqueId = ""
        self.createdDate         = 0
        self.accessExpiryTime    = 0
        self.userId              = ""
    }
    init(movieStreamUniqueId: String, createdDate: Double,
         accessExpiryTime: Double, userId: String){
        
        self.movieStreamUniqueId = movieStreamUniqueId
        self.createdDate         = createdDate
        self.accessExpiryTime    = accessExpiryTime
        self.userId              = userId
    }
    
}

