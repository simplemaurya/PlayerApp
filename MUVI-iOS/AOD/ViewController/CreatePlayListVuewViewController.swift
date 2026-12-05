//
//  CreatePlayListVuewViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 29/08/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit
import NVActivityIndicatorView

class CreatePlayListVuewViewController: UIViewController,UIGestureRecognizerDelegate,UITextFieldDelegate {

    @IBOutlet weak var createPlayListLabel: UILabel!
    
    @IBOutlet weak var playListNameTextField: UITextField!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var miniView: UIView!
    var object = Controller()
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var activityIndicator:NVActivityIndicatorView!
    
    @IBAction func textFieldEditBegin(_ sender: Any)
    {
        self.playListNameTextField.layer.borderColor = UIColor.btnBackgroundColor().cgColor
    }
    
    @IBAction func cancelButtonfunc(_ sender: Any)
    {
        self.dismiss(animated: false, completion: nil)
    }
    
    @IBAction func saveButtonFunc(_ sender: Any)
    {
        self.view.endEditing(true)
        if (self.playListNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)!
        {
            self.view.makeToast(message: UserDefaults.standard.string(forKey: "playlist_name_not_blank")!, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
        }
        else
        {
            self.addToPlayList()
        }
    }
    
    var is_episode:String = "1"
    var is_content:String = "1"
    
    func addToPlayList()
    {
        self.activityIndicator.startAnimating()
        
            self.object.addToPlayList(["authToken":self.appd.authToken,"playlistname":self.playListNameTextField.text!,"user_id":UserDefaults.standard.string(forKey: "id")!,"is_episode":self.is_episode,"is_content":self.is_content], url: self.appd.appBaseUrl + "addToPlaylist")
        {
            (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async {
                
                
                self.playListNameTextField.resignFirstResponder()
                self.activityIndicator.stopAnimating()
                
                if (!succeeded)
                {
                    //error here
                    print("!succeeded")
                }else
                {
                    self.dismiss(animated: false, completion: {
                        
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showAllPlayList"), object: nil)
                        
                        let alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert"), message: msg, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok"))
                        
//                        alert.show()
                        self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast())
                        
                    })
                }
            }
        }
    }
    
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
        
        
        self.miniView.layer.cornerRadius = 20
        var gesture = UITapGestureRecognizer(target: self, action: "dismissFunc")
        gesture.delegate = self
        self.view.addGestureRecognizer(gesture)
        
        self.miniView.backgroundColor = UIColor(hex: "#0c1233", alpha:1.0)
        
        self.saveButton.backgroundColor = UIColor.btnBackgroundColor()
        self.cancelButton.backgroundColor = UIColor.btnBackgroundColor()
        self.saveButton.layer.cornerRadius = self.appd.cornerRadius
        self.saveButton.clipsToBounds = true
        self.cancelButton.layer.cornerRadius = self.appd.cornerRadius
        self.cancelButton.clipsToBounds = true
        self.saveButton.tintColor = UIColor.white
        self.cancelButton.tintColor = UIColor.white
        
        self.playListNameTextField.delegate = self
        self.playListNameTextField.setTextImage(img: "playList")
        self.playListNameTextField.setBorderCorner(1.0, 23.0, UIColor.black)
        self.playListNameTextField.attributedPlaceholder = NSAttributedString(string: UserDefaults.standard.string(forKey: "playlist_name_hint")!,
                                                                              attributes: [NSAttributedString.Key.foregroundColor: UIColor.placeHolder()])
        self.playListNameTextField.tintColor = UIColor.darkGray
        self.playListNameTextField.textColor = UIColor.whiteTitleColor()
        
        self.createPlayListLabel.text = UserDefaults.standard.string(forKey: "create_your_playlist")
        self.saveButton.setTitle(UserDefaults.standard.string(forKey: "btn_save"), for: .normal)
        self.cancelButton.setTitle(UserDefaults.standard.string(forKey: "btn_cancel"), for: .normal)
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Woody Shaw - Stream Music" || targetName == "BeatsRX"{
            self.view.backgroundColor = UIColor.ContentBackground()
        }
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        navigationController?.navigationBar.isTranslucent = false
        navigationController?.navigationBar.barStyle = .black
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        
        self.view.endEditing(true)
        return false
        
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        if (touch.view?.isDescendant(of: self.miniView))!
        {
            return false
        }else
        {
            return true
        }
        return true
    }
    
    func dismissFunc()
    {
        self.dismiss(animated: false, completion: nil)
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
}
