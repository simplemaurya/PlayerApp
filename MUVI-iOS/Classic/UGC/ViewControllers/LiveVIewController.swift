//
//  LiveVIewController.swift
//  MUVI-iOS
//
//  Created by Santanu on 03/10/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
import UIKit
//import LFLiveKit
class  LiveVIewController: UIViewController, LFLiveSessionDelegate {
    //MARK: - Getters and Setters
     var button2: UIBarButtonItem!
    @IBOutlet weak var liveStatus: UILabel!
    @IBOutlet weak var startLive: UIButton!
    @IBOutlet weak var stopLive: UIButton!
    @IBOutlet weak var cameraButton: UIButton!
    //  Default resolution 368 * 640 Audio: 44.1 iphone6 ​​or more 48 two-channel directional vertical screen
    var session: LFLiveSession = {
        let audioConfiguration = LFLiveAudioConfiguration.defaultConfiguration(for: LFLiveAudioQuality.high)
        let videoConfiguration = LFLiveVideoConfiguration.defaultConfiguration(for: LFLiveVideoQuality.low3)
        let session = LFLiveSession(audioConfiguration: audioConfiguration, videoConfiguration: videoConfiguration)
        return session!
    }()
    //- 55
    // view
/*    var containerView: UIView = {
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height ))
        containerView.backgroundColor = UIColor.clear
        containerView.autoresizingMask = [UIViewAutoresizing.flexibleHeight, UIViewAutoresizing.flexibleHeight]
        return containerView
    }()
    
    // Status Label
    var stateLabel: UILabel = {
        let stateLabel = UILabel(frame: CGRect(x: 20, y: 20, width: 80, height: 40))
        stateLabel.text = "not connected"
        stateLabel.textColor = UIColor.white
        stateLabel.font = UIFont.systemFont(ofSize: 14)
        return stateLabel
    }()
    
    // Close button
    var closeButton: UIButton = {
        let closeButton = UIButton(frame: CGRect(x: UIScreen.main.bounds.width - 10 - 44, y: 20, width: 44, height: 44))
        closeButton.setImage(UIImage(named: "close_preview"), for: UIControlState())
        return closeButton
    }()
    
    // camera
    var cameraButton: UIButton = {
        let cameraButton = UIButton(frame: CGRect(x: UIScreen.main.bounds.width - 54 * 2, y: 20, width: 44, height: 44))
        cameraButton.setImage(UIImage(named: "camra_preview"), for: UIControlState())
        return cameraButton
    }()
    
    // camera beauty button
    var beautyButton: UIButton = {
        let beautyButton = UIButton(frame: CGRect(x: UIScreen.main.bounds.width - 54 * 3, y: 20, width: 44, height: 44))
        beautyButton.setImage(UIImage(named: "camra_beauty"), for: UIControlState.selected)
        beautyButton.setImage(UIImage(named: "camra_beauty_close"), for: UIControlState())
        return beautyButton
    }()
    
    // Start live button
    var startLiveButton: UIButton = {
        let startLiveButton = UIButton(frame: CGRect(x: 30, y: UIScreen.main.bounds.height - 50, width: UIScreen.main.bounds.width - 10 - 44, height: 44))
        
        startLiveButton.setFATitleColor(color: UIColor.buttonColor())
        startLiveButton.setFAIcon(icon: .FAPlayCircleO, iconSize: 30, forState: .normal)
        
//        startLiveButton.layer.cornerRadius = 22
//        startLiveButton.setTitleColor(UIColor.black, for:UIControlState())
//        startLiveButton.setTitle("Start live", for: UIControlState())
//        startLiveButton.titleLabel!.font = UIFont.systemFont(ofSize: 17)
//        startLiveButton.backgroundColor = UIColor.buttonColor()
        return startLiveButton
    }() */
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view, typically from a nib.
        
        session.delegate = self
        session.preView = self.view
        
        self.requestAccessForVideo()
        self.requestAccessForAudio()
        self.view.backgroundColor = UIColor.clear
//        self.view.addSubview(containerView)
//        containerView.addSubview(stateLabel)
//        containerView.addSubview(closeButton)
//        containerView.addSubview(beautyButton)
//        containerView.addSubview(cameraButton)
//        containerView.addSubview(startLiveButton)
        self.stopLive.isHidden = true
        self.startLive.isHidden = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain,target: self , action: #selector(UploadContentViewController.dissmiss(_:)))
        navigationItem.setLeftBarButton(button2, animated: false)
        
        self.startLive.setFATitleColor(color: UIColor.buttonColor())
        self.startLive.setFAIcon(icon: .FAPlayCircleO, iconSize: 40, forState: .normal)
        
        self.stopLive.setFATitleColor(color: UIColor.buttonColor())
        self.stopLive.setFAIcon(icon: .FAPauseCircleO, iconSize: 40, forState: .normal)
        
//        self.cameraButton.setFATitleColor(color: UIColor.buttonColor())
//        self.cameraButton.setFAIcon(icon: .FACamera, iconSize: 40, forState: .normal)
       //FACamera  cameraButton
        //FAPauseCircleO
        cameraButton.addTarget(self, action: #selector(didTappedCameraButton(_:)), for:.touchUpInside)
       // beautyButton.addTarget(self, action: #selector(didTappedBeautyButton(_:)), for: .touchUpInside)
       // startLive.addTarget(self, action: #selector(didTappedStartLiveButton(_:)), for: .touchUpInside)
    }
    
    @objc func dissmiss(_ sender: Any)
    {
        self.dismiss(animated: false, completion: nil)
    }

    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    //MARK: AccessAuth
    
    func requestAccessForVideo() -> Void {
        let status = AVCaptureDevice.authorizationStatus(for: AVMediaType.video);
        switch status  {
        // The license dialog did not appear, initiate a license
        case AVAuthorizationStatus.notDetermined:
            AVCaptureDevice.requestAccess(for: AVMediaType.video, completionHandler: { (granted) in
                if(granted){
                    DispatchQueue.main.async {
                        self.session.running = true
                    }
                }
            })
            break;
            
        //Authorization has been activated and can continue
        case AVAuthorizationStatus.authorized:
            session.running = true;
            break;
            
        //User explicitly denies authorization, or camera device cannot access
        case AVAuthorizationStatus.denied: break
        case AVAuthorizationStatus.restricted:break;
        default:
            break;
        }
    }
    
    func requestAccessForAudio() -> Void {
        let status = AVCaptureDevice.authorizationStatus(for:AVMediaType.audio)
        switch status  {
        // The license dialog did not appear, initiate a license
        case AVAuthorizationStatus.notDetermined:
            AVCaptureDevice.requestAccess(for: AVMediaType.audio, completionHandler: { (granted) in
                
            })
            break;
        // Authorization has been activated and can continue
        case AVAuthorizationStatus.authorized:
            break;
        // User explicitly denies authorization, or camera device cannot access
        case AVAuthorizationStatus.denied: break
        case AVAuthorizationStatus.restricted:break;
        default:
            break;
        }
    }
    
    //MARK: - Callbacks
    
    // Callback
    func liveSession(_ session: LFLiveSession?, debugInfo: LFLiveDebug?) {
        print("debugInfo: \(String(describing: debugInfo?.currentBandwidth))")
    }
    
    func liveSession(_ session: LFLiveSession?, errorCode: LFLiveSocketErrorCode) {
        print("errorCode: \(errorCode.rawValue)")
    }
    
    func liveSession(_ session: LFLiveSession?, liveStateDidChange state: LFLiveState) {
        print("liveStateDidChange: \(state.rawValue)")
        switch state {
        case LFLiveState.ready:
            liveStatus.text = "not connected"
            break;
        case LFLiveState.pending:
            liveStatus.text = "connecting"
            break;
        case LFLiveState.start:
            liveStatus.text = "connected"
            break;
        case LFLiveState.error:
            liveStatus.text = "connection error"
            break;
        case LFLiveState.stop:
            liveStatus.text = "not connected"
            break;
        default:
            break;
        }
    }
    
    @IBAction func stopLiveAction(_ sender: Any) {
        self.stopLive.isHidden = true
        self.startLive.isHidden = false
        session.stopLive()
    }
    @IBAction func startLiveAction(_ sender: Any) {
        
        self.stopLive.isHidden = false
        self.startLive.isHidden = true
//        startLive.isSelected = !startLive.isSelected;
//        if (startLive.isSelected) {
        
            // startLiveButton.setTitle("End live", for: UIControlState())
            let stream = LFLiveStreamInfo()
            // stream.url = "rtmp://live.hkstv.hk.lxdns.com:1935/live/stream153"
            stream.url = "rtmp://52.20.205.94/live/testuser123-1540472586?user=iYZo62MW&pass=yNpPCH3F"
            session.startLive(stream)
//        }
//        else {
//
//
//            // startLiveButton.setTitle("Start live", for: UIControlState())
//            session.stopLive()
//        }
    }
    //MARK: - Events
    
    // Start live
    @objc func didTappedStartLiveButton(_ button: UIButton) -> Void {
        startLive.isSelected = !startLive.isSelected;
        if (startLive.isSelected) {
            self.startLive.setFATitleColor(color: UIColor.buttonColor())
            self.startLive.setFAIcon(icon: .FAPauseCircleO, iconSize: 40, forState: .normal)
           // startLiveButton.setTitle("End live", for: UIControlState())
            let stream = LFLiveStreamInfo()
            // stream.url = "rtmp://live.hkstv.hk.lxdns.com:1935/live/stream153"
            stream.url = "rtmp://52.20.205.94/live/testuser123-1540472586?user=iYZo62MW&pass=yNpPCH3F"
            session.startLive(stream)
        }
        else {
            self.startLive.setFATitleColor(color: UIColor.buttonColor())
            self.startLive.setFAIcon(icon: .FAPlayCircleO, iconSize: 40, forState: .normal)
            
           // startLiveButton.setTitle("Start live", for: UIControlState())
            session.stopLive()
        }
       
    }
    
    // Beauty
    @objc func didTappedBeautyButton(_ button: UIButton) -> Void {
        session.beautyFace = !session.beautyFace;
      //  beautyButton.isSelected = !session.beautyFace
    }
    
    // camera
    @objc func didTappedCameraButton(_ button: UIButton) -> Void {
        let devicePositon = session.captureDevicePosition;
        session.captureDevicePosition = (devicePositon == AVCaptureDevice.Position.back) ? AVCaptureDevice.Position.front : AVCaptureDevice.Position.back;
    }
    
    // shut down
    func didTappedCloseButton(_ button: UIButton) -> Void  {
        
    }
    
    
    
}
