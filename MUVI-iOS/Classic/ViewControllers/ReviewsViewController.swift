//
//  ReviewsViewController.swift
//  FirstDigital
//
//  Created by MUVI on 26/06/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
//import NVActivityIndicatorView

class ReviewsViewController : UIViewController,UITableViewDataSource,UITableViewDelegate {
    
    
    
    // Outlet for tableview
    @IBOutlet weak var tableViewReviews: UITableView!
    // NavigationBar controller
    var navController:ActionBarNavController!
    // For storing contentlist array
    var contentListArray: [ReviewsViewModel] = [ReviewsViewModel]()
    
    // for getting appdeligate
    let appD = UIApplication.shared.delegate as! AppDelegate
    // for activity indicator
    var activityIndicator : NVActivityIndicatorView!
    //content_id for rating_review
    var id:String = ""
    
    //rating
    var rating_input_by_user:Double!
    
    //reviews
    var reviews_input_by_user:String = ""
    
    // language choose
    var langChoose:String!
    // no of item
    var itemCount:String!
    // message
    var msg:String = ""
    // controller()
    var objectC = Controller()
    // rating show
    var showrating:Int!
    // Facebook name variable
    var fb_Name:String!
    // NavigationbarButton
    var button2: UIBarButtonItem!
    @IBOutlet weak var totalView: UIView!
    // main view
    @IBOutlet weak var btnLinkView: UIView!
    // review text label
    @IBOutlet weak var submitYourReviewText: UILabel!
    // user enter label
    @IBOutlet weak var enterYourText: UILabel!
    // textview
    @IBOutlet weak var txtView: UITextView!
    // rating
    @IBOutlet weak var rating: CosmosView!
    // submit button
    @IBOutlet weak var btnSubmit: UIButton!
    // click button
    @IBOutlet weak var clickBtnLink: UIButton!
    // tabebiew extend
    @IBOutlet weak var tableViewExtending: NSLayoutConstraint!
    
    
    
    let buttonAttributes : [NSAttributedString.Key : Any] = [
        NSAttributedString.Key(rawValue: NSAttributedString.Key.font.rawValue) : UIFont.boldSystemFont(ofSize: 17),
        NSAttributedString.Key(rawValue: NSAttributedString.Key.foregroundColor.rawValue) : UIColor.buttonColor(),
        NSAttributedString.Key(rawValue: NSAttributedString.Key.underlineStyle.rawValue) : NSUnderlineStyle.single.rawValue]

    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationItem.accessibilityLabel = "page_title_review"

        self.tableViewReviews.estimatedRowHeight = 20.0
        self.tableViewReviews.rowHeight = UITableView.automaticDimension
        self.tableViewReviews.isOpaque = false
        self.tableViewReviews.backgroundView = nil
        self.tableViewReviews.isHidden = true
        self.submitYourReviewText.font = UIFont.lblHeader()
        self.rating.emptyBorderColor = UIColor.ratingColor()
        self.rating.filledBorderColor = UIColor.ratingColor()
        self.rating.filledColor = UIColor.ratingColor()
        self.enterYourText.font = UIFont.lblNormal()
        self.txtView.font = UIFont.lblNormal()
        self.submitYourReviewText.textColor = UIColor.textColor()
        self.btnSubmit.backgroundColor = UIColor.buttonColor()
        
        self.btnSubmit.accessibilityIdentifier = "post_review"
        self.rating.accessibilityIdentifier = "review_rating"
        self.txtView.accessibilityIdentifier = "review_textfield"
        
        // self.submitYourReviewText.backgroundColor = UIColor.buttonColor()
        self.btnSubmit.titleLabel?.font = UIFont.btnTitleLabel()
        self.tableViewReviews.tableFooterView = UIView()
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(ReviewsViewController.dissmiss(_:)))
        button2.accessibilityIdentifier = "back"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        if let con = UserDefaults.standard.string(forKey: "reviews")
        {
            self.title = con
        }else
        {
            self.title = "Reviews"
        }
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        
        if Reachability.isConnectedToNetwork() == true {
            self.view.addSubview(activityIndicator)
            
            self.activityIndicator.startAnimating()
            
            
            
            
            //function call
            self.ViewRatingReview()
            
            
            
            //register cell
            self.tableViewReviews.register(UINib(nibName: "TableScrollViewReviews", bundle: nil), forCellReuseIdentifier: "TableScrollViewReviews")
            
            
            
            
            //hiding submit view
            print("Showing Rating value:-\(String(describing: self.showrating))")
            if self.showrating == 0
            {
                totalView.isHidden = true
                
                //tableview extending all over
                tableViewExtending.constant = 0
                
            }
            
            
            
            //            let ratings: Double = Double((indexPath as NSIndexPath).row) / 99 * 5
            //            rating.rating = ratings
            
            if let con = UserDefaults.standard.string(forKey: "submit_rating")
            {
                submitYourReviewText.text = con
            }else
            {
                submitYourReviewText.text = "Submit your Rating"
            }
            
            
            if let con = UserDefaults.standard.string(forKey: "enter_review_here")
            {
                enterYourText.text = con
            }else
            {
                enterYourText.text = "Enter your Review here...max 50 characters"
            }
            
            
            btnSubmit.setTitle(UserDefaults.standard.string(forKey: "btn_post_review"), for: .normal)
            
//            if let con = UserDefaults.standard.string(forKey: "btn_post_review")
//            {
//                btnSubmit.setTitle(con, for: .normal)
//            }else
//            {
//                btnSubmit.setTitle("Post Review", for: .normal)
//            }
            
            
            if let con = UserDefaults.standard.string(forKey: "need_login_to_review")
            {
                clickBtnLink.setTitle(con, for: .normal)
            }else
            {
                clickBtnLink.setTitle("You need to login to add your review.", for: .normal)
            }
            
            clickBtnLink.accessibilityIdentifier = "login_link"
            
            btnSubmit.addTarget(self, action: #selector(ReviewsViewController.submitForReview(_:)), for: .touchUpInside)
            //notification trigger
            NotificationCenter.default.addObserver(self, selector: #selector(ReviewsViewController.reloadViewRating), name: NSNotification.Name(rawValue: "valueForReview"), object: nil)
            
            
            
        }
            
        else
        {
            var no_internet_connection = "No Internet Connection."
            var alert = "Alert"
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                no_internet_connection = con
            }
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }
            var btnok:String = "Ok"
            
            if let con = UserDefaults.standard.string(forKey:"btn_ok")
            {
                btnok = con
            }
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                self.dismiss(animated: true, completion: nil)
            }
            
            
            // Add the actions
            alertController.addAction(okAction)
            
            
            // Present the controller
            self.present(alertController, animated: true, completion: nil)
            self.tableViewReviews?.isHidden = true
            //  self.view.makeToast("No internet connection. Please try again.", backgroundColor: nil, messageColor: nil)
            activityIndicator.stopAnimating()
            
        }
        
        if let con = UserDefaults.standard.string(forKey: "need_login_to_review")
        {
            let attributeString = NSMutableAttributedString(string: con,
                                                            attributes: buttonAttributes)
            self.clickBtnLink.setAttributedTitle(attributeString, for: .normal)
        }
        else
        {
            let attributeString = NSMutableAttributedString(string: "You need to login to add your review.",
                                                            attributes: buttonAttributes)
            self.clickBtnLink.setAttributedTitle(attributeString, for: .normal)
            //clickBtnLink.setTitle("", for: .normal)
        }
        
        
        self.totalView.backgroundColor = UIColor.appbackgroundColor()
        self.clickBtnLink.backgroundColor = UIColor.clear
        // self.clickBtnLink.setTitleColor(UIColor.buttonColor(), for: .normal)
        self.totalView.backgroundColor = UIColor.appbackgroundColor()
        self.tableViewReviews.backgroundColor = UIColor.appbackgroundColor()
        self.rating.emptyBorderColor = UIColor.ratingColor()
        self.rating.filledBorderColor = UIColor.ratingColor()
        self.rating.filledColor = UIColor.ratingColor()
        self.enterYourText.textColor = UIColor.buttonColor()
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.btnSubmit.backgroundColor = UIColor.buttonColor()
        self.btnSubmit.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.btnLinkView.backgroundColor = UIColor.appbackgroundColor()
        
    }
    
    
    
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        
    
        
        let defaults = UserDefaults.standard
        
        if let name = defaults.string(forKey: "Keylogin"){
            print("Showing rating value:-\(String(describing: self.showrating))")
            
            if self.showrating == 0 {
                self.btnLinkView.isHidden = true
                self.totalView.isHidden = true
                self.tableViewExtending.constant = 0
            }
            else
            {
                self.btnLinkView.isHidden = true
                self.totalView.isHidden = false
            }
        }
        else
        {
            self.btnLinkView.isHidden = false
            self.totalView.isHidden = true
            self.clickBtnLink.isHidden = false
            self.clickBtnLink.addTarget(self, action: #selector(ReviewsViewController.clickToLoginPage(_:)), for: .touchUpInside)
        }

        
    }
    
    
    
    /// dissmiss : for dismissal
    ///
    /// - Parameter sender: Any
    @objc func dissmiss(_ sender: Any)
    {
        DispatchQueue.main.async(execute: { () -> Void in
            
            if let c = self.objectC.task{
                if self.objectC.task.state == .completed || self.objectC.task.state == .running
                {
                    print("Satys its running")
                    self.objectC.task.cancel()
                }
            }
            self.dismiss(animated: false, completion: nil)
            
        })
        
    }
    
    
    
    @objc func reloadViewRating(){
        self.ViewRatingReview()
    }
    
    
    
    
    
    
    
    
    /// submitForReview : for review submitting
    ///
    /// - Parameter sender: UIButton
    @objc func submitForReview(_ sender: UIButton)
    {
        print("Function call started")
        self.activityIndicator.startAnimating()
        view.endEditing(true)
        //setting rating entered
        let ratings: Double = Double(rating.rating)
        rating_input_by_user = ratings
        print("ratings entered:-\(String(describing: rating_input_by_user))")
        
        
        //setting review entered
        let reviewpart:String = String(txtView.text)
        reviews_input_by_user = reviewpart
        print("reviews entered:-\(reviews_input_by_user)")
        
        //function call
        self.SaveRatingReview()
       
    }
    
    
    
    
    /// clickToLoginPage : goto Login page
    ///
    /// - Parameter sender: UIButton
    @objc func clickToLoginPage(_ sender: UIButton)
    {
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
        
        //sign in and sign up process
        destination.mainPageComing = "reviewpage"
        destination.reviewComing = "true"
        print("DIpyassssss:\(destination.reviewComing)")
        
        
        let navigationController = UINavigationController(rootViewController: destination)
        navigationController.modalPresentationStyle = .fullScreen
        present(navigationController, animated: false, completion: nil)
    }
    
    
    
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        print(contentListArray.count)
        return contentListArray.count
    }
    
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "TableScrollViewReviews", for: indexPath as IndexPath) as! TableScrollViewReviewsCell
       
        cell.selectionStyle = .none
        cell.reviewViewModel = contentListArray[indexPath.row]
 
        return cell
    }
  
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        
        return UITableView.automaticDimension
        
    }
    
 
    
    
    
    //***** API call ----- Created by Dipya on 26/5/2017 ******
    /// SaveRatingReview : for Saving rating and reviews
    func SaveRatingReview(){
        
        
        
        print("Required parameters:- \((self.id,UserDefaults.standard.string(forKey: "id"),self.appD.authToken,self.rating_input_by_user,self.reviews_input_by_user))")
       

//       self.reviews_input_by_user = self.reviews_input_by_user.encodeEmoji
        //restricting special character
        self.addingRatingReview(["authToken": self.appD.authToken,"content_id": self.id, "user_id":UserDefaults.standard.string(forKey: "id")!, "rating":String(self.rating_input_by_user)], url: self.appD.appBaseUrl + "AddContentRating?" + "review=\(self.reviews_input_by_user)") { (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                //  self.activityIndicator.stopAnimating()
                
                if(!succeeded){
                    
                    self.activityIndicator.stopAnimating()
                }
                else
                {
                    print("saved")
                    
                    print("Content for Saved Array :-\(self.contentListArray.count)")
                    NotificationCenter.default.post(name: Notification.Name(rawValue: "reloadReview"), object: nil)
                    //function call
                    //self.ViewRatingReview()
                    
                    self.changedViewRatingReview()
                    //self.tableViewReviews.reloadData()
                    self.tableViewExtending.constant = 0
                    self.totalView.isHidden = true
                    self.activityIndicator.stopAnimating()
                    
                }
            })
        }
        
    }
 
    /// addingRatingReview : for adding reviews and rating
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: Post data as _ succeeded and _msg
    func addingRatingReview(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        //restricting special character
        let c  = url.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!
        
        var request = URLRequest(url: URL(string: c)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        
        print("ParametersInSave\((params["authToken"],params["content_id"],params["user_id"],params["rating"],params["review"]))")
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["content_id"], forHTTPHeaderField: "content_id")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(params["rating"], forHTTPHeaderField: "rating")
        request.setValue(params["review"], forHTTPHeaderField: "review")
         request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }            
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
                if let parseJSON = json {
                    
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        
                        print("Succes: \(success)")
                        
                        if success == 200{
                            postCompleted(true, "Added successfully")
                            
                            
                        }
                            
                        else
                        {
                            
                            
                            postCompleted(false, "Please check your Internet Connection.")
                        }
                        
                    }
                    return
                }
                else {
                   
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        
        task.resume()
        
    }
    
    
    
    
    
    
    
    
    
    //**** Calling API call ----- Created by Dipya on 24/5/2017 *****
    
    /// ViewRatingReview : for viewing rating and reviews
    func ViewRatingReview()
    {
        
        print("View Rating Review is called")
        
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.langChoose = c
        }
        
        
        if Reachability.isConnectedToNetwork() == true {
            
            activityIndicator.startAnimating()
            
            
            print(self.appD.authToken)
            
            
            var user_id:String = ""
            
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                user_id = con
                print("Dipya's UserId:-\(con)")
            }
            
            //to avoid twice reloading of data
            self.contentListArray.removeAll()
            self.objectC.postForRate(["authToken": self.appD.authToken,"content_id": self.id, "user_id":user_id], url: self.appD.appBaseUrl + "ViewContentRating") { (succeeded: Bool, msg: String,_ data:[ContentForRate],_ showrating:Int) -> () in
                
                
                DispatchQueue.main.async(execute: { () -> Void in
                    print("Coming here for Rate Review........")
                    
                    
                    self.activityIndicator.stopAnimating()
                    if (!succeeded)
                    {
                        
                        // self.view.makeToast(message: "No content to Display.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                    else
                    {
                        
                        
                        if data.count == 0
                        {
                            
                            //hidding one view showing another view
                            let defaults = UserDefaults.standard
                            
                            if let name = defaults.string(forKey: "Keylogin") {
                                print("Showing rating value:-\(String(describing: self.showrating))")
                                
                                if self.showrating == 0 {
                                    self.btnLinkView.isHidden = true
                                    self.totalView.isHidden = true
                                    self.tableViewExtending.constant = 0
                                }
                                else
                                {
                                    self.btnLinkView.isHidden = true
                                    self.totalView.isHidden = false
                                }
                            }
                            else
                            {
                                self.btnLinkView.isHidden = false
                                self.totalView.isHidden = true
                                self.clickBtnLink.isHidden = false
                                self.clickBtnLink.addTarget(self, action: #selector(ReviewsViewController.clickToLoginPage(_:)), for: .touchUpInside)
                            }
                        
                            
                        }
                        else
                        {
                            print("Santanu here")
                            self.contentListArray.removeAll()
                            
                             self.contentListArray = data.map({return ReviewsViewModel(reviewModel: $0)})
                            print("Content Array :-\(self.contentListArray.count)")
                            
                            
                            self.showrating = showrating
                            print("Showing the rating status value:-\(String(describing: self.showrating))")
                            
                            
                            
                            //hidding one view showing another view
                            let defaults = UserDefaults.standard
                            
                            if let name = defaults.string(forKey: "Keylogin"){
                                print("Showing rating value:-\(String(describing: self.showrating))")
                                
                                if self.showrating == 0 {
                                    self.btnLinkView.isHidden = true
                                    self.totalView.isHidden = true
                                    self.tableViewExtending.constant = 0
                                }
                                else
                                {
                                    self.btnLinkView.isHidden = true
                                    self.totalView.isHidden = false
                                }
                            }
                            else
                            {
                                self.btnLinkView.isHidden = false
                                self.totalView.isHidden = true
                                self.clickBtnLink.isHidden = false
                                self.clickBtnLink.addTarget(self, action: #selector(ReviewsViewController.clickToLoginPage(_:)), for: .touchUpInside)
                            }
                            
                            
                            
                            
                            self.tableViewReviews?.isHidden = false
                            self.tableViewReviews?.reloadData()
                            self.activityIndicator.stopAnimating()
                            
                        }
                    }
                })
                
            }
        }
        else{
            
            var no_internet_connection = "No Internet Connection."
            var alert = "Alert"
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                no_internet_connection = con
            }
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }
            var btnok:String = "Ok"
            
            if let con = UserDefaults.standard.string(forKey:"btn_ok")
            {
                btnok = con
            }
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                self.dismiss(animated: true, completion: nil)
            }
            
            
            // Add the actions
            alertController.addAction(okAction)
            
            
            // Present the controller
            self.present(alertController, animated: true, completion: nil)
            // Connect to internet and and choose any sorting option to reload.
            
            self.tableViewReviews?.isHidden = true
            self.tableViewReviews.backgroundColor = UIColor.white
            self.activityIndicator.stopAnimating()
            
            // activityIndicator.stopAnimating()
        }
        
        
    }
    
    
    
    
    
    var titlesForRate = [ContentForRate]()
    
    
    /// changepostForRate : Rating change action
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: Post data as _succeeded , _msg , _data and _showrating
    func changepostForRate(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[ContentForRate],_ showrating:Int) -> ()) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd hh:mm:ss a"
        //print("Permalink" + params["permalink"]!)
        self.titlesForRate = [ContentForRate]()
        
        
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        
        print("ParametersInView\((params["authToken"],params["content_id"],params["user_id"]))")
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["content_id"], forHTTPHeaderField: "content_id")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue("lastupload", forHTTPHeaderField: "orderby")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let taskddd = session.dataTask(with: request, completionHandler: { data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error",[ContentForRate](), 1)
                return
            }
            
            let err: NSError? = nil
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
           
            
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        NSLog("2")
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            NSLog("3")
                            postCompleted(false, "Authentication Failure",self.titlesForRate, 1)
                        }
                            
                        else
                        {
                            //show rating
                            if let showratings = parseJSON["showrating"] as? Int
                            {
                                self.showrating = showratings
                            }
                            else
                                
                            {
                                self.showrating = 1
                            }
                            
                            
                            let myBoard: NSArray = parseJSON["rating"] as! NSArray
                            // self.titles.removeAll(keepCapacity: false)
                            
                            for index:Int in 0  ..< myBoard.count {
                                
                                let json = myBoard[index] as! NSDictionary
                                
                                var displayname = ""
                                var createddate = ""
                                var rating = ""
                                var review = ""
                                var statusForCMSPart = ""
                                
                                
                                if let statusFromCMS = json["status"] as? String
                                {
                                    statusForCMSPart = statusFromCMS
                                }
                                else
                                {
                                    statusForCMSPart = ""
                                }
                                
                                if(statusForCMSPart != "0"){
                                    // NSLog("\(index)")
                                    if json["display_name"] as? String == nil
                                    {
                                        displayname = "Unknown User"
                                    }else{
                                        displayname = json["display_name"] as? String ?? ""
                                    }
                                    
                                    
                                    
                                    createddate = json["created_date"] as? String ?? ""
                                    
                                    
                                    if let ratingpart = json["rating"] as? String
                                    {
                                        rating = ratingpart
                                    }
                                    else
                                    {
                                        rating = ""
                                    }
                                    
                                    if let reviewpart = json["review"] as? String
                                    {
                                        review = reviewpart
                                    }
                                    else
                                    {
                                        review = ""
                                    }
                                    
                                    
                                    
                                    
                                    let movie:ContentForRate = ContentForRate(display_name: displayname, created_date: createddate, rating: rating, review: review, statusForCMSPart:statusForCMSPart)
                                    
                                    self.titlesForRate.append(movie)
                                }
                                
                            }
                            
                            
//                            UserDefaults.standard.set(self.showrating, forKey: "showrating")
//                            if UserDefaults.standard.bool(forKey: "APIDataCaching") {
//                                let data = try JSONEncoder().encode(self.titlesForRate)
//                                Storage.addObject(data, to: .caches, as: "ViewContentRating\(params["content_id"] ?? "")\(params["user_id"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
//                            }
                            postCompleted(true, "Data Received",self.titlesForRate,self.showrating)
                            
                            //self.titles.removeAll()
                            
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error",self.titlesForRate,1)
                }
            }
            catch {
                // report error
            }
        })
        
        taskddd.resume()
        //}
    }
    
    
    
    
    
    
    
    /// changedViewRatingReview : for changing rewies and rating
    func changedViewRatingReview()
    {
        
        print("View Rating Review is called")
        
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.langChoose = c
        }
        
        
        if Reachability.isConnectedToNetwork() == true {
            
            activityIndicator.startAnimating()
            
            
            print(self.appD.authToken)
            
            
            var user_id:String = ""
            
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                user_id = con
                print("Dipya's UserId:-\(con)")
            }
            
            //to avoid twice reloading of data
            
            
            self.changepostForRate(["authToken": self.appD.authToken,"content_id": self.id, "user_id":user_id], url: self.appD.appBaseUrl + "ViewContentRating") { (succeeded: Bool, msg: String,_ data:[ContentForRate],_ showrating:Int) -> () in
                
                
                DispatchQueue.main.async(execute: { () -> Void in
                    print("Coming here for Rate Review........")
                    
                    
                    self.activityIndicator.stopAnimating()
                    if (!succeeded)
                    {
                        
                    }
                    else
                    {
                        
                        
                        if data.count == 0
                        {
                        }
                        else
                        {
                            print("Santanu here")
                            self.contentListArray.removeAll()
                            
                            self.contentListArray = data.map({return ReviewsViewModel(reviewModel: $0)})
                            print("Content Array :-\(self.contentListArray.count)")
                            
                            
                            self.showrating = showrating
                            print("Showing the rating status value:-\(String(describing: self.showrating))")
                            
                            
                            
                            
                            //hidding one view showing another view
                            let defaults = UserDefaults.standard
                            
                            if let name = defaults.string(forKey: "Keylogin") {
                                print("Showing rating value:-\(String(describing: self.showrating))")
                                
                                if self.showrating == 0 {
                                    self.btnLinkView.isHidden = true
                                    self.totalView.isHidden = true
                                    self.tableViewExtending.constant = 0
                                }
                                else
                                {
                                    self.btnLinkView.isHidden = true
                                    self.totalView.isHidden = false
                                }
                            }
                            else
                            {
                                self.btnLinkView.isHidden = false
                                self.clickBtnLink.isHidden = false
                                self.totalView.isHidden = true
                                self.clickBtnLink.addTarget(self, action: #selector(ReviewsViewController.clickToLoginPage(_:)), for: .touchUpInside)
                            }
                            
                            
                            
                            
                            self.tableViewReviews?.isHidden = false
                            self.tableViewReviews?.reloadData()
                            self.activityIndicator.stopAnimating()
                            
                        }
                    }
                })
                
            }
        }
        else{
            
            var no_internet_connection = "No Internet Connection."
            var alert = "Alert"
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                no_internet_connection = con
            }
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }
            var btnok:String = "Ok"
            
            if let con = UserDefaults.standard.string(forKey:"btn_ok")
            {
                btnok = con
            }
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                self.dismiss(animated: true, completion: nil)
            }
            
            
            // Add the actions
            alertController.addAction(okAction)
            
            
            // Present the controller
            self.present(alertController, animated: true, completion: nil)
            // Connect to internet and and choose any sorting option to reload.
            
            self.tableViewReviews?.isHidden = true
            self.tableViewReviews.backgroundColor = UIColor.white
            self.activityIndicator.stopAnimating()
            
            // activityIndicator.stopAnimating()
        }
        
        
    }
    
    
    
    
    
    @IBAction func dismiss(_ sender: Any) {
        
        self.dismiss(animated: false, completion: nil)
        
        
        //triggering notifiation for data reload in Details Page
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "dismiss"), object: nil)
        
    }
    
}

extension String {
    var encodeEmoji: String{
        if let encodeStr = NSString(cString: self.cString(using: .nonLossyASCII)!, encoding: String.Encoding.utf8.rawValue){
            return encodeStr as String
        }
        return self
    }
    
    var decodeEmoji: String{
        let data = self.data(using: String.Encoding.utf8);
        let decodedStr = NSString(data: data!, encoding: String.Encoding.nonLossyASCII.rawValue)
        if let str = decodedStr{
            return str as String
        }
        return self
    }
}
