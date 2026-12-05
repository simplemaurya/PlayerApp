//
//  SubtitleDetailsEntity+CoreDataClass.swift
//  
//
//  Created by Apple on 06/02/20.
//
//

import Foundation
import CoreData

@objc(SubtitleDetailsEntity)
public class SubtitleDetailsEntity: NSManagedObject {
    
    class var context : NSManagedObjectContext{
        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }
    
    public class func saveData(with data: SubtitleDetailsEntityModel){
        
        let contentdData = NSEntityDescription.insertNewObject(forEntityName: EntityNames.SubtitleDetailsEntity.value, into: context) as! SubtitleDetailsEntity
        contentdData.movieStreamUniqueId = data.movieStreamUniqueId
        contentdData.subtitleURL = data.subtitleURL
        contentdData.subtitleLangCode = data.subtitleLangCode
        contentdData.subtitleName = data.subtitleName
        contentdData.languageType = data.languageType
        contentdData.parentUuid = data.parentUuid
        context.saveContext()
    }
    
    public class func fetchData(context: NSManagedObjectContext? = nil) -> [SubtitleDetailsEntityModel]{
        let ctx = context ?? self.context
        var contentDetailsData = [SubtitleDetailsEntityModel]()
        
        // Create the fetch request for SubtitleDetailsEntity
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: EntityNames.SubtitleDetailsEntity.value)

        do {
            // Fetch the content data, sorted by creationDate
            if let contentData = try ctx.fetch(fetchRequest) as? [SubtitleDetailsEntity] {
                contentDetailsData = contentData.map {
                    SubtitleDetailsEntityModel(
                        movieStreamUniqueId: $0.movieStreamUniqueId ?? "",
                        subtitleName: $0.subtitleName ?? "",
                        subtitleLangCode: $0.subtitleLangCode ?? "",
                        subtitleURL: $0.subtitleURL ?? "",
                        languageType: $0.languageType ?? ""
                    )
                }
            }
        } catch {
            print("Error in Data fetching: \(error)")
        }
        
        
//        let fetchRequest = NSFetchRequest<SubtitleDetailsEntity>(entityName: EntityNames.SubtitleDetailsEntity.value)
//        
//        do {
//            // Fetch the content data, sorted by creationDate
//            let contentData = try ctx.fetch(fetchRequest)
//            
//            // Map the fetched content data to ContentDetailsEntityModel
//            let _ = contentData.map {
//                let contentData = SubtitleDetailsEntityModel(movieStreamUniqueId: $0.movieStreamUniqueId ?? "", subtitleName: $0.subtitleName ?? "", subtitleLangCode: $0.subtitleLangCode ?? "", subtitleURL: $0.subtitleURL ?? "", languageType: $0.languageType ?? "")
//                contentDetailsData.append(contentData)
//            }
//            
//        } catch {
//            print("Error in Data fetching: \(error)")
//        }
        
        return contentDetailsData
    }
    
    public class func fetchData(with movieStreamUniqId: String) -> SubtitleDetailsEntityModel?{
        
        let contentData = fetchData()
        if contentData.count > 0{
            let content = contentData.first(where: {$0.movieStreamUniqueId == movieStreamUniqId})
            return content
        }else{
            return nil
        }
        
    }
    
    public class func updateData(with data: SubtitleDetailsEntityModel){
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.SubtitleDetailsEntity.value)
        do{
            if let result = try context.fetch(fetchRequest) as? [SubtitleDetailsEntity] {
                for object in result {
                    if (object.movieStreamUniqueId == data.movieStreamUniqueId) && (object.subtitleLangCode == data.subtitleLangCode) {
                        object.subtitleName = data.subtitleName
                        object.subtitleLangCode = data.subtitleLangCode
                        object.subtitleURL = data.subtitleURL
                    }
                }
            }
            
            context.saveContext()
        }
        catch{
            print("Error in Data fetching")
        }
        
    }
    
    public class func deleteData(with data: SubtitleDetailsEntityModel) {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.SubtitleDetailsEntity.value)
        do{
            if let result = try context.fetch(fetchRequest) as? [SubtitleDetailsEntity] {
                for object in result {
                  if object.movieStreamUniqueId == data.movieStreamUniqueId {
                        context.delete(object)
                        deleteFiles(data: object)
                    }
                }
            }
            
            context.saveContext()
        }
        catch{
            print("Error in Data fetching")
        }
        
    }
    
    public class func deleteData(with movieStreamUniqId: String) {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.SubtitleDetailsEntity.value)
        do{
            if let result = try context.fetch(fetchRequest) as? [SubtitleDetailsEntity] {
                for object in result {
                    if object.movieStreamUniqueId == movieStreamUniqId {
                        deleteFiles(data: object)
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
    
    fileprivate class func deleteFiles(data: SubtitleDetailsEntity){
        let subtitleDirectory = DownloadDirectory.subtitles
        
        if let subtitle = subtitleDirectory?.appendingPathComponent(data.subtitleURL ?? ""){
            subtitle.deleteFile()
        }
    }
}


public struct SubtitleDetailsEntityModel{
    var movieStreamUniqueId: String?
    var subtitleName: String?
    var subtitleLangCode: String?
    var subtitleURL: String?
    var languageType: String?
    var parentUuid: String?
    
    init(movieStreamUniqueId: String = "", subtitleName: String = "", subtitleLangCode: String = "", subtitleURL: String = "", languageType: String = "", parentUuid: String = ""){
        self.movieStreamUniqueId = movieStreamUniqueId
        self.subtitleName = subtitleName
        self.subtitleLangCode = subtitleLangCode
        self.subtitleURL = subtitleURL
        self.languageType = languageType
        self.parentUuid = parentUuid
    }
    
}

