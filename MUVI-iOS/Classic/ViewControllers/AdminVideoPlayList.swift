//
//  AdminVideoPlayList.swift
//  MUVI-iOS
//
//  Created by Sujit MacBook on 07/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
class AdminVideoPlayList: UIViewController,UITableViewDataSource, UITableViewDelegate, NSURLConnectionDataDelegate,NoInternetConnectionViewDelegate,GCKSessionManagerListener,GCKGenericChannelDelegate{
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String) {
        
    }
    
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.VideoPlayListDetailFunc()
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.currentConnectivityType = status
    }
    
    var alertUtility = AlertUtility()
    @IBOutlet weak var tableView: UITableView!
    // Variable used for reuseidentifier
    var reuseIdentifier = "HeaderCell"
    // Variable used for accessing Controller()
    var objectC = Controller()
    @IBOutlet weak var Castview: ChromeCastView!
    // var subView = UIView()
    @IBOutlet weak var subView: UIView!
    /// This variable is used to store the related contents for a particular content.
    @IBOutlet weak var audioMiniheight: NSLayoutConstraint!
    var activityIndicator:NVActivityIndicatorView!
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var currentConnectivityType : ConnectivityType?
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    var list_id = ""
    var list_name = ""
    var posterurl : String = ""
    var total_count: String = ""
    var muvi_uniqe_id : String = ""
    var movie_stream_uniq_id:String = ""
    var video_card_enabled:Int = 0
    var movieUrl:String = ""
    var content_types_id: String = ""
    // Actual url
    var actualUrl:URL!
    var poster:String = ""
    // download index
    var download_index:Int = 0
    // is offline check
    var is_offline:Int!
    // download status check
    var download_status:Int!
    // Variable used for getting serach coming string
    var searchComeing:String! = "no"
    // Variable used for accessing delegate class
    let appD = UIApplication.shared.delegate as! AppDelegate
    // Variable used for getting  release date
    var releaseDate:String!
    // Variable used for storing videoDuration
    var videoDurations:String?
    // Variable used for getting serial number value
    var series_number:String! = ""
    // Variable used for getting muvi_uniq_id
    var muvi_uniq_id:String = ""
    // Variable used for getting session_id
    var season_id = "0"
    // for name
    var name = ""
    // Variable used for getting censor rating
    var censorRationg = ""
    var completd_status = 0
    // Variable used for storing story
    var story: String?
    // Variable used for storing genre
    var genre: String?
    var castData: ChromcastOutputModel?
    //var for Cromecast playpause
    var activeCasting = false
    var chromeSeason = ""
    var episodeNumber = ""
    var playAll = false
    // Variable used for Navigation butoon
    var button1: UIBarButtonItem!
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    // Variable used for accessing googleCastButton
//    var googleCastButto:GCKUICastButton!
    // Variable used for getting timer
    var timer:Timer!
    // Variable used for accessing minimediaViewController
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    // Variable used for accessing remoteclient
    var remoteClient:GCKRemoteMediaClient!
    // Variable used for accessing mediadata
    var mediaData:String!
    // Variable used for getting media information
    var mediaInformation: GCKMediaInformation?
    // Variable used for getting count value
    var count = 0
    // Variable used for chromecasttimer value
    var chromecastTimer:Timer!
    // Variable used for getting active_track index value
    var active_track_index:String = "0"
    
    // Variable used for stroing streamid array
    var StreamidArray:[String] = [String]()
    var stream_unique_id_Array:[StreamUniquId] = [StreamUniquId]()
    var listsModelArray:[AdminVideoPlaylistControlViewModel] = [AdminVideoPlaylistControlViewModel]()
    
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    
    @IBAction func backButton(_ sender: AnyObject)
        
    {
        
        self.dismiss(animated: false, completion: nil)
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 2 ? self.listsModelArray.count : 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section{
        case 0:
            let cell: HeaderCell = tableView.dequeueReusableCell(withIdentifier: reuseIdentifier, for: indexPath) as! HeaderCell
            // cell.backgroundColor = UIColor.red
            if self.listsModelArray.count > 0{
                
                // cell.showLable.text = self.listsModelArray[0].playlist_Title
                cell.playButton.isHidden = false
                cell.playButton.setFATitleColor(color: UIColor.buttonColor())
                cell.playButton.setFAIcon(icon: .FAPlayCircle, iconSize: 55, forState: .normal)
                
                cell.playButton.addTarget(self, action: #selector(self.getAllVideoDetails(_:)), for: .touchUpInside)
                
                
                
                print( self.listsModelArray[indexPath.row].playlist_poster)
                cell.setCustomImage(posterUrl: self.listsModelArray[indexPath.row].playlist_poster)
                
            }else{
                cell.playButton.isHidden = true
            }
            return cell
            
        case 1:
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailsPageInfoAudio", for: indexPath) as! DetailsPageInfoAudio
            cell.followButton.isHidden = true
            
            
            if self.listsModelArray.count > 0 {
                cell.nameLabel.text = self.listsModelArray[0].playlist_Title
                cell.nameLabel.font = UIFont.showLabel()
                cell.genreLabel.text = total_count + " " + (UserDefaults.standard.string(forKey: "videos") ?? "Videos")
                // cell.numberOfSongs.textColor = UIColor.textColor()
            }
            
            return cell
        case 2:
            let cell: PravachanDetailsCell = tableView.dequeueReusableCell(withIdentifier: "PravachanDetailsCell", for: indexPath) as! PravachanDetailsCell
            
            cell.downloadButton.isHidden = true
            cell.downloadCompleteButton.isHidden = true
            if self.listsModelArray.count > 0{
                cell.episodeDetailsViewModel1 = self.listsModelArray[indexPath.row]
            }
            return cell
        default:
            let cell = UITableViewCell()
            cell.backgroundColor = .clear
            return cell
        }
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3//tableView.tag == 1 ? 1 : 6
    }
    
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        
        switch indexPath.section{
        case 0:
            return 180 //UITableView.automaticDimension
        case 1:
            return 80
        case 2:
            // return 150
            if let sizeTxt = UserDefaults.standard.object(forKey: "CellSize") as? String{
                if sizeTxt == "Potrait"{
                    return (self.listsModelArray.count == indexPath.row) ? 50 : 130//(CGFloat(130 * self.mainContentEpisode.count + 60))//(130 * 4 + 60)
                    
                }
                else{
                    return (self.listsModelArray.count == indexPath.row) ? 50 : 130//(CGFloat(130 * self.mainContentEpisode.count + 60))//(130 * 4 + 60)
                    
                }
                
            }
            else{
                return 0
            }
            
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.appD.adminPlaylistPlayall = true
        self.appD.adminVideoSelectedIndex = indexPath.row
        if self.listsModelArray.count > 0{
            self.muvi_uniqe_id = self.listsModelArray[indexPath.row].movie_uniqe_id
            self.movie_stream_uniq_id = self.listsModelArray[indexPath.row].stream_uniq_id
            self.name = self.listsModelArray[indexPath.row].title
            self.poster = self.listsModelArray[indexPath.row].poster
            self.story = self.listsModelArray[indexPath.row].cast
        }
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" {
            
            self.getVideoDetails(self.muvi_uniqe_id, self.movie_stream_uniq_id)
        }else if UserDefaults.standard.string(forKey: "Keylogin") != nil {
            self.getVideoDetails(self.muvi_uniqe_id, self.movie_stream_uniq_id)
        }
        else{
            let destination = self.storyboard!.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            destination.mainPageComing = "adminvideoplaylist"
            //                self.appD.muvi_id = self.muvi_uniq_id
            //                self.appD.season_id = self.season_id
            //
            //                self.appD.stream_unique_id = self.movie_stream_uniq_id
            destination.modalPresentationStyle = .fullScreen
            self.present(destination, animated: false, completion: nil)
        }
        
    }
    
    @objc func getAllVideoDetails(_ sender: UIButton){
        self.appD.adminPlaylistPlayall = true
         self.appD.adminVideoSelectedIndex = 0
        if self.listsModelArray.count > 0{
            self.muvi_uniqe_id = self.listsModelArray[0].movie_uniqe_id
            self.movie_stream_uniq_id = self.listsModelArray[0].stream_uniq_id
            self.name = self.listsModelArray[0].title
            self.poster = self.listsModelArray[0].poster
            self.story = self.listsModelArray[0].cast
        }
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" {
            
            self.getVideoDetails(self.muvi_uniqe_id, self.movie_stream_uniq_id)
        }else if UserDefaults.standard.string(forKey: "Keylogin") != nil {
            self.getVideoDetails(self.muvi_uniqe_id, self.movie_stream_uniq_id)
        }
        else{
            let destination = self.storyboard!.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            destination.mainPageComing = "adminvideoplaylist"
            self.appD.stream_unique_id = self.movie_stream_uniq_id
            destination.modalPresentationStyle = .fullScreen
            self.present(destination, animated: false, completion: nil)
        }
        
    }
    
    //=============
    override func viewWillAppear(_ animated: Bool) {
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        GCKCastContext.sharedInstance().sessionManager.add(self)
        if self.appD.isReadyToCast == true && self.appD.playedInChromecast{
            self.subView.isHidden = true
            self.audioMiniheight.constant = 0
            if  self.appD.activeCasting == true{
                self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
                
                //                self.appD.activeCasting = false
            }else{
                self.Castview.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
                //                self.appD.activeCasting = true
            }
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            
            if chromecastTimer != nil{
                chromecastTimer.invalidate()
            }
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(AdminVideoPlayList.update), userInfo: nil, repeats: true);
            
        }
            
        else {
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
            self.Castview.isHidden = true
            self.Castview.castSubTitlebtn.isHidden = true
            if AudioPlayerManager.shared.isPlaying() {
                
                self.subView.isHidden = false
                self.audioMiniheight.constant = 60
                self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 65))
                let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
                
                initialViewcontroller.posterUrl = self.poster
                initialViewcontroller.name = self.name
                initialViewcontroller.genre = self.appD.genre
                
                let def = UserDefaults.standard
                def.setValue("no", forKey: "comingNow")
                
                def.synchronize()
                
                addChild(initialViewcontroller)
                
                initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                self.subView.addSubview(initialViewcontroller.view)
                
                NSLayoutConstraint.activate([
                    initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
                    initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
                    initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
                    initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
                ])
                
                initialViewcontroller.didMove(toParent: self)
                
            }else
            {
                self.subView.isHidden = true
                self.audioMiniheight.constant = 0
            }
        }
    }
    var videoData: MuviPlayerModel?
    var licenseUrl:String = ""
    var played_length:String = ""
    var playTraier:String = ""
    var movieUrls:String!
    var isResume:Bool = false
    var content_type:String = ""
    var isLiveStreamContent:Bool = false
    
    
    /// This function is used to get the details of a Particular Video Content.
    ///
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - movie_stream_uniq_id: It identifies the stream uniq id for the video.
    
    func getVideoDetails(_ muvi_uniq_id:String, _ movie_stream_uniq_id: String, _ isDowloadButtonclicked: Bool = false)
    {
        if self.isInternetAvailable{
            self.activityIndicator.startAnimating()
            
            let inputParameters = ["authToken": self.appD.authToken,
                                   "content_uniq_id": muvi_uniq_id,
                                   "stream_uniq_id": movie_stream_uniq_id,
                                   "internet_speed": UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1.0",
                                   "lang_code": (self.appD.lang) ?? "en"]
            
            self.objectC.getVideoDetailsWebService(inputParameters, url: appD.appBaseUrl + "getVideoDetails") { (succeeded, message, data) in
        
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert\
                    
                    self.activityIndicator.stopAnimating()
                    
                    if(!succeeded){
                        
                        print(message)
                        self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        
                        
                    }
                        
                    else
                        
                    {
                        MuviPIPVideoPlayer.shared.destroy()
                        AudioPlayerManager.shared.pause()
                        //Close video player before audio player plays
                        if self.appD.pictureInPictureController != nil {
                            if self.appD.pictureInPictureController.isPictureInPictureActive {
                                self.appD.stopPIP = true
                                self.appD.pictureInPictureController.stopPictureInPicture()
                            }
                        }
                        self.videoData = data
                        self.appD.currentSubtitleModel = data.subtitleData ?? [SubtitleInfoModel]()
                      
                        self.videourl_for_chromecast = data.videoUrl ?? ""
                        self.chromecast_licenseUrl = data.chromecastLicenseUrl ?? ""
                        self.licenseUrl = data.licenseUrl!
                        if UserDefaults.standard.string(forKey: "resume_watch_status") == "1"{
                            
                            self.played_length = (self.videoData?.played_length)!
                            self.isResume = true
                        }else{
                            self.played_length = "0"
                            self.isResume = false
                        }
                        
                        self.movieUrls = (self.videoData?.videoUrl)!
                        
                        let defauls = UserDefaults.standard
                        defauls.set(self.videoData?.download_status, forKey: "download_status")
                        defauls.synchronize()
                      
                        self.is_offline = (self.videoData?.isOffline)!
                        self.download_status = (self.videoData?.download_status)!
                        
                        self.played_length = (self.videoData?.played_length)!
                        
                        if self.videoData?.thirdparty_url != "" {
                            
                            if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))!{
                                
                                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                                let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
                                let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                                destination.thirdparty_url = self.videoData?.thirdparty_url
                                navCon.modalPresentationStyle = .fullScreen
                                self.present(navCon, animated: true, completion: nil)
                                
                            }
                            else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))!{
                                
                                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                                let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer
                                
                                vc.titleNav = "HTML Player"
                                vc.movieUrl = self.videoData?.thirdparty_url
                                
                                let navigationController = UINavigationController(rootViewController: vc)
                                navigationController.modalPresentationStyle = .fullScreen
                                self.present(navigationController, animated: true, completion: nil)
                                
                            }else{
                                if let con = UserDefaults.standard.string(forKey:"play_all_thirdparty_video_msg")
                                {
                                    
                                    self.alertUtility.showAlertDefault(vc: self, message: con)
                                    
                                }else{
                                    
                                    self.alertUtility.showAlertDefault(vc: self, message: "This video can't be played")
                                }
                            }
                        }
                        else {
                            let playerData = data
                            playerData.parentContentName = self.name
                            playerData.childContentName = self.name
                            playerData.duration = self.videoDurations ?? ""
                            playerData.contentStory = self.story ?? ""
                            self.playVideo(with: data)
                        }
                        
                    }
                    
                })
            }
            
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.activityIndicator.stopAnimating()
        }
    }
    
    
    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false) {
        
        if self.appD.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected {
            let playerViewController = MuviPlayerViewController.shared
            playerViewController.muviPlayerData = data
            playerViewController.isComingFromOffline = false
            playerViewController.modalPresentationStyle = .fullScreen
            
            DispatchQueue.main.async {
                self.present(playerViewController, animated: true) {
                    playerViewController.initializePlayer()
                }
            }
            
        }
        else{
            self.streamToDevice(data.videoUrl!, isTrailer: isTrailer)
        }
        
    }
    /// streamToDevice : This functionis used to cast the Video on ChromeCast.
    ///
    /// - Parameters:
    ///   - urlss: It represents the Video Url or Trailer Url
    ///   - isTrailer: It represents the type of the Url whether is is a Video Url or Trailer Url.
    func streamToDevice(_ urlss:String, isTrailer:Bool) {
        UserDefaults.standard.set(1,forKey: "indexvalue")
        print("Urls:- \(urlss)")
        print(isTrailer)
        
        if AudioPlayerManager.shared.isPlaying(){
            AudioPlayerManager.shared.pause()
            
        }
        self.subView.isHidden = true
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(AdminVideoPlayList.update), userInfo: nil, repeats: true);
        
        var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
        
        if self.searchComeing == "watch" {
            self.tableView.isHidden = false
        }
        
        //if self.content_types_id == "3"{
        
        // if self.remoteClient == nil{
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        let metadata = GCKMediaMetadata()
        if isTrailer == true{
            print("isTrailer true")
            self.content_type = "2"
            if self.content_types_id == "3"
            {
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.name  + " - Trailer"
                //chromeCastUtility?.castTitle = self.name ?? "" + " - Trailer"
                metadata.setString(self.name + " - Trailer", forKey: kGCKMetadataKeyTitle)
            }
            else{
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.name + " - Trailer"
                metadata.setString(self.name + " - Trailer", forKey: kGCKMetadataKeyTitle)
            }
        }
        else{
            
            self.content_type = "1"
            if self.content_types_id == "3"
            {
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.name
                metadata.setString(self.name , forKey: kGCKMetadataKeyTitle)
            }
            else{
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.name
                metadata.setString(self.name , forKey: kGCKMetadataKeyTitle)
            }
            
        }
        print("metadata above part")
        if self.content_types_id == "3"
        {
            ChromeCastUtility.shared.chromeCastUtilityData?.castSeason  = "S " + self.series_number + " E " + self.episodeNumber
            metadata.setString(self.story ?? "",
                               forKey:kGCKMetadataKeySubtitle)
        }
        else{
            ChromeCastUtility.shared.chromeCastUtilityData?.castSeason  = "S " + self.series_number + " E " + self.episodeNumber
            metadata.setString(self.name,
                               forKey:kGCKMetadataKeySubtitle)
        }
        var url:NSURL!
        if self.content_types_id == "3"
        {
            ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.poster
            if self.poster != ""{
                print("Print banner Image:- \(self.poster)")
                url = NSURL(string:self.poster)
            }
            
        }else{
            if self.poster != ""{
                print("Print banner Image:- \(String(describing: self.poster))")
                url = NSURL(string:self.poster)
            }
        }
        metadata.addImage(GCKImage(url: url! as URL, width: 280, height: 160))
        if isTrailer == true{
            self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ,castDuration : self.videoDurations ?? "")
            ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        }else{
            self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ,castDuration : self.videoDurations ?? "")
            ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        }
        
        if Controller.SubtitleModel.count > 0{
            for i in 1..<Controller.SubtitleModel.count{
                
                let captionsTrack = GCKMediaTrack(identifier: i - 1,
                                                  contentIdentifier: Controller.SubtitleModel[i].url,
                                                  
                                                  contentType: "text/vtt",
                                                  type: GCKMediaTrackType.text,
                                                  textSubtype: GCKMediaTextTrackSubtype.subtitles,
                                                  name: Controller.SubtitleModel[i].language,
                                                  languageCode: Controller.SubtitleModel[i].code,
                                                  customData: nil)
                
            //    tracks.append(contentsOf: [captionsTrack])
            }
        }
        if urlss.hasPrefix(".m3u8"){
            print("sujit")
            self.mediaInformation = GCKMediaInformation(
                contentID:
                urlss,
                streamType: GCKMediaStreamType.live,
                contentType: "application/vnd.apple.mpegurl",
                metadata: metadata,
                streamDuration: TimeInterval(FP_INFINITE),
                mediaTracks: nil,
                textTrackStyle: nil,
                customData: nil
            )
        }
        else if urlss.contains(".mpd"){
            print("sujit cast")
            print(self.appD.streaming_restriction)
            
            let jsonObject:NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.name, forKey: "description")
            jsonObject.setValue(self.videoData?.chromecastLicenseUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey:  "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_uniq_id.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "movie_id")
            
            jsonObject.setValue(self.movie_stream_uniq_id, forKey: "episode_id")
            print("Final Played_length\(self.played_length)")
            jsonObject.setValue("0", forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            if self.played_length != "0"{
                jsonObject.setValue("first_time", forKey: "seek_status")
            }else{
                jsonObject.setValue("", forKey: "seek_status")
            }
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue(self.appD.streaming_restriction, forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue("0", forKey: "start_time")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("0", forKey: "log_unique_id")
            jsonObject.setValue("0", forKey: "location")
            jsonObject.setValue("mped_dash", forKey: "video_type")
            jsonObject.setValue(self.content_type, forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            
            //changed by Dipya in video url
            print("sujit cast")
            self.mediaInformation = GCKMediaInformation(
                contentID:
                urlss,
                streamType: GCKMediaStreamType.buffered,
                contentType: "application/dash+xml",
                metadata: metadata,
                streamDuration: 0,
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
            )
        }
            
        else{
            
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey:  "id"), forKey: "user_id")
            if self.searchComeing == "yes"
            {
                jsonObject.setValue(self.name, forKey: "description")
            }
            else if self.searchComeing == "episodeDetailsSingleTrailer" {
                jsonObject.setValue(self.name, forKey: "description")
            }
            else if self.searchComeing == "no" {
                jsonObject.setValue(self.name, forKey: "description")
            }
            else if self.searchComeing == "lib" {
                jsonObject.setValue(self.name, forKey: "description")
            }
            else{
                jsonObject.setValue(self.name, forKey: "description")
            }
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
            jsonObject.setValue(self.movie_stream_uniq_id, forKey: "episode_id")
            jsonObject.setValue(self.played_length, forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue("0", forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            jsonObject.setValue("0", forKey: "start_time")
            if self.played_length != "0"{
                jsonObject.setValue("first_time", forKey: "seek_status")
            }else{
                jsonObject.setValue("", forKey: "seek_status")
            }
            //jsonObject.setValue("first_time", forKey: "seek_status")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("", forKey: "log_unique_id")
            jsonObject.setValue("location", forKey: "location")
            jsonObject.setValue("", forKey: "video_type")
            jsonObject.setValue(self.content_type, forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            
            self.mediaInformation = GCKMediaInformation(
                contentID:
                urlss,
                streamType: GCKMediaStreamType.buffered,
                contentType: "video/mp4",
                metadata: metadata,
                streamDuration: 0,
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
            )
        }
        
        
        //code for resume casting
        
        // self.remoteClient.loadMedia(mediaInformation!, autoplay: true)  //code reverted nothing for resume casting
        
        print("Played length is \(self.played_length)")
        if self.isResume {
            let cc:Int32  = 600;
            let cmt:CMTime = CMTime(seconds: Double(self.played_length)!, preferredTimescale: cc)
            
            self.remoteClient.loadMedia(mediaInformation!, autoplay: true,playPosition: CMTimeGetSeconds(cmt))
            self.appD.playedInChromecast = true
            self.appD.activeCasting = true
        }
        else{
            self.remoteClient.loadMedia(mediaInformation!, autoplay: true)
            self.appD.playedInChromecast = true
            self.appD.activeCasting = true
        }
        //code for resume casting
        
        
        let context : GCKCastContext = GCKCastContext.sharedInstance()
        
        if self.searchComeing == "lib"
        {
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            self.Castview.isHidden = false
            
            self.Castview.castTitle.text = self.name
            self.Castview.castSeason.text =  self.chromeSeason
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            if Controller.SubtitleModel.count > 1 {
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
                
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            self.Castview.castPoster.layer.cornerRadius = 5
            self.Castview.castPoster.clipsToBounds = true
            
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleToFill
            }
            
            let expand = context.defaultExpandedMediaControlsViewController
            expand.editButtonItem.title = "Done"
            
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
        }
        else if self.searchComeing == "no"
        {
            //code for expand the mini view [ChromeCast]
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            self.Castview.isHidden = false
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            self.Castview.castTitle.text = self.name
            self.Castview.castSeason.text = self.chromeSeason
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            if Controller.SubtitleModel.count > 1 {
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            self.Castview.castPoster.layer.cornerRadius = 5
            self.Castview.castPoster.clipsToBounds = true
            
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleToFill
            }
            
            let expand = context.defaultExpandedMediaControlsViewController
            expand.editButtonItem.title = "Done"
            
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
            //self.view.addSubview(self.miniMediaViewController.view)
        }
        else{
            
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            self.Castview.isHidden = false
            self.Castview.castTitle.text = self.name
            self.Castview.castSeason.text = self.chromeSeason
            
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            if Controller.SubtitleModel.count > 1 {
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
                
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            self.Castview.castPoster.layer.cornerRadius = 5
            self.Castview.castPoster.clipsToBounds = true
            //            self.Castview.castPoster.loadImage(urlString: self.poster, placeholderImage: UIImage()) {
            //                success, error in
            //                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            //                self.Castview.castPoster.contentMode = .scaleToFill
            //            }
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleToFill
            }
            
            let expand = context.defaultExpandedMediaControlsViewController
            expand.editButtonItem.title = "Done"
            
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
            
        }
        print("enter into remote part")
        
        //}
        
        print("doen not enter into remote part")
        
    }

    
    func stringFromTime(interval: TimeInterval) -> String {
        
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }
    
    /// update : Used for Updating while playig or pausing and etc..
    @objc func update()   {
        if self.remoteClient != nil{
            //self.activityIndicator.stopAnimating()
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                let context : GCKCastContext = GCKCastContext.sharedInstance()
                let data = ChromeCastUtility.shared.getValue()
                self.Castview.isHidden = false
                self.Castview.castTitle.text = data.castTitle
                self.Castview.castSeason.text = data.castSeason
                
                let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                
                let videoDuration = Double((content_duration?.streamDuration) ?? 0.0)
                let playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                print("total duration :- \( videoDuration)")
                print("played duration :-\( playedLength)")
                self.Castview.castProgressbar.progress = (Float(playedLength / videoDuration))
                
                self.Castview.castProgressbar.setProgress(self.Castview.castProgressbar.progress, animated: true)
                
                
                self.Castview.castPoster.kf.setImage(with: URL(string: data.castPoster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.Castview.castPoster.contentMode = .scaleToFill
                }
                
                
                if Controller.SubtitleModel.count > 1 {
                    self.Castview.castSubTitlebtn.isHidden = false
                    self.Castview.castSubTitlebtn.backgroundColor = .clear
                    
                }else{
                    self.Castview.castSubTitlebtn.isHidden = true
                }
                
                
                let expand = context.defaultExpandedMediaControlsViewController
                expand.editButtonItem.title = "Done"
                expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
                print("StatusMedia:- Playing")
                self.appD.playedInChromecast = true
                
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.buffering{
                print("StatusMedia:- Buffering")
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                print("StatusMedia:- Idle")
                if self.miniMediaViewController != nil{
                    self.miniMediaViewController.view.removeFromSuperview()
                }
                
                
                self.Castview.isHidden = true
                
                
                
                self.appD.playedInChromecast = false
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                UserDefaults.standard.set(1,forKey: "indexvalue")
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.unknown{
                if self.miniMediaViewController != nil{
                    self.miniMediaViewController.view.removeFromSuperview()
                }
                
                self.Castview.isHidden = true
                
                self.appD.playedInChromecast = false
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                UserDefaults.standard.set(1,forKey: "indexvalue")
                
                self.appD.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.loading{
                print("StatusMedia:- laoding")
                self.appD.playedInChromecast = true
            }
            else{
                print("StatusMedia:- paused")
                
                self.appD.playedInChromecast = false
            }
            print("StatusMedia:-\(String(describing: self.remoteClient.mediaStatus))")
            
            
        }
        
    }

    override func viewDidLoad() {
        
        _ = CGSize(width: 50, height:50)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        self.Castview.isHidden = true
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.tableView.backgroundColor = UIColor.appbackgroundColor()
        self.navigationController?.navigationBar.tintColor = UIColor.white
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: .circleStrokeSpin, color: UIColor.indicatorColor())
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        
        self.view.addSubview(activityIndicator)
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        GCKCastContext.sharedInstance().sessionManager.add(self)
        self.Castview.isHidden = true
        self.Castview.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.Castview.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for:
            UIControl.Event.touchUpInside)
        self.Castview.castExpandedbtn.addTarget(self, action: #selector(expandedBtnClicked), for: UIControl.Event.touchUpInside)
        NotificationCenter.default.addObserver(self, selector: #selector(startPlayingFunc), name: NSNotification.Name(rawValue: "startPlaying"), object: nil)
        // self.title = UserDefaults.standard.string(forKey: "my_playlist") ?? "My Playlist"
        
        self.tableView.register(UINib(nibName: "HeaderCell", bundle: nil), forCellReuseIdentifier: "HeaderCell")
        
        self.tableView.register(UINib(nibName: "DetailsPageInfoAudio", bundle: nil), forCellReuseIdentifier: "DetailsPageInfoAudio")
        
        self.tableView.register(UINib(nibName: "PravachanDetailsCell", bundle: nil), forCellReuseIdentifier: "PravachanDetailsCell")
        button1 = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(self.searchOption(_:)))
        
        //added by dipya for tags
        button1.accessibilityIdentifier = "search"
        
        
//        googleCastButto = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        googleCastButto.tintColor = UIColor.navBarItemColorChange()
//        let barBu:UIBarButtonItem = UIBarButtonItem(customView: googleCastButto)
//        
//        //added by dipya for tags
//        //        barBu.accessibilityLabel = "chromecast"
//        
//        
//        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: googleCastButto)
        navigationItem.leftItemsSupplementBackButton = true
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace
            , target: nil, action: nil)
        
        //                  let button4 = UIButton(type: .custom)
        //                  button4.setFATitleColor(color: UIColor.navBarItemColorChange())
        //                  button4.setFAIcon(icon: .FABell, iconSize: 24, forState: .normal)
        //                  button4.frame = CGRect(x: 0.0, y: 0.0, width: 24, height: 24)
        //                  button4.addTarget(self,
        //                                    action: #selector(EpisodeDetailsSingle.gotoNotification),
        //                                    for: UIControl.Event.touchUpInside)
        //
        //                  //added by dipya for tags
        //                  button4.accessibilityIdentifier = "notify_bell"
        //
        //
        //                  let newBarButton = ENMBadgedBarButtonItem(customView: button4, value: "\(count)")
        //                  newBarButton.badgeBackgroundColor = .red
        //                  newBarButton.badgeTextColor = .white
        //                  leftBarButton = newBarButton
        //                  //count = count + 1
        //                  if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
        //                      count = 0
        //                  }
        //                  leftBarButton?.badgeValue = "\(count)"
        //
        //CMS enabled by Monali
        //let defaults = UserDefaults.standard
        if UserDefaults.standard.string(forKey: "isChromecastEnable") == "0"{
            navigationItem.setRightBarButtonItems([button1], animated: false)
            
        }
        else
        {
            
            navigationItem.setRightBarButtonItems([button1,spaceButton], animated: false)
            
            
            
        }
        self.VideoPlayListDetailFunc()
    }
    
    /// This function is used to present SearchViewController
    ///
    /// - Parameter sender: It hold the sender object.
    @objc func searchOption(_ sender:AnyObject)
    {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
        
        
        let navBar = UINavigationController(rootViewController: destination!)
        navBar.modalPresentationStyle = .fullScreen
        self.present(navBar, animated: false, completion: nil)
        
    }
    //chromeCastarrowbtnbtnClicked : Action for chromeCastarrowbtnbtnClicked
    ///created by sujit
    ///Return : void
    @objc func expandedBtnClicked(){
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "ChromeCastFullView") as! ChromeCastFullView
        let navbar = UINavigationController(rootViewController: destination)
        navbar.modalPresentationStyle = .fullScreen
        self.present(navbar, animated: true, completion: nil)
    }
    //chromecast playbtnclicked
    
    @objc func chromeCastPlaybtnClicked(){
        self.appD.activeCasting = !self.appD.activeCasting
        if self.remoteClient != nil && self.appD.activeCasting{
            self.remoteClient.play()
            
            self.Castview.castPlaybtn.setImage(UIImage(named: "castpausebtn"), for: .normal)
            
            //            self.appD.activeCasting = false
        }else{
            if self.remoteClient != nil {
                
                self.remoteClient.pause()
                self.Castview.castPlaybtn.setImage(UIImage(named: "castplaybtn"), for: .normal)
                
                //                self.appD.activeCasting = true
            }
            
        }
    }
    
    //chromecast subtitlebtn clicked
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
    //MARK: - GCKGenericChannel Delegates
    func castChannelDidConnect(_ channel: GCKGenericChannel) {
        
        print("Connected Channel")
        GCKCastContext.sharedInstance().sessionManager.add(self)
        let jsonObject: NSMutableDictionary = NSMutableDictionary()
        
        jsonObject.setValue(UserDefaults.standard.string(forKey: "chromecast_splash_image_url"), forKey: "splash_image")
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: jsonObject)
            if let json = String(data: jsonData, encoding: .utf8) {
                channel.sendTextMessage(json, error: nil)
                print(json)
            }
        } catch {
            print("something went wrong with parsing json")
        }
        
    }
    
    //chromecast code
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        
        print("Session starts episode single")
        //GCKCastContext.sharedInstance().sessionManager.add(self)
        // self.Castview.isHidden = false
        let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
        chk.delegate = self
        session.add(chk)
        self.appD.isReadyToCast = true
        NotificationCenter.default.addObserver(self, selector: #selector(EpisodeDetailsSingle.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
        
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        
    }
    
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
        print("session end here episode single")
        guard error == nil else { return }
        
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        self.remoteClient = nil
        self.Castview.isHidden = true
        
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        self.view.setNeedsLayout()
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        UserDefaults.standard.set(1,forKey: "indexvalue")
        sessionManager.remove(self)
        
        
    }
    var subtitleIndex:Int = 1
    
    /// subtitleoffFun : Used for subtitle off
    ///
    /// - Parameter noti: NSNotification
    @objc func subtitleoffFun(_ noti:NSNotification) {
        if self.remoteClient == nil{
            self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        }else{
            let index:Int = noti.object as! Int
            print("erwhjk:- \(index)")
            self.subtitleIndex = index
            if index == 0 {
                
                self.remoteClient.setActiveTrackIDs([])
                
            }else{
                
                let indexx:Int = index - 1
                let innn = NSNumber(value: indexx)
                print("bibhu")
                print(innn)
                
                self.remoteClient.setActiveTrackIDs([innn])
                self.active_track_index = Controller.SubtitleModel[subtitleIndex].language
                print("papu")
                print(self.active_track_index)
            }
        }
    }
    @objc func startPlayingFunc(_ notification: NSNotification){
        self.getVideoDetails(self.muvi_uniqe_id, self.movie_stream_uniq_id)
    }
    func VideoPlayListDetailFunc()
    {
        self.activityIndicator.startAnimating()
        // print(UserDefaults.standard.string(forKey: "id")!)
        self.objectC.VideoPlayListDetail(["authToken":self.appd.authToken,"user_id":UserDefaults.standard.string(forKey: "id") ?? "","playlist_id": self.list_id], url: self.appd.appBaseUrl + "playListDetails")
        {
            (success:Bool, msg:String,total_count:String,data:[AdminVideoListModel]) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                   self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: "No content to show")
                    
                }else if total_count.count == 0 {
                    self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: msg)
                }
                else
                {
                    //self.listsModelArray = data
                    self.listsModelArray = data.map({return AdminVideoPlaylistControlViewModel(AdminVideoListModel: $0)})
                    self.appD.adminVideolistsModelArray = self.listsModelArray
                    self.total_count = String(self.listsModelArray.count)
                    if self.listsModelArray.count > 0{
                        var cellSize = CGSize(width: 0.0, height: 0.0)
                        cellSize = self.getCollectionViewCellSize(imageUrl: self.listsModelArray[0].poster)
                        
                        
                        if(cellSize.width < cellSize.height){
                            
                            UserDefaults.standard.set("Potrait", forKey: "CellSize")
                            UserDefaults.standard.synchronize()
                        }
                        else{
                            UserDefaults.standard.set("Landscape", forKey: "CellSize")
                            UserDefaults.standard.synchronize()
                        }
                    }
                    
                    self.tableView.reloadData()
                }
            }
        }
    }
}
