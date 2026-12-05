//
//  AddToQueuePlayListViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 31/08/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit
import AudioPlayerManager
import NVActivityIndicatorView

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
    
    //usable variable here
    var content_id:String = ""
    
    var subView = UIView()
    var posterurl:String = ""
    var name:String = ""
    var genre:String = ""
    var activityIndicator:NVActivityIndicatorView!
    
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var myPlayListvalueChecked:String = ""
    var selectedIndexPath:Int = 0
    var listsModelArray:[listsModel] = [listsModel]()
    var castName:[String] = [String]()
    var list_id:String = ""
    var content_types_id:String = ""
    var episodeDetailsArray:[EpisodeDetailsModel] = [EpisodeDetailsModel]()
    var muvi_uniq_id:String = ""
    var permalink:String = ""
    var dataAarray:[FeaturedContent] = [FeaturedContent]()
    
    var is_episode: String = "1"
    override func viewDidLoad() {
        super.viewDidLoad()

        let size = CGSize(width: 50, height:50)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: NVActivityIndicatorType(rawValue: 3), color: UIColor.toast())
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        // Do any additional setup after loading the view.
        
        var gest = UITapGestureRecognizer(target: self, action: "dismiss")
        gest.delegate = self
        self.view.addGestureRecognizer(gest)
        
//        self.playListImageView.loadImage(urlString: self.playListSelectedImage)
        self.playListImageView.backgroundColor = UIColor.clear
        
        self.playListImageView.layer.borderWidth = 0.5
        self.playListImageView.layer.borderColor = UIColor.whiteTitleColor().cgColor
        
        self.playListLabel.text = self.playListSelectedName
        
        self.playListLabel.textColor = UIColor.whiteTitleColor()
        self.playListLabel.font = self.playListLabel.font.withSize(13)
        
        self.headerView.backgroundColor = UIColor.ContentBackground()
        
        self.addToPlayList.setTitleColor(UIColor.ContentBackground(), for: .normal)
        self.addToQueueButton.setTitleColor(UIColor.ContentBackground(), for: .normal)
        
        self.lblGenre.text = self.genre
        self.playListLabel.textColor = UIColor.btnBackgroundColor()
        self.lblGenre.textColor = UIColor.btnBackgroundColor()
        
        let attributedString = NSMutableAttributedString(string: self.lblGenre.text!)
        attributedString.addAttribute(NSAttributedString.Key.kern, value: CGFloat(1.0), range: NSRange(location: 0, length: attributedString.length))
        self.lblGenre.attributedText = attributedString
        
        let attributedString1 = NSMutableAttributedString(string: self.playListLabel.text!)
        attributedString1.addAttribute(NSAttributedString.Key.kern, value: CGFloat(1.0), range: NSRange(location: 0, length: attributedString1.length))
        self.playListLabel.attributedText = attributedString1
        
        self.miniView.backgroundColor = UIColor.white
       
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
  
    override func viewDidAppear(_ animated: Bool) {
        navigationController?.navigationBar.isTranslucent = false
        navigationController?.navigationBar.barStyle = .black
    }
    func dismiss()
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
         if UserDefaults.standard.string(forKey: "Keylogin") != nil{
        var viewCon:UIViewController = self.presentingViewController!
        
        self.dismiss(animated: false, completion: {
            
            var destination = AddToPlayListViewController(nibName: "AddToPlayListViewController", bundle: nil)
            
            destination.content_id = self.content_id
            destination.is_episode = self.is_episode
            destination.definesPresentationContext = true
            destination.modalPresentationStyle = .overCurrentContext
            
            viewCon.present(destination, animated: false, completion: nil)
            
        })
         }else{
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            let navigationController = UINavigationController(rootViewController: destination)
            present(navigationController, animated: false, completion: nil)
        }
        
    }
    
    @IBAction func addToQueueFunc(_ sender: Any) {
        
        DispatchQueue.main.async {
            
            self.dismiss(animated: false, completion: {
                
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: self.selectedIndexPath)
                
            })
            
        }
        
        
        
       /* if self.myPlayListvalueChecked == "true"
        {
            self.activityIndicator.startAnimating()
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            if self.appd.listsModelArray.count > 0
            {
                if self.appd.singlrPartArrayContain.contains(self.appd.listsModelArray[self.selectedIndexPath].title)
                {
                    //dont append in array
                }else{
                    
                    if self.list_id != self.appd.list_id
                    {
                        self.appd.myPlayListName.removeAll()
                        self.appd.myPlayListGenre.removeAll()
                        self.appd.myPlayListImage.removeAll()
                        self.appd.myPlayListMuvi_Uniq_id.removeAll()
                        self.appd.myPlayListStream_Uniq_id.removeAll()
                        
                        self.appd.myPlayListName.append(self.listsModelArray[self.selectedIndexPath].title)
                        self.appd.myPlayListGenre.append(self.listsModelArray[self.selectedIndexPath].cast)
                        
                        self.appd.myPlayListImage.append(self.listsModelArray[self.selectedIndexPath].poster)
                        
                        self.appd.myPlayListMuvi_Uniq_id.append(self.listsModelArray[self.selectedIndexPath].movie_uniq_id)
                        self.appd.myPlayListStream_Uniq_id.append(self.listsModelArray[self.selectedIndexPath].stream_uniq_id)
                        
                        self.appd.nameAudioPlaerPage = self.listsModelArray[self.selectedIndexPath].title
                        self.appd.posterUrl = self.listsModelArray[self.selectedIndexPath].poster
                        self.appd.genre = self.castName.joined(separator: ",")
                        
                    }else{
                        self.appd.myPlayListName.append(self.listsModelArray[self.selectedIndexPath].title)
                        self.appd.myPlayListGenre.append(self.listsModelArray[self.selectedIndexPath].cast)
                        self.appd.myPlayListImage.append(self.listsModelArray[self.selectedIndexPath].poster)
                        
                        self.appd.myPlayListMuvi_Uniq_id.append(self.listsModelArray[self.selectedIndexPath].movie_uniq_id)
                        self.appd.myPlayListStream_Uniq_id.append(self.listsModelArray[self.selectedIndexPath].stream_uniq_id)
                        
                        self.appd.nameAudioPlaerPage = self.listsModelArray[self.selectedIndexPath].title
                        self.appd.posterUrl = self.listsModelArray[self.selectedIndexPath].poster
                        self.appd.genre = self.castName.joined(separator: ",")
                        
                    }
                    self.appd.singlrPartArrayContain.append(self.listsModelArray[self.selectedIndexPath].title)
                }
                initialViewcontroller.appd.myPlayListvalueChecked = "true"
                
                initialViewcontroller.name = self.listsModelArray[self.selectedIndexPath].title
                initialViewcontroller.posterUrl = self.listsModelArray[self.selectedIndexPath].poster
                initialViewcontroller.genre = self.listsModelArray[self.selectedIndexPath].cast
                
                self.posterurl = self.listsModelArray[self.selectedIndexPath].poster
                self.name = self.listsModelArray[self.selectedIndexPath].title
                self.genre = self.listsModelArray[self.selectedIndexPath].cast
                
                self.appd.nameAudioPlaerPage = self.listsModelArray[self.selectedIndexPath].title
                self.appd.posterUrl = self.listsModelArray[self.selectedIndexPath].poster
                self.appd.genre = self.castName.joined(separator: ",")
                
                initialViewcontroller.appd.list_id = self.list_id
                
                //cast name send to audio page
                initialViewcontroller.appd.castName = self.castName
                
                initialViewcontroller.content_uniq_id = self.listsModelArray[self.selectedIndexPath].movie_uniq_id
                initialViewcontroller.stream_uniq_id = self.listsModelArray[self.selectedIndexPath].stream_uniq_id
                
                addChildViewController(initialViewcontroller)
                
                var def = UserDefaults.standard
                def.setValue("false", forKey: "comingNow")
                def.synchronize()
                
                initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                self.subView.addSubview(initialViewcontroller.view)
                
                
                NSLayoutConstraint.activate([
                    initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
                    initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
                    initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
                    initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
                    ])
                
                initialViewcontroller.didMove(toParentViewController: self)
            }
        }
        else if self.content_types_id == "6"
        {
            self.activityIndicator.startAnimating()
            
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.appd.myPlayListvalueChecked = "false"
            
            initialViewcontroller.name = self.episodeDetailsArray[self.selectedIndexPath].episode_title
            initialViewcontroller.posterUrl = self.episodeDetailsArray[self.selectedIndexPath].poster_url
            initialViewcontroller.genre = self.castName.joined(separator: ",")
            
            //self. page value assign hiere
            self.posterurl = self.episodeDetailsArray[self.selectedIndexPath].poster_url
            self.name = self.episodeDetailsArray[self.selectedIndexPath].episode_title
            self.genre = self.castName.joined(separator: ",")
            
            self.appd.nameAudioPlaerPage = self.episodeDetailsArray[self.selectedIndexPath].episode_title
            self.appd.posterUrl = self.episodeDetailsArray[self.selectedIndexPath].poster_url
            self.appd.genre = self.castName.joined(separator: ",")
            
            initialViewcontroller.content_uniq_id = self.muvi_uniq_id
            initialViewcontroller.stream_uniq_id = self.episodeDetailsArray[self.selectedIndexPath].movie_stream_uniq_id
            
            initialViewcontroller.Episodepermalink = self.permalink
            initialViewcontroller.selectedIndexPath = self.selectedIndexPath
            
            addChildViewController(initialViewcontroller)
            
            var def = UserDefaults.standard
            def.setValue("false", forKey: "comingNow")
            def.synchronize()
            
            initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
            
            self.subView.addSubview(initialViewcontroller.view)
            
            NSLayoutConstraint.activate([
                initialViewcontroller.view.leadingAnchor.constraint(equalTo: self.subView.leadingAnchor),
                initialViewcontroller.view.trailingAnchor.constraint(equalTo: self.subView.trailingAnchor),
                initialViewcontroller.view.topAnchor.constraint(equalTo: self.subView.topAnchor),
                initialViewcontroller.view.bottomAnchor.constraint(equalTo: self.subView.bottomAnchor)
                ])
            
            initialViewcontroller.didMove(toParentViewController: self)
        }else
        {
            self.activityIndicator.startAnimating()
            
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.appd.myPlayListvalueChecked = ""
            
            if initialViewcontroller.appd.singlePartArray.count > 0
            {
                
                if self.appd.singlrPartArrayContain.contains(self.dataAarray[self.selectedIndexPath].name)
                {
                    //dont append in array
                }else{
                    
                    initialViewcontroller.appd.singlePartArray += self.dataAarray
                    self.appd.singlrPartArrayContain.append(self.dataAarray[self.selectedIndexPath].name)
                }
            }else
            {
                
                initialViewcontroller.appd.singlePartArray += self.dataAarray
                self.appd.singlrPartArrayContain.append(self.dataAarray[self.selectedIndexPath].name)
            }
            
            initialViewcontroller.name = self.dataAarray[0].name
            initialViewcontroller.posterUrl = self.dataAarray[0].poster_url
            initialViewcontroller.genre = self.castName.joined(separator: ",")
            
            self.appd.nameAudioPlaerPage = self.dataAarray[0].name
            self.appd.posterUrl = self.dataAarray[0].poster_url
            self.appd.genre = self.castName.joined(separator: ",")
            
            // send data to same variable and use this when we directly clicked and go to AudioFull Page then Posterurl not found so this will i do.
            
            self.posterurl = self.dataAarray[0].poster_url
            self.name = self.dataAarray[0].name
            self.genre = self.castName.joined(separator: ",")
            
            //cast name send to audio page
            initialViewcontroller.appd.castName = self.castName
            
            initialViewcontroller.content_uniq_id = self.dataAarray[0].muvi_uniq_id
            initialViewcontroller.stream_uniq_id = self.dataAarray[0].movie_stream_uniq_id
            
            addChildViewController(initialViewcontroller)
            
            var def = UserDefaults.standard
            def.setValue("false", forKey: "comingNow")
            def.synchronize()
            
            initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
            self.subView.addSubview(initialViewcontroller.view)
            
            
            NSLayoutConstraint.activate([
                initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
                initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
                initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
                initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
                ])
            
            initialViewcontroller.didMove(toParentViewController: self)
        }*/
        
    }
}
