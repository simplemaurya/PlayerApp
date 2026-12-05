//
//  Untitled.swift
//  MUVI-iOS
//
//  Created by Muvi on 09/12/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import UIKit
import Foundation
import LocalAuthentication

class ReferFriendViewController: UIViewController {
  
  @IBOutlet weak var lblReferralCode: UILabel!
  @IBOutlet weak var txtReferralCode: UITextField!
  
  @IBOutlet weak var btnCopyCode: UIButton!
  @IBOutlet weak var lblReferralLink: UILabel!
  
  @IBOutlet weak var txtReferralLink: UITextField!
  
  @IBOutlet weak var btnCopyLink: UIButton!
  
  @IBOutlet weak var btnShareLink: UIButton!
  
  @IBOutlet weak var lblReferralHistory: UILabel!
  @IBOutlet weak var referralHistoryTableview: UITableView!
  
  @IBOutlet weak var referFriendTableView: UITableView!
  var segmentedControl = UISegmentedControl()
  var filteredData = [ReferFriendModel]()
  
  private var segmentControl: UISegmentedControl!
  private var underlineView: UIView!
  private var underlineConstraint: NSLayoutConstraint?
  private var segmentCount: CGFloat = 4
  
  var referralLink = ""
  let referFriendViewModel = ReferFriendViewModel()
  
  let appD = UIApplication.shared.delegate as! AppDelegate
  
  override func viewDidLoad() {
      super.viewDidLoad()
      setCallBacks()
      initialSetup()
//      setupTextField()
//      setupButton()
//      setUpLabel()
      changeStatusBarStyle()
  }
  
    override var preferredStatusBarStyle: UIStatusBarStyle {
      return appD.statusBarStyle
    }

    func changeStatusBarStyle(){
      switch appD.themeType {
        case 0: appD.statusBarStyle = .lightContent
        case 1: appD.statusBarStyle = .default
        default: break
      }
      setNeedsStatusBarAppearanceUpdate()
    }
  
  func setCallBacks(){
    self.referFriendViewModel.reloadTableview = {success in
      DispatchQueue.main.async{
        self.referFriendTableView.reloadData()
      }
    }
    
    self.referFriendViewModel.setReferralHistoryData = {historyData in
        self.filteredData = historyData
    }
    
    self.referFriendViewModel.showProgressIndicator = {success in
      if success {
          ProgressIndicator.shared.show()
      } else {
          ProgressIndicator.shared.hide()
      }
    }
  }
  
  func setupTextField(){
    
   
    //attributedPlaceholder: NSAttributedString(string: "656700BB", attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor()])
    txtReferralCode.setTextFieldDefaultProperty(font:UIFont.headerlable().withSize(40),textColor: UIColor.textColor(),textAlignment: .center,backgroundColor:.clear,borderColor: UIColor.textColor().withAlphaComponent(0.5))
    txtReferralCode.text = UserDefaults.standard.string(forKey: UDKey.REFERRAL_CODE)
    txtReferralCode.isUserInteractionEnabled = false
    
    txtReferralLink.setTextFieldDefaultProperty(font:UIFont.lblBold().withSize(16),textColor: UIColor.textColor(),textAlignment: .center,backgroundColor:.clear,borderColor: UIColor.textColor().withAlphaComponent(0.5))
    let referralLink = "https://" + (UserDefaults.standard.string(forKey: UDKey.DOMAIN) ?? "") + "/sign-up?refer=" + (UserDefaults.standard.string(forKey: UDKey.REFERRAL_CODE) ?? "")
    txtReferralLink.text = referralLink
    txtReferralLink.isUserInteractionEnabled = false
  }
  
  func setupButton(){
      btnCopyCode.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.COPY_CODE), font:UIFont.lblBold().withSize(15),textColor:UIColor.textColor(),backgroundColor:UIColor.buttonColor())
      
      btnCopyLink.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.COPY), font:UIFont.lblBold().withSize(15),textColor:UIColor.textColor(),backgroundColor:UIColor.placeHolderColor())
      
      btnShareLink.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.SHARE), font:UIFont.lblBold().withSize(15), textColor:UIColor.textColor(),backgroundColor:UIColor.buttonColor())
      
  }
  
  func setUpLabel(){
    lblReferralCode.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_REFERRAL_CODE).uppercased(),font: UIFont.lblBold().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
    lblReferralLink.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_LINK).uppercased(),font: UIFont.lblBold().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
    lblReferralHistory.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_HISTORY).uppercased(),font: UIFont.lblBold().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
  }
  
  func initialSetup(){
    //self.navigationBar.isTranslucent = false
    if self.appD.targetName == "Sigma" {
      self.view.bindToKeyboard()
    }
    referralLink = "https://" + (UserDefaults.standard.string(forKey: UDKey.DOMAIN) ?? "") + "/sign-up?refer=" + (UserDefaults.standard.string(forKey: UDKey.REFERRAL_CODE) ?? "")
    self.referFriendTableView.backgroundColor = UIColor.appbackgroundColor()
    self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    self.referFriendViewModel.getReferralHistory()
    self.setBackgroundColor()
    self.configureNavbar(LanguageTranslation.shared.getLangString(key: LanguageKey.REFER_A_FRIEND))
    
    self.referFriendTableView.separatorColor = UIColor.placeHolderColor()
    self.referFriendTableView.tableFooterView = UIView()
    if #available(iOS 15.0, *) {
      referFriendTableView.sectionHeaderTopPadding = 0
     }
    referFriendTableView.register(
        ReferralHistoryHeaderView.self,
        forHeaderFooterViewReuseIdentifier: ReferralHistoryHeaderView.identifier
    )
  }
  
  //MARK: - Configure the Navigation Bar
  func configureNavbar(_ title: String, isenabled: Bool = true){
      self.navigationController?.setNavigationBarHidden(false, animated: true)
      self.navigationController?.navigationBar.isTranslucent = false
      if #available(iOS 13.0, *) {
          self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
      } else {
          self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
      }
      self.navigationController?.navigationBar.backgroundColor = .clear
      let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
      backButton.tintColor = UIColor.textColor()
      let vcTitleLabelButton = UIButton(type: .custom)
      vcTitleLabelButton.contentHorizontalAlignment = .left
      vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
      vcTitleLabelButton.setTitle(title, for: .normal)
      vcTitleLabelButton.titleLabel?.font = UIFont.lblBold().withSize(18)
      vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
      let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
      self.navigationItem.leftBarButtonItems = []
      self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
      
      if !isenabled {
          self.navigationItem.setLeftBarButtonItems(isEnabled: isenabled)
          vcTitleLabelButton.setTitleColor(UIColor.gray, for: .normal)
      }
      
      self.navigationItem.removeBarButtonGlass()
  }
  
  //MARK: - Back Action
  @objc func backAction(){
      self.navigationController?.popViewController(animated: true)
  }
      
  @IBAction func copyCodeAction(_ sender: Any) {
    UIPasteboard.general.string = txtReferralCode.text
  }
  
  @IBAction func copyLinkAction(_ sender: Any) {
    UIPasteboard.general.string = txtReferralLink.text
  }
  
  @IBAction func shareLinkAction(_ sender: UIButton) {
  }
  
}

extension ReferFriendViewController:UITableViewDelegate,UITableViewDataSource{
  
  func numberOfSections(in tableView: UITableView) -> Int {
      return 3
  }
  
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    if section == 0 || section == 1{
      return 1
    }else if section == 2{
      if self.filteredData.count > 0{
        return self.filteredData.count
      }else{
        return 1
      }
    }
    return 0
  }
  
  func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
    if indexPath.section == 0 || indexPath.section == 1{
      return UITableView.automaticDimension
    }else if indexPath.section == 2{
      if self.filteredData.count > 0{
        return 60
      }else{
        return 100
      }
    }
    return .zero
  }
  
  func configReferralCodeCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> ReferralCodeTableViewCell{
    let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.REFERRAL_CODE_TABLEVIEW_CELL, for: indexPath) as! ReferralCodeTableViewCell
    cell.backgroundColor = UIColor.clear
    cell.selectionStyle = .none
    return cell
  }
  
  func configReferralLinkCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> ReferralLinkTableViewCell{
    let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.REFERRAL_LINK_TABLEVIEW_CELL, for: indexPath) as! ReferralLinkTableViewCell
    cell.backgroundColor = UIColor.clear
    cell.selectionStyle = .none
    cell.delegate = self
   
    cell.txtReferralLink.text = referralLink
    return cell
  }
  
  func configReferralHistoryCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> ReferralHistoryTableViewCell{
    let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.REFERRAL_HISTORY_TABLEVIEW_CELL, for: indexPath) as! ReferralHistoryTableViewCell
    cell.backgroundColor = UIColor.clear
    cell.selectionStyle = .none
    cell.setData(referralData: self.filteredData[indexPath.row])
    
    return cell
  }
  
  func configNoReferralActivityCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> NoReferralActivityTableViewCell{
    let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.NO_REFERRAL_ACTIVITY_TABLEVIEW_CELL, for: indexPath) as! NoReferralActivityTableViewCell
    cell.backgroundColor = UIColor.clear
    cell.selectionStyle = .none
    
    return cell
  }
  
  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    if indexPath.section == 0{
        return configReferralCodeCell(tableView, cellForRowAt: indexPath)
    } else if indexPath.section == 1 {
        return configReferralLinkCell(tableView, cellForRowAt: indexPath)
    } else {
      if self.filteredData.count > 0{
        return configReferralHistoryCell(tableView, cellForRowAt: indexPath)
      }else{
        return configNoReferralActivityCell(tableView, cellForRowAt: indexPath)
      }
    }
  }
    
  func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
    if section == 0 || section == 1{
      return 30.0
    }
    if section == 2{
      return 80.0
    }else{
      return 0
    }
   
  }

  func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
    if section == 0 || section == 1{
      return createLabelHeaderView(section: section)
    }else{
      return createSegmentHeaderView(section: section)
    }
  }
  
  func tableView(_ tableView: UITableView,
                 heightForFooterInSection section: Int) -> CGFloat {
      return 8
  }

  func tableView(_ tableView: UITableView,
                 viewForFooterInSection section: Int) -> UIView? {
      return UIView()
  }
  
  func tableView(_ tableView: UITableView,
                 willDisplay cell: UITableViewCell,
                 forRowAt indexPath: IndexPath) {

      if indexPath.section == 2 {
        cell.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0)
      } else {
        cell.separatorInset = .zero
      }
  }
  
  func createLabelHeaderView(section: Int) -> UIView{
     let headerView = UIView()
     let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 30))
     headerView.addSubview(headerLabel)
     headerView.backgroundColor = .appbackgroundColor()
     headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerView.rightAnchor, topConstant: 0, leftConstant: 20, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
     headerLabel.textColor = UIColor.textColor()
     if UIDevice.current.userInterfaceIdiom == .pad{
       headerLabel.font = UIFont.lblHeader().withSize(20)
     }else{
       headerLabel.font = UIFont.lblHeader().withSize(14)
     }
     if section == 0{
       headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_REFERRAL_CODE)
     }
     if section == 1{
       headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_LINK)
     }
     return headerView
  }
  
  func createSegmentHeaderView(section:Int) -> UIView{
    /*  let containerView = UIView()
      containerView.backgroundColor = .clear

      // Label
      let titleLabel = UILabel()
      
      titleLabel.translatesAutoresizingMaskIntoConstraints = false
      titleLabel.textColor = UIColor.textColor()
      if UIDevice.current.userInterfaceIdiom == .pad{
        titleLabel.font = UIFont.lblHeader().withSize(20)
      }else{
        titleLabel.font = UIFont.lblHeader().withSize(14)
      }
    
      // Segmented Control (NO background)
      let items = [LanguageTranslation.shared.getLangString(key: LanguageKey.ALL), LanguageTranslation.shared.getLangString(key: LanguageKey.AVAILABLE),LanguageTranslation.shared.getLangString(key: LanguageKey.USED),LanguageTranslation.shared.getLangString(key: LanguageKey.PENDING)]
      segmentedControl = UISegmentedControl(items: items)
      segmentedControl.selectedSegmentIndex = 0
      segmentedControl.backgroundColor = .clear
      segmentedControl.selectedSegmentTintColor = .clear
      segmentedControl.translatesAutoresizingMaskIntoConstraints = false
      segmentedControl.removeBorder()
      segmentedControl.addTarget(self,
                                 action: #selector(segmentControlValueChanged(_:)),
                                 for: .valueChanged)

      // Underline
      underlineView = UIView()
      underlineView.backgroundColor = .buttonColor()
      underlineView.translatesAutoresizingMaskIntoConstraints = false

      containerView.addSubview(titleLabel)
      containerView.addSubview(segmentedControl)
      containerView.addSubview(underlineView)
      
        titleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_HISTORY).uppercased()
    
      NSLayoutConstraint.activate([
          titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 8),
          titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),

          segmentedControl.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
          segmentedControl.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
          segmentedControl.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),

          underlineView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 4),
          underlineView.heightAnchor.constraint(equalToConstant: 2),
          underlineView.widthAnchor.constraint(
              equalTo: segmentedControl.widthAnchor,
              multiplier: 1 / segmentCount
          ),
          underlineView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -4)
      ])

      // Leading constraint stored for animation
      underlineConstraint = underlineView.leadingAnchor.constraint(
          equalTo: segmentedControl.leadingAnchor
      )
      underlineConstraint?.isActive = true

      return containerView*/
      let header = referFriendTableView.dequeueReusableHeaderFooterView(
           withIdentifier: ReferralHistoryHeaderView.identifier
       ) as! ReferralHistoryHeaderView

       header.delegate = self
       return header
  }

  
  @objc func segmentControlValueChanged(_ sender: UISegmentedControl){
      print("Selected index:", sender.selectedSegmentIndex)
      let segmentWidth = sender.frame.width / CGFloat(sender.numberOfSegments)
        underlineConstraint?.constant =
            segmentWidth * CGFloat(sender.selectedSegmentIndex)

        UIView.animate(withDuration: 0.25) {
            sender.superview?.layoutIfNeeded()
        }
    self.applyFilter(index:sender.selectedSegmentIndex)
  }
  
  func applyFilter(index:Int){
    switch index{
    case 0:
      filteredData = self.referFriendViewModel.referralHistoryArray
    case 1:
      filteredData = self.referFriendViewModel.referralHistoryArray.filter({$0.status == ReferralStatus.AVAILABLE.rawValue})
    case 2:
      filteredData = self.referFriendViewModel.referralHistoryArray.filter({$0.status == ReferralStatus.USED.rawValue})
    case 3:
      filteredData = self.referFriendViewModel.referralHistoryArray.filter({$0.status == ReferralStatus.PENDING.rawValue})
    default:
      filteredData = self.referFriendViewModel.referralHistoryArray
      break
    }
    UIView.performWithoutAnimation {
      self.referFriendTableView.reloadData()
    }
  }
  
}

extension ReferFriendViewController:ReferralinkDelegate{
  func btnCopyClicked(){
    UIPasteboard.general.string = txtReferralLink.text
    self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_LINK_COPIED),backgroundColor: nil,messageColor: UIColor.toast_message_Color())
  }
  
  func btnShareClicked(){
    ProgressIndicator.shared.show()
    let appName = Bundle.main.infoDictionary?["CFBundleName"]
    
    let text = """
     \(LanguageTranslation.shared.getLangString(key: LanguageKey.I_HAVE_BEEN_USING)) \(appName ?? "") \(LanguageTranslation.shared.getLangString(key: LanguageKey.APP)) \(LanguageTranslation.shared.getLangString(key: LanguageKey.AND)) \(LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_LOVE_TOO)).
     
     \(LanguageTranslation.shared.getLangString(key: LanguageKey.SIGN_UP_USING_MY_LINK)) \(LanguageTranslation.shared.getLangString(key: LanguageKey.AND)) \(LanguageTranslation.shared.getLangString(key: LanguageKey.GET)) \(UserDefaults.standard.string(forKey: UDKey.REFERRAL_DISCOUNT) ?? "")% \(LanguageTranslation.shared.getLangString(key: LanguageKey.DISCOUNT)):
     
     \(referralLink) 
     \(LanguageTranslation.shared.getLangString(key: LanguageKey.OR)) \(LanguageTranslation.shared.getLangString(key: LanguageKey.ENTER_MY_REFERRAL_CODE)) \(UserDefaults.standard.string(forKey: UDKey.REFERRAL_CODE) ?? "") \(LanguageTranslation.shared.getLangString(key: LanguageKey.AT)) \(LanguageTranslation.shared.getLangString(key: LanguageKey.SIGNUP)).
     """
    
    let items = [text] as [Any]
    
    DispatchQueue.main.async {
        ProgressIndicator.shared.hide()
        let activityViewController = UIActivityViewController(activityItems: items, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop ]
        self.present(activityViewController, animated: true, completion: nil)
    }
  }
}

extension ReferFriendViewController:SegmentHeaderDelegate{
  func segmentChanged(index: Int) {
    self.applyFilter(index: index)
  }
    
}
