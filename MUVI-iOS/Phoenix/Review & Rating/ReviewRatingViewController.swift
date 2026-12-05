//
//  ReviewRatingViewController.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 28/08/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class ReviewRatingViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var writeAReview: UIButton!
    @IBOutlet weak var tableViewBottomConstraint: NSLayoutConstraint!
    let appD = UIApplication.shared.delegate as! AppDelegate
    var window: UIWindow!
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var ratingViewModel = RatingReviewViewModel()
    var contentUuid = ""
    var contentName = ""
    var noInternetView : PhoenixNoInternetView!
    var shouldShowWriteReview = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        setUpNavigationBarMenu()
        setupCallBack()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.ratingViewModel.callReviewListingAPI(contentUuid: contentUuid, contentName: contentName)
    }
    
    //MARK: - Override the Status Bar
    override var preferredStatusBarStyle: UIStatusBarStyle {
      return statusBarStyle
    }
    
    func changeStatusBarStyle(){
      switch appD.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
      }
      setNeedsStatusBarAppearanceUpdate()
    }
    
    func initialSetup(){
        self.setBackgroundColor()
        self.changeStatusBarStyle()
        
        self.tableView.backgroundColor = .clear
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 0
        }
        self.appD.currentWindowPIP = UIApplication.shared.keyWindow
        
        if tableView.responds(to: #selector(getter: UIView.layoutMargins)) {
            tableView.estimatedRowHeight = 144.5
            tableView.rowHeight = UITableView.automaticDimension
        }
       
        self.tableView.separatorColor = .clear
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(UIInputViewController.dismissKeyboard))

       view.addGestureRecognizer(tap)
        
        writeAReview.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.WRITE_A_REVIEW), font:UIFont.lblBold().withSize(17), isEnabled: true)
        self.writeAReview.backgroundColor = UIColor.buttonColor()
        self.writeAReview.tintColor = .textColor()
        self.writeAReview.isHidden = true
        if !shouldShowWriteReview{
            self.tableViewBottomConstraint.constant = 10
        }
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    //MARK: - Setup Call Backs From View Model
    private func setupCallBack(){
//        //MARK: - Show Alert
//        ratingViewModel.showAlert = { alert in
//            self.present(alert, animated: true, completion: nil)
//        }
        
        //MARK: - Toast
        ratingViewModel.showToastMessage = { message in
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        //MARK: - Reload Table View
        ratingViewModel.reloadTableView = { success in
            self.tableView.reloadData()
            if !self.ratingViewModel.hidePostCell {
                self.writeAReview.isHidden = !self.shouldShowWriteReview
            }
            self.tableViewBottomConstraint.constant = self.writeAReview.isHidden ? 10 : 80
        }
        
        //MARK: - Show Progress Indicator
        ratingViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        //MARK: - No Internet -
        ratingViewModel.noInternet = { success in
            if success {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = false
                }
                ProgressIndicator.shared.hide()
                self.tableView.isScrollEnabled = false
                self.tableView.isUserInteractionEnabled = false
            }
        }
        
        ratingViewModel.reviewPosted = {success in
            if success{
                self.writeAReview.isHidden = true
                self.tableViewBottomConstraint.constant = 10
                self.shouldShowWriteReview = true
                self.ratingViewModel.postedReview = true
                self.ratingViewModel.callReviewListingAPI(contentUuid: self.contentUuid, contentName: self.contentName)
            //  self.navigationController?.popViewController(animated: false)
            }
        }
        
        ratingViewModel.makeToast = { message in
            self.view.makeToast(message: message,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
        }
    }
    
    //MARK: - Setup Navigation Bar Menu
    func setUpNavigationBarMenu() {
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        self.navigationController?.navigationBar.backgroundColor = .clear
        self.setBackgroundColor()
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.WRITE_A_REVIEW), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    //MARK: - Back Action
    @objc func backAction(){
      self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: - Login Page Func
    func gotoLoginPage(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    @IBAction func writeAReviewTapped(_ sender: UIButton) {
        self.writeAReview.isHidden = true
        self.tableViewBottomConstraint.constant = 10
        self.shouldShowWriteReview = false
        self.tableView.reloadData()
    }
}

extension ReviewRatingViewController:UITableViewDelegate,UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            return 1
        }else{
            if self.ratingViewModel.listingApiCalled{
                if self.ratingViewModel.reviewListingArr.count > 0{
                    return self.ratingViewModel.reviewListingArr.count
                }
                else{
                    return 1
                }
            }else{
                return 0
            }
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0{
            let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.POST_REVIEW_TABLEVIEW_CELL, for: indexPath) as! PostReviewTableViewCell
            cell.delegate = self
            cell.selectionStyle = .none
            return cell
        }
        else if indexPath.section == 1{
            if self.ratingViewModel.reviewListingArr.count > 0{
                let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.RATING_LISTING_TABLEVIEW_CELL, for: indexPath) as! RatingListingTableViewCell
                cell.setData(reviewData: self.ratingViewModel.reviewListingArr[indexPath.row])
                cell.selectionStyle = .none
                return cell
            }else{
                let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.NO_RATING_TABLEVIEW_CELL, for: indexPath) as! NoRatingTableViewCell
                cell.selectionStyle = .none
                return cell
            }
        }
        else{
            let tableviewCell = UITableViewCell()
            tableviewCell.backgroundColor = .appbackgroundColor()
            return tableviewCell
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 1{
            let headerView = UIView()
            let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
            headerView.addSubview(headerLabel)
            headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerView.rightAnchor, topConstant: 12, leftConstant: 20, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
            headerLabel.textColor = UIColor.textColor()
            if UIDevice.current.userInterfaceIdiom == .pad{
                headerLabel.font = UIFont.lblHeader().withSize(20)
            }else{
                headerLabel.font = UIFont.lblHeader().withSize(14)
            }
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.RATINGS_REVIEWS).uppercased()
            headerView.backgroundColor = .appbackgroundColor()
            return headerView
        }else{
            return UIView()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if (section == 1) {
            return 44.0
        }
        return 0.0
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 && !self.ratingViewModel.hidePostCell && !shouldShowWriteReview{
            return UITableView.automaticDimension
        }else if indexPath.section == 1{
            return UITableView.automaticDimension
        }else{
            return 0
        }
        
    }
    
}

extension ReviewRatingViewController:PostReviewDelegate{
    func postReviewTapped(rating: Int, review: String) {
            view.endEditing(true)
            self.ratingViewModel.postReview(userUuid: UserDefaults.standard.string(forKey: "id") ?? "", contentUuid: contentUuid, rating: rating, review: review)
    }
    
    func maxCharacter(limitCrossed: Bool) {
        if limitCrossed{
            view.endEditing(true)
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.MAX_CHARACTER), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
}
