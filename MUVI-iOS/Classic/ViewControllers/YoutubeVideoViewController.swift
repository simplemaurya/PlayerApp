//
//  YoutubeVideoViewController.swift
//  Gianttest
//
//  Created by MUVI on 30/12/16.
//  Copyright © 2016 Arun. All rights reserved.
//

import Foundation
import UIKit
import MediaPlayer
import AVFoundation
import AVKit
class YoutubeVideoViewController:UIViewController,UIGestureRecognizerDelegate
{
    
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    var toggleButton:Bool = false
    // for dismissal
    @IBAction func dismiss(_ sender: Any)
    {
        self.dismiss(animated:false, completion: nil)
    }
  
    
    private var player: YTSwiftyPlayer!
    
    var thirdparty_url:String!
    var titleNav:String!
    
    
    override func viewWillAppear(_ animated: Bool) {
        
        self.view.backgroundColor = UIColor.black
        
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    
    /// toggle : Toggle button
    ///
    /// - Parameter sender: Any
    @objc func toggle(_ sender: Any)
    {
        if self.toggleButton == false
        {
            self.toggleButton = true
            self.navigationController?.navigationBar.isHidden = false
        }
        else
        {
            self.toggleButton = false
            self.navigationController?.navigationBar.isHidden = false
        }
    }
    override func viewDidLoad() {
        
       // self.navigationItem.titleView = appDelegate.addAppLogoNavBar()
        
        self.navigationController?.navigationBar.barTintColor =  UIColor.navBarColor()
        self.navigationController?.navigationBar.isTranslucent = false
        
        let button1 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(self.BackButtonActionFunc(_:)))
        navigationItem.setLeftBarButton(button1, animated: false)
        self.navigationController?.navigationBar.tintColor = UIColor.white
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.white]
        self.navigationItem.title = self.titleNav
        
      
        super.viewDidLoad()
        let _: [AnyHashable: Any] = [
            AnyHashable("controls"): 1,
            AnyHashable("showinfo"): 1,
           
        ]
    
        if self.thirdparty_url != ""
        {
            let thirdpartyUrl = self.thirdparty_url
            let thirdpartyUrlArray = thirdpartyUrl!.components(separatedBy: "/")
            let com = thirdpartyUrlArray
            print(com[4])
            
            
            if UIDevice.current.userInterfaceIdiom == .pad {
                   player = YTSwiftyPlayer(
                   frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height - 80),
                   playerVars: [.videoID(thirdpartyUrlArray[4])])
                }
                else{
                   player = YTSwiftyPlayer(
                   frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height),
                   playerVars: [.videoID(thirdpartyUrlArray[4])])
                }
                
            
            player.autoplay = false
            // Set player view.
//            view = player
            self.view.addSubview(player)
            // Set delegate for detect callback information from the player.
            player.delegate = self
            
            // Load the video.
            player.loadPlayer()
            
            let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(YoutubeVideoViewController.toggle(_:)))
            
            tapRecognizer.delegate = self
            tapRecognizer.numberOfTapsRequired = 1
            
            self.player.addGestureRecognizer(tapRecognizer)
            
        }
        self.view.backgroundColor = UIColor.appbackgroundColor()
        
    }
    @objc func BackButtonActionFunc(_ sender: Any)
    {
        self.player?.pauseVideo()
        self.dismiss(animated: true, completion: nil)
    }
    
    
}
extension YoutubeVideoViewController : YTSwiftyPlayerDelegate{
    func playerReady(_ player: YTSwiftyPlayer){}
    func player(_ player: YTSwiftyPlayer, didUpdateCurrentTime currentTime: Double){}
    func player(_ player: YTSwiftyPlayer, didChangeState state: YTSwiftyPlayerState){}
    func player(_ player: YTSwiftyPlayer, didChangePlaybackRate playbackRate: Double){}
    func player(_ player: YTSwiftyPlayer, didReceiveError error: YTSwiftyPlayerError){}
    func player(_ player: YTSwiftyPlayer, didChangeQuality quality: YTSwiftyVideoQuality){}
    func apiDidChange(_ player: YTSwiftyPlayer){}
    func youtubeIframeAPIReady(_ player: YTSwiftyPlayer){}
    func youtubeIframeAPIFailedToLoad(_ player: YTSwiftyPlayer){}
}

