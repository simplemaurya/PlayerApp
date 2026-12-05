//
//  PhoenixNoInternetView.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 27/01/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import Foundation

class PhoenixNoInternetView: UIView {
    
    //MARK: - IBoutlets
    @IBOutlet weak var retryButton: UIButton!
    @IBOutlet weak var pleaseCheckConnectionLabel: UILabel!
    @IBOutlet var mainView: UIView!
    @IBOutlet weak var iconRss: UIImageView!
    @IBOutlet weak var noConnectionLabel: UILabel!
    @IBOutlet weak var activityIndicatorView: UIView!
  //Activity Indicator
//    var activityIndicator: NVActivityIndicatorView!
    
    //Variables
    //It is used to check Internet Connectivity.
    let reachability = Reachability()!
    
    public var delegate: NoInternetConnectionViewDelegate?
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    //MARK: - Init Coder
    override init(frame: CGRect) {
        super.init(frame: frame)
        initialSetUp()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //MARK: - Initial Setup - For The View
    func initialSetUp(){
        setUpUI()
        startReachability()
    }
    
    private func setUpUI(){
        Bundle.main.loadNibNamed("PhoenixNoInternetView", owner: self, options: nil)
        addSubview(mainView)
        mainView.frame = self.bounds
        mainView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        self.mainView.backgroundColor = UIColor.appbackgroundColor()
//        self.activityIndicatorView.backgroundColor = UIColor.clear
//        let rect = CGRect(
//          origin: CGPoint(x: 0, y: 0),
//          size: CGSize(width: self.activityIndicatorView.frame.width,height: self.activityIndicatorView.frame.height)
//        )
//        activityIndicator = NVActivityIndicatorView(frame: rect,  type: .circleStrokeSpin, color: UIColor.buttonColor())
//        self.activityIndicatorView.addSubview(activityIndicator)

        self.retryButton.backgroundColor = UIColor.buttonColor()
        self.retryButton.layer.cornerRadius = 4
        self.retryButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.RETRY), for: .normal)
        self.retryButton.layer.masksToBounds = true
        self.retryButton.titleLabel?.font = UIFont.lblBold().withSize(14)
        self.retryButton.setTitleColor(UIColor.textColor(), for: .normal)
        self.retryButton.addTarget(self, action: #selector(self.retryButtonAction(sender:)), for: .touchUpInside)
        
        self.noConnectionLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONNECTION).uppercased()
        self.noConnectionLabel.font = UIFont.lblBold().withSize(20)
        self.noConnectionLabel.textColor = UIColor.textColor()
        
        self.pleaseCheckConnectionLabel.textColor = UIColor.descriptionTextColor()
        self.pleaseCheckConnectionLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_CHECK_YOUR_INTERNET_CONNECTION)
        self.pleaseCheckConnectionLabel.font = UIFont.lblNormal().withSize(13)
        self.pleaseCheckConnectionLabel.textAlignment = .center
        self.pleaseCheckConnectionLabel.numberOfLines = 2
        self.iconRss.tintColor = UIColor.descriptionTextColor()
    }
    
    //MARK: - Start Reachability
    func startReachability(){
        NotificationCenter.default.addObserver(self, selector: #selector(reachabilityChanged(notification:)), name: .reachabilityChanged, object: reachability)
        do{
            try reachability.startNotifier()
        }catch{
            print("could not start reachability notifier")
        }
    }
   
    
    /// This function is used to check the internet connectivity each time.
    //MARK: - Parameter notification: NSNotification
    @objc func reachabilityChanged(notification: Notification) {
        
        let reachability = notification.object as! Reachability
        
        switch reachability.connection {
        case .wifi:
            delegate?.getInternetStatus(status: .wifi, isInternetAvailable: true)
        case .cellular:
            delegate?.getInternetStatus(status: .cellular, isInternetAvailable: true)
        case .none:
            delegate?.getInternetStatus(status: .none, isInternetAvailable: false)
        }
    }
    
  @objc func retryButtonAction(sender: UIButton){
    sender.backgroundColor = UIColor.buttonColor().withAlphaComponent(0.4)
    UIView.animate(withDuration: 1.0, animations: {
      sender.backgroundColor = UIColor.buttonColor()
    })
    delegate?.refreshCurrentViewController(sender: sender)
  }
    
    deinit {
        reachability.stopNotifier()
    }
    
}
