//
//  RenameViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 30/08/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit
import NVActivityIndicatorView

class RenameViewController: UIViewController,UITextFieldDelegate,UIGestureRecognizerDelegate {

    var activityIndicator:NVActivityIndicatorView!
    var object = Controller()
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    @IBOutlet weak var miniView: UIView!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    
    @IBOutlet weak var editPlayListLabel: UILabel!
    var playlist_id:String = ""
    var list_name = ""
    @IBAction func saveButtonFunc(_ sender: Any) {
        self.view.endEditing(true)
        if (self.textField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)!
        {
            self.view.makeToast(message: UserDefaults.standard.string(forKey: "playlist_name_not_blank")!, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
        }
        else if (self.textField.text?.hasPrefix(" "))!
        {
            self.view.makeToast(message: UserDefaults.standard.string(forKey: "playlist_name_not_blank")!, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
        }
        else
        {
            self.PlayListNameEditFunc()
        }
    }
    
    @IBAction func cancelButtonFunc(_ sender: Any)
    {
        self.dismiss(animated: false, completion: nil)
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
        
        
        
        //button background color change
        self.saveButton.backgroundColor = UIColor.btnBackgroundColor()
        self.saveButton.tintColor = UIColor.buttonTextColor()
        
        self.cancelButton.backgroundColor = UIColor.btnBackgroundColor()
        self.cancelButton.tintColor = UIColor.buttonTextColor()
        
        //textfield deleget here
        self.textField.delegate = self
        self.textField.text = self.list_name
        //getsure here
        var gest = UITapGestureRecognizer(target: self, action: "dismiss")
        gest.delegate = self
        self.view.addGestureRecognizer(gest)
//        self.textField.setBorderCorner(1.0, 23.0, UIColor.black)
//        self.textField.attributedPlaceholder = NSAttributedString(string: "Enter PlayList Name",
//                                                                              attributes: [NSForegroundColorAttributeName: UIColor.gray])
        self.miniView.backgroundColor = UIColor(hex:"#0c1233",alpha:1.0)
        
        self.saveButton.backgroundColor = UIColor.btnBackgroundColor()
        self.cancelButton.backgroundColor = UIColor.btnBackgroundColor()
        self.saveButton.layer.cornerRadius = 15.0
        self.saveButton.clipsToBounds = true
        self.cancelButton.layer.cornerRadius = 15.0
        self.cancelButton.clipsToBounds = true
        self.saveButton.tintColor = UIColor.white
        self.cancelButton.tintColor = UIColor.white
        
        self.textField.delegate = self
        self.textField.setTextImage(img: "playList")
        self.textField.setBorderCorner(1.0, 23.0, UIColor.black)
        self.textField.attributedPlaceholder = NSAttributedString(string: UserDefaults.standard.string(forKey: "playlist_name_hint")!,
                                                                  attributes: [NSAttributedString.Key.foregroundColor: UIColor.placeHolder()])
        self.textField.tintColor = UIColor.darkGray
        self.textField.textColor = UIColor.whiteTitleColor()
        
        self.editPlayListLabel.text = UserDefaults.standard.string(forKey: "edit_playlist_name")
        self.saveButton.setTitle(UserDefaults.standard.string(forKey: "btn_save"), for: .normal)
        self.cancelButton.setTitle(UserDefaults.standard.string(forKey: "btn_cancel"), for: .normal)
        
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
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        
        self.view.endEditing(true)
        return false
        
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    
    func PlayListNameEditFunc()
    {
        self.activityIndicator.startAnimating()
        self.object.PlayListNameEdit(["authToken":self.appd.authToken,"playlist_id":self.playlist_id,"user_id":UserDefaults.standard.string(forKey: "id")!,"playlist_name":self.textField.text!], url: self.appd.appBaseUrl + "PlayListNameEdit")
        {
            (success:Bool, msg:String) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                    //error
                }else
                {
                    self.dismiss(animated: false, completion: {
                    
                         NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showAllPlayList"), object: nil)
                        
                        var alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert"), message: msg, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok"))
                        
                        alert.show()
                        
                    })
                    
                }
            }
        }
    }
}
