//
//  EPGViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 21/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

var currentPositionFrame = CGRect()
let defaultSlotWidth: CGFloat = 160.0
var indicatorOffset: CGFloat = 0
var indicatorHeight: CGFloat = 0
var defaultProgramHeight: CGFloat = 44
let programCellSpacing: CGFloat = 5.0

class EPGViewController: UIViewController {
    
    @IBOutlet weak var channelTableView: UITableView!
    @IBOutlet weak var programCollectionView: UICollectionView!
    @IBOutlet weak var daysCollectionView: UICollectionView!
    @IBOutlet weak var noChannelLabel: UILabel!
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var window: UIWindow!
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var programTimesArray = [Date]()
    var programDaysData = [String]()
    var selectedDayIndex = 0
    var isInitalApicalled: Bool = false
    var noInternetView : PhoenixNoInternetView!
    private var wasInternetAvailable = false
    
    //View Model
    let epgViewModel = EPGViewModel.shared
    
  
   private var isScrolling = false
  
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
    }
    
    //MARK: - Initial Setup Function
    func initialSetup(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.setBackgroundColor()
        let targetName = Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String ?? ""
        self.navigationItem.leftBarButtonItem = self.setLiveTvNavigation(title: LanguageTranslation.shared.getLangString(key: LanguageKey.LIVE_TV))
        self.navigationItem.removeBarButtonGlass()
        indicatorHeight = self.getWindowHeight()
        // initialSetup loads the channels; reachability should reload only on reconnection.
        self.wasInternetAvailable = Reachability.isConnectedToNetwork()
        //No internet
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
          let appWindow =  UIApplication.shared.keyWindow!
          self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
          appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        
        
        self.noChannelLabel.isHidden = true
        self.noChannelLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.THERE_IS_NO_CHANNEL_FOUND), font: UIFont.lblNormal().withSize(17) ,textColor: .textColor(), textAlignment: .center)
        
        self.viewModelCallBack()
        self.isInitalApicalled = false
        self.setupFloatyButton(action: #selector(floatyButtonTapped))
        
        self.programTimesArray = self.generateTimeArray()
        self.programDaysData = self.getWeekdayNamesStartingFromToday()
        
        self.programCollectionView.delegate = self
        self.programCollectionView.dataSource = self
        EPGStoryboardManager.registerCollectionViewCell(.EPGParentCollectionViewCell, in: self.programCollectionView)
        
        self.daysCollectionView.delegate = self
        self.daysCollectionView.dataSource = self
        EPGStoryboardManager.registerCollectionViewCell(.EPGDaysCollectionViewCell, in: self.daysCollectionView)
        self.daysCollectionView.backgroundColor = UIColor.clear
        
        self.channelTableView.delegate = self
        self.channelTableView.dataSource = self
        self.channelTableView.backgroundColor = .clear
        self.channelTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.channelTableView.frame.width, height: 0))
        self.channelTableView.showsVerticalScrollIndicator = false
        self.channelTableView.showsVerticalScrollIndicator = false
        self.channelTableView.separatorStyle = .none
        if #available(iOS 15.0, *) {
            self.channelTableView.sectionHeaderTopPadding = 0
        }
        
        EPGStoryboardManager.registerTableViewCell(.EPGChannelTableViewCell, in: self.channelTableView)
        
        NotificationCenter.default.addObserver(self, selector: #selector(updateView(_:)), name: Notification.Name("updateView"), object: nil)
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(handleAudioMiniCloseNotification(_:)),
                                               name: Notification.Name("audioMiniClose"),
                                               object: nil)
        
        //MARK: EPG changes - New
        self.getAllChannelList { success in
            DispatchQueue.main.async {
                if !success {
                    if self.epgViewModel.channelListArray.count == 0 {
                        self.view.makeToast(message: "No channel to display", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                } else {
                    _ = self.epgViewModel.channelListArray
                    self.isInitalApicalled = true
                    self.updateChannelUI()
                }
            }
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("updateView"), object: nil)
        NotificationCenter.default.removeObserver(self, name: Notification.Name("audioMiniClose"), object: nil)
    }
    
    //MARK: - Method to update the channel table view scroll.
    @objc func updateView(_ notification : Notification) {
        if let data = notification.userInfo as? [String: CGFloat]{
            let check = data["data"] ?? 0.0
            self.channelTableView.contentOffset = CGPoint(x: channelTableView.contentOffset.x, y: check)
        }
    }
    
    @objc private func handleAudioMiniCloseNotification(_ notification: Notification) {
        if let userInfo = notification.userInfo,
           let data = userInfo["data"] as? Bool {
            if data {
                self.adjustFloatyPositionVC()
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    }
    
    func setLiveTvNavigation(title:String) -> UIBarButtonItem {
        let titleLabel = UILabel()
        titleLabel.setLabelDefaultProperty(text:  title, font: UIFont.lblBold().withSize(20),textColor: UIColor.textColor(),textAlignment: .center)
        return UIBarButtonItem(customView: titleLabel)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            DispatchQueue.main.async {
                tabBarController.updateAudioStricyPlayerPortion(viewController: self)
            }
        }
        
        //MARK: EPG changes - New
        if self.isInitalApicalled {
            self.getAllChannelList { success in
                DispatchQueue.main.async {
                    if !success {
                        if self.epgViewModel.channelListArray.count == 0 {
                            self.view.makeToast(message: "No channel to display", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        }
                    } else {
                        self.updateChannelUI()
                    }
                }
            }
        }
        
        self.adjustFloatyPositionVC()
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "ThanthiOne" || targetName == "Starrrt App" {
            self.hideFloatyButton()
        } else {
            if UserDefaults.standard.value(forKey: "mini_status") == nil {
                self.hideFloatyButton()
            } else if UserDefaults.standard.value(forKey: "mini_status") != nil {
                if UserDefaults.standard.value(forKey: "mini_status") as! String != "1" {
                    self.hideFloatyButton()
                }
            } else {
                self.showFloatyButton()
            }
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return statusBarStyle
    }
    
    private func changeStatusBarStyle(){
        switch appD.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
        }
        setNeedsStatusBarAppearanceUpdate()
    }
    
    private func viewModelCallBack(){
        epgViewModel.showActivityIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        epgViewModel.noInternet = { success in
            if success {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                }
            } else {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = true
                }
            }
        }
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        print("Memory warning received in \(String(describing: self))")
    }
    
    //MARK: - Function to check if current time matches any time in the array
    //////interval in seconds so multiplying 60
    ///30 is the interval time
    func getCurrentTimeIndex(timeArray: [Date], interval: TimeInterval = 30 * 60) -> Int {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        dateFormatter.timeZone = TimeZone.current // Ensure correct time zone is set
        
        // Format the current time string
        let currentTimeString = dateFormatter.string(from: Date())
        guard let currentTimeDate = dateFormatter.date(from: currentTimeString) else {
            return 0
        }
        
        for (index, time) in timeArray.enumerated() {
            let timeString = dateFormatter.string(from: time)
            if let timeDate = dateFormatter.date(from: timeString) {
                let timeDifference = abs(currentTimeDate.timeIntervalSince(timeDate))
                if timeDifference <= interval {
                    return index
                }
            }
        }
        return 0
    }
    
    //MARK: - Method to get the current cell position in side collection view.
    func getCellPositionInCollectionView(collectionView: UICollectionView, indexPath: IndexPath) -> CGPoint? {
        if indexPath.section < collectionView.numberOfSections &&
           indexPath.item < collectionView.numberOfItems(inSection: indexPath.section) {
            if let cellAttributes = collectionView.layoutAttributesForItem(at: indexPath) {
                return cellAttributes.frame.origin
            }
        }
        return nil
    }
    
    //Remove Line
    private func removeLineView(from containerView: UICollectionView) {
        DispatchQueue.main.async {
            if let lineView = containerView.viewWithTag(1002) {
                lineView.removeFromSuperview()
            }
            ProgressIndicator.shared.hide()
        }
    }
}


extension EPGViewController : UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == self.daysCollectionView {
            return self.programDaysData.count
        }else{
            return 1
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        if collectionView == self.daysCollectionView{
            guard let cell = EPGStoryboardManager.dequeueCollectionViewCell(in: collectionView, identifier: .EPGDaysCollectionViewCell, for: indexPath) as? EPGDaysCollectionViewCell else {
                return UICollectionViewCell()
            }
            cell.backgroundColor = .placeHolderColor()
            
            let dayName = self.programDaysData[indexPath.item]
            let combinedText = getDayWithFormattedDate(for: dayName, at: indexPath.item)
            cell.titleLabel.text = combinedText
            cell.titleLabel.font = .normalText()
            cell.titleLabel.textColor = .textColor()
            cell.backgroundColor = indexPath.item == self.selectedDayIndex ? .buttonColor() : .placeHolderColor()
            cell.layer.cornerRadius = 4
            cell.clipsToBounds = true
            cell.tag = indexPath.item
            return cell
        } else {
            guard let cell = EPGStoryboardManager.dequeueCollectionViewCell(in: collectionView, identifier: .EPGParentCollectionViewCell, for: indexPath) as? EPGParentCollectionViewCell else {
                return UICollectionViewCell()
            }
            cell.timesArray = self.programTimesArray
            cell.setData(epgChannelData: self.epgViewModel.channelListArray, dayIndex: self.selectedDayIndex)
            cell.programDataTableViewCell.reloadData()
            cell.programTimeCollectionViewCell.reloadData()
            
            cell.backgroundColor = UIColor.clear
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == self.daysCollectionView {
            let dayName = self.programDaysData[indexPath.item]
            let combinedText = getDayWithFormattedDate(for: dayName, at: indexPath.item)
            let textSize = (combinedText as NSString).size(withAttributes: [
                NSAttributedString.Key.font: UIFont.normalText()
            ])
            let padding: CGFloat = 20.0
            let totalWidth = textSize.width + padding
            return CGSize(width: totalWidth, height: 35)
        } else {
            
            
            let cellDefaultWidth: CGFloat = defaultSlotWidth
            let spacing: CGFloat = 5.0
            let totalSlots = 48
            
            // Calculate total width
            let totalSlotWidth = cellDefaultWidth * CGFloat(totalSlots) // Total slot width
            let totalSpacingWidth = spacing * CGFloat(totalSlots - 1)   // Total spacing width
            let totalWidth = totalSlotWidth + totalSpacingWidth         // Total width of collection view
           
            return CGSize(width: totalWidth, height: self.programCollectionView.frame.height)
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if collectionView == self.daysCollectionView {
            return 10
        } else {
            return programCellSpacing
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        if collectionView == self.daysCollectionView {
            return 10
        } else {
            return programCellSpacing
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == self.daysCollectionView {
            if self.selectedDayIndex == indexPath.item {
                return
            }
            self.selectedDayIndex = indexPath.item
            self.daysCollectionView.reloadData()
            self.programCollectionView.reloadData()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.scrollToCurrentTime()
            }
        }
    }
    
    
    func getDayWithFormattedDate(for dayName: String, at index: Int) -> String {
        let today = Date()
        let calendar = Calendar.current
        var formattedDate = ""
        var dayPrefix = dayName
        
        if let targetDate = calendar.date(byAdding: .day, value: index, to: today) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd MMM"
            formattedDate = dateFormatter.string(from: targetDate)
            if index == 0 {
                dayPrefix = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.TODAY))"
            } else {
                dateFormatter.dateFormat = "E"
                dayPrefix = dateFormatter.string(from: targetDate)
            }
        }
        
        return "\(dayPrefix)/\(formattedDate)"
    }
    
}

extension EPGViewController : UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.epgViewModel.channelListArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = EPGStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .EPGChannelTableViewCell, for: indexPath) as? EPGChannelTableViewCell else {
            return UITableViewCell()
        }
        
        let channel = epgViewModel.channelListArray[indexPath.row]
        cell.backgroundColor = .clear
        cell.dayTitleLabel.isHidden = true
        cell.channelLogoImageView.isHidden = true
        cell.innerView.backgroundColor = .gray
        cell.channelLogoImageView.image = nil
        
        if let logoURL = URL(string: channel.channelLogo), !channel.channelLogo.isEmpty {
            cell.channelLogoImageView.isHidden = false
            cell.channelLogoImageView.kf.setImage(with: logoURL)
        } else {
            cell.dayTitleLabel.isHidden = false
            cell.dayTitleLabel.text = channel.channelName
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.width, height: 55))
        headerView.backgroundColor = .appbackgroundColor()
        
        let innerView = UIView()
        innerView.backgroundColor = .placeHolderColor()
        innerView.layer.cornerRadius = 8
        innerView.layer.masksToBounds = true
        headerView.addSubview(innerView)
        
        innerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            innerView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 10),
            innerView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -10),
            innerView.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 5),
            innerView.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -5)
        ])
        
        let titleLabel = UILabel()
        titleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.CHANNELS)
        titleLabel.textColor = .textColor()
        titleLabel.font = .normalText().withSize(14)
        titleLabel.textAlignment = .center
        innerView.addSubview(titleLabel)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: innerView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: innerView.centerYAnchor)
        ])
        
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 55
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 55
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.navigateToChannelDetailsPage(indexPath: indexPath)
    }
    
    private func navigateToChannelDetailsPage(indexPath: IndexPath){
        let channel = epgViewModel.channelListArray[indexPath.row]
        if MuviTemplate.shared.activeTemplate == .Phoenix  {
            let vc = EPGStoryboardManager.instantiateViewController(.EPGDetailsPageViewController, from: .EPG) as! EPGDetailsPageViewController
            vc.permalink = channel.channelUuid
            vc.poster = channel.channelBanner
            vc.structureUuid = channel.structureUuid
            vc.banner = channel.channelBanner
            vc.channelDetails = channel
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            let vc = EPGStoryboardManager.instantiateViewController(.EPGDetailsRaidenViewController, from: .EPG) as! EPGDetailsRaidenViewController
            vc.permalink = channel.channelUuid
            vc.poster = channel.channelBanner
            vc.structureUuid = channel.structureUuid
            vc.banner = channel.channelBanner
            vc.channelDetails = channel
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

extension EPGViewController {
    private func scrollToCurrentTime() {
        
        guard self.selectedDayIndex == 0 else {
            removeLineView(from: self.programCollectionView)
            return
        }
        
        let currentTime = Date()
        let offset = self.calculateOffset(for: currentTime)
        indicatorOffset = offset
        guard let cell = self.programCollectionView.cellForItem(at: IndexPath(item: 0, section: 0)) as? EPGParentCollectionViewCell,
              let _ = cell.programDataTableViewCell.cellForRow(at: IndexPath(item: 0, section: 0)) as? EPGParentProgramTableViewCell else {
            ProgressIndicator.shared.hide()
            return
        }
        
        currentPositionFrame = CGRect(
            origin: CGPoint(x: offset - 8, y: 0),
            size: CGSize(width: 8, height: self.programCollectionView.frame.height)
        )
        cell.programDataTableViewCell.reloadData()
        self.channelTableView.reloadData()
        self.addLineViewIndicator(containerView: self.programCollectionView, offSet: offset)
        self.programCollectionView.setContentOffset(CGPoint(x: offset - 200, y: 0), animated: true)
        
        ProgressIndicator.shared.hide()
    }
    
    func addLineViewIndicator(containerView: UICollectionView, offSet: CGFloat) {
        DispatchQueue.main.async {
            if let lineView = containerView.viewWithTag(1002) {
                lineView.removeFromSuperview()
            }
            
            let lineContainer = UIView(frame: CGRect(
                origin: CGPoint(x:  offSet - 8, y: 60),
                size: CGSize(width: 8, height: indicatorHeight)
            ))
            lineContainer.tag = 1002
            let verticalLine = UIView(frame: CGRect(
                origin: CGPoint(x: (lineContainer.frame.width - 2) / 2, y: 0),
                size: CGSize(width: 1, height: indicatorHeight)
            ))
            verticalLine.backgroundColor = .red
            let horizontalLine = UIView(frame: CGRect(
                origin: CGPoint(x: (lineContainer.frame.width - 20) / 2, y: -2),
                size: CGSize(width: 20, height: 1)
            ))
            horizontalLine.backgroundColor = .red
            lineContainer.addSubview(verticalLine)
            lineContainer.addSubview(horizontalLine)
            containerView.addSubview(lineContainer)
        }
    }
    
    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
        self.appD.currentAudioPlayingId = ""
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
}

extension DateFormatter {
    static let epgDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.timeZone = TimeZone.current
        return formatter
    }()
}


extension  EPGViewController {
    
    //MARK: - Go To Login Page Here
    func gotoLoginPage(){
        self.stopCurrentPlayer()
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
            let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
            viewController.mainTabbar = self.tabBarController
            viewController.modalPresentationStyle = .fullScreen
            self.present(viewController, animated: false, completion: nil)
        } else {
            let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
            let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
            viewController.mainTabbar = self.tabBarController
            viewController.modalPresentationStyle = .fullScreen
            self.present(viewController, animated: false, completion: nil)
        }
    }
    
    @objc private func floatyButtonTapped() {
        
        guard (UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil) else {
            self.gotoLoginPage()
            return
        }
        
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.VC.deviceVideoListing) as! DeviceVideoListingViewController
        destination.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(destination, animated: true)
    }
}

extension UIViewController {
    //MARK: - Method to get the week days
    func getWeekdayNamesStartingFromToday() -> [String] {
        let calendar = Calendar.current
        let today = Date()
        let weekdayIndex = calendar.component(.weekday, from: today)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE"
        var weekdayNames: [String] = []
        for offset in 1...7 {
            if let date = calendar.date(byAdding: .day, value: offset-1, to: today) {
                let weekdayName = dateFormatter.string(from: date)
                if weekdayName == dateFormatter.string(from: today){
                    weekdayNames.append("\(LanguageTranslation.shared.getLangString(key: LanguageKey.TODAY))")
                }else{
                    weekdayNames.append("\(weekdayName)")
                }
            }
        }
        
        return weekdayNames
    }
    
    func generateTimeArray() -> [Date] {
        var timeArray = [Date]()
        var calendar = Calendar.current
        calendar.timeZone = TimeZone.current
        let todayStart = calendar.startOfDay(for: Date())
        var currentTime = todayStart
        
        // Iterate through the day in 30-minute intervals
        while calendar.component(.day, from: currentTime) == calendar.component(.day, from: todayStart) {
            timeArray.append(currentTime)
            currentTime = calendar.date(byAdding: .minute, value: 30, to: currentTime)!
        }
        
        return timeArray
    }
    
    func formatTimeArray(_ dates: [Date]) -> [String] {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        dateFormatter.timeZone = TimeZone.current
        
        return dates.map { dateFormatter.string(from: $0) }
    }
    
    func formatTime(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        dateFormatter.timeZone = TimeZone.current
        return dateFormatter.string(from: date)
    }
    
    func calculateOffset(for time: Date) -> CGFloat {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone.current
        let hour = calendar.component(.hour, from: time)
        let minute = calendar.component(.minute, from: time)
        
        let totalMinutes = hour * 60 + minute
        let totalSlots = CGFloat(totalMinutes) / 30.0
        return totalSlots * (defaultSlotWidth + programCellSpacing)
    }
    
    func getWindowHeight() -> CGFloat {
        guard let window = UIApplication.shared.windows.first else {
            return UIScreen.main.bounds.height
        }
        return window.frame.height
    }
    
}

extension EPGViewController : NoInternetConnectionViewDelegate {
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        let connectionRestored = !self.wasInternetAvailable && isInternetAvailable
        self.wasInternetAvailable = isInternetAvailable

        guard isInternetAvailable else {
            return
        }
        
        if self.noInternetView != nil{
            self.noInternetView.isHidden = true
        }

        guard connectionRestored else {
            return
        }
        
        //MARK: EPG changes - New
        self.getAllChannelList { success in
            DispatchQueue.main.async {
                if !success {
                    if self.epgViewModel.channelListArray.count == 0 {
                        self.view.makeToast(message: "No channel to display", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                } else {
                    self.updateChannelUI()
                }
            }
        }
    }
    
    func refreshCurrentViewController(sender: UIButton) {
    }
}

extension EPGViewController:UIScrollViewDelegate{
  func scrollViewDidScroll(_ scrollView: UIScrollView) {

        if isScrolling { return }

        isScrolling = true

        if scrollView == channelTableView {

          NotificationCenter.default.post(name: NSNotification.Name(rawValue :"updateProgramCellView"), object: self, userInfo : ["data" : self.channelTableView.contentOffset.y])
          
        }

        isScrolling = false
    }

}

//MARK: - EPG New API Changes
extension EPGViewController {
    
    //Get all channel list from api
    func getAllChannelList(completion: @escaping (Bool) -> Void) {
        guard let templateUuid = UserDefaults.standard.string(forKey: "templateUuid"), !templateUuid.isEmpty else {
            completion(false)
            return
        }
        
        self.epgViewModel.epgChannelListApi(templateUuid: templateUuid) { success in
            completion(success)
            return
        }
    }
    
    //Update UI based on channel list api response
    func updateChannelUI() {
        DispatchQueue.main.async {
            self.channelTableView.reloadData()
            self.programCollectionView.reloadData()
            self.noChannelLabel.isHidden = (self.epgViewModel.channelListArray.count > 0)
            let gap: CGFloat = programCellSpacing
            let numberOfItems = CGFloat(self.epgViewModel.channelListArray.count)
            indicatorHeight = ((defaultProgramHeight + gap) * numberOfItems - gap) + 50
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.scrollToCurrentTime()
            }
        }
    }
}
