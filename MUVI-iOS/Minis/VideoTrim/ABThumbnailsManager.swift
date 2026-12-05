//
//  ABThumbnailsManager.swift
//  Sapphire
//
//  Created by Anshuman Das on 18/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit
import AVFoundation

class ABThumbnailsManager: NSObject {
    
    var thumbnailViews = [UIImageView]()

    private func addImagesToView(images: [UIImage], view: UIView){
        
        self.thumbnailViews.removeAll()
        var xPos: CGFloat = 0.0
        var width: CGFloat = 0.0
        for image in images{
            DispatchQueue.main.async {
                if xPos + view.frame.size.height < view.frame.width{
                    width = view.frame.size.height
                }else{
                    width = view.frame.size.width - xPos
                }
                
                let imageView = UIImageView(image: image)
                imageView.alpha = 0
                imageView.contentMode = UIView.ContentMode.scaleAspectFill
                imageView.clipsToBounds = true
                imageView.frame = CGRect(x: xPos + 1.0,
                                         y: 0.0,
                                         width: width - 1.0,
                                         height: view.frame.size.height)
                self.thumbnailViews.append(imageView)
                
                // TODO :- add separator line between thumbnails
                // Dheeraj
                
//                let progressBarImageView = UIImageView(image: UIImage(named: "minis_progress_bar"))
//                progressBarImageView.alpha = 0
//                progressBarImageView.contentMode = UIView.ContentMode.scaleAspectFill
//                progressBarImageView.clipsToBounds = true
//                progressBarImageView.frame = CGRect(x: xPos + width - 1.0,
//                                                    y: 0.0,
//                                                    width: 1.0,
//                                                    height: view.frame.size.height)
//                self.thumbnailViews.append(progressBarImageView)

                
                view.addSubview(imageView)
//                view.addSubview(progressBarImageView)
                UIView.animate(withDuration: 0.2, animations: {() -> Void in
                    imageView.alpha = 1.0
//                    progressBarImageView.alpha = 1.0
                })
//                view.sendSubviewToBack(progressBarImageView)
                view.sendSubviewToBack(imageView)
                xPos = xPos + view.frame.size.height
            }
        }
    }
    
    private func thumbnailCount(inView: UIView) -> Int{
        let num = Double(inView.frame.size.width) / Double(inView.frame.size.height)
        return Int(ceil(num))
    }
    
    func updateThumbnails(view: UIView, videoURL: URL, duration: Float64) -> [UIImageView]{
        
        for view in self.thumbnailViews{
            DispatchQueue.main.async {
                view.removeFromSuperview()
            }
        }
        
        var thumbnails = [UIImage]()
        var offset: Float64 = 0
        let imagesCount = self.thumbnailCount(inView: view)
        
        for i in 0..<imagesCount{
            let thumbnail = ABVideoHelper.thumbnailFromVideo(videoUrl: videoURL,
                                                             time: CMTimeMake(value: Int64(offset), timescale: 1))
            offset = Float64(i) * (duration / Float64(imagesCount))
            thumbnails.append(thumbnail)
        }
        self.addImagesToView(images: thumbnails, view: view)
        return self.thumbnailViews
    }
}
