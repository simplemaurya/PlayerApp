//
//  NotificationService.swift
//  NSE
//
//  Created by Anshuman Das on 01/08/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UserNotifications

class NotificationService: UNNotificationServiceExtension {

    var contentHandler: ((UNNotificationContent) -> Void)?
    var bestAttemptContent: UNMutableNotificationContent?

    override func didReceive(_ request: UNNotificationRequest, withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void) {
        self.contentHandler = contentHandler
        bestAttemptContent = (request.content.mutableCopy() as? UNMutableNotificationContent)
        
        // Modify the notification content
        if let bestAttemptContent = bestAttemptContent {
            bestAttemptContent.title = "\(bestAttemptContent.title)"
            bestAttemptContent.body = "\(bestAttemptContent.body)"
            bestAttemptContent.categoryIdentifier = "cms_driven_notification"
            
            // Fetch notification image
            if let fcmOptions = bestAttemptContent.userInfo[AnyHashable("fcm_options")] as? [String:Any],
               let imageURLString = fcmOptions["image"] as? String, let imageURL = URL(string: imageURLString) {
                
                // Download notification image
                self.downloadImage(from: imageURL) { (attachment) in
                    if let attachment = attachment {
                        bestAttemptContent.attachments = [attachment]
                    }
                    contentHandler(bestAttemptContent)
                }
            }
            else {
                contentHandler(bestAttemptContent)
            }
        }
    }
    
    override func serviceExtensionTimeWillExpire() {
        // Called just before the extension will be terminated by the system.
        // Use this as an opportunity to deliver your "best attempt" at modified content, otherwise the original push payload will be used.
        if let contentHandler = contentHandler, let bestAttemptContent =  bestAttemptContent {
            contentHandler(bestAttemptContent)
        }
    }
    
    private func downloadImage(from url: URL, completion: @escaping (UNNotificationAttachment?) -> Void) {
        URLSession.shared.downloadTask(with: url) { (temporaryURL, response, error) in
            guard let temporaryURL = temporaryURL else {
                completion(nil)
                return
            }

            let fileManager = FileManager.default
            // Create a unique identifier
            let attachmentID = UUID().uuidString + ".png"
            // Move downloaded file to app's temporary directory
            let localURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(attachmentID)

            do {
                try fileManager.moveItem(at: temporaryURL, to: localURL)
                let attachment = try UNNotificationAttachment(identifier: attachmentID, url: localURL, options: nil)
                completion(attachment)
            } catch {
                print("Failed to save image attachment: \(error.localizedDescription)")
                completion(nil)
            }
        }.resume()
    }

}
