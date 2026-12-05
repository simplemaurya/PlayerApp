//
//  PhoenixVideoResolutionViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 13/02/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class PhoenixVideoResolutionViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIGestureRecognizerDelegate{
    @IBOutlet var tableHeight: NSLayoutConstraint!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var tableBottom: NSLayoutConstraint!
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var genreFilterArray:[GenreFilterModel] = [GenreFilterModel]()
    var menuIconArray:[String] = [String]()
    var sizeArray:[String] = [String]()
    var selectedLangArray: [String] = [String]()
    var indexvalue:Int = 0
    var genreFilterAppend:[String] = [String]()
    var isGenreName:Bool = false
    var isChecked:Bool = false
    var tapBGGesture: UITapGestureRecognizer!
    var apiCon:String!
    var activityIndicator:NVActivityIndicatorView!
    var objectC = Controller()
    var delegate: PhoenixVideoResolutionDelegate?
    var currentVideoData: MuviPlayerModel!
    var selectOrder: String = ""
    let apiQueue = OperationQueue()

    override func viewDidLoad() {
        
        
        if self.appD.isMiniPlayerRunning{
            self.tableBottom.constant = 65
        }
        super.viewDidLoad()
        self.selectedLangArray.removeAll()
        self.selectedLangArray.append(self.appD.videoDetailsModel[0].url)
        self.changeStatusBarStyle()
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        self.tableView.estimatedRowHeight = 40
        self.tableView.backgroundColor = UIColor.tabBarColor() // .appbackgroundColor().lighter()
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        // self.selectedLangArray.append(UserDefaults.standard.string(forKey: "LangChoose")!)
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        activityIndicator.startAnimating()
        self.tableView.register(UINib(nibName: "DownloadResolutionCell", bundle: nil), forCellReuseIdentifier: "DownloadResolutionCell")
        
        self.tableView.register(UINib(nibName: "FilterBy", bundle: nil), forCellReuseIdentifier: "FilterBy")
        
        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(VideoResolutionViewController.settingsBGTapped))
        tapBGGesture.delegate = self
        tapBGGesture.numberOfTapsRequired = 1
        tapBGGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapBGGesture)
       
        if self.appD.videoDetailsModel.count > 0{
            let url = self.appD.videoDetailsModel[0].url
            if !url.contains("m3u8"){
                self.view.backgroundColor = UIColor.clear
                self.tableView.isHidden = true
                self.getContentLength(urlString: url, index: 0)
            }else{
                self.tableView.isHidden = false
                activityIndicator.stopAnimating()
            }
        }
       // self.view.backgroundColor = UIColor.backgroundOverlayColor()
        self.tableHeight.constant = (self.appD.videoDetailsModel.count > 0 ?  (CGFloat(self.appD.videoDetailsModel.count * 30) + 50.0)  : 0) + (UIApplication.shared.windows.first?.safeAreaInsets.bottom ?? 0.0)
        self.tableView.layoutIfNeeded()
        if #available(iOS 15.0, *) {
          tableView.sectionHeaderTopPadding = 0
        }
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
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
    func getContentLength(urlString: String, index: Int){
        let url = URL(string: urlString)!
        fetchContentLength(for: url, completionHandler: { contentLength in
            
            DispatchQueue.main.async(execute: {
                self.appD.videoDetailsModel[index].videoSize = contentLength
                if(index == self.appD.videoDetailsModel.count){
                    self.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
                    self.tableView.isHidden = false
                    self.tableView.reloadData()
                    self.activityIndicator.stopAnimating()
                }
                else{
                    let nextIndex = index + 1
                    if nextIndex < self.appD.videoDetailsModel.count{
                        self.getContentLength(urlString: self.appD.videoDetailsModel[nextIndex].url, index: nextIndex)
                    }
                    else{
                        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
                        self.tableView.isHidden = false
                        self.tableView.reloadData()
                        self.activityIndicator.stopAnimating()
                    }
                    
                }
            })

        })
    }

    
    
    func fetchContentLength(for url: URL, completionHandler: @escaping (_ contentLength: String) -> ()) {
        
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        
        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
            guard error == nil, let response = response as? HTTPURLResponse, let contentLength = response.allHeaderFields["Content-Length"] as? String else {
                completionHandler("0")
                return
            }
            completionHandler(contentLength)
        }
        
        task.resume()
    }
    
    //MARK: Button Action
    
    /// cancelFunction : cancel button effect
    ///
    /// - Parameter sender: Any
    @IBAction func cancelFunction(_ sender: Any) {
        
          self.dismiss(animated: false, completion: nil)
        
    }
    /// applyFunction : apply button effect
    ///
    /// - Parameter sender: Any
    @IBAction func applyFunction(_ sender: Any) {
        
         self.selectOrder = self.selectedLangArray.joined(separator: ",")
        print("selectOrder:\(self.selectOrder)")
        let imageDataDict:[String: String] = ["URL": self.selectOrder]
        // post a notification
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Resolution"), object: nil, userInfo: imageDataDict)
        self.dismiss(animated: false, completion:nil)
    }
    
    /// settingsBGTapped : setting button effect
    @objc func settingsBGTapped()  {
        
        delegate?.getResolutionValue(resolution: nil, videoData: nil)
        
        print("Called gesture")
        self.dismiss(animated: false, completion: nil)
        
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if (touch.view?.isDescendant(of: self.tableView))!
        {
            return false
        }else
        {
            return true
        }
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.appD.videoDetailsModel.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "DownloadResolutionCell", for: indexPath) as! DownloadResolutionCell
        cell.backgroundColor = UIColor.clear
        if self.appD.videoDetailsModel[indexPath.row].url.contains("m3u8"){
             cell.downloadresolution.text = self.appD.videoDetailsModel[indexPath.row].resolution + "p"
        }else{
            cell.downloadresolution.text = (indexPath.row == 0) ? self.appD.videoDetailsModel[indexPath.row].resolution : self.appD.videoDetailsModel[indexPath.row].resolution + "p"
        }
        cell.downloadSize.text = "(\(String(format: "%.1f",CGFloat((Int(self.appD.videoDetailsModel[indexPath.row].videoSize) ?? 0)/1024)/1024))" + " MB)"
        cell.downloadSize.text = (cell.downloadSize.text == "(0.0 MB)") ? "" : cell.downloadSize.text
        cell.downloadresolution.font = UIFont.normalText()
    
        cell.downloadresolution.textColor = UIColor.textColor()
        cell.downloadSize.textColor = UIColor.textColor()
        cell.accessibilityIdentifier = "download_\(self.appD.videoDetailsModel[indexPath.row].resolution)"
        cell.selectionStyle = .none
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        if self.selectedLangArray.contains(self.appD.videoDetailsModel[indexPath.row].url){
            cell.selectIcon.image = UIImage.fontAwesomeIcon(name: .circleThin, textColor: UIColor.hintcolor(), size: CGSize(width: 25, height: 25))
        }
        else{
            cell.selectIcon.image = UIImage.fontAwesomeIcon(name: .circleThin, textColor: UIColor.hintcolor(), size: CGSize(width: 25, height: 25))
        }
        
        return cell
    }
    
    
 
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView?
      {
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 50))
        let headerLabel = UILabel()
        headerView.addSubview(headerLabel)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  nil, topConstant: 0, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: view.frame.width, heightConstant: 0)
          headerLabel.backgroundColor = UIColor.tabBarColor() // .appbackgroundColor().lighter()
          headerLabel.text = " \(LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD_OPTIONS))"
        headerLabel.textColor = UIColor.textColor()
          headerLabel.font = UIFont.lblBold().withSize(20.0)
        return headerView
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        
            return 50
       
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        self.selectedLangArray.removeAll()
        
        self.indexvalue = indexPath.row
         let cell = tableView.dequeueReusableCell(withIdentifier: "DownloadResolutionCell") as! DownloadResolutionCell
        
        cell.selectIcon.image = UIImage.fontAwesomeIcon(name: .dotCircleO, textColor: UIColor.buttonColor(), size: CGSize(width: 25, height: 25))
        
        self.selectedLangArray.append(self.appD.videoDetailsModel[indexPath.row].url)
        
        self.selectOrder = self.selectedLangArray.joined(separator: ",")
        print("selectOrder:\(self.selectOrder)")
        
         
        self.dismiss(animated: false) {
            self.delegate?.getResolutionValue(resolution: self.appD.videoDetailsModel[indexPath.row], videoData: self.currentVideoData)
        }
        print(self.selectedLangArray)
       
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if(self.appD.videoDetailsModel.count>0){
            return 30
        }
        else{
            return 0
        }
    }
    
    //hide status bar from vertical side
    override public var prefersStatusBarHidden: Bool
    {
        return true
    }
}

protocol PhoenixVideoResolutionDelegate{
    func getResolutionValue(resolution: videoDetails?, videoData: MuviPlayerModel?)
}

