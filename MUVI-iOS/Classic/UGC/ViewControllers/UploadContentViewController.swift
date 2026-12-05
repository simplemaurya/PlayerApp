  //
 //  UploadContentViewController.swift
 //  MUVI-iOS
 //
 //  Created by Muvi on 06/06/18.
 //  Copyright © 2018 Muvi. All rights reserved.
 //

 import Foundation
 import UIKit
 //import ASToast
 //import NVActivityIndicatorView
 class  UploadContentViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, ActionBarNavControllerDelegate, UIGestureRecognizerDelegate, UITextFieldDelegate, UITextViewDelegate
 {
     @IBOutlet weak var contentName: UITextField!
     @IBOutlet weak var browseTopbaneer: UIButton!
     @IBOutlet weak var removeTopBanner: UIButton!
     
     @IBOutlet  weak var categoryArrow: UIButton!
     @IBOutlet weak var selectCategoryButton: UIButton!
     @IBOutlet weak var dropView: UIView!
     @IBOutlet weak var saveVideoButton: UIButton!
     @IBOutlet weak var videoBrowse: UIButton!
     @IBOutlet weak var videoUploadVIew: UIView!
     @IBOutlet weak var uploadVideoLable: UILabel!
     @IBOutlet weak var scrollView: UIScrollView!
     @IBOutlet weak var saveButton: UIButton!
     @IBOutlet weak var uploadBannerAction: UIButton!
     @IBOutlet weak var removeContentAction: UIButton!
     @IBOutlet weak var browseAction: UIButton!
     @IBOutlet weak var updatePoster: UIImageView!
     var posterImage:UIImageView =  UIImageView()
     @IBOutlet weak var story: UITextView!
     
     @IBOutlet weak var contentNameWarning: UILabel!
     @IBOutlet weak var contentView: UIView!
     @IBOutlet weak var drpoDownImage: UIImageView!
     @IBOutlet weak var catagoryDrpodown: UITextField!
     
     @IBOutlet weak var categoryWarning: UILabel!
     @IBOutlet weak var topBannerImage: UIImageView!
     @IBOutlet weak var topBannerLabel: UILabel!
     @IBOutlet weak var uploadPosterLabel: UILabel!
     @IBOutlet weak var categoryLabel: UILabel!
     @IBOutlet weak var uploadContentLabel: UILabel!
     var navController:ActionBarNavController!
     // used for checking menu show or hide
     var menuShow: Bool = false
    
     // used for left bar button
     var leftBarButton: ENMBadgedBarButtonItem?
     // used for notification count
     var noti_count = 0
     // used for notification
     var notify:String!
     // used for tap gesture recogniser
     var tapBGGesture: UITapGestureRecognizer!
     var imagePicker_view: ImagePicker!
     let appD = UIApplication.shared.delegate as! AppDelegate
     var button1: UIBarButtonItem!
     var button2: UIBarButtonItem!
     var searchButton: UIBarButtonItem!
     var permalink: String = ""
     var tilename: String = ""
     var picker:DownPicker!
     var categoryArray:[String] = [String]()
     var categoryIdArray:[String] = [String]()
     var imagePicker = UIImagePickerController()
     
     var cropImage: UIImage!
     var comingfrom : String = ""
     
     var categoryLists: [CategoryListModel] = [CategoryListModel]()
     var activityIndicator:NVActivityIndicatorView!
     var objectC = Controller()
     // var localPermalinkUGC = ""
     
     //    var imgefortopbanner = false
     //    var imageforupdateposter = false
     
     var localContentName = ""
     var localContentDescription = ""
     var localContentCategory = ""
     var stringValueGenre = ""
     var stringCategoryValue = ""
     var checkCategory = false
     var sizeOf = UserDefaults.standard.string(forKey: "size_of") ?? "Size of"
     var alertUtility = AlertUtility()
     @IBAction func removeBannerClicked(_ sender: Any) {
      //  self.drpoDownImage.backgroundColor = UIColor.posterImageBackgroundColor()
       // drpoDownImage.image = nil
         
         self.drpoDownImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(named: "bannerplaceholder.png"), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
             self.drpoDownImage.contentMode = .scaleAspectFit
         })
         UserDefaults.standard.removeObject(forKey: "imageDefaultsBanner")
     }
     
     @IBAction func RemovebtnCkicked(_ sender: Any) {
       //  self.updatePoster.backgroundColor = UIColor.posterImageBackgroundColor()
        // updatePoster.image = nil
         self.updatePoster.kf.setImage(with: URL(string: ""), placeholder: UIImage(named: "posterplaceholder.png"), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
             self.updatePoster.contentMode = .scaleAspectFit
         })
        
         UserDefaults.standard.removeObject(forKey: "imageDefaultsPoster")
     }
     @IBAction func browseTopbannerClicked(_ sender: Any) {
         self.isClickedForBanner = true
         self.appD.imgefortopbanner = "2"
 //        imagePicker_view.sourceType = .savedPhotosAlbum;
 //        imagePicker_view.allowsEditing = false
          self.selectImage = true
         self.imagePicker_view.present(from: sender as! UIView)
         //self.browseImageFromGalleryForTopbanner()
         
     }
     
     //    var rightBar:
     @objc override func viewDidLoad() {
         super.viewDidLoad()
         print("here 2")

          self.imagePicker_view = ImagePicker(presentationController: self, delegate: self)
         UserDefaults.standard.removeObject(forKey: "SavedCategoryArray")
         UserDefaults.standard.removeObject(forKey: "SavedCategoryName")
         // add navigation bar items
         self.navigationController?.navigationBar.isTranslucent = false
         self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
         if let con = UserDefaults.standard.string(forKey: "upload_content")
         {
             self.navigationItem.title = con
         }else{
             self.navigationItem.title = "Upload Content"
         }
         self.navController = (self.navigationController as? ActionBarNavController)
         self.navController.actionBarDelegate = self
         self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
         
         button1 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain,target: self , action: #selector(UploadContentViewController.dissmiss(_:)))
         navigationItem.setLeftBarButton(button1, animated: false)
         
         self.view.backgroundColor = UIColor.appbackgroundColor()
         self.updatePoster.kf.setImage(with: URL(string: ""), placeholder: UIImage(named: "posterplaceholder.png"), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
             
         })
         self.drpoDownImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(named: "bannerplaceholder.png"), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
             self.drpoDownImage.contentMode = .scaleAspectFit
         })
         //used for progress indicator view setup
         self.indicatorView()
        //used for Upload content page layout setup
         self.contentLayoutSetup()
         
         tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
         tapBGGesture.delegate = self
         tapBGGesture.numberOfTapsRequired = 1
         tapBGGesture.cancelsTouchesInView = false
         self.view.addGestureRecognizer(tapBGGesture)
         
         NotificationCenter.default.addObserver(self, selector: #selector(self.categoryValue(_:)), name: NSNotification.Name(rawValue: "categoryValue"), object: nil)
          NotificationCenter.default.addObserver(self, selector: #selector(self.contentValueAfterimageSet(_:)), name: NSNotification.Name(rawValue: "contentValueAfterimageSet"), object: nil)
         if self.categoryLists.count > 0 {
             for index:Int in 0  ..< self.categoryLists.count {
                 self.categoryArray.append(self.categoryLists[index].categoryName)
                 self.categoryIdArray.append(self.categoryLists[index].categoryId)
             }
         }
         _ = ""
         if self.localContentName != ""{
             self.contentName.text = self.localContentName
             
         }
     getCategoryList()
        
     }
     
    
     override var prefersHomeIndicatorAutoHidden: Bool {
         return true
     }
     // MARK: - Progress Indicator View Setup
     /// indicatorView : Used for adding Activity Indicator  view
     ///
     func indicatorView(){
         let rect = CGRect(
             origin: CGPoint(x: 0, y: 0),
             size: CGSize(width: 60,height: 60)
         )
         activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
         activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
         self.view.addSubview(activityIndicator)

     }
     
     // MARK: - Upload COntent layout setup
     /// contentLayoutSetup : Used for Upload COntent layout setup
     ///
     func contentLayoutSetup(){
         
         self.dropView.layer.cornerRadius = 5.0
         self.setAccessbilityIdentifier()
         self.contentNameUISetup()
         self.storyUISetUp()
         self.categoryUISetup()
         self.uploadPosterUISetup()
         self.uploadBannerUIsetup()
         self.saveButtonSetUp()
       
     }
     
     // MARK: - Accessbility Identifier
     /// setAccessbilityIdentifier : Used for set Accessbility Identifier for all UI content of Upload content page
     ///
     func setAccessbilityIdentifier(){
         
         self.navigationItem.accessibilityLabel = "page_title_upload_content"
         self.contentName.accessibilityIdentifier = "content_name_field"
         self.story.accessibilityIdentifier = "description"
         self.uploadPosterLabel.accessibilityIdentifier = "upload_poster"
         self.browseAction.accessibilityIdentifier = "browse_poster"
         self.removeContentAction.accessibilityIdentifier = "remove_poster"
         self.topBannerLabel.accessibilityIdentifier = "upload_banner"
         self.browseTopbaneer.accessibilityIdentifier = "browse_banner"
         self.removeTopBanner.accessibilityIdentifier = "remove_banner"
         self.saveButton.accessibilityIdentifier = "save_continue"
         
     }
     
     // MARK: - UI Setup
     /// contentNameUISetup : Used for set Content Name UI
     ///
     func contentNameUISetup(){
         
         self.contentName.attributedPlaceholder = NSAttributedString(string:UserDefaults.standard.string(forKey: "content_name")!, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
         self.contentName.backgroundColor = .white
         self.contentName.layer.borderColor = UIColor.textColor().cgColor
         self.contentName.layer.borderWidth = 1.0
         self.contentName.layer.cornerRadius = 5
         self.contentName.textColor = UIColor.black
         self.contentName.delegate = self
         self.contentName.font = UIFont.lblNormal()
         
     }
     /// storyUISetUp : Used for set Story/Description UI
     ///
     func storyUISetUp(){
         
         self.story.delegate = self
         self.story.font = UIFont.lblNormal()
         self.story.text = UserDefaults.standard.string(forKey: "content_description")!
         self.story.textColor = UIColor.hintcolor()
         self.story.backgroundColor = UIColor.white
         self.story.layer.borderColor = UIColor.textColor().cgColor
         self.story.layer.borderWidth = 1.0
         self.story.layer.cornerRadius = 5
         self.story.selectedTextRange = self.story.textRange(from: self.story.beginningOfDocument, to: self.story.beginningOfDocument)
         self.story.layer.cornerRadius = 5.0
         
     }
     
     /// categoryUISetup : Used for set Category section UI
     ///
     func categoryUISetup(){
         
         self.categoryArrow.setFATitleColor(color: UIColor.buttonColor())
         self.categoryArrow.setFAText(prefixText: "", icon: FAType.FAAngleRight,
                                      postfixText: "" , size: 25, forState: .normal)
         self.selectCategoryButton.setTitle(UserDefaults.standard.string(forKey: "select_category")!, for: .normal)
         self.selectCategoryButton.setTitleColor(UIColor.black, for: .normal)
         self.selectCategoryButton.titleLabel?.font = UIFont.btnTitleLabel()
         self.dropView.layer.cornerRadius = 8.0
         self.dropView.layer.borderWidth = 1.0
         self.dropView.layer.borderColor = UIColor.textColor().cgColor
     }
     
     /// uploadPosterUISetup : Used for set Upload Poster section UI
     ///
     func uploadPosterUISetup(){
         
         self.uploadPosterLabel.textColor = UIColor.textColor()
         self.uploadPosterLabel.font = UIFont.lblNormal()
         let a = " (" + " " + self.sizeOf + " "
         let b = a + String(self.appD.posterWidth) + "*" + String(self.appD.posterHeight)
         let c = b + " ) :"
         self.uploadPosterLabel.text = UserDefaults.standard.string(forKey: "content_upload_poster")! + c // "\(UserDefaults.standard.string(forKey: "content_upload_poster")!)(size of \String(self.appD.posterWidth) * \String(self.appD.posterHeight)):"
         

         self.browseAction.setTitle(UserDefaults.standard.string(forKey: "btn_browse")!, for: .normal)
         self.browseAction.setTitleColor(UIColor.buttonTextColor(), for: .normal)
         self.browseAction.backgroundColor = UIColor.buttonColor()
         self.browseAction.titleLabel?.font = UIFont.btnTitleLabel()
         
         self.removeContentAction.setTitle(UserDefaults.standard.string(forKey: "btn_remove")!, for: .normal)
         self.removeContentAction.setTitleColor(UIColor.buttonTextColor(), for: .normal)
         self.removeContentAction.backgroundColor = UIColor.removeButtonColor()
         self.removeContentAction.titleLabel?.font = UIFont.btnTitleLabel()
         
         self.browseAction.layer.cornerRadius = 5.0
         self.removeContentAction.layer.cornerRadius = 5.0
         
         
         
     }
     
     /// uploadBannerUIsetup : Used for set Upload Banner section UI
     ///
     func uploadBannerUIsetup(){
         
         self.topBannerLabel.textColor = UIColor.textColor()
         self.topBannerLabel.font = UIFont.lblNormal()
         let a = " (" + " " + self.sizeOf + " "
         let b = a + String(self.appD.bannerWidth) + "*" + String(self.appD.bannerHeight)
         let c = b + " ) :"
         self.topBannerLabel.text = UserDefaults.standard.string(forKey: "content_upload_banner")! + c


         self.browseTopbaneer.setTitle(UserDefaults.standard.string(forKey: "btn_browse")!, for: .normal)
         self.browseTopbaneer.setTitleColor(UIColor.buttonTextColor(), for: .normal)
         self.browseTopbaneer.backgroundColor = UIColor.buttonColor()
         self.browseTopbaneer.titleLabel?.font = UIFont.btnTitleLabel()
         
         self.removeTopBanner.setTitle(UserDefaults.standard.string(forKey: "btn_remove")!, for: .normal)
         self.removeTopBanner.setTitleColor(UIColor.buttonTextColor(), for: .normal)
         self.removeTopBanner.backgroundColor = UIColor.removeButtonColor()
         self.removeTopBanner.titleLabel?.font = UIFont.btnTitleLabel()
         
         self.browseTopbaneer.layer.cornerRadius = 5.0
         self.removeTopBanner.layer.cornerRadius = 5.0
     }
     
     /// saveButtonSetUp : Used for set Save button UI
     ///
     func saveButtonSetUp(){
         
         self.saveButton.setTitle(UserDefaults.standard.string(forKey: "btn_save_continue")!, for: .normal)
         self.saveButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
         self.saveButton.backgroundColor = UIColor.buttonColor()
         //self.saveButton.layer.cornerRadius = 5.0
         self.saveButton.titleLabel?.font = UIFont.btnTitleLabel()
         
     }
     
     
    @objc func contentValueAfterimageSet(_ notification:NSNotification){
         if var bgImage = UserDefaults.standard.imageForKey(key: "imageDefaultsPoster") {
                             self.updatePoster.backgroundColor = UIColor.clear
                             let ratioWidth = self.appD.posterWidth
                             let ratioHeight = self.appD.posterHeight
                             bgImage = self.ResizeImage(image: bgImage, targetSize: CGSize(width:CGFloat(ratioWidth), height:CGFloat(ratioHeight)))
                             updatePoster.image = bgImage
                             print("Image Size (W:\(bgImage.size.width) h: \(bgImage.size.height)")
                             updatePoster.contentMode = .scaleAspectFit
                            self.contentName.text = localContentName
                            self.story.text = localContentDescription
                            //self.categoryWarning.text = localContentCategory ?? ""
                         }
                         if var bgImage = UserDefaults.standard.imageForKey(key: "imageDefaultsBanner") {
                             self.drpoDownImage.backgroundColor = UIColor.clear
                             let ratioWidth = self.appD.bannerWidth
                             let ratioHeight = self.appD.bannerHeight
                             bgImage = self.ResizeImage(image: bgImage, targetSize: CGSize(width:CGFloat(ratioWidth), height:CGFloat(ratioHeight)))
                             drpoDownImage.image = bgImage
                             print("Image Size (W:\(bgImage.size.width) h: \(bgImage.size.height)")
                             drpoDownImage.contentMode = .scaleAspectFit
                            self.contentName.text = localContentName
                            self.story.text = localContentDescription
                           // self.categoryWarning.text = localContentCategory ?? ""
                         }
     }
     
     
     // MARK: - SetCategory
     /// categoryValue : used for selected category
     ///
     /// - Parameter notification: NSNotification
     @objc func categoryValue(_ notification:NSNotification)
     {
         self.checkCategory = true
         let dict = notification.object as! NSDictionary
         let receivedgenre = dict["category"] as! [String]
         //categoryName
         let categoryName = dict["categoryName"] as! [String]
         
         stringValueGenre = receivedgenre.joined(separator: ",")
         stringCategoryValue = categoryName.joined(separator: ", ")
         
         self.categoryWarning.text = stringCategoryValue
         self.categoryWarning.textColor = UIColor.buttonColor()
         
              self.categoryWarning.font = UIFont.lblNormal()
        
        
         print(stringValueGenre)
         print(stringCategoryValue)
         
         if self.categoryWarning.text == "" {
             self.selectCategoryButton.setTitle(UserDefaults.standard.string(forKey: "select_category")!, for: .normal)
         }
         else{
              self.selectCategoryButton.setTitle(UserDefaults.standard.string(forKey: "edit_category")!, for: .normal)
         }
        
         
         //edit_category
         
     }
     
    // MARK: - Category Section Action
     /// categoryImageAction : Used for to show Category page
     ///
     /// - Parameter sender: Any
     @IBAction func categoryImageAction(_ sender: Any) {
         
         let destination = ContentCategoryVIewController(nibName: "FilterbyCategoryViewController", bundle: nil)
         let navBar = UINavigationController(rootViewController: destination)
         destination.categoryLists = self.categoryLists
 //        if self.checkCategory {
 //            destination.selectedCategoryArray = [self.stringValueGenre]
 //        }
         navBar.modalPresentationStyle = .fullScreen
         self.present(navBar, animated: false, completion: nil)
         
     }
     
     /// categoryButtonAction : Used for to show Category page
     ///
     /// - Parameter sender: Any
     @IBAction func categoryButtonAction(_ sender: Any) {
         
         let destination = ContentCategoryVIewController(nibName: "FilterbyCategoryViewController", bundle: nil)
         let navBar = UINavigationController(rootViewController: destination)
         destination.categoryLists = self.categoryLists
         navBar.modalPresentationStyle = .fullScreen
         self.present(navBar, animated: false, completion: nil)
         
     }
     
     
    
     
   // MARK: - TextView Delegates
     func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
         
         // Combine the textView text and the replacement text to
         // create the updated text string
         let currentText:String = textView.text
         let updatedText = (currentText as NSString).replacingCharacters(in: range, with: text)
         
         // If updated text view will be empty, add the placeholder
         // and set the cursor to the beginning of the text view
         if updatedText.isEmpty {
             
             textView.text = UserDefaults.standard.string(forKey: "content_description")!
             textView.textColor = UIColor.hintcolor()
             
             textView.selectedTextRange = textView.textRange(from: textView.beginningOfDocument, to: textView.beginningOfDocument)
         }
             
             // Else if the text view's placeholder is showing and the
             // length of the replacement string is greater than 0, set
             // the text color to black then set its text to the
             // replacement string
         else if textView.textColor == UIColor.hintcolor() && !text.isEmpty {
             textView.textColor = UIColor.black
             textView.text = text
         }
             
             // For every other case, the text should change with the usual
             // behavior...
         else {
             return true
         }
         
         // ...otherwise return false since the updates have already
         // been made
         return false
     }
  
     
     
   
     func textViewDidChangeSelection(_ textView: UITextView) {
         if self.view.window != nil {
             if textView.textColor == UIColor.hintcolor() {
                 textView.selectedTextRange = textView.textRange(from: textView.beginningOfDocument, to: textView.beginningOfDocument)
             }
         }
     }
     
     
     
     func ResizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
         let size = image.size
         
         let widthRatio  = targetSize.width  / image.size.width
         let heightRatio = targetSize.height / image.size.height
         
         // Figure out what our orientation is, and use that to form the rectangle
         var newSize: CGSize
         if(widthRatio > heightRatio) {
             newSize = CGSize(width: targetSize.width, height: targetSize.height)
             
         } else {
             newSize = CGSize(width: size.width * widthRatio, height: size.height * widthRatio)
         }
         
         // This is the rect that we've calculated out and this is what is actually used below
         let rect = CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height)
         
         // Actually do the resizing to the rect using the ImageContext stuff
         UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
         image.draw(in: rect)
         let newImage = UIGraphicsGetImageFromCurrentImageContext()
         UIGraphicsEndImageContext()
         
         return newImage ?? UIImage()
     }
     
     
     
     
     @objc func settingsBGTapped()  {
         
         print("Called gesture")
         self.navController.hideDropDownMenu()
         self.appD.menuShow = false
         view.endEditing(true)
     }
     
     func textFieldShouldReturn(_ textField: UITextField) -> Bool // called when 'return' key pressed. return NO to ignore.
     {
         textField.resignFirstResponder()
         return true;
     }
     
     
     func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
         
         return true
         
     }
     func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
         
         if self.appD.menuShow == true{
             return true
         }
         return false
         
     }
     
     
     
     @IBAction func saveAction(_ sender: Any) {
         
         
         let nameOfContent = contentName.text!
         _ = story.text!
         let categoryName = categoryWarning.text
         if nameOfContent == ""
         {
             print("missing fields")
             self.view.makeToast(message: UserDefaults.standard.string(forKey: "content_name_required")!, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
             
         }
         else if  categoryName == ""
         {
             self.view.makeToast(message: UserDefaults.standard.string(forKey: "select_a_category")!, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
         }
         else{
            self.activityIndicator.startAnimating()
             self.saveButton.isHidden = false
             let imageData:NSData = updatePoster.image!.pngData()! as NSData
             let strBase64 = imageData.base64EncodedString(options: .lineLength64Characters)
             let imageDataBanner:NSData = drpoDownImage.image!.pngData()! as NSData
             _ = imageDataBanner.base64EncodedString(options: .lineLength64Characters)
             print("Image Size in base64 (W:\(strBase64)")
             
             self.uploadMetadata()
         }
         
     }

     var storyText = ""
     func uploadMetadata(){
         if Reachability.isConnectedToNetwork() == true{
             
            // var id = self.categoryArray.index(of: catagoryDrpodown.text!)
             //var ctaegory_id = self.categoryIdArray[id!]
             
             
             if self.story.text == UserDefaults.standard.string(forKey: "content_description")! {
                 self.storyText = ""
             } else{
                 self.storyText = self.story.text ?? ""
             }
             let userId = UserDefaults.standard.string(forKey: "id")
             print(UserDefaults.standard.imageForKey(key: "imageDefaultsPoster") ?? "")
             if UserDefaults.standard.imageForKey(key: "imageDefaultsPoster") == nil{
                 
               posterImage.image = UIImage()
               posterImage.tintColor = UIColor.gray
             }
             else{
                 posterImage.image = self.updatePoster.image
             }
             //UIApplication.shared.beginIgnoringInteractionEvents()
            self.objectC.assignBroadCastToContent(params: ["authToken":self.appD.authToken, "content_name":self.contentName.text!, "category_id": stringValueGenre, "user_id":userId!, "description":self.storyText,"uploaded_content_type":"0","lang_code": (self.appD.lang), "country": UserDefaults.standard.string(forKey: "countryRestrictionValue") ?? "IN","device_type":"3"], posterImage:  posterImage.image ?? UIImage(), bannerImage: self.drpoDownImage.image ?? UIImage(), url: self.appD.appBaseUrl + "assignBroadCastToContent")
             {
                 (Success:Bool, msg: String, data: [UploadMetadataOutputModel]) -> () in
                 DispatchQueue.main.async {
                     
                   //  //UIApplication.shared.endIgnoringInteractionEvents()
                     self.activityIndicator.stopAnimating()
                     
                     
                     if (!Success)
                     {
                         
                     }
                     else
                     {
                         print(data.count)
                         print(data[0].uploadVideoPath)
                         //http://cms.edocent.com/rest/videoData?user_id=17702&movie_unique_id=bb3acf269c7e80c0ffbf432fa1d169ba&device_type=3&authToken=
                         // Create the alert controller
                         self.appD.uploadContentStatus = true
                         var ok:String = "Ok"
                         var cancel:String = "Cancel"
                         var upload:String = "Upload Success"
                         var msg:String = "Broadcast Content created successfully. Do you want to upload video ?"
                         if let con = UserDefaults.standard.string(forKey:"yes")
                         {
                             ok = con
                         }
                         if let con = UserDefaults.standard.string(forKey:"no")
                         {
                             cancel = con
                         }
                         if let con = UserDefaults.standard.string(forKey:"success")
                         {
                             upload = con
                         }
                         if let con = UserDefaults.standard.string(forKey:"upload_video_warning")
                         {
                             msg = con
                         }
                         let alertController = UIAlertController(title: upload, message: msg, preferredStyle: .alert)
                         
                         // Create the actions
                         let okAction = UIAlertAction(title: ok, style: UIAlertAction.Style.default) {
                             UIAlertAction in
                             NSLog("OK Pressed")

                             let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "UploadWebkitView") as! UploadWebkitView
                             
                             let navBar = ActionBarNavController(rootViewController: mainViewController)
                             mainViewController.uploadUrl = data[0].uploadVideoPath + self.appD.authToken
                             navBar.modalPresentationStyle = .fullScreen
                             self.present(navBar, animated: false, completion: nil)
                             
                             
                             
                         }
                         let cancelAction = UIAlertAction(title: cancel, style:UIAlertAction.Style.cancel) {
                             UIAlertAction in
                             NSLog("Cancel Pressed")
                             self.dismiss(animated: true, completion: nil)
                         }
                         
                         // Add the actions
                         alertController.addAction(okAction)
                         alertController.addAction(cancelAction)
                         
                         // Present the controller
                         self.present(alertController, animated: true, completion: nil)
                         
                     }
                 }
             }
         }else
         {
             self.activityIndicator.stopAnimating()
             if let con = UserDefaults.standard.string(forKey: "alert")
             {
                 self.alertUtility.showAlertDefault(vc: self, message: con)
                 
             }else{
                 self.alertUtility.showAlertDefault(vc: self, message: "No internet connection.Please try again.")
             }
         }
     }
     
     func topMostController() -> UIViewController {
         var topController: UIViewController = UIApplication.shared.keyWindow!.rootViewController!
         while (topController.presentedViewController != nil) {
             topController = topController.presentedViewController!
         }
         return topController
     }
     
     @objc func searchOption(_ sender:AnyObject)
     {
         var _:Bool = false
         let storyBoard = UIStoryboard(name: "Main", bundle: nil)
         
         let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
         
         
         let navBar = UINavigationController(rootViewController: destination!)
         self.present(navBar, animated: false, completion: nil)
         
     }
     @objc func dissmiss(_ sender: Any)
     {

       self.dismiss(animated: false, completion: nil)
//        self.dismiss(animated: true) {
//            let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "UploadsViewController") as! UploadsViewController
//            mainViewController.contentType = "movie"
//            let defaults = UserDefaults.standard
//            defaults.set("movie", forKey: "localPermalink")
//            let navBar = ActionBarNavController(rootViewController: mainViewController)
//             navBar.modalPresentationStyle = .fullScreen
//            self.present(navBar, animated: false, completion: nil)
//        }
     }
     
     @objc func showToastMessage()
     {
         //        var style = ToastStyle
     }
     
     func getCategoryList()
     {
         if Reachability.isConnectedToNetwork() == true{
             self.categoryLists.removeAll()
             self.activityIndicator.startAnimating()
             
            self.objectC.getCategoryListWebService(params: ["authToken":self.appD.authToken,"lang_code": (self.appD.lang)], url: self.appD.appBaseUrl + "getCategoryList")
             {
                 (Success:Bool, msg: String, data: [CategoryListModel]) -> () in
                 DispatchQueue.main.async {
                     
                     self.activityIndicator.stopAnimating()
                     
                     if (!Success)
                     {
                         
                     }
                     else
                     {
                         self.categoryLists.append(contentsOf: data)
                         if self.categoryLists.count > 0 {
                             for index:Int in 0  ..< self.categoryLists.count {
                                 self.categoryArray.append(self.categoryLists[index].categoryName)
                                 self.categoryIdArray.append(self.categoryLists[index].categoryId)
                             }
                         }
                         _ = ""
                         if self.localContentName != ""{
                         //    self.catagoryDrpodown.text = self.localContentCategory
                             
                         }
                       //  self.showDropdownList()
                     }
                 }
             }
         }else
         {
             if let con = UserDefaults.standard.string(forKey: "alert")
             {
                 self.alertUtility.showAlertDefault(vc: self, message: con)
                 
             }else{
                 self.alertUtility.showAlertDefault(vc: self, message: "No internet connection.Please try again.")
             }
         }
     }
     
     @objc func showDropdownList()
     {
         let imageName = UIImage.fontAwesomeIcon(name: .angleDown, textColor: UIColor.buttonColor(), size: CGSize(width: 20, height: 20))
         let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
         imageView.image = imageName
         self.catagoryDrpodown.rightView = imageView
         self.catagoryDrpodown.rightViewMode = .always
         //  self.categoryArray = ["a", "b","c","d"]
         
         self.picker = DownPicker(textField: self.catagoryDrpodown, withData: self.categoryArray)
         self.picker.addTarget(self, action: #selector(UploadContentViewController.dp_Selected(_:)), for: .valueChanged)
         self.catagoryDrpodown.textColor = UIColor.black
         
         
     }
     
     @objc func dp_Selected(_ dp: Any) {
         print("drop down list")
     }
     
     
     @IBAction func browsePoster(_ sender: Any) {
 //        let chooseImage = UIAlertController(title: "Choose Photo", message: "Upload Poster", preferredStyle: UIAlertControllerStyle.actionSheet)
 //
 //        let fromGallery = UIAlertAction(title: "Gallery", style: .default) { (action:UIAlertAction) in
 //            print("You've pressed default")
 //            self.browseImageFromGallery()
 //        }
 //
 ////        let fromCamera = UIAlertAction(title: "Camera", style: .default){ (action:UIAlertAction) in
 ////
 ////            self.browseFromCamera()
 ////        }
 //
 //        let dismiss = UIAlertAction(title: "Cancel", style: UIAlertActionStyle.cancel, handler: nil)
 //
 //        // relate actions to controllers
 //        chooseImage.addAction(fromGallery)
 //      //  chooseImage.addAction(fromCamera)
 //        chooseImage.addAction(dismiss)
 //
 //        if let popoverPresentationController = chooseImage.popoverPresentationController {
 //            popoverPresentationController.sourceView = self.browseAction
 //            popoverPresentationController.sourceRect = (sender as AnyObject).bounds
 //        }
 //        self.present(chooseImage, animated: true, completion: nil)
         self.isClickedForBanner = false
         self.appD.imgefortopbanner = "1"
          self.selectImage = true
         self.imagePicker_view.present(from: sender as! UIView)
         //self.browseImageFromGallery()
         
         
     }
     func browseFromCamera()
     {
         if UIImagePickerController.isSourceTypeAvailable(.camera){
             print("Button capture")
             
             imagePicker.delegate = self as UIImagePickerControllerDelegate & UINavigationControllerDelegate
             imagePicker.sourceType = .camera;
             imagePicker.allowsEditing = false
             self.appD.imgefortopbanner = "1"
             self.present(imagePicker, animated: true, completion: nil)
             
         }
     }
     func browseImageFromGallery()
     {
         if UIImagePickerController.isSourceTypeAvailable(.savedPhotosAlbum){
             print("Button capture")
             
             imagePicker.delegate = self as UIImagePickerControllerDelegate & UINavigationControllerDelegate
             imagePicker.sourceType = .savedPhotosAlbum;
             imagePicker.allowsEditing = false
             self.appD.imgefortopbanner = "1"
             self.isClickedForBanner = false
             self.present(imagePicker, animated: true, completion: nil)
             
         }
     }
     var isClickedForBanner = false
     func browseImageFromGalleryForTopbanner() {
         if UIImagePickerController.isSourceTypeAvailable(.savedPhotosAlbum){
             print("Button capture")
             
             imagePicker.delegate = self as UIImagePickerControllerDelegate & UINavigationControllerDelegate
             imagePicker.sourceType = .savedPhotosAlbum;
             imagePicker.allowsEditing = false
             self.appD.imgefortopbanner = "2"
             self.isClickedForBanner = true
             self.present(imagePicker, animated: true, completion: nil)
             
         }
     }
     func browseFromCameraForTopbanner(){
         if UIImagePickerController.isSourceTypeAvailable(.camera){
             print("Button capture")
             
             imagePicker.delegate = self as UIImagePickerControllerDelegate & UINavigationControllerDelegate
             imagePicker.sourceType = .camera;
             imagePicker.allowsEditing = false
             self.appD.imgefortopbanner = "2"
             self.isClickedForBanner = true
             self.present(imagePicker, animated: true, completion: nil)
             
         }
     }
     //imagePickerControllerDidCancel
     var abc = UIImagePickerController()
     func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
         
         picker.dismiss(animated: true, completion: nil)
     }
     //MARK: - UIImagePickerController Delegate
     func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
         
         
         self.selectedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage
         self.selectImage = true
         picker.dismiss(animated: false, completion: nil)
         
     }
     //  Converted to Swift 4 by Swiftify v4.1.6809 - https://objectivec2swift.com/
     
     var selectedImage: UIImage!
     var selectImage = false

     override func viewWillAppear(_ animated: Bool) {
         super.viewWillAppear(true)
         print("here 1")
        
         if self.appD.uploadVideoStatus {
             
             self.dismiss(animated: false, completion: nil)
         }
         else{
             if self.selectImage {
                 self.selectImage = false
                 let cropperViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "cropperViewController") as! CropperViewController
                 cropperViewController.image = self.selectedImage
                 cropperViewController.comingForBanner = self.isClickedForBanner
                 cropperViewController.contentName = self.contentName.text ?? ""
                 cropperViewController.contentDescription = self.story.text ?? ""
                cropperViewController.categoryText = stringCategoryValue
                 //self.catagoryDrpodown.text
                self.navigationController?.modalPresentationStyle = .fullScreen
                 self.present(cropperViewController, animated: true)
             }
             else{
                 if var bgImage = UserDefaults.standard.imageForKey(key: "imageDefaultsPoster") {
                     self.updatePoster.backgroundColor = UIColor.clear
                     let ratioWidth = self.appD.posterWidth
                     let ratioHeight = self.appD.posterHeight
                     bgImage = self.ResizeImage(image: bgImage, targetSize: CGSize(width:CGFloat(ratioWidth), height:CGFloat(ratioHeight)))
                     updatePoster.image = bgImage
                     print("Image Size (W:\(bgImage.size.width) h: \(bgImage.size.height)")
                     updatePoster.contentMode = .scaleAspectFit
                    self.contentName.text = localContentName
                    self.story.text = localContentDescription
                    //self.categoryWarning.text = localContentCategory ?? ""
                 }
                 if var bgImage = UserDefaults.standard.imageForKey(key: "imageDefaultsBanner") {
                     self.drpoDownImage.backgroundColor = UIColor.clear
                     let ratioWidth = self.appD.bannerWidth
                     let ratioHeight = self.appD.bannerHeight
                     bgImage = self.ResizeImage(image: bgImage, targetSize: CGSize(width:CGFloat(ratioWidth), height:CGFloat(ratioHeight)))
                     drpoDownImage.image = bgImage
                     print("Image Size (W:\(bgImage.size.width) h: \(bgImage.size.height)")
                     drpoDownImage.contentMode = .scaleAspectFit
                    self.contentName.text = localContentName
                    self.story.text = localContentDescription
                   // self.categoryWarning.text = localContentCategory ?? ""
                 }
             }
         }
         
     }
 //    func convertToGrayScale(image: UIImage) -> UIImage {
 //
 //        // Create image rectangle with current image width/height
 //        let imageRect:CGRect = CGRect(x:0, y:0, width:image.size.width, height: image.size.height)
 //
 //        // Grayscale color space
 //        let colorSpace = CGColorSpaceCreateDeviceGray()
 //        let width = image.size.width
 //        let height = image.size.height
 //
 //        // Create bitmap content with current image size and grayscale colorspace
 //        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue)
 //
 //        // Draw image into current context, with specified rectangle
 //        // using previously defined context (with grayscale colorspace)
 //        let context = CGContext(data: nil, width: Int(width), height: Int(height), bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace, bitmapInfo: bitmapInfo.rawValue)
 //        context?.draw(image.cgImage!, in: imageRect)
 //        let imageRef = context?.makeImage()
 //
 //        // Create a new UIImage object
 //        let newImage = UIImage(cgImage: imageRef!)
 //
 //        return newImage
 //    }
 }
  extension UploadContentViewController: ImagePickerDelegate {

     func didSelect(image: UIImage?) {
         
 //        if self.appD.uploadVideoStatus {
 //
 //            self.dismiss(animated: false, completion: nil)
 //        }
        // else{
             if self.selectImage {
                 self.selectImage = false
                 let cropperViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "cropperViewController") as! CropperViewController
                 cropperViewController.image = image
                 cropperViewController.comingForBanner = self.isClickedForBanner
                 cropperViewController.contentName = self.contentName.text ?? ""
                 cropperViewController.contentDescription = self.story.text ?? ""
                 //  cropperViewController.categoryText = self.catagoryDrpodown.text ?? ""
                 //self.catagoryDrpodown.text
                 
                 self.present(cropperViewController, animated: true)
             }
             else{
                 if var bgImage = UserDefaults.standard.imageForKey(key: "imageDefaultsPoster") {
                     self.updatePoster.backgroundColor = UIColor.clear
                     let ratioWidth = self.appD.posterWidth
                     let ratioHeight = self.appD.posterHeight
                     bgImage = self.ResizeImage(image: bgImage, targetSize: CGSize(width:CGFloat(ratioWidth), height:CGFloat(ratioHeight)))
                     updatePoster.image = bgImage
                     print("Image Size (W:\(bgImage.size.width) h: \(bgImage.size.height)")
                     updatePoster.contentMode = .scaleAspectFit
                 }
                 if var bgImage = UserDefaults.standard.imageForKey(key: "imageDefaultsBanner") {
                     self.drpoDownImage.backgroundColor = UIColor.clear
                     let ratioWidth = self.appD.bannerWidth
                     let ratioHeight = self.appD.bannerHeight
                     bgImage = self.ResizeImage(image: bgImage, targetSize: CGSize(width:CGFloat(ratioWidth), height:CGFloat(ratioHeight)))
                     drpoDownImage.image = bgImage
                     print("Image Size (W:\(bgImage.size.width) h: \(bgImage.size.height)")
                     drpoDownImage.contentMode = .scaleAspectFit
                 }
             }
         //}
         
     }
  }




