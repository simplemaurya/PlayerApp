//
//  ChromeCastFullView.swift
//
//
//  Created by Muvi on 04/01/19.
//

import UIKit

class ChromeCastFullView: UIViewController,GCKSessionManagerListener,GCKGenericChannelDelegate {
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String)
    {
        
        
    }
    // remote client check
    var remoteClient:GCKRemoteMediaClient!
    // media data check
    var mediaData:String!
    var castDevice_name : GCKDevice!
    // google cast button check
//    var googleCastButto:GCKUICastButton!
    // device scanner check
   // private var deviceScanner: GCKDeviceScanner
    // mediainformation
    var mediaInformation: GCKMediaInformation?
    // current track activity
    var active_track_index:String = "0"
    var chromeSeason = ""
    //variable for castdata model
    var castData: ChromcastOutputModel?
//    var barBu:UIBarButtonItem!
    // app deligate
    let appD = UIApplication.shared.delegate as! AppDelegate
    // chrome cast timer
    var chromecastTimer: Timer!
    //var for Cromecast playpause
    var activeCasting = false
    var isResumetimer = false
    var playedLength = 0.0
    var castvalue:Double = 0.0
    var sliderTimer: Timer!
    
    @IBOutlet weak var backView: UIImageView!
    @IBOutlet weak var chromeCastTitle: UILabel!
    @IBOutlet weak var castTitle: UILabel!
    @IBOutlet weak var castSeason: UILabel!
    @IBOutlet weak var castSubTitlebtn: UIButton!
    @IBOutlet weak var castPlaybtn: UIButton!
    @IBOutlet weak var castPoster: UIImageView!
    @IBOutlet weak var castProgressbar:UISlider!
    @IBOutlet weak var castPriviousBtn: UIButton!
    @IBOutlet weak var castNextBtn: UIButton!
    @IBOutlet weak var castDownbtn: UIButton!
    @IBOutlet weak var castPreviewtensecbtn: UIButton!
    @IBOutlet weak var castForwardtensecbtn: UIButton!
    @IBOutlet weak var castAddtoqueuebtn: UIButton!
    @IBOutlet weak var castMutebtn: UIButton!
    
    @IBOutlet weak var castImage: UIImageView!
    @IBOutlet weak var seekStartTime: UILabel!
    
    @IBOutlet weak var seekEndValue: UILabel!
    
    @IBAction func downBtnClicked(_ sender: Any) {
        
        self.dismiss(animated: true, completion: nil)
        
    }
    
    @objc func backButton(){
        
        self.dismiss(animated: true, completion: nil)
    }
    
    private lazy var kReceiverAppID:String = {
        // You can add your own app id here that you get by registering with the
        // Google Cast SDK Developer Console https://cast.google.com/publish
        return self.appD.kGCKMediaDefaultReceiverApplicationID
    }()
    
    required init(coder aDecoder: NSCoder) {
//        let filterCriteria = GCKFilterCriteria(forAvailableApplicationWithID:
//            kGCKMediaDefaultReceiverApplicationID)
//        deviceScanner = GCKDeviceScanner(filterCriteria:filterCriteria)
        super.init(coder: aDecoder)!
    }
    func stringFromTime(interval: TimeInterval) -> String {
        
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }
    
    func secondsToHoursMinutesSeconds (seconds : Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    func castSeekUpdateTime(currentTime: Double, totalDuration: Double) -> (String,String){
        
        let (h,m,s) = secondsToHoursMinutesSeconds(seconds: Int(currentTime))
        
        // var x =
        let (hours,mins,secs) = secondsToHoursMinutesSeconds(seconds: Int(totalDuration))
        
        
        return (String(format:"%02i:%02i:%02i", h, m, s), String(format:"%02i:%02i:%02i", hours, mins, secs))
    }
    override func viewWillDisappear(_ animated: Bool) {
        if sliderTimer != nil{
            sliderTimer.invalidate()
        }
    }
    @objc func onSliderValChanged(slider: UISlider, event: UIEvent) {
        if let touchEvent = event.allTouches?.first {
            switch touchEvent.phase {
            case .began:
                self.sliderTimer.invalidate()
            case .moved:
                self.sliderTimer.invalidate()
            case .ended:
                let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                let x = Float((content_duration?.streamDuration) ?? 0.0)
                self.playedLength = Double(slider.value * x)
                self.remoteClient.seek(toTimeInterval: TimeInterval(self.playedLength))
                sliderTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(ChromeCastFullView.seekChanged), userInfo: nil, repeats: true);
            default:
                break
            }
        }
    }
    @objc func seekChanged(){
        // let context : GCKCastContext = GCKCastContext.sharedInstance()
        if self.remoteClient != nil{
            let content_duration = self.remoteClient.mediaStatus?.mediaInformation
            
          
            let videoDuration = Double((content_duration?.streamDuration) ?? 0.0)//
            
            let (x,y) = self.castSeekUpdateTime(currentTime: Double(self.remoteClient.approximateStreamPosition()), totalDuration: (Double(content_duration?.streamDuration ?? 0.0) - ( Double(self.remoteClient.approximateStreamPosition()))))
            
            self.seekStartTime.text = String(x)
            self.seekEndValue.text = String("-" + y)
            
            self.castProgressbar.value = (Float(self.remoteClient.approximateStreamPosition() / videoDuration))
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        let data = ChromeCastUtility.shared.getValue()
        self.castTitle.text = data.castTitle
        self.castSeason.text = data.castSeason
        if Controller.SubtitleModel.count > 1 {
            
            self.castSubTitlebtn.isHidden = false
            self.castSubTitlebtn.backgroundColor = .clear
            
        }else{
            self.castSubTitlebtn.isHidden = true
        }
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(ChromeCastFullView.update), userInfo: nil, repeats: true);
        if sliderTimer != nil{
            sliderTimer.invalidate()
        }else{
            sliderTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(ChromeCastFullView.seekChanged), userInfo: nil, repeats: true);
        }
        if self.appD.isReadyToCast == true  &&  self.appD.playedInChromecast
        {
            
            
            if  self.appD.activeCasting == true{
                self.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
                
                //                self.appD.activeCasting = false
            }else{
                self.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
                //                self.appD.activeCasting = true
            }
            
            self.castMutebtn.setImage(UIImage(named: "castunmutebtn"), for: .normal)
            
            self.playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
            if chromecastTimer != nil{
                chromecastTimer.invalidate()
            }
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(ChromeCastFullView.update), userInfo: nil, repeats: true);
            sliderTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(ChromeCastFullView.seekChanged), userInfo: nil, repeats: true);
            
        }else{
            self.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
            //            self.appD.activeCasting = false
        }
        
        
    }
    /// chromeCastPlaybtnClicked : Action for ChromecastPlaybtnClick
    ///
    /// - Returns: void
    
    @objc func chromeCastPlaybtnClicked(){
        self.appD.activeCasting = !self.appD.activeCasting
        if self.remoteClient != nil && self.appD.activeCasting{
            self.remoteClient.play()
            
            self.castPlaybtn.setImage(UIImage(named: "castpausebtn"), for: .normal)
            
        }else{
            if self.remoteClient != nil {
                
                self.remoteClient.pause()
                self.castPlaybtn.setImage(UIImage(named: "castplaybtn"), for: .normal)
            }
            
        }
    }
    
    
    /// subTitlebtnClicked : Action for subTitlebtnClicked
    ///
    /// - Returns: void
    @objc func subTitlebtnClicked(){
        if self.appD.isReadyToCast == true{
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "Subtitledrmviewcontroller") as! Subtitledrmviewcontroller
            
            destination.SubtitleArray = Controller.SubtitleModel
            
            self.present(destination, animated: true, completion: nil)
        }else{
            print("Not connected")
        }
    }
    /// castMutebtnClicked : Action for subTitlebtnClicked
    ///
    /// - Returns: void
    @objc func castMutebtnClicked(){
        if self.appD.isReadyToCast == true && self.remoteClient != nil {
            if self.remoteClient.mediaStatus?.isMuted == true{
                self.remoteClient.setStreamMuted(false)
                self.castMutebtn.setImage(UIImage(named: "castunmutebtn"), for: .normal)
            }else{
                self.remoteClient.setStreamMuted(true)
                self.castMutebtn.setImage(UIImage(named: "castmutebtn"), for: .normal)
            }
        }else{
            self.remoteClient.setStreamMuted(true)
            self.castMutebtn.setImage(UIImage(named: "castunmutebtn"), for: .normal)
        }
    }
    /// castForwardtensecbtnClicked : Action for ChromecastPlaybtnClick
    ///
    /// - Returns: void
    
    @objc func castForwardtensecbtnClicked(){
        if self.remoteClient != nil {
            let content_duration = self.remoteClient.mediaStatus?.mediaInformation
            
            if ((Double(content_duration?.streamDuration ?? 0.0)) - (self.playedLength)) > 10.0{
                self.remoteClient.seek(toTimeInterval: self.remoteClient.approximateStreamPosition() + 10.0)
            }else{
                
            }
            
        }else{
            
        }
    }
    /// castPreviewtensecbtnClicked : Action for ChromecastPlaybtnClick
    ///
    /// - Returns: void
    
    @objc func castPreviewtensecbtnClicked(){
        if self.remoteClient != nil {
            let content_duration = self.remoteClient.mediaStatus?.mediaInformation
            
            if (Double(content_duration?.streamDuration ?? 0.0)) > 10.0{
                self.remoteClient.seek(toTimeInterval: self.remoteClient.approximateStreamPosition() - 10.0)
            }else{
                
            }
            
        }else{
            
        }
    }
    var subtitleIndex:Int = 1
    // subtitle off with notification
    @objc func subtitleoffFun(_ noti:NSNotification) {
        
        
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        let index:Int = noti.object as! Int
        self.subtitleIndex = index
        if index == 0 {
            
            self.remoteClient.setActiveTrackIDs([])
            
        }else{
            
            let indexx:Int = index - 1
            let innn = NSNumber(value: indexx)
            self.remoteClient.setActiveTrackIDs([innn])
            self.active_track_index = Controller.SubtitleModel[subtitleIndex].language
            print(self.active_track_index)
        }
        
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        let data = ChromeCastUtility.shared.getValue()

        var posterURL = URL(string: data.castPoster)
        if !data.castPoster.starts(with: "http"){
            posterURL = URL(fileURLWithPath: data.castPoster)
        }
        self.backView.kf.setImage(with: posterURL, placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
            self.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            self.castPoster.contentMode = .scaleToFill
        }
        
        self.castProgressbar.minimumValue = 0.0
        self.backView.blurView.setup(style: UIBlurEffect.Style.dark, alpha: 0.9).enable()
        self.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for: UIControl.Event.touchUpInside)
        
        self.castMutebtn.addTarget(self, action: #selector(castMutebtnClicked), for: UIControl.Event.touchUpInside)
        self.castForwardtensecbtn.addTarget(self, action: #selector(castForwardtensecbtnClicked), for: UIControl.Event.touchUpInside)
        self.castPreviewtensecbtn.addTarget(self, action: #selector(castPreviewtensecbtnClicked), for: UIControl.Event.touchUpInside)
        self.castProgressbar.addTarget(self, action: #selector(onSliderValChanged(slider:event:)), for: .valueChanged)
       
        let content_duration = self.remoteClient?.mediaStatus?.mediaInformation
        self.seekEndValue.text = String(Double(content_duration?.streamDuration ?? 0.0))
        let x = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.device.friendlyName
        self.chromeCastTitle.text = x
        
   
        if !data.castPoster.starts(with: "http"){
            posterURL = URL(fileURLWithPath: data.castPoster)
        }
        self.castPoster.kf.setImage(with: posterURL, placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
            self.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            self.castPoster.contentMode = .scaleToFill
        }
        
        self.castPoster.layer.cornerRadius = 8.0
        self.castPoster.clipsToBounds = true
//        googleCastButto = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
//        googleCastButto.tintColor = UIColor.navBarItemColorChange()
//        GCKCastContext.sharedInstance().sessionManager.add(self)
//        barBu = UIBarButtonItem(customView: googleCastButto)
        self.castImage.image = UIImage(named: "chromcastimage")
        
        let c  = UIBarButtonItem(image: UIImage(named: "castdownbtn"), style: .plain, target: self, action: #selector(backButton))
        self.navigationItem.leftBarButtonItem =  c
        self.navigationController?.navigationBar.tintColor = UIColor.white
        
        
//        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: googleCastButto)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ChromeCastFullView.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
        
    }
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
        
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        if self.sliderTimer != nil{
            self.sliderTimer.invalidate()
        }
        if self.remoteClient != nil{
            self.remoteClient = nil
        }
        self.appD.isReadyToCast = false
        sessionManager.remove(self)
        UserDefaults.standard.set(1,forKey: "indexvalue")
        self.dismiss(animated: true, completion: nil)
    }
    // for updating nedia player
    @objc func update()   {
        if self.remoteClient != nil{
            //self.activityIndicator.stopAnimating()
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                let context : GCKCastContext = GCKCastContext.sharedInstance()
                let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                                
                let data = ChromeCastUtility.shared.getValue()
                let videoDuration = Double((content_duration?.streamDuration) ?? 0.0)//Double(data.castDuration.toSeconds())
                playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                                
                self.castTitle.text = data.castTitle
                self.castSeason.text = data.castSeason

                var posterURL = URL(string: data.castPoster)
                if !data.castPoster.starts(with: "http"){
                    posterURL = URL(fileURLWithPath: data.castPoster)
                }
                self.castPoster.kf.setImage(with: posterURL, placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    self.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.castPoster.contentMode = .scaleToFill
                }
                if Controller.SubtitleModel.count > 1 {
                    
                    self.castSubTitlebtn.isHidden = false
                    self.castSubTitlebtn.backgroundColor = .clear
                    
                }else{
                    self.castSubTitlebtn.isHidden = true
                }
                self.appD.activeCasting = true
                let expand = context.defaultExpandedMediaControlsViewController
                expand.editButtonItem.title = "Done"
                expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
                
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.buffering{
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                
                self.castSubTitlebtn.isHidden = true
                
                
                self.appD.playedInChromecast = false
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                if self.sliderTimer != nil{
                    self.sliderTimer.invalidate()
                }
                self.remoteClient = nil
                
                UserDefaults.standard.set(1,forKey: "indexvalue")
                self.dismiss(animated: true, completion: nil)
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.unknown{
                self.castSubTitlebtn.isHidden = true
                self.appD.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.loading{
                self.appD.playedInChromecast = true
            }else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.paused{
                self.appD.playedInChromecast = true
            }
            else{
                
                self.appD.playedInChromecast = false
            }
        }
        
    }
    
    
}
