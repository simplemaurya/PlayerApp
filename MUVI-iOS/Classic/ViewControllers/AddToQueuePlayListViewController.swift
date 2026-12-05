//
//  AddToQueuePlayListViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 31/08/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit
//////import AudioPlayerManager
//import NVActivityIndicatorView

class AddToQueuePlayListViewController: UIViewController,UIGestureRecognizerDelegate {

    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var miniView: UIView!
    @IBOutlet weak var playListLabel: UILabel!
    @IBOutlet weak var playListImageView: UIImageView!
    @IBOutlet weak var addToQueueButton: UIButton!
    @IBOutlet weak var addToPlayList: UIButton!
    @IBOutlet weak var lblGenre: UILabel!
    
    
    var playListSelectedImage:String = ""
    var playListSelectedName:String = ""
    var playListMuvi_Uniq_id:String = ""
    var playListStream_niq_Id:String = ""
    var playListGenre:String = ""
    var gradientLayer: CAGradientLayer!
    //usable variable here
    var content_id:String = ""
    var purchase_type = ""
    var subView = UIView()
    var posterurl:String = ""
    var name:String = ""
    var genre:String = ""
    var activityIndicator:NVActivityIndicatorView!
    var content_types_id = ""
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var myPlayListvalueChecked:String = ""
    var selectedIndexPath:Int = 0
    var listsModelArray:[listsModel] = [listsModel]()
    var castName:[String] = [String]()
    var list_id:String = ""
    var objectAPI = Controller()
    var episodeDetailsArray:[EpisodeDetailsModel] = [EpisodeDetailsModel]()
    var muvi_uniq_id:String = ""
    var permalink:String = ""
    var dataAarray:[FeaturedContent] = [FeaturedContent]()
    var willStop: Bool = false
    var is_episode: String = "1"
    var is_Free_Content = false
    var content_types_idd = ""
    override func viewDidLoad() {
        super.viewDidLoad()

        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
         activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: UIColor.indicatorColor())
               
               activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
               
               self.view.addSubview(activityIndicator)
        
        // Do any additional setup after loading the view.
        
        let gest = UITapGestureRecognizer(target: self, action: #selector(dismisss))
        gest.delegate = self
        self.view.addGestureRecognizer(gest)
        
//        self.playListImageView.loadImage(urlString: self.playListSelectedImage)
        self.playListImageView.backgroundColor = UIColor.clear
        
        self.playListImageView.layer.borderWidth = 0.5
        self.playListImageView.layer.borderColor = UIColor.whiteTitleColor().cgColor
        
        self.playListLabel.text = self.playListSelectedName
        
        self.playListLabel.textColor = UIColor.whiteTitleColor()
        self.playListLabel.font = self.playListLabel.font.withSize(13)
        
        self.headerView.backgroundColor = UIColor.placeHolderColor()
        
        self.addToPlayList.setTitleColor(UIColor.white, for: .normal)
        self.addToQueueButton.setTitleColor(UIColor.white, for: .normal)
        
        self.lblGenre.text = self.genre
        self.playListLabel.textColor = UIColor.btnBackgroundColor()
        self.lblGenre.textColor = UIColor.btnBackgroundColor()
        
        let attributedString = NSMutableAttributedString(string: self.lblGenre.text!)
        attributedString.addAttribute(NSAttributedString.Key.kern, value: CGFloat(1.0), range: NSRange(location: 0, length: attributedString.length))
        self.lblGenre.attributedText = attributedString
        
        let attributedString1 = NSMutableAttributedString(string: self.playListLabel.text!)
        attributedString1.addAttribute(NSAttributedString.Key.kern, value: CGFloat(1.0), range: NSRange(location: 0, length: attributedString1.length))
        self.playListLabel.attributedText = attributedString1
        
        //self.miniView.backgroundColor = UIColor.gray
       
        self.addToPlayList.setTitle(UserDefaults.standard.string(forKey: "add_to_playlist"), for: .normal)
        self.addToQueueButton.setTitle(UserDefaults.standard.string(forKey: "add_to_queue"), for: .normal)
        
        if UserDefaults.standard.string(forKey: "isPlayList") == "1"
        {
            self.addToPlayList.isHidden = false
        }
        else
        {
            self.addToPlayList.isHidden = true
        }
       
        if UserDefaults.standard.integer(forKey: "isQueue") == 1
        
        {
            self.addToQueueButton.isHidden = false
        }
        else
        {
            self.addToQueueButton.isHidden = true
        }
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        NotificationCenter.default.addObserver(self, selector: #selector(self.playListFunc(_:)), name: NSNotification.Name(rawValue: "addToPlayList"), object: nil)
    }
    
    func createGradientLayer() {
        gradientLayer = CAGradientLayer()
        
        gradientLayer.frame = self.miniView.bounds
        
        gradientLayer.colors = [UIColor.gradient_top().cgColor, UIColor.gradientButtom().cgColor]
        
        self.miniView.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        navigationController?.navigationBar.isTranslucent = false
        navigationController?.navigationBar.barStyle = .black
         self.createGradientLayer()
    }
    @objc func dismisss()
    {
        self.dismiss(animated: false, completion: nil)
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        if (touch.view?.isDescendant(of: self.miniView))!
        {
            return false
        }
        return true
    }
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBAction func playListFunc(_ sender: Any) {
        self.appd.forPlaylist = true
        self.appd.forqueue = false
         if UserDefaults.standard.string(forKey: "Keylogin") != nil{
           self.isContentAuthorized()
        }

         else{
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            destination.mainPageComing = "From_playlist"
            let navigationController = UINavigationController(rootViewController: destination)
            navigationController.modalPresentationStyle = .fullScreen
            present(navigationController, animated: false, completion: nil)
        }
    }
    


    @IBAction func addToQueueFunc(_ sender: Any) {
         self.appd.forqueue = true
         self.appd.forPlaylist = false
        
        if self.content_types_idd == "5"{
            self.purchase_type = "show"
        }else{
            self.purchase_type = "episode"
        }
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
            self.dismiss(animated: false, completion: {
                
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: self.selectedIndexPath)
                
            })
            return
        }
        else if self.is_Free_Content && UserDefaults.standard.string(forKey: "is_login_required_for_freecontent") == "0"
        {
            self.dismiss(animated: false, completion: {
                
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: self.selectedIndexPath)
                
            })
            return
        }
        if UserDefaults.standard.string(forKey: "Keylogin") != nil{
            self.isContentAuthorized()
        }
            
        else{
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            destination.mainPageComing = "From_playlist"
            let navigationController = UINavigationController(rootViewController: destination)
            navigationController.modalPresentationStyle = .fullScreen
            present(navigationController, animated: false, completion: nil)
        }

        
     
        
    }
func isContentAuthorized(_ indexPath: Int = 0, _ index: Int = 0)
{
    if self.content_types_idd == "5"{
        self.purchase_type = "show"
    }else{
        self.purchase_type = "episode"
    }
    self.activityIndicator.startAnimating()
    
    self.objectAPI.checkPPVSubscription(["authToken": self.appd.authToken, "user_id": UserDefaults.standard.object(forKey: "id") as? String ?? "", "movie_id":self.appd.content_uniq_id, "season_id":"1", "episode_id":self.appd.stream_uniq_id,"purchase_type": self.purchase_type,"country":UserDefaults.standard.object(forKey: "countryRestrictionValue") as? String ?? ""], url: appd.appBaseUrl + "isContentAuthorized") { (success: Bool, msg: String,_ data:PPVCheckModel) -> () in
        
        DispatchQueue.main.async {
            
            self.activityIndicator.stopAnimating()
            if (!success)
            {
                self.willStop = true
                if let con = UserDefaults.standard.string(forKey:"error_data_fetching")
                {
                    self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.white)
                    
                }else{
                    self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.white)
                    
                }
                
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
                if self.appd.currentQueue.count > 0
                {
                    self.appd.currentQueue.removeLast()
                }
            }else
            {
                let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                print(targetName)
                if data.code == 429{
                    if self.appd.forqueue{
                        DispatchQueue.main.async {
                            
                            self.dismiss(animated: false, completion: {
                                
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: self.selectedIndexPath)
                                
                            })
                        }
                    }else{
                        let viewCon:UIViewController = self.presentingViewController!
                    
                            self.dismiss(animated: false, completion: {
                    
                                let destination = AddToPlayListViewController(nibName: "AddToPlayListViewController", bundle: nil)
                    
                                destination.content_id = self.content_id
                                destination.is_episode = self.is_episode
                                destination.definesPresentationContext = true
                                destination.modalPresentationStyle = .overCurrentContext
                                //destination.modalPresentationStyle = .fullScreen
                                viewCon.present(destination, animated: false, completion: nil)
                    
                            })
                    }
                }
                else if data.code == 425 || data.code == 426 || data.code == 430
                {
                    self.view.makeToast(message: "Please purchase the content before adding to playlist.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                    var msg = UserDefaults.standard.string(forKey: "activate_subscription_watch_video") ?? "You are not authorized to play this content."
//                    if targetName == "Aeon Audio" || targetName == "Health Journeys" || targetName == "Sapphire"{
//
//                        self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
//                    }
//                    else{
//                        self.showPurchaseAlert(code: data.code ?? 0)
//                    }
                    
                    
                }
                else if(data.code == 427){
                    
                    self.view.makeToast(message: "Please purchase the content before adding to playlist.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                    var msg = UserDefaults.standard.string(forKey: "content_not_available_in_your_country") ?? "This video is not allowed to play in your country."
//                    if targetName == "Aeon Audio" || targetName == "Health Journeys" || targetName == "Sapphire"{
//
//                        self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
//                    }
//                    else{
//                        self.showPurchaseAlert(code: data.code ?? 0)
//                    }
//
                    
                }
                else if(data.code == 428){
                    self.view.makeToast(message: "Please purchase the content before adding to playlist.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                    var msg = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching") ?? "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content."
//                    if targetName == "Aeon Audio" || targetName == "Health Journeys" || targetName == "Sapphire"{
//
//                        self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
//                    }
//                    else{
//                        self.showPurchaseAlert(code: data.code ?? 0)
//                    }
                    
                }
                else if (data.code == 431){
                    self.view.makeToast(message: "Please purchase the content before adding to playlist.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                    var msg = UserDefaults.standard.string(forKey: "already_purchase_this_content") ?? "Sorry, you have already purchased this content earlier."
//                    if targetName == "Aeon Audio" || targetName == "Health Journeys" || targetName == "Sapphire"{
//
//                        self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
//                    }
//                    else{
//                        self.showPurchaseAlert(code: data.code ?? 0)
//                    }
                    
                    
                }
                    
                else{
                    //  self.activityIndicator.stopAnimating()
                    //self.getMonetizationDetails(desc,code:code)
                }
                
            }
        }
    }
}
}
