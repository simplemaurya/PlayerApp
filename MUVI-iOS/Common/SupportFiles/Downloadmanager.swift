import AVFoundation
import Foundation
class Downloadmanager:NSObject {

static var shared = Downloadmanager()
private var config: URLSessionConfiguration!
private var downloadSession: AVAssetDownloadURLSession!
//var mesiaSelectionmap = [AVAssetDownloadTask : AVMediaSelection]()

override private init() {
    super.init()
    config = URLSessionConfiguration.background(withIdentifier: "\(Bundle.main.bundleIdentifier!).background")
    downloadSession = AVAssetDownloadURLSession(configuration: config, assetDownloadDelegate: self, delegateQueue: OperationQueue.main)
}
    func setupAssetDownload1(_ url: URL){
        let options = [AVURLAssetAllowsCellularAccessKey: false]

        let asset = AVURLAsset(url: url, options: options)

        // Create new AVAssetDownloadTask for the desired asset
        let downloadTask = downloadSession.makeAssetDownloadTask(asset: asset,
                                                                 assetTitle: "Test Download123",
                                                                 assetArtworkData: nil,
                                                                 options: [AVAssetDownloadTaskMinimumRequiredMediaBitrateKey: 45000]
                                                                 
)
        // Start task and begin download
        downloadTask?.resume()
    }
    func setupAssetDownload(_ url: URL) {
    let options = [AVURLAssetAllowsCellularAccessKey: false]

    let asset = AVURLAsset(url: url, options: options)

    // Create new AVAssetDownloadTask for the desired asset
    let downloadTask = downloadSession.makeAssetDownloadTask(asset: asset,
                                                             assetTitle: "Dual Download test",
                                                             assetArtworkData: nil,
                                                             options: [AVAssetDownloadTaskMinimumRequiredMediaBitrateKey: 258157])
        //258157
    // Start task and begin download
    downloadTask?.resume()
}

func restorePendingDownloads() {
    // Grab all the pending tasks associated with the downloadSession
    downloadSession.getAllTasks { tasksArray in
        // For each task, restore the state in the app
        for task in tasksArray {
            guard let downloadTask = task as? AVAssetDownloadTask else { break }
            // Restore asset, progress indicators, state, etc...
            let asset = downloadTask.urlAsset
            downloadTask.resume()
        }
    }
}

func playOfflineAsset() -> AVURLAsset? {
    guard let assetPath = UserDefaults.standard.value(forKey: "assetPath") as? String else {
        // Present Error: No offline version of this asset available
        return nil
    }
    let baseURL = URL(fileURLWithPath: NSHomeDirectory())
    let assetURL = baseURL.appendingPathComponent(assetPath)
    let asset = AVURLAsset(url: assetURL)
    if let cache = asset.assetCache, cache.isPlayableOffline {
        return asset
        // Set up player item and player and begin playback
    } else {
        return  nil
        // Present Error: No playable version of this asset exists offline
    }
}

func getPath() -> String {
    return UserDefaults.standard.value(forKey: "assetPath") as? String ?? ""
}

func deleteOfflineAsset() {
    do {
        let userDefaults = UserDefaults.standard
        if let assetPath = userDefaults.value(forKey: "assetPath") as? String {
            let baseURL = URL(fileURLWithPath: NSHomeDirectory())
            let assetURL = baseURL.appendingPathComponent(assetPath)
            try FileManager.default.removeItem(at: assetURL)
            userDefaults.removeObject(forKey: "assetPath")
        }
    } catch {
        print("An error occured deleting offline asset: \(error)")
    }
}
}

extension Downloadmanager: AVAssetDownloadDelegate {
    func urlSession(_ session: URLSession, assetDownloadTask: AVAssetDownloadTask, didLoad timeRange: CMTimeRange, totalTimeRangesLoaded loadedTimeRanges: [NSValue], timeRangeExpectedToLoad: CMTimeRange) {
        var percentComplete = 0.0
        // Iterate through the loaded time ranges
        for value in loadedTimeRanges {
        // Unwrap the CMTimeRange from the NSValue
        let loadedTimeRange = value.timeRangeValue
        // Calculate the percentage of the total expected asset duration
        percentComplete += loadedTimeRange.duration.seconds / timeRangeExpectedToLoad.duration.seconds
    }
        percentComplete *= 100

    debugPrint("Progress \( assetDownloadTask) \(percentComplete)")

    let params = ["percent": percentComplete]
    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "completion"), object: nil, userInfo: params)
    // Update UI state: post notification, update KVO state, invoke callback, etc.
}

func urlSession(_ session: URLSession, assetDownloadTask: AVAssetDownloadTask, didFinishDownloadingTo location: URL) {
    // Do not move the asset from the download location
    UserDefaults.standard.set(location.relativePath, forKey: "assetPath")
}

func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
    debugPrint("Download finished: \(location)")
}
//func urlSession(_ session: URLSession, assetDownloadTask: AVAssetDownloadTask, didResolve resolvedMediaSelection: AVMediaSelection) {
//        // Store away for later retrieval when main asset download is complete
//            // mediaSelectionMap is defined as: [AVAssetDownloadTask : AVMediaSelection]()
//            mesiaSelectionmap[assetDownloadTask] = resolvedMediaSelection
//    }
func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
//    guard error == nil else { return }
//       guard let task = task as? AVAssetDownloadTask else { return }
//
//       // Determine the next available AVMediaSelectionOption to download
//       let mediaSelectionPair = nextMediaSelection(task.urlAsset)
//
//       // If an undownloaded media selection option exists in the group...
//       if let group = mediaSelectionPair.mediaSelectionGroup,
//          let option = mediaSelectionPair.mediaSelectionOption {
//
//           // Exit early if no corresponding AVMediaSelection exists for the current task
//           guard let originalMediaSelection = mesiaSelectionmap[task] else { return }
//
//           // Create a mutable copy and select the media selection option in the media selection group
//           let mediaSelection = originalMediaSelection.mutableCopy() as! AVMutableMediaSelection
//           mediaSelection.select(option, in: group)
//
//           // Create a new download task with this media selection in its options
//           let options = [AVAssetDownloadTaskMediaSelectionKey: mediaSelection]
//           let task = downloadSession.makeAssetDownloadTask(asset: task.urlAsset,
//                                                            assetTitle: "Test",
//                                                            assetArtworkData: nil,
//                                                            options: options)
//
//           // Start media selection download
//           task?.resume()
//
//       } else {
//           // All media selection downloads complete
//       }
   

    //======
    debugPrint("Task completed: \(task), error: \(String(describing: error))")

    guard error == nil else { return }
    guard let task = task as? AVAssetDownloadTask else { return }

    print("DOWNLOAD: FINISHED")
}
//    func nextMediaSelection(_ asset: AVURLAsset) -> (mediaSelectionGroup: AVMediaSelectionGroup?,
//                                                     mediaSelectionOption: AVMediaSelectionOption?) {
//
//        // If the specified asset has not associated asset cache, return nil tuple
//        guard let assetCache = asset.assetCache else {
//            return (nil, nil)
//        }
//
//        // Iterate through audible and legible characteristics to find associated groups for asset
//        for characteristic in [AVMediaCharacteristic.audible, AVMediaCharacteristic.legible] {
//
//            if let mediaSelectionGroup = asset.mediaSelectionGroup(forMediaCharacteristic: characteristic) {
//
//                // Determine which offline media selection options exist for this asset
//                let savedOptions = assetCache.mediaSelectionOptions(in: mediaSelectionGroup)
//
//                // If there are still media options to download...
//                if savedOptions.count < mediaSelectionGroup.options.count {
//                    for option in mediaSelectionGroup.options {
//                        if !savedOptions.contains(option) {
//                            // This option hasn't been downloaded. Return it so it can be.
//                            return (mediaSelectionGroup, option)
//                        }
//                    }
//                }
//            }
//        }
//        // At this point all media options have been downloaded.
//        return (nil, nil)
//    }
}
