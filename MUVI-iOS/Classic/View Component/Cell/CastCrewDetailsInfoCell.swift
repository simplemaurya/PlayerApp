//
//  CastCrewDetailsInfoCell.swift
//
//
//  Created by MUVI on 07/07/17.
//
//

import Foundation
import UIKit
import CoreImage.CIFilterBuiltins
class CastCrewDetailsInfoCell: UITableViewCell
{
    @IBOutlet weak var castImage: UIImageView!

   
    @IBOutlet weak var castbckground: UIImageView!
    
    @IBOutlet weak var followButton: UIButton!
    @IBOutlet weak var castName: UILabel!
    
    @IBOutlet weak var backButton: UIButton!
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.followButton.isHidden = true
        
        self.castName.textColor = UIColor.textColor()
        
        self.backgroundColor = UIColor.clear
        self.castName.font = UIFont.castName().withSize(22)
        self.castName.numberOfLines = 2
        self.castName.translatesAutoresizingMaskIntoConstraints = false
        self.castName.lineBreakMode = .byWordWrapping
       
        self.followButton.backgroundColor = UIColor.buttonColor()
        self.followButton.titleLabel?.textColor = UIColor.buttonTextColor()
        self.followButton.titleLabel?.font = UIFont.trailerButton()
        
        self.followButton.clipsToBounds = true
        
        self.castImage.layer.cornerRadius = 8
        self.castImage.layer.borderWidth = 1
        self.castImage.layer.borderColor = UIColor.navBarColor().cgColor
        self.castImage.contentMode = .scaleAspectFill
        
        let darkBlur = UIBlurEffect(style: .regular)
        let blurView = UIVisualEffectView(effect: darkBlur)
        blurView.frame = castbckground.bounds
        blurView.alpha = 0.95
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        castbckground.addSubview(blurView)
        castbckground.contentMode = .scaleAspectFill
        
        /// Overlay
        
        let gradient = CAGradientLayer()
//        gradient.frame = castbckground.bounds
        gradient.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: castbckground.bounds.height)
        let startColor = UIColor.black.withAlphaComponent(0.5)
        let middleColor = UIColor.black.withAlphaComponent(0.2)
        let endColor = UIColor.black.withAlphaComponent(0)
        gradient.colors = [startColor.cgColor, middleColor.cgColor, endColor.cgColor]
        castbckground.layer.insertSublayer(gradient, at: 1)
    }
    
    /// Adding blur effect using CoreImage
    func setBackgroundImage(image: UIImage) {
            
//            if #available(iOS 13.0, *){
//                let context = CIContext(options: nil)
//                let blurFilter = CIFilter.gaussianBlur()
//                blurFilter.inputImage = CIImage(image: image)
//    //            blurFilter.radius = 10
//
//                if let output = blurFilter.outputImage {
//                    if let cgimg = context.createCGImage(output, from: output.extent) {
//                        let processedImage = UIImage(cgImage: cgimg)
//                        // use your blurred image here
//                        castbckground.image = processedImage
//                    }
//                }
//            } else {
//                let context = CIContext(options: nil)
//                let currentFilter = CIFilter(name: "CIGaussianBlur")
//                let beginImage = CIImage(image: image)
//                currentFilter!.setValue(beginImage, forKey: kCIInputImageKey)
//    //            currentFilter!.setValue(10, forKey: kCIInputRadiusKey)
//
//                if let output = currentFilter?.outputImage {
//                    if let cgimg = context.createCGImage(output, from: output.extent) {
//                        let processedImage = UIImage(cgImage: cgimg)
//                        // use your blurred image here
//                        castbckground.image = processedImage
//                    }
//                }
//            }
        castbckground.image = image
        castbckground.contentMode = .scaleAspectFill
    }


}
