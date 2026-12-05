//
//  VideoDetailsEntity+CoreDataClass.swift
//
//
//  Created by Apple on 27/03/20.
//
//

import Foundation
import CoreData

@objc(VideoDetailsEntity)
public class VideoDetailsEntity: NSManagedObject {
    
//    class var context : NSManagedObjectContext {
//        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
//    }
    
    // Create a background context that will be used for background operations
    class var context: NSManagedObjectContext {
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        return appDelegate.persistentContainer.newBackgroundContext()  // This ensures we're using a background context
    }
    
    // Save Data (Thread-Safe)
    public class func saveData(with data: VideoDetailsEntityModel, context: NSManagedObjectContext) {
        context.performAndWait {
            let contentdData = NSEntityDescription.insertNewObject(forEntityName: EntityNames.VideoDetailsEntity.value, into: context) as! VideoDetailsEntity
            contentdData.movieStreamUniqueId    = data.movieStreamUniqueId
            contentdData.videoURL               = data.videoURL
            contentdData.playedLength           = data.playedLength
            contentdData.duration               = data.duration
            contentdData.fileSize               = data.fileSize
            contentdData.videoType              = data.videoType
            contentdData.licenseToken           = data.licenseToken
            contentdData.bandwidth              = data.bandwidth
            contentdData.userId                 = data.userId
            contentdData.parentUuid             = data.parentUuid
            
            do {
                try context.save()
            } catch {
                print("Error saving background context: \(error)")
            }
        }
    }
    
    // Fetch Data (Thread-Safe)
    public class func fetchData(userId: String, context: NSManagedObjectContext? = nil) -> [VideoDetailsEntityModel] {
        let ctx = context ?? self.context
        var contentDetailsData = [VideoDetailsEntityModel]()
        
        let fetchRequest: NSFetchRequest<VideoDetailsEntity> = VideoDetailsEntity.fetchRequest()
        
        do {
            let contentData = try ctx.fetch(fetchRequest)
            for item in contentData {
                if item.userId == userId {
                    let contentDataItem = VideoDetailsEntityModel(
                        movieStreamUniqueId: item.movieStreamUniqueId ?? "",
                        videoURL: item.videoURL ?? "",
                        playedLength: item.playedLength ?? "",
                        duration: item.duration ?? "",
                        fileSize: item.fileSize ?? "",
                        videoType: item.videoType ?? VideoType.nonDRM,
                        licenseToken: item.licenseToken ?? "",
                        bandwidth: item.bandwidth ?? "",
                        userId: item.userId ?? "",
                        parentUuid: item.parentUuid ?? ""
                    )
                    
                    contentDetailsData.append(contentDataItem)
                }
            }
            
            return contentDetailsData
            
        } catch {
            print("Error in Data fetching: \(error.localizedDescription)")
            return []
        }
    }
    
    // Fetch Data by movieStreamUniqId (Thread-Safe)
    public class func fetchData(with movieStreamUniqId: String, parentUuid: String, context: NSManagedObjectContext? = nil) -> VideoDetailsEntityModel? {
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        let contentData = fetchData(userId: currentUserId, context: context)
        if contentData.count > 0 {
            let content = contentData.first(where: { $0.movieStreamUniqueId == movieStreamUniqId && $0.parentUuid == parentUuid})
            return content
        } else {
            return nil
        }
    }
    
    // Update Data (Thread-Safe)
    public class func updateData(with data: VideoDetailsEntityModel, context: NSManagedObjectContext? = nil) {
        let ctx = context ?? self.context
        
        ctx.perform {
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.VideoDetailsEntity.value)
            do {
                if let result = try ctx.fetch(fetchRequest) as? [VideoDetailsEntity] {
                
                    for object in result {
                        if object.movieStreamUniqueId == data.movieStreamUniqueId && object.parentUuid == data.parentUuid {
                            object.videoURL               = data.videoURL
                            object.movieStreamUniqueId    = data.movieStreamUniqueId
                            object.playedLength           = data.playedLength
                            object.duration               = data.duration
                            object.fileSize               = data.fileSize
                            object.videoType              = data.videoType
                            object.licenseToken           = data.licenseToken
                            object.bandwidth              = data.bandwidth
                            object.parentUuid             = data.parentUuid
                        }
                    }
                }
        
                try ctx.save()
            } catch {
                print("Error in Data fetching")
            }
        }
    }
    
    // Delete Data (Thread-Safe)
    public class func deleteData(with data: VideoDetailsEntityModel, userId: String) {
        let ctx = self.context
        
        ctx.perform {
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.VideoDetailsEntity.value)
            do {
                if let result = try ctx.fetch(fetchRequest) as? [VideoDetailsEntity] {
                    for object in result {
                        if object.movieStreamUniqueId == data.movieStreamUniqueId && object.userId == userId && object.parentUuid == data.parentUuid {
                            ctx.delete(object)
                            deleteFiles(data: data)
                        }
                    }
                }
                try ctx.save()
            } catch {
                print("Error in Data fetching")
            }
        }
    }
    
    // Delete Data by movieStreamUniqId (Thread-Safe)
    public class func deleteData(with movieStreamUniqId: String, parentUuid: String) {
        let ctx = self.context
        
        ctx.perform {
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: EntityNames.VideoDetailsEntity.value)
            do {
                let userId = UserDefaults.standard.string(forKey: "id")
                if let result = try ctx.fetch(fetchRequest) as? [VideoDetailsEntity] {
                    for object in result {
                        if object.movieStreamUniqueId == movieStreamUniqId && object.userId == userId && object.parentUuid == parentUuid{
                            if let currentVideoData = fetchData(with: movieStreamUniqId, parentUuid: parentUuid) {
                                deleteFiles(data: currentVideoData)
                            }
                            ctx.delete(object)
                        }
                    }
                }
                try ctx.save()
            } catch {
                print("Error in Data fetching")
            }
        }
    }
    
    fileprivate class func deleteFiles(data: VideoDetailsEntityModel){
        let videoDirectory = DownloadDirectory.videos
        
        if let video = videoDirectory?.appendingPathComponent(data.videoURL ?? ""){
            video.deleteFile()
        }
    }
}


public struct VideoDetailsEntityModel{
    var movieStreamUniqueId: String?
    var videoURL: String?
    var playedLength: String?
    var duration: String?
    var fileSize: String?
    var videoType: String?
    var licenseToken: String?
    var bandwidth: String?
    var userId: String?
    var parentUuid: String?
    
    init(){
        self.movieStreamUniqueId = ""
        self.videoURL            = ""
        self.playedLength        = "0.0"
        self.duration            = "0.0"
        self.fileSize            = ""
        self.videoType           = VideoType.nonDRM
        self.licenseToken        = ""
        self.bandwidth           = ""
        self.userId              = ""
        self.parentUuid          = ""
    }
    init(movieStreamUniqueId: String, videoURL: String,
         playedLength: String, duration: String, fileSize: String, videoType: String, licenseToken: String, bandwidth: String, userId: String, parentUuid: String){
        
        self.movieStreamUniqueId = movieStreamUniqueId
        self.videoURL            = videoURL
        self.playedLength        = playedLength
        self.duration            = duration
        self.fileSize            = fileSize
        self.videoType           = videoType
        self.licenseToken        = licenseToken
        self.bandwidth           = bandwidth
        self.userId              = userId
        self.parentUuid          = parentUuid
    }
    
}

