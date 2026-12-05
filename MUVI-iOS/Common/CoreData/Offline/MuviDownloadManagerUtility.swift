//
//  MuviDownloadManagerUtility.swift
//  MUVI-iOS
//
//  Created by Apple on 06/02/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
import CoreData

open class MuviDownloadUtility: NSObject {
    
    static let homeDirectoryURL: URL = URL(fileURLWithPath: NSHomeDirectory())
    static let documentDirectory = (NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true) as [String]).first
    static let documentDirectoryURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    
    @objc public class func getUniqueFileNameWithPath(_ filePath : NSString) -> NSString {
        
        let fullFileName        : NSString = filePath.lastPathComponent as NSString
        let fileName            : NSString = fullFileName.deletingPathExtension as NSString
        let fileExtension       : NSString = fullFileName.pathExtension as NSString
        var suggestedFileName   : NSString = fileName
        
        var isUnique            : Bool = false
        var fileNumber          : Int = 0
        
        let fileManger          : FileManager = FileManager.default
        
        repeat {
            var fileDocDirectoryPath : NSString?
            
            if fileExtension.length > 0 {
                fileDocDirectoryPath = "\(filePath.deletingLastPathComponent)/\(suggestedFileName).\(fileExtension)" as NSString?
            } else {
                fileDocDirectoryPath = "\(filePath.deletingLastPathComponent)/\(suggestedFileName)" as NSString?
            }
            
            let isFileAlreadyExists : Bool = fileManger.fileExists(atPath: fileDocDirectoryPath! as String)
            
            if isFileAlreadyExists {
                fileNumber += 1
                suggestedFileName = "\(fileName)(\(fileNumber))" as NSString
            } else {
                isUnique = true
                if fileExtension.length > 0 {
                    suggestedFileName = "\(suggestedFileName).\(fileExtension)" as NSString
                }
            }
        
        } while isUnique == false
        
        return suggestedFileName
    }
    
    @objc public class func contentDataSize(contentLength: Int64) -> String{
        
        let fileSizeWithUnit = ByteCountFormatter.string(fromByteCount: contentLength, countStyle: .file)
        
        return "\(fileSizeWithUnit)"
    }
    
    @objc public class func calculateFileSizeInUnit(_ contentLength : Int64) -> Float {
        let dataLength : Float64 = Float64(contentLength)
        if dataLength >= (1024.0*1024.0*1024.0) {
            return Float(dataLength/(1024.0*1024.0*1024.0))
        } else if dataLength >= 1024.0*1024.0 {
            return Float(dataLength/(1024.0*1024.0))
        } else if dataLength >= 1024.0 {
            return Float(dataLength/1024.0)
        } else {
            return Float(dataLength)
        }
    }
    
    @objc public class func calculateUnit(_ contentLength : Int64) -> NSString {
        if(contentLength >= (1024*1024*1024)) {
            return "GB"
        } else if contentLength >= (1024*1024) {
            return "MB"
        } else if contentLength >= 1024 {
            return "KB"
        } else {
            return "Bytes"
        }
    }
    
    @objc public class func addSkipBackupAttributeToItemAtURL(_ docDirectoryPath : NSString) -> Bool {
        let url : URL = URL(fileURLWithPath: docDirectoryPath as String)
        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: url.path) {
            
            do {
                try (url as NSURL).setResourceValue(NSNumber(value: true as Bool), forKey: URLResourceKey.isExcludedFromBackupKey)
                return true
            } catch let error as NSError {
                print("Error excluding \(url.lastPathComponent) from backup \(error)")
                return false
            }

        } else {
            return false
        }
    }
    
    @objc public class func getFreeDiskspace() -> NSNumber? {
        let documentDirectoryPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let systemAttributes: AnyObject?
        do {
            systemAttributes = try FileManager.default.attributesOfFileSystem(forPath: documentDirectoryPath.last!) as AnyObject?
            let freeSize = systemAttributes?[FileAttributeKey.systemFreeSize] as? NSNumber
            return freeSize
        } catch let error as NSError {
            print("Error Obtaining System Memory Info: Domain = \(error.domain), Code = \(error.code)")
            return nil;
        }
    }
    
    @objc public class func fetchContentLength(for url: URL, completionHandler: @escaping (_ contentLength: String) -> ()) {
        
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        
        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
            guard error == nil, let response = response as? HTTPURLResponse, let contentLength = response.allHeaderFields["Content-Length"] as? String else {
                completionHandler("0")
                return
            }
            completionHandler(contentLength)
        }
        
        task.resume()
    }
    
    @objc public class func getSystemTimeStamp(timeStamp: TimeInterval) -> Double {
        
        let date = Date(timeIntervalSince1970: timeStamp)
        let currentTimeZone = TimeZone.current
        let timeZoneDiffereceInSecond = currentTimeZone.secondsFromGMT()
        let finalDate = Calendar.current.date(byAdding: .second, value: timeZoneDiffereceInSecond, to: date)
        let finalTimeInterval = finalDate?.timeIntervalSince1970 ?? 0
        return finalTimeInterval
    }
    
    @objc public class func isSpaceAvailabelforDownload(currentFileSize: Int64) -> Bool{
        
        let systemFreeSpace = (MuviDownloadUtility.getFreeDiskspace() ?? 0).int64Value
        
        var upcomingDownloadMemory = Int64(0)
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        let getVideoDetails = VideoDetailsEntity.fetchData(userId: currentUserId).filter({($0.videoURL?.starts(with: "http") ?? false)})
        for index in 0..<getVideoDetails.count{
            upcomingDownloadMemory += Int64(getVideoDetails[index].fileSize ?? "0") ?? 0
        }
        
        // 300 MB Free space left
        let remainingMemory = systemFreeSpace - upcomingDownloadMemory - (300 * 1000 * 1000)
        
        if remainingMemory > currentFileSize{
            return true
        }
        
        return false
        
    }
}


public enum EntityNames: String{
    case ContentDetailsEntity, CurrentDownloadEntity, SubtitleDetailsEntity, VideoDetailsEntity,AccessPeriodEntity
    var value : String {
        switch self {
        case .ContentDetailsEntity: return "ContentDetailsEntity"
        case .CurrentDownloadEntity: return "CurrentDownloadEntity"
        case .SubtitleDetailsEntity: return "SubtitleDetailsEntity"
        case .VideoDetailsEntity: return "VideoDetailsEntity"
        case .AccessPeriodEntity: return "AccessPeriodEntity"
            
        }
    }
}

public enum DownloadStatus{
    static let downloading = "downloading"
    static let pending     = "pending"
    static let paused      = "paused"
    static let downloaded  = "downloaded"
}

public enum VideoType{
    static let drm        = "drm"
    static let nonDRM     = "nonDRM"
    static let audio      = "audio"
    static let document   = "document"
}

public enum DownloadDirectory{
    static let videos = MuviDownloadUtility.documentDirectoryURL?.appendingPathComponent("videos")
    static let subtitles = MuviDownloadUtility.documentDirectoryURL?.appendingPathComponent("subtitles")
    static let images = MuviDownloadUtility.documentDirectoryURL?.appendingPathComponent("images")
    static let tokens = MuviDownloadUtility.documentDirectoryURL?.appendingPathComponent(".tokens")
}


extension NSManagedObjectContext{
    func saveContext(){
        do{
            try save()
        }
        catch{
            print("Not save")
        }
    }
}


extension URL{
    var isExist: Bool {
        let path = self.path
        return FileManager.default.fileExists(atPath: path)
    }
    
    func createFolder(folderName: String){
        
        let folderPath = (MuviDownloadUtility.documentDirectory ?? "") + "/\(folderName)"
        if !FileManager.default.fileExists(atPath: folderPath) {
            try! FileManager.default.createDirectory(atPath: folderPath, withIntermediateDirectories: true, attributes: nil)
            print("\(folderPath) created successfully.")
        }
    }
    
    func deleteFile(){
        do{
            if FileManager.default.fileExists(atPath: self.path){
                guard let isDir = (try self.resourceValues(forKeys: [.isDirectoryKey])).isDirectory else { return }
                if !isDir{
                    let _ = try FileManager.default.removeItem(at: self)
                }
                
            }else{
                print("Cannot find file")
            }
            
        }catch{
            print("Cannot delete file")
        }
    }
    
//    var fileSize: Int? {
//        let value = try? resourceValues(forKeys: [.fileSizeKey])
//        return value?.fileSize
//    }
    
    //  Converted to Swift 5.2 by Swiftify v5.2.23024 - https://swiftify.com/
    var fileSize: Int? {

        var size = 0

        guard let enumerator = FileManager.default.enumerator(at: self, includingPropertiesForKeys: nil, options: FileManager.DirectoryEnumerationOptions(rawValue: 0), errorHandler: nil) else {return size}
        for url in enumerator {
            guard let url = url as? URL else {
                continue
            }
            // Get values
            var resourceValues: [URLResourceKey : Any]? = nil
            do {
                resourceValues = try (url as NSURL).resourceValues(forKeys: [.isRegularFileKey, .fileAllocatedSizeKey, .nameKey])
            } catch {
            }

            // Skip unregular files
            let isRegularFile = (resourceValues?[URLResourceKey.isRegularFileKey] as? NSNumber)?.boolValue ?? false
            if !isRegularFile {
                continue
            }

            let fileAllocatedSize = (resourceValues?[URLResourceKey.fileAllocatedSizeKey] as? NSNumber)?.uint64Value ?? 0

            size += Int(fileAllocatedSize)
        }

        return size
    }
}
