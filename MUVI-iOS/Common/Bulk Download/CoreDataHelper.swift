//
//  CoreDataHelper.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 25/04/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import Foundation
import CoreData

extension Notification.Name {
    static let bulkDownloadQueueDidSave = Notification.Name("bulkDownloadQueueDidSave")
    static let downloadDidComplete = Notification.Name("downloadDidComplete")
}

class CoreDataHelper {
    
    //MARK: - Models for ContentDetailsEntity
    
    // Save Models
    static func saveModels(_ model: ContentDetailsEntityModel, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer

        persistentContainer.performBackgroundTask { context in
            ContentDetailsEntity.saveData(with: model, context: context)

            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error saving single model: \(error)")
                DispatchQueue.main.async {
                    completion?()
                }
            }
        }
    }
    
    // Save All Models
    static func saveAllModels(_ model: [ContentDetailsEntityModel], completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer

        persistentContainer.performBackgroundTask { context in
            ContentDetailsEntity.saveAllData(with: model, context: context)

            do {
                try context.save()
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .bulkDownloadQueueDidSave, object: model)
                    completion?()
                }
            } catch {
                print("❌ Error saving single model: \(error)")
                DispatchQueue.main.async {
                    completion?()
                }
            }
        }
    }
    
    // Fetch Models
    static func fetchData(completion: @escaping ([ContentDetailsEntityModel]) -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            let result = ContentDetailsEntity.fetchData(context: context)
            
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
    
    // Fetch Models For UniqueId
    static func fetchModelsForUniqueId(with movieStreamUniqueId: String, parentUuid: String, completion: @escaping (ContentDetailsEntityModel?) -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            let result = ContentDetailsEntity.fetchData(with: movieStreamUniqueId, parentUuid: parentUuid, context: context)
            
            DispatchQueue.main.async {
                completion(result) // Return the result on the main thread
            }
        }
    }
    
    // Update Models
    static func updateModels(_ model: ContentDetailsEntityModel, fieldNames: [FieldName], completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            ContentDetailsEntity.updateData(with: model, fieldNames: fieldNames, context: context)
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    if model.downloadStatus == DownloadStatus.downloaded {
                        NotificationCenter.default.post(name: .downloadDidComplete, object: model)
                    }
                    completion?()
                }
            } catch {
                print("❌ Error updating ContentDetailsEntity model: \(error)")
                if let conflicts = (error as NSError).userInfo[NSPersistentStoreSaveConflictsErrorKey] as? [NSMergeConflict] {
                  for conflict in conflicts {
                      print("Conflict object: \(conflict.sourceObject)")
                     // print("Snapshot: \(conflict.objectSnapshot ?? [:])")
                  }
              }
                DispatchQueue.main.async {
                    completion?()
                }
            }
        }
    }
    
    // Delete Models
    static func deleteModels(_ data: String, parentUuid: String, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            ContentDetailsEntity.deleteData(with: data, parentUuid: parentUuid, context: context)
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error deleting data: \(error)")
                DispatchQueue.main.async {
                    completion?()
                    
                }
            }
        }
    }
    
    // Fetch Models For UniqueId - Async
    @available(iOS 13.0.0, *)
    static func fetchModelsForUniqueIdAsync(with streamId: String, parentUuid: String) async -> ContentDetailsEntityModel? {
        await withCheckedContinuation { continuation in
            self.fetchModelsForUniqueId(with: streamId, parentUuid: parentUuid) { content in
                continuation.resume(returning: content)
            }
        }
    }
    
    static func fetchForUniqueId(with movieStreamUniqueId: String, parentUuid: String) -> ContentDetailsEntityModel? {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        let context = persistentContainer.newBackgroundContext() // create a private context

        var result: ContentDetailsEntityModel?
        context.performAndWait { // synchronous
            result = ContentDetailsEntity.fetchData(with: movieStreamUniqueId, parentUuid: parentUuid, context: context)
        }
        
        return result
    }

    
    //MARK: - Models for CurrentDownloadEntity
    
    // Save Models
    static func saveDownloadModel(_ data: CurrentDownloadEntityModel, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            CurrentDownloadEntity.saveData(with: data, context: context)
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error saving data: \(error)")
                DispatchQueue.main.async {
                    completion?()
                }
            }
        }
    }
    
    // Fetch Models (ASYNC)
    static func fetchDownloadData(completion: @escaping ([CurrentDownloadEntityModel]) -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            let result = CurrentDownloadEntity.fetchData(context: context)
            
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
    
    // Fetch Models For UniqueId (ASYNC)
    static func fetchDownloadModelsForUniqueId(with movieStreamUniqueId: String, parentUuid: String, completion: @escaping (CurrentDownloadEntityModel?) -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            let result = CurrentDownloadEntity.fetchData(with: movieStreamUniqueId, parentUuid: parentUuid, context: context)
            
            DispatchQueue.main.async {
                completion(result) // Return the result on the main thread
            }
        }
    }
    
    // Update Models
    static func updateDownloadModel(_ data: CurrentDownloadEntityModel, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            CurrentDownloadEntity.updateData(with: data, context: context)
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error updating data: \(error)")
                DispatchQueue.main.async {
                    completion?()
                }
            }
        }
    }
    
    // Delete Models
    static func deleteDownloadModel(_ data: CurrentDownloadEntityModel, isDownloadCompleted: Bool = false, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            CurrentDownloadEntity.deleteData(with: data, isDownloadCompleted: isDownloadCompleted, context: context)
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error deleting data: \(error)")
                DispatchQueue.main.async {
                    completion?()
                    
                }
            }
        }
    }
    
    //MARK: - Models for VideoDetailsEntity
    // Save Models
    static func saveVideoModels(_ model: VideoDetailsEntityModel, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer

        persistentContainer.performBackgroundTask { context in
            VideoDetailsEntity.saveData(with: model, context: context)

            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error saving single model: \(error)")
                DispatchQueue.main.async {
                    completion?()
                }
            }
        }
    }
    
    // Fetch Models
    static func fetchVideoData(completion: @escaping ([VideoDetailsEntityModel]) -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        // Read UserDefaults in main thread BEFORE background task
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        
        persistentContainer.performBackgroundTask { context in
            let result = VideoDetailsEntity.fetchData(userId: currentUserId, context: context)
           
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
    
    // Fetch Models For UniqueId
    static func fetchVideoForUniqueId(with movieStreamUniqueId: String, parentUuid: String, completion: @escaping (VideoDetailsEntityModel?) -> Void) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            let result = VideoDetailsEntity.fetchData(with: movieStreamUniqueId, parentUuid: parentUuid, context: context)
            
            DispatchQueue.main.async {
                completion(result) // Return the result on the main thread
            }
        }
    }
    
    // Update Models
    static func updateVideoModels(_ model: VideoDetailsEntityModel, fieldNames: [FieldName], completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            VideoDetailsEntity.updateData(with: model, context: context)
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error updating VideoDetailsEntity model: \(error)")
                DispatchQueue.main.async {
                    completion?()
                }
            }
        }
    }
    
    // Delete Models
    static func deleteVideoModel(_ data: VideoDetailsEntityModel, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        // Read UserDefaults in main thread BEFORE background task
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        
        persistentContainer.performBackgroundTask { context in
            VideoDetailsEntity.deleteData(with: data, userId: currentUserId)
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error deleting data: \(error)")
                DispatchQueue.main.async {
                    completion?()
                    
                }
            }
        }
    }
    
    //MARK: - Models for AccessPeriodEntity
    // Delete Models
    static func deleteAccessPeriodModel(movieStreamUniqId: String, parentUuid: String, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        // Read UserDefaults in main thread BEFORE background task
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        
        persistentContainer.performBackgroundTask { context in
            AccessPeriodEntity.deleteData(with: movieStreamUniqId, parentUuid: parentUuid, context: context)
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error deleting data: \(error)")
                DispatchQueue.main.async {
                    completion?()
                    
                }
            }
        }
    }
    
    //MARK: - BulkDownloadEntity
    // Delete Models
    static func deleteBulkModels(parentUUID: String, contentUUID: String, completion: (() -> Void)? = nil) {
        let persistentContainer = (UIApplication.shared.delegate as! AppDelegate).persistentContainer
        
        persistentContainer.performBackgroundTask { context in
            let bulkdownload = BulkDownload()
            bulkdownload.deleteBulkDownload(parentuuid: parentUUID, contentuuid: contentUUID, context: context)
            
            do {
                try context.save()
                DispatchQueue.main.async {
                    completion?()
                }
            } catch {
                print("❌ Error deleting data: \(error)")
                DispatchQueue.main.async {
                    completion?()
                    
                }
            }
        }
    }
}

//MARK: - Async/Wait
extension CoreDataHelper {
  
    @available(iOS 13.0.0, *)
    static func deleteDownloadModelsAsync(_ data: CurrentDownloadEntityModel, isDownloadCompleted: Bool = false, completion: (() -> Void)? = nil) async {
        let persistentContainer = await (UIApplication.shared.delegate as! AppDelegate).persistentContainer

        await persistentContainer.performBackgroundTask { context in
            CurrentDownloadEntity.deleteData(with: data, isDownloadCompleted: isDownloadCompleted, context: context)
            do {
                try context.save()
            } catch {
                print("❌ Error deleting data: \(error)")
            }
        }
    }
    
    @available(iOS 13.0.0, *)
    static func deleteModelsAsync(_ data: String, parentUuid: String) async {
        let persistentContainer = await (UIApplication.shared.delegate as! AppDelegate).persistentContainer

        await persistentContainer.performBackgroundTask { context in
            ContentDetailsEntity.deleteData(with: data, parentUuid: parentUuid, context: context)
            do {
                try context.save()
            } catch {
                print("❌ Error deleting data: \(error)")
            }
        }
    }
    
    @available(iOS 13.0.0, *)
    static func fetchModelsAsync() async -> [ContentDetailsEntityModel] {
        let persistentContainer = await (UIApplication.shared.delegate as! AppDelegate).persistentContainer

        return await withCheckedContinuation { continuation in
            persistentContainer.performBackgroundTask { context in
                let result = ContentDetailsEntity.fetchData(context: context)
                continuation.resume(returning: result)
            }
        }
    }
    
    
    @available(iOS 13.0.0, *)
    static func fetchVideoUniqueIdAsync(with movieStreamUniqueId: String, parentUuid: String) async -> VideoDetailsEntityModel? {
        let persistentContainer = await (UIApplication.shared.delegate as! AppDelegate).persistentContainer

        return await withCheckedContinuation { continuation in
            persistentContainer.performBackgroundTask { context in
                let result = VideoDetailsEntity.fetchData(with: movieStreamUniqueId, parentUuid: parentUuid, context: context)
                continuation.resume(returning: result)
            }
        }
    }
    @available(iOS 13.0.0, *)
    static func deleteVideoModelAsync(_ data: VideoDetailsEntityModel) async {
        let persistentContainer = await (UIApplication.shared.delegate as! AppDelegate).persistentContainer

        // Read UserDefaults on the main thread before entering the background task
        let currentUserId = await MainActor.run {
            UserDefaults.standard.string(forKey: "id") ?? ""
        }

        await persistentContainer.performBackgroundTask { context in
            VideoDetailsEntity.deleteData(with: data, userId: currentUserId)
            do {
                try context.save()
            } catch {
                print("❌ Error deleting video data: \(error)")
            }
        }
    }
}
