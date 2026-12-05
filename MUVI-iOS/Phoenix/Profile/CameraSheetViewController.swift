//
//  CameraSheetViewController.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 24/01/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Photos
import PhotosUI

protocol PickerViewDelegate: AnyObject{
    func imagePicked(image:UIImage)
    func closeButtonTapped()
}

class CameraSheetViewController: UIViewController {

    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var profilePhotoLbl: UILabel!
    @IBOutlet weak var cameraButton: UIButton!
    @IBOutlet weak var cameraLbl: UILabel!
    @IBOutlet weak var galleryButton: UIButton!
    @IBOutlet weak var galleryLbl: UILabel!
    weak var delegate : PickerViewDelegate?
    private var croppingStyle = CropViewCroppingStyle.default
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.bottomView.backgroundColor = .placeHolderColor()
        setupButton()
        setUpLabel()
        // Do any additional setup after loading the view.
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.delegate?.closeButtonTapped()
    }
    
    func setupButton(){
        cameraButton.layer.cornerRadius = cameraButton.frame.size.height/2
        cameraButton.backgroundColor = UIColor.tabBarColor().withAlphaComponent(0.3)
        cameraButton.tintColor = UIColor.textColor()
        galleryButton.layer.cornerRadius = cameraButton.frame.size.height/2
        galleryButton.backgroundColor = UIColor.tabBarColor().withAlphaComponent(0.3)
        galleryButton.tintColor = UIColor.textColor()
    }
    
    func setUpLabel(){
        profilePhotoLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.PROFILE_PHOTO),font: UIFont.lblBold().withSize(18),textColor: UIColor.textColor(),textAlignment: .left)
        cameraLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.CAMERA),font: UIFont.lblNormal().withSize(16),textColor: UIColor.textColor(),textAlignment: .left)
        galleryLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.GALLERY),font: UIFont.lblNormal().withSize(16),textColor: UIColor.textColor(),textAlignment: .left)
    }
    
    @IBAction func closeAction(_ sender: Any) {
        
        print("pressed .....")
        self.view.removeFromSuperview()
    }
    
    @IBAction func cameraAction(_ sender: Any) {
        if UIImagePickerController.isSourceTypeAvailable(UIImagePickerController.SourceType.camera){
            print("Button capture")
            
            let image = UIImagePickerController()
            image.delegate = self
            image.sourceType = UIImagePickerController.SourceType.camera
            image.allowsEditing = false
            
            self.present(image, animated: true, completion: nil)
        }
    }
    
    @IBAction func galleryAction(_ sender: Any) {
        if #available(iOS 14.0, *) {
            var configuration = PHPickerConfiguration()
            configuration.filter = .images
            let picker = PHPickerViewController(configuration: configuration)
            picker.delegate = self
            self.present(picker,animated: true)
        } else {
            if UIImagePickerController.isSourceTypeAvailable(UIImagePickerController.SourceType.photoLibrary){
                 let imagePicker = UIImagePickerController()
                 imagePicker.delegate = self
                 imagePicker.allowsEditing = false
                 imagePicker.sourceType = UIImagePickerController.SourceType.photoLibrary
                 self.present(imagePicker, animated: true, completion: nil)
               }
            // Fallback on earlier versions
        }
    }
    
    
//    func isPhotosAuthorized() {
//
//        PHPhotoLibrary.requestAuthorization({ isAuthorized in
//            if isAuthorized == .authorized { } else {
//                let noPermissionAlert = MuviMedia.shared.showAlertForNoPermissions(.photos, with: self.closeBtnAction)
//                DispatchQueue.main.async {
//                    self.present(noPermissionAlert, animated: true)
//                }
//            }
//        })
//
//    }
}

extension CameraSheetViewController:UIImagePickerControllerDelegate,UINavigationControllerDelegate{
    
    func imagePickerController(picker: UIImagePickerController!, didFinishPickingImage image: UIImage!, editingInfo: NSDictionary!){
        print("i've got an image");
    }
    
    //MARK:- UIImagePickerViewDelegate.
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            self.view.removeFromSuperview()
            self.dismiss(animated: true) { [weak self] in

                guard let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage else { return }
                //Setting image to your image view
                  let cropViewController = CropViewController(croppingStyle: .default, image: image)
                  cropViewController.delegate = self
                  cropViewController.customAspectRatio = (CGSize(width: 100, height: 100))
                  self?.present(cropViewController, animated: true, completion: nil)
                }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true, completion: nil)
            self.view.removeFromSuperview()
    }
}

extension CameraSheetViewController:PHPickerViewControllerDelegate{
    @available(iOS 14.0, *)
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        dismiss(animated: true)
        self.view.removeFromSuperview()
        let itemProvider = results.first?.itemProvider
        if let itemProvider = itemProvider,itemProvider.canLoadObject(ofClass: UIImage.self){
            itemProvider.loadObject(ofClass: UIImage.self) { image, error in
                if let image = image as? UIImage{
                    DispatchQueue.main.async {
                        let cropViewController = CropViewController(croppingStyle: .default, image: image)
                        cropViewController.delegate = self
                        cropViewController.customAspectRatio = (CGSize(width: 100, height: 100))
                        self.present(cropViewController, animated: true, completion: nil)
                    }
                }
            }
        }
    }
}

extension CameraSheetViewController:CropViewControllerDelegate{
    
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
            // 'image' is the newly cropped version of the original image
        print(image)
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]

        // Create URL
        let url = documents.appendingPathComponent("image.png")

        // Convert to Data
        if let data = image.pngData() {
            do {
                try data.write(to: url)
            } catch {
                print("Unable to Write Image Data to Disk")
            }
        }
        self.dismiss(animated: true) { [weak self] in
            self?.delegate?.imagePicked(image: image)
         }
        }
}
