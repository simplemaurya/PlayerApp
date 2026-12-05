//
//  CurrentDownloadEntity+CoreDataClass.swift
//  
//
//  Created by Apple on 10/02/20.
//
//

import Foundation
import CoreData

@objc(CurrentDownloadEntity)
public class CurrentDownloadEntity: NSManagedObject {
    
    class var context : NSManagedObjectContext{
        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }
    
    public class func saveData(with data: CurrentDownloadEntityModel, context: NSManagedObjectContext){
        let ctx = context
        
        let contentdData = NSEntityDescription.insertNewObject(forEntityName: EntityNames.CurrentDownloadEntity.value, into: ctx) as! CurrentDownloadEntity
        contentdData.parentName = data.contentDetails?.parentName ?? ""
        contentdData.contentName = data.contentDetails?.contentName ?? ""
        contentdData.movieUniqueId = data.contentDetails?.movieUniqueId ?? ""
        contentdData.movieStreamUniqueId = data.contentDetails?.movieStreamUniqueId ?? ""
        contentdData.childName = data.contentDetails?.childName ?? ""
        contentdData.seasonNumber = data.contentDetails?.seasonNumber ?? ""
        contentdData.seasonName = data.contentDetails?.seasonName ?? ""
        contentdData.seasonPoster = data.contentDetails?.seasonPoster ?? ""
        contentdData.episodeNumber = data.contentDetails?.episodeNumber ?? ""
        contentdData.isParent = data.contentDetails?.isParent ?? ""
        contentdData.parentPoster = data.contentDetails?.parentPoster ?? ""
        contentdData.parentBanner = data.contentDetails?.parentBanner ?? ""
        contentdData.childPoster = data.contentDetails?.childPoster ?? ""
        contentdData.chromeCastPoster = data.contentDetails?.chromeCastPoster ?? ""
        contentdData.parentStory = data.contentDetails?.parentStory ?? ""
        contentdData.childStory = data.contentDetails?.childStory ?? ""
        contentdData.contentTypesId = data.contentDetails?.contentTypesId ?? ""
        contentdData.permalink = data.contentDetails?.permalink ?? ""
        contentdData.contentLevel = data.contentDetails?.contentLevel?.stringValue ?? ""
        contentdData.contentParentUuid = data.contentDetails?.contentParentUuid ?? ""
        contentdData.userId = data.contentDetails?.userId ?? ""
        contentdData.downloadStatus = data.downloadStatus ?? ""
        contentdData.contentRootParentUuid = data.contentDetails?.contentRootParentUuid ?? ""
        contentdData.castDetails = data.contentDetails?.castDetails ?? ""
        contentdData.bulkDownload = data.contentDetails?.bulkDownload ?? ""
        contentdData.isAdminPlaylist = data.contentDetails?.isAdminPlaylist ?? false
        contentdData.isUserPlaylist = data.contentDetails?.isUserPlaylist ?? false
        contentdData.contentCreatedBy = data.contentDetails?.contentCreatedBy ?? ""
        contentdData.uploadedUserType = data.contentDetails?.uploadedUserType ?? ""
      
        do {
            try ctx.save()
        } catch {
            print("Error saving background context: \(error)")
        }
    }
    
    public class func fetchData(context: NSManagedObjectContext? = nil) -> [CurrentDownloadEntityModel]{
        let ctx = context ?? self.context
        var contentDetailsData = [CurrentDownloadEntityModel]()

        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.CurrentDownloadEntity.value)

        do {
            let contentData = try ctx.fetch(fetchRequest) as! [CurrentDownloadEntity]
            
            for item in contentData {
                let downloadStatus = item.downloadStatus ?? DownloadStatus.pending
                let parentName = item.parentName ?? ""
                let contentName = item.contentName ?? ""
                let movieUniqueId = item.movieUniqueId ?? ""
                let movieStreamUniqueId = item.movieStreamUniqueId ?? ""
                let childName = item.childName ?? ""
                let seasonNumber = item.seasonNumber ?? ""
                let seasonName = item.seasonName ?? ""
                let seasonPoster = item.seasonPoster ?? ""
                let episodeNumber = item.episodeNumber ?? ""
                let isParent = item.isParent ?? ""
                let parentPoster = item.parentPoster ?? ""
                let parentBanner = item.parentBanner ?? ""
                let childPoster = item.childPoster ?? ""
                let chromeCastPoster = item.chromeCastPoster ?? ""
                let parentStory = item.parentStory ?? ""
                let childStory = item.childStory ?? ""
                let contentTypesId = item.contentTypesId ?? ""
                let permalink = item.permalink ?? ""
                let contentLevel = item.contentLevel?.integer ?? 0
                let contentParentUuid = item.contentParentUuid ?? ""
                let userId = item.userId ?? ""
                let contentRootParentUuid = item.contentRootParentUuid ?? ""
                let castDetails = item.castDetails ?? ""
                let bulkDownload = item.bulkDownload ?? "false"
                let addToQueue = false
                let isAdminPlaylist = item.isAdminPlaylist
                let isUserPlaylist = item.isUserPlaylist
                let duration = item.duration ?? ""
                let contentCreatedBy = item.contentCreatedBy ?? ""
                let uploadedUserType = item.uploadedUserType ?? ""

                let contentData = ContentDetailsEntityModel(
                    downloadStatus: downloadStatus,
                    parentName: parentName,
                    contentName: contentName,
                    movieUniqueId: movieUniqueId,
                    movieStreamUniqueId: movieStreamUniqueId,
                    childName: childName,
                    seasonNumber: seasonNumber,
                    seasonName: seasonName,
                    seasonPoster: seasonPoster,
                    episodeNumber: episodeNumber,
                    isparent: isParent,
                    parentPoster: parentPoster,
                    parentBanner: parentBanner,
                    childPoster: childPoster,
                    chromeCastPoster: chromeCastPoster,
                    parentStory: parentStory,
                    childStory: childStory,
                    contentTypesId: contentTypesId,
                    permalink: permalink,
                    contentLevel: contentLevel,
                    contentParentUuid: contentParentUuid,
                    userId: userId,
                    contentRootParentUuid: contentRootParentUuid,
                    castDetails: castDetails,
                    bulkDownload: bulkDownload,
                    addToQueue: addToQueue,
                    isAdminPlaylist: isAdminPlaylist,
                    isUserPlaylist: isUserPlaylist,
                    duration: duration,
                    contentCreatedBy: contentCreatedBy,
                    uploadedUserType: uploadedUserType
                )
              
                let data = CurrentDownloadEntityModel(contentDetails: contentData, downloadStatus: item.downloadStatus ?? "")
                
                if item.userId == UserDefaults.standard.string(forKey: "id") {
                    if data.contentDetails?.bulkDownload == "false" {
                        contentDetailsData.append(data)
                    }
                }
            }
            
        } catch {
            print("Error in Data fetching")
        }

        return contentDetailsData

    }
    
    public class func fetchData(with movieStreamUniqId: String, parentUuid: String, context: NSManagedObjectContext? = nil) -> CurrentDownloadEntityModel?{
        
        let contentData = fetchData(context: context)
        if contentData.count > 0{
            let content = contentData.first(where: {$0.contentDetails?.movieStreamUniqueId == movieStreamUniqId && $0.contentDetails?.contentParentUuid == parentUuid})
            return content
        }else{
            return nil
        }
    }
    
    
    public class func updateData(with data: CurrentDownloadEntityModel, context: NSManagedObjectContext? = nil){
        let ctx = context ?? self.context
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.CurrentDownloadEntity.value)
        do{
            if let result = try ctx.fetch(fetchRequest) as? [CurrentDownloadEntity] {
                for object in result {
                    if object.movieStreamUniqueId == data.contentDetails?.movieStreamUniqueId && object.contentParentUuid == data.contentDetails?.contentParentUuid {
                        object.parentName = data.contentDetails?.parentName ?? ""
                        object.contentName = data.contentDetails?.contentName ?? ""
                        object.movieUniqueId = data.contentDetails?.movieUniqueId ?? ""
                        object.movieStreamUniqueId = data.contentDetails?.movieStreamUniqueId ?? ""
                        object.childName = data.contentDetails?.childName ?? ""
                        object.seasonNumber = data.contentDetails?.seasonNumber ?? ""
                        object.seasonName = data.contentDetails?.seasonName ?? ""
                        object.seasonPoster = data.contentDetails?.seasonPoster ?? ""
                        object.episodeNumber = data.contentDetails?.episodeNumber ?? ""
                        object.isParent = data.contentDetails?.isParent ?? ""
                        object.parentPoster = data.contentDetails?.parentPoster ?? ""
                        object.parentBanner = data.contentDetails?.parentBanner ?? ""
                        object.childPoster = data.contentDetails?.childPoster ?? ""
                        object.chromeCastPoster = data.contentDetails?.chromeCastPoster ?? ""
                        object.parentStory = data.contentDetails?.parentStory ?? ""
                        object.childStory = data.contentDetails?.childStory ?? ""
                        object.contentTypesId = data.contentDetails?.contentTypesId ?? ""
                        object.permalink = data.contentDetails?.permalink ?? ""
                        object.contentRootParentUuid = data.contentDetails?.contentRootParentUuid ?? ""
                        object.downloadStatus = data.downloadStatus ?? ""
                        object.castDetails = data.contentDetails?.castDetails ?? ""
                        object.bulkDownload = data.contentDetails?.bulkDownload ?? ""
                        object.contentParentUuid = data.contentDetails?.contentParentUuid ?? ""
                    }
                }
            }
            
            try ctx.save()
        }
        catch{
            print("Error in Data fetching")
        }
        
    }
    
    public class func deleteData(with data: CurrentDownloadEntityModel, isDownloadCompleted: Bool = false, context: NSManagedObjectContext? = nil) {
        let ctx = context ?? self.context
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.CurrentDownloadEntity.value)
        do{
            if let result = try ctx.fetch(fetchRequest) as? [CurrentDownloadEntity] {
                for object in result {
                    if object.movieStreamUniqueId == data.contentDetails?.movieStreamUniqueId && object.contentParentUuid == data.contentDetails?.contentParentUuid {
                        ctx.delete(object)
                        if !isDownloadCompleted{
                            if let contentData = data.contentDetails{
                                ContentDetailsEntity.deleteData(with: contentData.movieStreamUniqueId ?? "", parentUuid: contentData.contentParentUuid ?? "")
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
    
    public class func deleteAll() {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: EntityNames.CurrentDownloadEntity.value)
        let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        do {
            try context.execute(batchDeleteRequest)
                
        } catch {
            print("Detele all data in \("Current Download Details") error :", error)
        }
        
    }
}


public struct CurrentDownloadEntityModel{
    var contentDetails: ContentDetailsEntityModel?
    var downloadStatus: String?
    
    init(){
        self.contentDetails = ContentDetailsEntityModel()
        self.downloadStatus = ""
    }
    init(contentDetails: ContentDetailsEntityModel, downloadStatus: String){
        
        self.contentDetails = contentDetails
        self.downloadStatus = downloadStatus
    }
    
    init(contentDetails: CurrentDownloadEntity){
        self.contentDetails?.parentName = contentDetails.parentName
        self.contentDetails?.contentName = contentDetails.contentName
        self.contentDetails?.movieUniqueId = contentDetails.movieUniqueId
        self.contentDetails?.movieStreamUniqueId = contentDetails.movieStreamUniqueId
        self.contentDetails?.childName = contentDetails.childName
        self.contentDetails?.seasonNumber = contentDetails.seasonNumber
        self.contentDetails?.seasonName = contentDetails.seasonName
        self.contentDetails?.seasonPoster = contentDetails.seasonPoster
        self.contentDetails?.episodeNumber = contentDetails.episodeNumber
        self.contentDetails?.isParent = contentDetails.isParent
        self.contentDetails?.parentPoster = contentDetails.parentPoster
        self.contentDetails?.chromeCastPoster = contentDetails.chromeCastPoster
        self.contentDetails?.parentBanner = contentDetails.parentBanner
        self.contentDetails?.childPoster = contentDetails.childPoster
        self.contentDetails?.parentStory = contentDetails.parentStory
        self.contentDetails?.childStory = contentDetails.childStory
        self.contentDetails?.contentTypesId = contentDetails.contentTypesId
        self.contentDetails?.permalink = contentDetails.permalink
        self.contentDetails?.contentLevel = contentDetails.contentLevel?.integer
        self.contentDetails?.contentParentUuid = contentDetails.contentParentUuid
        self.contentDetails?.userId = contentDetails.userId
        self.contentDetails?.downloadStatus = contentDetails.downloadStatus
        self.contentDetails?.contentRootParentUuid = contentDetails.contentRootParentUuid
        self.contentDetails?.castDetails = contentDetails.castDetails
        self.contentDetails?.bulkDownload = contentDetails.bulkDownload
    }
    
}

