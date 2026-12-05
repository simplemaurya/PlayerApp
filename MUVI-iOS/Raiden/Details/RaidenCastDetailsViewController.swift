//
//  RaidenCastDetailsViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 20/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//


import UIKit
import Foundation
import Muvi6APISDK

class RaidenCastDetailsViewController: UIViewController {
  //MARK: - IBOutlets and Variables
  @IBOutlet weak var castDetailsTableView: UITableView!

  //Cast Details
  var statusBarStyle: UIStatusBarStyle = .lightContent
  let appD = UIApplication.shared.delegate as! AppDelegate
  var castDetails : CastDetails!

  //Cast UUID
  var castUuid: String?
  // variable used for cast and crew array
  var CastCrewDetailsArray:[CastCrewDetailsViewModel] = [CastCrewDetailsViewModel]()
  // variable used for posterUrl string
  var posterURL:String = ""
  // variable used for postername string
  var posterName:String = ""
  // variable used for story string
  var story:String = ""
  // variable used for content type string
  var content_types_id:String = ""
  // variable used for genre string
  var genre:String = ""
  // variable used for posterUrl string
  var posterURLString:String = ""
  // variable used for name string
  var name:String = ""
  // variable used for summary string
  var summary:String = ""
  // variable used for cast_image string
  var cast_image:String = ""
  // variable used for release_date string
  var release_date:String = ""
  // Variable used for accessing Controller()
  var objectC = Controller()

  //It holds the current internet connection status
  var isInternetAvailable: Bool = false

  var controler = Muvi6ApiController()

  // It is used for no internet connection
  var noInternetView : PhoenixNoInternetView!
  
  override func viewDidLoad() {
    super.viewDidLoad()
    // Do any additional setup after loading the view.
    // Do any additional setup after loading the view.
    self.initialSetup()
    self.setUpNavigationBarMenu()
    changeStatusBarStyle()
  }

  //Status Bar Override VC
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

  //MARK: - Initial Setup
  private func initialSetup(){
    self.setBackgroundColor()
    self.setupCastTableView()
    //Add The No Internet Views Over the Window
    if UIApplication.shared.keyWindow != nil {
      let appWindow =  UIApplication.shared.keyWindow!
      self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
      appWindow.addSubview(noInternetView)
    }
    self.noInternetView.isHidden = true
    self.noInternetView.delegate = self
    self.isInternetAvailable = Reachability.isConnectedToNetwork()

    //Activity Indicator
    self.view.addSubview(ProgressIndicator.shared.activityIndicator)

    NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefresh(sender:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
    if #available(iOS 15.0, *) {
      castDetailsTableView.sectionHeaderTopPadding = 0
    }
  }

  override func viewWillAppear(_ animated: Bool) {
      super.viewWillAppear(animated)
    
      NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
      
      if Reachability.isConnectedToNetwork() == false {
          if self.noInternetView != nil {
              self.noInternetView.isHidden = false
          }
      }
  }

  //MARK: - Setup Navigation Bar Menu
  func setUpNavigationBarMenu() {
    self.navigationController?.setNavigationBarHidden(false, animated: true)
    self.navigationController?.navigationBar.isTranslucent = false
    self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
    self.navigationController?.navigationBar.backgroundColor = .clear
    self.setBackgroundColor()

    let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
    backButton.tintColor = UIColor.textColor()
    self.navigationItem.leftBarButtonItem = backButton
      self.navigationItem.removeBarButtonGlass()
  }
  //MARK: - Back Action
  @objc func backAction(){
    self.navigationController?.popViewController(animated: true)
  }


  private func setupCastTableView(){
    self.castDetailsTableView.delegate = self
    self.castDetailsTableView.dataSource = self
    self.castDetailsTableView.backgroundColor = UIColor.clear
    self.castDetailsTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.castDetailsTableView.frame.width, height: 0))
    self.castDetailsTableView.estimatedRowHeight = 44
    self.castDetailsTableView.sectionHeaderHeight = 44
    self.castDetailsTableView.rowHeight = UITableView.automaticDimension

    //Cast Header Cell
    self.castDetailsTableView.register(UINib(nibName: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL)

    //Cast Details Info Cell
    self.castDetailsTableView.register(UINib(nibName: Storyboard.PHOENIX_CAST_DETAILSINFO_TABLEVIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_CAST_DETAILSINFO_TABLEVIEW_CELL)

    //Cast Related Content Cell
    self.castDetailsTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL)
  }


  /// This function is used to dismiss the current ViewController.
  ///
  /// - Parameter sender: It holds the sender Object.
  @objc func dissmiss(_ sender: Any)
  {
    self.navigationController?.popViewController(animated: true)

  }

  /// remoteRefresh : used for refresh for different state
  ///
  /// - Parameter sender:AnyObject
  @objc func remoteRefresh(sender:AnyObject) {
    let castDetailsOperation = BlockOperation{
      // self.castCrewDetails()
    }
    //apiQueue.addOperation(castDetailsOperation)
  }

  //MARK: - Config Header Cell
  func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDetailsPageHeaderCell {
    let cell: PhoenixDetailsPageHeaderCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL, for: indexPath) as! PhoenixDetailsPageHeaderCell
    cell.selectionStyle = .none
    cell.playButton.isHidden = true
    cell.btnWatchNow.isHidden = true
    cell.headerImage.isHidden = false
    cell.gradientOverlay.isHidden = false
    cell.contentView.backgroundColor = UIColor.appbackgroundColor()
    if let posterImage = self.castDetails.castImageDetails?.fileUrl {
      if posterImage != "" {
        cell.setCustomImage(posterUrl: posterImage)
      } else {
        cell.headerImage.image = nil
          cell.headerImage.backgroundColor = .gray
          cell.headerImage.image = UIImage(named: "no_image")
      }
    } else {
      cell.headerImage.image = nil
        cell.headerImage.backgroundColor = .gray
        cell.headerImage.image = UIImage(named: "no_image")
    }
    //cell.btnBack.addTarget(self, action: #selector(self.dissmiss(_:)), for: .touchUpInside)
    return cell
  }


  //MARK: - Config Details Cell
  func configCastDetailsCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixCastDetailsInfoTableViewCell {
    let cell: PhoenixCastDetailsInfoTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_CAST_DETAILSINFO_TABLEVIEW_CELL, for: indexPath) as! PhoenixCastDetailsInfoTableViewCell
    cell.backgroundColor = UIColor.clear
    cell.castName = self.castDetails.castName
    cell.castType = self.castDetails.castTypeDetails?.castTypeName
    cell.castDesc = self.castDetails.castBio
    cell.castBorn = "Born on : Bhubaneswar, India"
  //  cell.castLeadingConstraint.constant = 8
  //  cell.castTrailingConstraint.constant = 8
    cell.setNeedsLayout()
    return cell
  }

  //MARK: - Confi Related Content Cell
  func configCastRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenRelatedContentTableViewCell {
    let cell: RaidenRelatedContentTableViewCell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL, for: indexPath) as! RaidenRelatedContentTableViewCell
    cell.backgroundColor = UIColor.clear
    cell.isHidden = true
    return cell
  }
}

extension RaidenCastDetailsViewController : UITableViewDelegate, UITableViewDataSource {
  func numberOfSections(in tableView: UITableView) -> Int {
    return 2
  }
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    if section == 0 {
      return 2
    } else {
      return 1
    }
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell: UITableViewCell = UITableViewCell()
    if indexPath.section == 0 {
      if indexPath.row == 0 {
        return self.configHeaderCell(tableView, cellForRowAt: indexPath)
      } else if indexPath.row == 1 {
        return self.configCastDetailsCell(tableView, cellForRowAt: indexPath)
      }
    } else if indexPath.section == 1 {
      return self.configCastRelatedContentCell(tableView, cellForRowAt: indexPath)
    }
    return cell
  }

  func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
    if indexPath.section == 0 {
      if indexPath.row == 0 {
        return UIScreen.main.bounds.size.width * 0.8
      } else if indexPath.row == 1 {
        return UITableView.automaticDimension
      }
    } else if indexPath.section == 1 {
      return UITableView.automaticDimension
    }
    return .zero
  }

  func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
    if section == 1 {
      let headerView = UIView()
      let headerButton = UIButton()
      let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
      headerView.addSubview(headerButton)
      headerView.addSubview(headerLabel)
      headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 6, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
      headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 6, leftConstant: 8, bottomConstant: 6, rightConstant: 0, widthConstant: 0, heightConstant: 0)
      headerLabel.textColor = UIColor.textColor()
      if UIDevice.current.userInterfaceIdiom == .pad{
        headerLabel.font = UIFont.lblHeader().withSize(20)
      }else{
        headerLabel.font = UIFont.lblHeader().withSize(14)
      }
      headerLabel.font = headerLabel.font.withSize(14)
      headerButton.titleLabel!.font =  UIFont.btnTitleLabel()
      headerButton.clipsToBounds = true
      headerButton.backgroundColor = UIColor.clear
      headerButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 16, bottom: 5, right: 4)

      //View All Button Icon Image
      let viewAllOriginalImg = UIImage(named: "Icon_viewall")
      let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
      headerButton.setImage(viewAllTintedImage , for: .normal)
      headerButton.tintColor = UIColor.textColor()
      headerButton.imageEdgeInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
      headerButton.imageView?.contentMode = .scaleAspectFill
      if section == 1 {
        headerLabel.text = "Known For".uppercased()
      }
      headerView.isHidden = true
      return headerView
    } else {
      return UIView()
    }
  }

  func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
    if section == 1 {
      return CGFloat.leastNormalMagnitude
    }
    return CGFloat.leastNormalMagnitude
  }
}

extension RaidenCastDetailsViewController : NoInternetConnectionViewDelegate {
  func refreshCurrentViewController(sender: UIButton) {
    if Reachability.isConnectedToNetwork() == true {
      if self.noInternetView != nil{
        self.noInternetView.isHidden = true
      }
    }
    self.castDetailsTableView.reloadData()
  }
  
  func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
    self.isInternetAvailable = isInternetAvailable
  }
}

