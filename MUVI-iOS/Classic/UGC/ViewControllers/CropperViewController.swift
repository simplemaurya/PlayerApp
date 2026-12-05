//
//  CropperViewController.swift
//
//  Created by Artem Krachulov.
//  Copyright (c) 2016 Artem Krachulov. All rights reserved.
//  Website: http://www.artemkrachulov.com/
//

import UIKit
//import AKImageCropperView

final class CropperViewController: UIViewController {
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    //    //variable for dismiss
    //    var comingfrom = ""
    
    //  MARK: - Properties
    
    var image: UIImage!
    
    // MARK: - Connections:
    
    // MARK: -- Outlets
    var comingForBanner = false
    var categoryText = ""
    var contentName = ""
    var contentDescription = ""
    private var cropView: AKImageCropperView {
        return cropViewProgrammatically ?? cropViewStoryboard
    }
    
    @IBOutlet weak var cropViewStoryboard: AKImageCropperView!
    private var cropViewProgrammatically: AKImageCropperView!
    
    @IBOutlet weak var overlayActionView: UIView!
    
    @IBOutlet weak var navigationView: UIView!
    
    // MARK: -- Actions
    
    @IBAction func backAction(_ sender: AnyObject) {
        
        guard !cropView.isEdited else {
            
            let alertController = UIAlertController(title: "Warning!", message:
                "All changes will be lost.", preferredStyle: UIAlertController.Style.alert)
            
            alertController.addAction(UIAlertAction(title: "Yes", style: UIAlertAction.Style.cancel, handler: { _ in
                
                _ = self.navigationController?.popViewController(animated: true)
                self.dismiss(animated: false, completion: nil)
            }))
            
            alertController.addAction(UIAlertAction(title: "No", style: UIAlertAction.Style.default, handler: nil))
            
            present(alertController, animated: true, completion: nil)
            return
        }
        
        // _ = navigationController?.popViewController(animated: true)
        dismiss(animated: true, completion: nil)
    }
    
    @IBAction func cropRandomAction(_ sender: AnyObject) {
        
        //        cropView.setCropRectAnin(CGRect(x: 50, y: 200, width: 100, height: 100))
        
        
        /*
         let randomWidth = max(UInt32(cropView.configuration.cropRect.minimumSize.width), arc4random_uniform(UInt32(cropView.scrollView.frame.size.width)))
         let randomHeight = max(UInt32(cropView.configuration.cropRect.minimumSize.height), arc4random_uniform(UInt32(cropView.scrollView.frame.size.height)))
         let offsetX = CGFloat(arc4random_uniform(UInt32(cropView.scrollView.frame.size.width) - randomWidth))
         let offsetY = CGFloat(arc4random_uniform(UInt32(cropView.scrollView.frame.size.height) - randomHeight))
         
         cropView.cropRect(CGRectMake(offsetX, offsetY, CGFloat(randomWidth), CGFloat(randomHeight)))*/
    }
    
    //    @IBAction func randomImageAction(_ sender: AnyObject) {
    //        let images = Constants.images.flatMap { $0 }
    //        cropView.image = UIImage(named: images[Int(arc4random_uniform(UInt32(images.count)))])
    //        angle = 0.0
    //    }
    var cropImage: UIImage!
    @IBAction func cropImageAction(_ sender: AnyObject) {
        guard let image = self.cropView.croppedImage
            
            else {
                
                return
        }
        //          let imageDefaults = UserDefaults.standard
        //          imageDefaults.setImage(image: image, forKey: "imageDefaultsPoster")
        //        self.dismiss(animated: true) {
        //                        self.dismiss(animated: true, completion: nil)
        //                    }
        if self.comingForBanner {
//            let uploadContentViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "UploadContentViewController") as! UploadContentViewController
//            let nvc: ActionBarNavController = ActionBarNavController(rootViewController: uploadContentViewController)
//            uploadContentViewController.cropImage = image
//            uploadContentViewController.comingfrom = "fromcroppervc"
//            uploadContentViewController.localContentName = self.contentName
//            uploadContentViewController.localContentDescription = self.contentDescription
//            uploadContentViewController.localContentCategory = self.categoryText
            let imageDefaults = UserDefaults.standard
            imageDefaults.setImage(image: image, forKey: "imageDefaultsBanner")
             NotificationCenter.default.post(name: Notification.Name(rawValue: "contentValueAfterimageSet"), object: nil)
          self.dismiss(animated: true, completion: nil)
//            nvc.modalPresentationStyle = .fullScreen
//
//         self.present(nvc, animated: true, completion: nil)
        }
        else{
//            let uploadContentViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "UploadContentViewController") as! UploadContentViewController
//            let nvc: ActionBarNavController = ActionBarNavController(rootViewController: uploadContentViewController)
//            uploadContentViewController.cropImage = image
//            uploadContentViewController.comingfrom = "fromcroppervc"
//            uploadContentViewController.localContentName = self.contentName
//            uploadContentViewController.localContentDescription = self.contentDescription
//            uploadContentViewController.localContentCategory = self.categoryText
            let imageDefaults = UserDefaults.standard
            imageDefaults.setImage(image: image, forKey: "imageDefaultsPoster")

            NotificationCenter.default.post(name: Notification.Name(rawValue: "contentValueAfterimageSet"), object: nil)
            self.dismiss(animated: true, completion: nil)
//           nvc.modalPresentationStyle = .fullScreen
//            self.present(nvc, animated: true, completion: nil)
        }
        
        //        self.dismiss(animated: true) {
        //            self.dismiss(animated: true, completion: nil)
        //        }
        
        
        
    }
    
    @IBAction func showHideOverlayAction(_ sender: AnyObject) {
        
        if cropView.isOverlayViewActive {
            
            cropView.hideOverlayView(animationDuration: 0.3)
            
            UIView.animate(withDuration: 0.3, delay: 0, options: UIView.AnimationOptions.curveLinear, animations: {
                self.overlayActionView.alpha = 0
                
            }, completion: nil)
            
        } else {
            
            cropView.showOverlayView(animationDuration: 0.3)
            
            UIView.animate(withDuration: 0.3, delay: 0.3, options: UIView.AnimationOptions.curveLinear, animations: {
                self.overlayActionView.alpha = 1
                
            }, completion: nil)
            
        }
    }
    
    var angle: Double = 0.0
    
    @IBAction func rotateAction(_ sender: AnyObject) {
        
        angle += Double.pi / 2
        
        cropView.rotate(angle, withDuration: 0.3, completion: { _ in
            
            if self.angle == 2 * Double.pi {
                self.angle = 0.0
            }
        })
    }
    
    @IBAction func resetAction(_ sender: AnyObject) {
        
        cropView.reset(animationDuration: 0.3)
        angle = 0.0
    }
    
    // MARK: -  Life Cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationController?.isNavigationBarHidden = true
        
        // Programmatically initialization
        
        /*
         cropViewProgrammatically = AKImageCropperView()
         */
        
        // iPhone 4.7"
        
        
        //        cropViewProgrammatically = AKImageCropperView(frame: CGRect(x: 0, y: 20.0, width: 280.0, height: 400.0))
        //        view.addSubview(cropViewProgrammatically)
        
        
        // with constraints
        
        /*
         cropViewProgrammatically = AKImageCropperView()
         cropViewProgrammatically.translatesAutoresizingMaskIntoConstraints = false
         view.addSubview(cropViewProgrammatically)
         
         if #available(iOS 9.0, *) {
         
         cropViewProgrammatically.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
         cropViewProgrammatically.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
         topLayoutGuide.bottomAnchor.constraint(equalTo: cropViewProgrammatically.topAnchor).isActive = true
         cropViewProgrammatically.bottomAnchor.constraint(equalTo: navigationView.topAnchor).isActive = true
         
         } else {
         
         for attribute: NSLayoutAttribute in [.top, .left, .bottom, .right] {
         
         var toItem: Any?
         var toAttribute: NSLayoutAttribute!
         
         if attribute == .top {
         
         toItem = topLayoutGuide
         toAttribute = .bottom
         
         } else if attribute == .bottom {
         
         toItem = navigationView
         toAttribute = .top
         } else {
         toItem = view
         toAttribute = attribute
         }
         
         view.addConstraint(
         NSLayoutConstraint(
         item: cropViewProgrammatically,
         attribute: attribute,
         relatedBy: NSLayoutRelation.equal,
         toItem: toItem,
         attribute: toAttribute,
         multiplier: 1.0, constant: 0))
         }
         }
         */
        
        
        // Inset for overlay action view
        
        /*
         cropView.overlayView?.configuraiton.cropRectInsets.bottom = 50
         */
        
        // Custom overlay view configuration
        
        /*
         var customConfiguraiton = AKImageCropperCropViewConfiguration()
         customConfiguraiton.cropRectInsets.bottom = 50
         cropView.overlayView = CustomImageCropperOverlayView(configuraiton: customConfiguraiton)
         */
        
        cropView.delegate = self
        cropView.image = image
        //cropViewOutlet.image = image
        // cropView.delegate = self;
        // cropView.overlayView?.cropRect.origin.y = 100
        cropView.showOverlayView(animationDuration: 0.3)
        
        if self.comingForBanner {
            let ratioWidth = self.appD.bannerWidth
            let ratioHeight = self.appD.bannerHeight
            cropView.overlayView?.fixedRatio(ratioX: CGFloat(ratioWidth), ratioY: CGFloat(ratioHeight))
        }
        else{
            let ratioWidth = self.appD.posterWidth
            let ratioHeight = self.appD.posterHeight
            cropView.overlayView?.fixedRatio(ratioX: CGFloat(ratioWidth), ratioY: CGFloat(ratioHeight))
        }
        
        //        cropView.overlayView?.cropRect.size.width = 280
        //        cropView.overlayView?.cropRect.size.height = 400
        
        
    }
}

//  MARK: - AKImageCropperViewDelegate

extension CropperViewController: AKImageCropperViewDelegate {
    
    func imageCropperViewDidChangeCropRect(view: AKImageCropperView, cropRect rect: CGRect) {
        //        print("New crop rectangle: \(rect)")
    }
    
}

extension UserDefaults {
    func imageForKey(key: String) -> UIImage? {
        var image: UIImage?
        if let imageData = data(forKey: key) {
            image = NSKeyedUnarchiver.unarchiveObject(with: imageData) as? UIImage
        }
        return image
    }
    func setImage(image: UIImage?, forKey key: String) {
        var imageData: NSData?
        if let image = image {
            imageData = NSKeyedArchiver.archivedData(withRootObject: image) as NSData?
        }
        set(imageData, forKey: key)
    }
}
