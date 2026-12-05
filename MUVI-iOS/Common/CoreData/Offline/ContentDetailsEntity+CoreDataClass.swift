//
//  ContentDetailsEntity+CoreDataClass.swift
//  
//
//  Created by Apple on 06/02/20.
//
//

import Foundation
import CoreData

@objc(ContentDetailsEntity)
public class ContentDetailsEntity: NSManagedObject {
    
    class var context : NSManagedObjectContext{
        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }
    
    public class func saveData(with data: ContentDetailsEntityModel, context: NSManagedObjectContext){
        let ctx = context
        
        if let _ = self.fetchData(with: data.movieStreamUniqueId ?? "", parentUuid: data.contentParentUuid ?? "", context: ctx) {
            self.updateData(with: data, fieldNames: [.all], context: ctx)
            return
        }
        
        let contentdData = NSEntityDescription.insertNewObject(forEntityName: EntityNames.ContentDetailsEntity.value, into: context) as! ContentDetailsEntity
        contentdData.downloadStatus = data.downloadStatus
        contentdData.contentName = data.contentName
        contentdData.parentName = data.parentName
        contentdData.movieUniqueId = data.movieUniqueId
        contentdData.movieStreamUniqueId = data.movieStreamUniqueId
        contentdData.childName = data.childName
        contentdData.seasonNumber = data.seasonNumber
        contentdData.seasonName = data.seasonName
        contentdData.seasonPoster = data.seasonPoster
        contentdData.episodeNumber = data.episodeNumber
        contentdData.isParent = data.isParent
        contentdData.parentPoster = data.parentPoster
        contentdData.parentBanner = data.parentBanner
        contentdData.childPoster = data.childPoster
        contentdData.chromeCastPoster = data.chromeCastPoster
        contentdData.parentStory = data.parentStory
        contentdData.childStory = data.childStory
        contentdData.contentTypesId = data.contentTypesId
        contentdData.permalink = data.permalink
        contentdData.contentLevel = data.contentLevel?.stringValue
        contentdData.contentParentUuid = data.contentParentUuid ?? ""
        contentdData.userId = data.userId
        contentdData.castDetails = data.castDetails
        contentdData.structureUuid = data.structureUuid
        contentdData.maturityRating = data.maturityRating
        contentdData.addToQueue = data.addToQueue ?? false
        contentdData.creationDate = Date()
        contentdData.isAdminPlaylist = data.isAdminPlaylist ?? false
        contentdData.isUserPlaylist = data.isUserPlaylist ?? false
        contentdData.contentParentUuid = data.contentParentUuid ?? ""
        contentdData.duration = data.duration
        contentdData.contentCreatedBy = data.contentCreatedBy
        contentdData.uploadedUserType = data.uploadedUserType
      
        do {
            try ctx.save()
        } catch {
            print("Error saving background context: \(error)")
        }
        
    }
    
    public class func saveAllData(with data: [ContentDetailsEntityModel], context: NSManagedObjectContext) {
        let ctx = context
        
        // Loop through each data item and save it individually
        for model in data {
            if let _ = self.fetchData(with: model.movieStreamUniqueId ?? "", parentUuid: model.contentParentUuid ?? "", context: ctx) {
                self.updateData(with: model, fieldNames: [.all], context: ctx)
            } else {
                let contentdData = NSEntityDescription.insertNewObject(forEntityName: EntityNames.ContentDetailsEntity.value, into: ctx) as! ContentDetailsEntity
                contentdData.downloadStatus = model.downloadStatus
                contentdData.parentName = model.parentName
                contentdData.movieUniqueId = model.movieUniqueId
                contentdData.movieStreamUniqueId = model.movieStreamUniqueId
                contentdData.childName = model.childName
                contentdData.seasonNumber = model.seasonNumber
                contentdData.seasonName = model.seasonName
                contentdData.seasonPoster = model.seasonPoster
                contentdData.episodeNumber = model.episodeNumber
                contentdData.isParent = model.isParent
                contentdData.parentPoster = model.parentPoster
                contentdData.parentBanner = model.parentBanner
                contentdData.childPoster = model.childPoster
                contentdData.chromeCastPoster = model.chromeCastPoster
                contentdData.parentStory = model.parentStory
                contentdData.childStory = model.childStory
                contentdData.contentTypesId = model.contentTypesId
                contentdData.permalink = model.permalink
                contentdData.contentLevel = model.contentLevel?.stringValue
                contentdData.contentParentUuid = model.contentParentUuid ?? ""
                contentdData.userId = model.userId
                contentdData.castDetails = model.castDetails
                contentdData.structureUuid = model.structureUuid
                contentdData.maturityRating = model.maturityRating
                contentdData.addToQueue = model.addToQueue ?? false
                contentdData.creationDate = Date()
                contentdData.isAdminPlaylist = model.isAdminPlaylist ?? false
                contentdData.isUserPlaylist = model.isUserPlaylist ?? false
                contentdData.duration = model.duration
                contentdData.contentCreatedBy = model.contentCreatedBy
                contentdData.uploadedUserType = model.uploadedUserType
            }
        }

        // Save context after all data items have been processed
        do {
            try ctx.save()
        } catch {
            print("Error saving background context: \(error)")
        }
    }
    
    public class func fetchData(context: NSManagedObjectContext? = nil) -> [ContentDetailsEntityModel]{
        let ctx = context ?? self.context
        var contentDetailsData = [ContentDetailsEntityModel]()
        
        // Create the fetch request for ContentDetailsEntity
        let fetchRequest = NSFetchRequest<ContentDetailsEntity>(entityName: EntityNames.ContentDetailsEntity.value)
        
        // Sort by creationDate to maintain the order of insertion
        let sortDescriptor = NSSortDescriptor(key: "creationDate", ascending: true)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        do {
            // Fetch the content data, sorted by creationDate
            let contentData = try ctx.fetch(fetchRequest)
            
            // Map the fetched content data to ContentDetailsEntityModel
            let _ = contentData.map {
                let data = ContentDetailsEntityModel(contentDetailsEntity: $0)
                
                // Filter based on userId
                if data.userId == UserDefaults.standard.string(forKey: "id") {
                    contentDetailsData.append(data)
                }
            }
            
        } catch {
            print("Error in Data fetching: \(error)")
        }
        
        return uniqueSinglePartDocuments(contentDetailsData)
    }

    // Older downloads can contain both nil-parent and empty-parent records for one document.
    // Keep completed downloads visible instead of their stale zero-progress copies.
    static func uniqueSinglePartDocuments(_ contents: [ContentDetailsEntityModel]) -> [ContentDetailsEntityModel] {
        var result = [ContentDetailsEntityModel]()
        var documentIndices = [[String]: Int]()
        for content in contents {
            guard content.contentTypesId == "6", (content.contentLevel ?? 0) <= 1,
                  content.isAdminPlaylist != true, content.isUserPlaylist != true,
                  let streamId = content.movieStreamUniqueId, !streamId.isEmpty else {
                result.append(content)
                continue
            }
            let key = [content.userId ?? "", streamId, content.contentParentUuid ?? ""]
            if let index = documentIndices[key] {
                if result[index].downloadStatus != DownloadStatus.downloaded {
                    result[index] = content
                }
            } else {
                documentIndices[key] = result.count
                result.append(content)
            }
        }
        return result
    }
    
    public class func fetchData(with movieStreamUniqId: String, parentUuid: String, context: NSManagedObjectContext? = nil) -> ContentDetailsEntityModel?{
        let contentData = fetchData(context: context)
        if contentData.count > 0{
            let content = contentData.first(where: {$0.movieStreamUniqueId == movieStreamUniqId && ($0.contentParentUuid ?? "") == parentUuid})
            return content
        }else{
            return nil
        }
    }
    
    public class func updateData(with data: ContentDetailsEntityModel, fieldNames: [FieldName], context: NSManagedObjectContext? = nil){
        let ctx = context ?? self.context
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.ContentDetailsEntity.value)
       
        do{
            if let result = try ctx.fetch(fetchRequest) as? [ContentDetailsEntity] {
                for object in result {
                    if object.movieStreamUniqueId == data.movieStreamUniqueId && object.userId == data.userId && (object.contentParentUuid ?? "") == (data.contentParentUuid ?? "") {
                        
                        let _ = fieldNames.map {
                            switch $0{
                            case .downloadStatus:
                                object.downloadStatus = data.downloadStatus
                            case .parentName:
                                object.parentName = data.parentName
                                break;
                            case .contentName:
                                object.contentName = data.contentName
                                break;
                            case .movieUniqueId:
                                object.movieUniqueId = data.movieUniqueId
                                break;
                            case .childName:
                                object.childName = data.childName
                                break;
                            case .seasonNumber:
                                object.seasonNumber = data.seasonNumber
                                break;
                            case .seasonPoster:
                                object.seasonPoster = data.seasonPoster
                                break;
                            case .episodeNumber:
                                object.episodeNumber = data.episodeNumber
                                break;
                            case .parentPoster:
                                object.parentPoster = data.parentPoster
                                break;
                            case .parentBanner:
                                object.parentBanner = data.parentBanner
                                break;
                            case .childPoster:
                                object.childPoster = data.childPoster
                                break;
                            case .parentStory:
                                object.parentStory = data.parentStory
                                break;
                            case .childStory:
                                object.childStory = data.childStory
                                break;
                            case .contentTypesId:
                                object.contentTypesId = data.contentTypesId
                                break;
                            case .permalink:
                                object.permalink = data.permalink
                            case .contentLevel:
                                object.contentLevel = data.contentLevel?.stringValue
                            case .contentParentUuid:
                                object.contentParentUuid = data.contentParentUuid ?? ""
                            case .userId:
                                object.userId = data.userId
                                break;
                            case .bulkDownload:
                                object.bulkDownload = data.bulkDownload
                            case .isAdminPlaylist:
                                object.isAdminPlaylist = data.isAdminPlaylist ?? false
                            case .isUserPlaylist:
                                object.isUserPlaylist = data.isUserPlaylist ?? false
                            case .expiryDate:
                              object.expiryDate = data.expiryDate
                            case .duration:
                              object.duration = data.duration
                            case .contentCreatedBy:
                              object.contentCreatedBy = data.contentCreatedBy
                            case .uploadedUserType:
                              object.uploadedUserType = data.uploadedUserType
                            case .all:
                                object.downloadStatus = data.downloadStatus
                                object.parentName = data.parentName
                                object.movieUniqueId = data.movieUniqueId
                                object.childName = data.childName
                                object.seasonNumber = data.seasonNumber
                                object.seasonName = data.seasonName
                                object.seasonPoster = data.seasonPoster
                                object.episodeNumber = data.episodeNumber
                                object.parentPoster = data.parentPoster
                                object.parentBanner = data.parentBanner
                                object.childPoster = data.childPoster
                                object.chromeCastPoster = data.chromeCastPoster
                                object.parentStory = data.parentStory
                                object.childStory = data.childStory
                                object.contentTypesId = data.contentTypesId
                                object.permalink = data.permalink
                                object.contentLevel = data.contentLevel?.stringValue
                                object.contentParentUuid = data.contentParentUuid ?? ""
                                object.castDetails = data.castDetails
                                object.isAdminPlaylist = object.isAdminPlaylist
                                object.isUserPlaylist = object.isUserPlaylist
                                object.duration = object.duration
                                object.contentCreatedBy = data.contentCreatedBy
                                object.uploadedUserType = data.uploadedUserType
                                //object.userId = data.userId
                                break;
                            }
                        }
                    }
                }
            }
            
            try ctx.save()
        }
        catch{
            print("Error in Data fetching")
        }
        
    }
    
    public class func deleteInvalidData() {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.ContentDetailsEntity.value)
        do{
          let userId = UserDefaults.standard.string(forKey: "id")
            if let result = try context.fetch(fetchRequest) as? [ContentDetailsEntity] {
                for object in result {
                  if (object.movieStreamUniqueId == nil && object.userId == userId) {
                        let currentData = object
                        context.delete(object)
                        deleteFiles(data: currentData)
                    }
                }
            }
            context.saveContext()
        } catch{ print("Error in Data fetching") }

        let downloadFetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.CurrentDownloadEntity.value)
        do{
          let userId = UserDefaults.standard.string(forKey: "id")
            if let result = try context.fetch(downloadFetchRequest) as? [CurrentDownloadEntity] {
                for object in result {
                  if (object.movieStreamUniqueId == nil && object.userId == userId ) {
                        let currentData = object
                        context.delete(object)
                        deleteFiles(data: currentData)
                    }
                }
            }
            context.saveContext()
        } catch{ print("Error in Data fetching") }
        
    }
    
    public class func deleteData(with movieStreamUniqId: String, parentUuid: String, context: NSManagedObjectContext? = nil) {
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        
        let ctx = context ?? self.context
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.ContentDetailsEntity.value)
        do{
          let userId = UserDefaults.standard.string(forKey: "id")
            if let result = try ctx.fetch(fetchRequest) as? [ContentDetailsEntity] {
                for object in result {
                    if (object.movieStreamUniqueId == movieStreamUniqId && object.userId == userId && (object.contentParentUuid ?? "") == parentUuid) {
                        let currentData = object
                        ctx.delete(object)
                        
                        AccessPeriodEntity.deleteData(with: movieStreamUniqId, parentUuid: parentUuid)
                        
                        let videoData = VideoDetailsEntity.fetchData(userId: currentUserId).filter { (currentVideoData) -> Bool in
                            return (currentVideoData.movieStreamUniqueId == movieStreamUniqId && currentVideoData.parentUuid == parentUuid)
                        }
                        
                        if videoData.count > 0{
                            VideoDetailsEntity.deleteData(with: videoData[0], userId: userId ?? "")
                        }
                        
                        
                        let subtitleData = SubtitleDetailsEntity.fetchData().filter { (currentSubtitle) -> Bool in
                            return (currentSubtitle.movieStreamUniqueId == movieStreamUniqId && currentSubtitle.parentUuid == parentUuid)
                        }
                        if subtitleData.count > 0{
                            SubtitleDetailsEntity.deleteData(with: subtitleData[0])
                        }
                        
                        deleteFiles(data: currentData)
                    }
                }
            }
            
            try ctx.save()
        }
        catch{
            print("Error in Data fetching")
        }
        
    }
    
    public class func deleteAll(context: NSManagedObjectContext? = nil) {
        let ctx = context ?? self.context
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: EntityNames.ContentDetailsEntity.value)
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        do {
            try ctx.execute(deleteRequest)
            try ctx.save()
        } catch {
            print("Error deleting all content data: \(error)")
        }
        
        /* OLD Code
        let dispatchQueue = DispatchQueue(label: "com.release.gianttest.deleteDownloadedContent", qos: .background)
        dispatchQueue.async {
            for contents in fetchData(){
                deleteData(with: contents.movieStreamUniqueId ?? "")
            }
        }
        */
    }
    
    fileprivate class func deleteFiles(data: ContentDetailsEntity){
        let imageDirectory = DownloadDirectory.images
        
        if let parentPoster = imageDirectory?.appendingPathComponent(data.parentPoster ?? ""){
            parentPoster.deleteFile()
        }
        
        if let parentBanner = imageDirectory?.appendingPathComponent(data.parentBanner ?? ""){
            parentBanner.deleteFile()
        }
        
        if let childPoster = imageDirectory?.appendingPathComponent(data.childPoster ?? ""){
            childPoster.deleteFile()
        }
    }
    
    fileprivate class func deleteFiles(data: CurrentDownloadEntity){
        let imageDirectory = DownloadDirectory.images
        
        if let parentPoster = imageDirectory?.appendingPathComponent(data.parentPoster ?? ""){
            parentPoster.deleteFile()
        }
        
        if let parentBanner = imageDirectory?.appendingPathComponent(data.parentBanner ?? ""){
            parentBanner.deleteFile()
        }
        
        if let childPoster = imageDirectory?.appendingPathComponent(data.childPoster ?? ""){
            childPoster.deleteFile()
        }
    }
    
}


public struct ContentDetailsEntityModel{
    var downloadStatus:String?
    var contentName: String?
    var parentName: String?
    var movieUniqueId: String?
    var movieStreamUniqueId: String?
    var childName: String?
    var seasonNumber: String?
    var seasonName: String?
    var seasonPoster: String?
    var episodeNumber: String?
    var isParent: String?
    var parentPoster: String?
    var parentBanner: String?
    var childPoster: String?
    var chromeCastPoster: String?
    var parentStory: String?
    var childStory: String?
    var contentTypesId: String?
    var permalink: String?
    var contentLevel: Int?
    var contentParentUuid: String?
    var userId: String?
    var contentRootParentUuid: String?
    var castDetails: String?
    var structureUuid: String?
    var maturityRating: String?
    var bulkDownload: String?
    var addToQueue: Bool?
    var isAdminPlaylist: Bool?
    var isUserPlaylist: Bool?
    var expiryDate: Date?
    var isContentParent: Int?
    var duration: String?
    var contentCreatedBy: String?
    var uploadedUserType: String?
    
    init(){
        self.downloadStatus = DownloadStatus.pending
        self.parentName = ""
        self.movieUniqueId = ""
        self.movieStreamUniqueId = ""
        self.childName = ""
        self.seasonNumber = ""
        self.seasonName = ""
        self.seasonPoster = ""
        self.episodeNumber = ""
        self.isParent = ""
        self.parentPoster = ""
        self.parentBanner = ""
        self.childPoster = ""
        self.chromeCastPoster = ""
        self.parentStory = ""
        self.childStory = ""
        self.contentTypesId = ""
        self.permalink = ""
        self.contentLevel = 0
        self.contentParentUuid = ""
        self.userId = ""
        self.contentRootParentUuid = ""
        self.castDetails = ""
        self.structureUuid = ""
        self.maturityRating = ""
        self.bulkDownload = ""
        self.addToQueue = false
        self.isAdminPlaylist = false
        self.isUserPlaylist = false
        self.duration = ""
        self.contentCreatedBy = ""
        self.uploadedUserType = ""
    }
  init(downloadStatus:String = DownloadStatus.pending, parentName: String, contentName:String, movieUniqueId: String, movieStreamUniqueId: String, childName: String,
         seasonNumber: String, seasonName: String, seasonPoster:String ,episodeNumber: String, isparent: String, parentPoster: String, parentBanner: String,
         childPoster: String, chromeCastPoster: String, parentStory: String, childStory: String,
       contentTypesId: String, permalink: String, contentLevel: Int, contentParentUuid: String, userId: String, contentRootParentUuid:String, castDetails: String, bulkDownload: String, addToQueue: Bool, isAdminPlaylist: Bool, isUserPlaylist: Bool, duration: String, contentCreatedBy: String, uploadedUserType: String ) {
        
        self.downloadStatus = downloadStatus
        self.parentName = parentName
        self.contentName = contentName
        self.movieUniqueId = movieUniqueId
        self.movieStreamUniqueId = movieStreamUniqueId
        self.childName = childName
        self.seasonNumber = seasonNumber
        self.seasonName = seasonName
        self.seasonPoster = seasonPoster
        self.episodeNumber = episodeNumber
        self.isParent = isparent
        self.parentPoster = parentPoster
        self.parentBanner = parentBanner
        self.childPoster = childPoster
        self.chromeCastPoster = chromeCastPoster
        self.parentStory = parentStory
        self.childStory = childStory
        self.contentTypesId = contentTypesId
        self.permalink = permalink
        self.contentLevel = contentLevel
        self.contentParentUuid = contentParentUuid
        self.userId = userId
        self.contentRootParentUuid = contentRootParentUuid
        self.castDetails = castDetails
        self.bulkDownload = bulkDownload
        self.addToQueue = addToQueue
        self.isAdminPlaylist = isAdminPlaylist
        self.isUserPlaylist = isUserPlaylist
        self.duration = duration
        self.contentCreatedBy = contentCreatedBy
        self.uploadedUserType = uploadedUserType
    }
    
    init(contentDetailsEntity: ContentDetailsEntity){
        self.contentName = contentDetailsEntity.contentName
        self.downloadStatus = contentDetailsEntity.downloadStatus
        self.parentName = contentDetailsEntity.parentName
        self.movieUniqueId = contentDetailsEntity.movieUniqueId
        self.movieStreamUniqueId = contentDetailsEntity.movieStreamUniqueId
        self.childName = contentDetailsEntity.childName
        self.seasonNumber = contentDetailsEntity.seasonNumber
        self.seasonName = contentDetailsEntity.seasonName
        self.seasonPoster = contentDetailsEntity.seasonPoster
        self.episodeNumber = contentDetailsEntity.episodeNumber
        self.isParent = contentDetailsEntity.isParent
        self.parentPoster = contentDetailsEntity.parentPoster
        self.parentBanner = contentDetailsEntity.parentBanner
        self.childPoster = contentDetailsEntity.childPoster
        self.chromeCastPoster = contentDetailsEntity.chromeCastPoster
        self.parentStory = contentDetailsEntity.parentStory
        self.childStory = contentDetailsEntity.childStory
        self.contentTypesId = contentDetailsEntity.contentTypesId
        self.permalink = contentDetailsEntity.permalink
        self.contentLevel = contentDetailsEntity.contentLevel?.integer
        self.contentParentUuid = contentDetailsEntity.contentParentUuid ?? ""
        self.userId = contentDetailsEntity.userId
        self.contentRootParentUuid = contentDetailsEntity.contentRootParentUuid
        self.castDetails = contentDetailsEntity.castDetails
        self.structureUuid = contentDetailsEntity.structureUuid
        self.maturityRating = contentDetailsEntity.maturityRating
        self.bulkDownload = contentDetailsEntity.bulkDownload
        self.addToQueue = contentDetailsEntity.addToQueue
        self.isAdminPlaylist = contentDetailsEntity.isAdminPlaylist
        self.isUserPlaylist = contentDetailsEntity.isUserPlaylist
        self.expiryDate = contentDetailsEntity.expiryDate
        self.duration = contentDetailsEntity.duration
        self.contentCreatedBy = contentDetailsEntity.contentCreatedBy
        self.uploadedUserType = contentDetailsEntity.uploadedUserType
    }
    
}

public enum FieldName{
    case downloadStatus, parentName, contentName, movieUniqueId, childName, seasonNumber, seasonPoster , episodeNumber, expiryDate
    case parentPoster, parentBanner, childPoster, parentStory, childStory, contentTypesId, permalink, contentLevel, contentParentUuid, userId, bulkDownload, isAdminPlaylist, isUserPlaylist, duration, contentCreatedBy, uploadedUserType
    case all
}
