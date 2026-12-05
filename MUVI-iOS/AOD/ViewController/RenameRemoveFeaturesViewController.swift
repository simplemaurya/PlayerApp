//
//  RenameRemoveFeaturesViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 30/08/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit
import NVActivityIndicatorView

class RenameRemoveFeaturesViewController: UIViewController,UIGestureRecognizerDelegate {

    
    @IBOutlet weak var removeButton: UIButton!
    @IBOutlet weak var renameButton: UIButton!
    var object = Controller()
    var playlist_id:String = ""
    var showLabelPlayListName:String = ""
    var playListImage:String = ""
    var activityIndicator:NVActivityIndicatorView!
    @IBOutlet weak var miniview: UIView!
    @IBOutlet weak var playListNameLabel: UILabel!
    @IBOutlet weak var playListNameImage: UIImageView!
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        
        let size = CGSize(width: 50, height:50)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: NVActivityIndicatorType(rawValue: 3), color: UIColor.toast())
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        
        self.view.addSubview(activityIndicator)

        
        self.playListNameLabel.text = self.showLabelPlayListName
        self.playListNameImage.loadImage(urlString: self.playListImage)
        
        //self.miniview.backgroundColor = UIColor.ContentBackground()
        
        //gesture here
        var gest = UITapGestureRecognizer(target: self, action: "dismiss")
        gest.delegate = self
        self.view.addGestureRecognizer(gest)
        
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
        
        if (touch.view?.isDescendant(of: self.miniview))!
        {
            return false
        }
        return true
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBAction func renameButtonFunc(_ sender: Any) {
        
        var viewCon:UIViewController = self.presentingViewController!
        
        self.dismiss(animated: false, completion: {
            
            var destination = RenameViewController(nibName: "RenameViewController", bundle: nil)
            destination.playlist_id = self.playlist_id
           
            destination.textField.text = self.playListNameLabel.text
            destination.definesPresentationContext = true
            destination.modalPresentationStyle = .overCurrentContext
            
            viewCon.present(destination, animated: false, completion: nil)
            
        })
        
    }
    
    @IBAction func removeButtonFunc(_ sender: Any) {
        
        self.activityIndicator.startAnimating()
        
        self.object.playListRemove(["authToken":self.appd.authToken,"playlist_id":self.playlist_id,"user_id":UserDefaults.standard.string(forKey: "id")!], url: self.appd.appBaseUrl + "DeletePlaylist")
        {
            (success:Bool, msg:String) -> () in
            
            self.activityIndicator.stopAnimating()
            
            DispatchQueue.main.async {
                
            
            if(!success)
            {
                //error
            }else
            {
                self.dismiss(animated: false, completion: {
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showAllPlayList"), object: nil)
                    
                    var alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", message: msg, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok")
                    
                    alert.show()
                    
                })
            }
         }
       }
    }
    
    
}
