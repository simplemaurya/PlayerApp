//
//  CastViewController.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 10/01/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//
/* view controller getting and showing cast and crew details like their name and cast type. comment by santanu */

import Foundation
import UIKit

class CastViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,ActionBarNavControllerDelegate, UIGestureRecognizerDelegate
{
    //variable for Controller()
    var objectC = Controller()
   // var castDetail:[CastDetails] = [CastDetails]()
    // variable for storing Cast in array
    var castData: [CastViewModel] = [CastViewModel]()
    // variable for navigation Controller
    var navController:ActionBarNavController!
    // variable for Tapgesture
    var tapBGGesture: UITapGestureRecognizer!
    // variable for menu
    var menuShow: Bool = false
    // variable for collectionView
    @IBOutlet weak var myCollectionView: UICollectionView!
    //var castArray = ["Ben Affleck","Narshimha", "Tom Hardy", "Nicole Kiddman", "Angelo","Kristian"]
    var reuseIdentifier = "Cell"
    //variable for storing permalink
    var permalink: String?
    // variable for appdeligate
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    // cast array Variable
    var castArray :[String] = []
    // celebrity array variable
    var celeb_image :[String] = []
    // cast type array variable
    var cast_type :[String] = []
    // muvi unique id  variable
    var muvi_uniq_id: String?
    // barButton item
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    
    
    //added by DIpya
    var showrating:Int!
    
    //rating
    var rating:String!
    
    //reviews
    var reviews:String!
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    var activityIndicator:NVActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        self.myCollectionView.delegate = self
        self.myCollectionView.dataSource = self
        
        if let con = UserDefaults.standard.string(forKey: "cast_crew_button_title")
        {
            self.navigationItem.title = con
        }else{
            self.navigationItem.title = "Cast and Crew"
        }
        
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
       // activityIndicator.startAnimating()
        
        //getting all cast details
        self.castDetails()
        
        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
        tapBGGesture.delegate = self
        tapBGGesture.numberOfTapsRequired = 1
        tapBGGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapBGGesture)
        
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(CastViewController.dissmiss(_:)))
        
        navigationItem.setLeftBarButton(button2, animated: false)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.myCollectionView.backgroundColor = UIColor.clear
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)

    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        let defa = UserDefaults.standard
        defa.setValue("true", forKey: "casrTrue")
        defa.synchronize()
        
    }
    
    /// dissmiss : used for dismissing
    ///
    /// - Parameter sender: Any
    @objc func dissmiss(_ sender: Any)
    {
//        DispatchQueue.main.async {
//             if let c = self.objectC.task {
//                           if self.objectC.task.state == .completed || self.objectC.task.state == .running
//                           {
//
//                               self.objectC.task.cancel()
//                           }
//                       }
//                       self.dismiss(animated: false, completion: nil)
//        }
        self.navigationController?.popViewController(animated: true)
    }
    
    
    
    /// settingsBGTapped : Setting Button Tapped
    @objc func settingsBGTapped()  {
        
        print("Called gesture")
        self.navController.hideDropDownMenu()
        self.appd.menuShow = false
        
        
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        return true
    }
    /// gestureRecognizer : used for menu gesture
    ///
    /// - Parameters:
    ///   - gestureRecognizer: UIGestureRecognizer
    ///   - otherGestureRecognizer: UIGestureRecognizer
    /// - Returns: Bool
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if self.appd.menuShow == true{
            return true
        }
        return false
    }
 
    /// canAutoRotate : Used for Autorotating
    ///
    /// - Returns: Bool
    override func canAutoRotate() -> Bool {
        return false
    }
   
    
    /// castDetails : Called for CastDetails
    func castDetails(){
        if self.isInternetAvailable {
            print(self.permalink as Any)
            if self.castData.count == 0
            {
                self.myCollectionView.isHidden = true
                self.myCollectionView.backgroundColor = UIColor.white
                
                self.view.makeToast(message: UserDefaults.standard.string(forKey: "no_content") ?? "No Cast Found", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                
                
            }else{
                
                self.myCollectionView.isHidden = false
                self.myCollectionView.reloadData()
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    /// dismissVC : used for dismiss the ViewController
    ///
    /// - Parameter sender: AnyObject
    @IBAction func dismissVC(_ sender: AnyObject)
    {
        self.dismiss(animated: true, completion: nil)
        
    }
    func didRotateMain(_ sender:AnyObject)
    {
      
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        print("Count:-- \(self.castData.count)")
        return self.castData.count
    }
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
       
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CastndCrewCell", for: indexPath) as! CastndCrewCell
        
        cell.castndCrewViewModel = castData[indexPath.row]
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        let cell = collectionView.cellForItem(at: indexPath) as! CastndCrewCell
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let destination = storyboard.instantiateViewController(withIdentifier: "CastAndCrewDetailsViewController") as! CastAndCrewDetailsViewController
        
        destination.permalink = self.castData[indexPath.item].permalink
        print("Permalink going there:-\(String(describing: self.castData[indexPath.item].permalink))")
        destination.permalinkForFollow = self.castData[indexPath.item].permalink
        destination.rating = self.rating
        destination.reviews = self.reviews
        print(self.showrating as Any)
        destination.showrating = self.showrating
        
        destination.bgImage = cell.castImage.image ?? UIImage()
        
//        let navigationController = ActionBarNavController(rootViewController: destination)
//        navigationController.modalPresentationStyle = .fullScreen
//        present(navigationController, animated: true, completion: nil)
        self.navigationController?.pushViewController(destination, animated: true)
        
    }


  
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        if UIDevice.current.userInterfaceIdiom == .phone{
            if UIDevice.current.orientation.isLandscape{
                let sectionInsets = UIEdgeInsets(top: 5.0, left: 2.5, bottom: 40.0, right: 2.5)
                return sectionInsets
            }
            else{
                let sectionInsets = UIEdgeInsets(top: 3.0, left: 2.5, bottom: 40.0, right: 2.5)
                return sectionInsets
            }
        }
        else{
            let sectionInsets = UIEdgeInsets(top: 3.0, left: 2.0, bottom: 40.0, right: 2.0)
            return sectionInsets
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        var width:CGFloat!
        var height:CGFloat!
       
        if UIDevice.current.userInterfaceIdiom == .phone{
            let cellSpacing = CGFloat(1) //Define the space between each cell
            let leftRightMargin = CGFloat(15) //If defined in Interface Builder for "Section Insets"
            let numColumns = CGFloat(1) //The total number of columns you want
            
            let totalCellSpace = cellSpacing
            let screenWidth = UIScreen.main.bounds.width
            width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
            width = width + 4
            height = 120
          
        }
        else
        {
            let cellSpacing = CGFloat(1) //Define the space between each cell
            let leftRightMargin = CGFloat(12) //If defined in Interface Builder for "Section Insets"
            let numColumns = CGFloat(2) //The total number of columns you want
            let totalCellSpace = cellSpacing * (numColumns - 1)
            let screenWidth = UIScreen.main.bounds.width
            width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns + 3.5
            height = 130.0//whatever height you want
            
        }
        
        return CGSize(width: width, height: height);
        
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout
        collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if UIDevice.current.userInterfaceIdiom == .phone{
            
            return 2.0
        }
        else
        {
            return 1.5
        }
    }

}
extension CastViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.noInternetView != nil{
            self.noInternetView.isHidden = true
        }
        self.castDetails()
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}
