//
//  NotificationViewController.swift
//  NCE
//
//  Created by Anshuman Das on 01/08/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import UserNotifications
import UserNotificationsUI

class NotificationViewController: UIViewController, UNNotificationContentExtension {

    @IBOutlet var notificationImage: UIImageView!
    
    // Update notification image width and height
    override var preferredContentSize: CGSize {
        get {
            return CGSize(width: UIScreen.main.bounds.width, height: 100)
        }
        set {
            super.preferredContentSize = newValue
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any required interface initialization here.
    }
    
    func didReceive(_ notification: UNNotification) {
        // Process any custom data or attachments. Here we are processing image
        if let attachment = notification.request.content.attachments.first, attachment.url.startAccessingSecurityScopedResource() {
            let imageData = try? Data(contentsOf: attachment.url)
            self.notificationImage.image = UIImage(data: imageData!)
            self.notificationImage.contentMode = .scaleAspectFill
            attachment.url.stopAccessingSecurityScopedResource()
        }
        else {
            self.notificationImage.image = UIImage(named: "default-aod-img-blank")
            self.notificationImage.contentMode = .scaleAspectFit
        }
    }
    
    func didReceive(_ response: UNNotificationResponse, completionHandler completion: @escaping (UNNotificationContentExtensionResponseOption) -> Void) {
        // Handle user interaction with the notification (optional)
        completion(.dismissAndForwardAction)
    }

}
