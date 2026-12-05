////
////  MiniPlayer1ViewController.swift
////  quiz
////
////  Created by Dheeraj Kumar Mani on 22/10/21.
////
//
//import UIKit
//import AVKit
//import AVFoundation
//import Foundation
//
//typealias Parameters = [String: String]
//
//class MiniPlayer1ViewController: UIViewController {
//    
//    @IBOutlet weak var muteButton: UIButton!
//    @IBOutlet weak var muteView: UIView!
//    // Used for scrolling with each cell for 1 minis content
//    @IBOutlet weak var minisCollectionView: UICollectionView!
//
//    // player back button
//    @IBOutlet weak var backButton: UIButton!
//
//    @IBOutlet weak var topBarHeightConstraint: NSLayoutConstraint!
//
//    // To track playing status
//    var currentPlayingCell: PlayerCollectionViewCell? = nil
//
//    // To navigated to the selected index
//    var selectedIndex: Int? = 0
//    
//    // Loading and setup for the first time
//    var isFirstTime: Bool = true
//
//    // to check player's previous state
//    var wasPlaying: Bool = false
//    
//    // to show quiz animation
//    let waitingTime = 3.0
//    
//    // description state
//    var isDescriptionExpanded: Bool = false
//    
//    // list of minis
//    // Need to get it from API
//    var minisList: [Mini] = []
//
//    var movieUniqueId: String!
//
//    var isVideoLiked: Bool = false
//    
//    var backActionPerformed = false
//    
//    let appDelegate = UIApplication.shared.delegate as! AppDelegate
//
//    //--Anu
//    var fromHomeVC = false
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//
//        self.minisCollectionView.contentInsetAdjustmentBehavior = .never
//        self.minisCollectionView.scrollsToTop = false
//        self.title = ""
//        self.topBarHeightConstraint.constant = topbarHeight
//        self.getMinisQueueAndSetupPlayer(movieUniqueId ?? "", queueFlag: .both)
//        
//        NotificationCenter.default.addObserver(self, selector: #selector(playPausePlayer), name:Notification.Name(rawValue: "playPauseMinisPlayer"), object: nil)
//        NotificationCenter.default.addObserver(self, selector: #selector(pausePlayer), name:Notification.Name(rawValue: "pauseMinisPlayer"), object: nil)
//
//        UIApplication.shared.statusBarStyle = .lightContent
//    }
//    
//    func showNoAlertMessageIfChromeCastIsConnected() {
//                
//        let alertController = UIAlertController(
//            title: UserDefaults.standard.string(forKey: "alert") ?? "Alert",
//            message: UserDefaults.standard.string(forKey: "no_internet_connection")
//                     ?? "No Internet Connection.",
//            preferredStyle: .alert)
//        
//        let okAction = UIAlertAction(
//            title: UserDefaults.standard.string(forKey:"btn_ok") ?? "Ok",
//            style: UIAlertAction.Style.default) { alertAction in }
//        
//        alertController.addAction(okAction)
//        
//        self.present(alertController, animated: true, completion: nil)
//
//    }
//    
//    func getMinisQueueAndSetupPlayer(_ movieUniqueId: String, queueFlag: QueueFlag) {
//        //MARK: - TO DO
//        ///self.getMinisQueueWS(params, queueFlag: queueFlag)
//        DispatchQueue.main.async {
//        ///guard needToReload == true else { return }
//        self.minisCollectionView.reloadData()
//        if queueFlag == .both, minisQueue.prevMinis!.count > 0 {
//            self.minisCollectionView.scrollToItem(at: IndexPath(item: self.selectedIndex ?? 0, section: 0), at: [], animated: false)
//        }
//    }
//    
//    @objc func playPausePlayer() {
//
//        if wasPlaying == true {
//            self.currentPlayingCell?.player?.play()
//            wasPlaying = false
//        }
//        
//    }
//    
//    @objc func pausePlayer() {
//        
//        if self.currentPlayingCell?.player?.isPlaying == true {
//            wasPlaying = true
//        }
//        self.currentPlayingCell?.player?.pause()
//    }
//    
//    override func viewWillAppear(_ animated: Bool) {
//        super.viewWillAppear(animated)
//        // self.navigationController?.navigationBar.layer.opacity = 0.0
//        self.navigationController?.isNavigationBarHidden = true
//    }
//    
//    override func viewDidAppear(_ animated: Bool) {
//        super.viewDidAppear(animated)
//        self.navigationController?.setClear()
//
//        // check the previous state of the player and do required action
//        self.playPausePlayer()
//    }
//    
//    override func viewDidDisappear(_ animated: Bool) {
//        super.viewDidDisappear(animated)
//        
//        // in case of any external events, store the player state
//        // and pause the player if playing
//        if backActionPerformed{
//            if self.currentPlayingCell?.player != nil{
//                self.pausePlayer()
//                self.currentPlayingCell?.player = nil
//            }
//            self.minisCollectionView.reloadData()
//        }
//            
//        self.pausePlayer()
//    }
//    
//    override var prefersStatusBarHidden: Bool {
//        return true
//    }
//    
//    override public func observeValue(forKeyPath keyPath: String?,
//                                      of object: Any?,
//                                      change: [NSKeyValueChangeKey : Any]?,
//                                      context: UnsafeMutableRawPointer?) {
//        
//        if keyPath == "timeControlStatus", let change = change, let newValue = change[NSKeyValueChangeKey.newKey] as? Int, let oldValue = change[NSKeyValueChangeKey.oldKey] as? Int {
//            let oldStatus = AVPlayer.TimeControlStatus(rawValue: oldValue)
//            let newStatus = AVPlayer.TimeControlStatus(rawValue: newValue)
//            if newStatus != oldStatus {
//                DispatchQueue.main.async {[weak self] in
//                    if newStatus == .playing || newStatus == .paused {
//                        self?.currentPlayingCell?.actIndicator.stopAnimating()
//                    } else {
//                        self?.currentPlayingCell?.actIndicator.startAnimating()
//                    }
//                }
//            }
//        }
//        let playbackLikelyToKeepUp = self.currentPlayingCell?.player?.currentItem?.isPlaybackLikelyToKeepUp
//        if playbackLikelyToKeepUp == false {
//            self.currentPlayingCell?.actIndicator.startAnimating()
//        } else {
//            self.currentPlayingCell?.actIndicator.stopAnimating()
//        }
//        
//    }
//    
//    func addObserverToCurrentPlayingCell() {
//        NotificationCenter.default.addObserver(
//            self,
//            selector: #selector(playerDidFinishPlaying),
//            name: .AVPlayerItemDidPlayToEndTime,
//            object: currentPlayingCell?.player?.currentItem)
//        
//        currentPlayingCell?.player?.addObserver(
//            self, forKeyPath: "timeControlStatus",
//            options: [.old, .new], context: nil)
//    }
//    
//    func removeObserverFromCurrentPlayingCell() {
//        
//        // hide the quiz view before remove the player observer
//        currentPlayingCell?.quizContainerView?.isHidden = true
//        
//        NotificationCenter.default.removeObserver(
//            self,
//            name: NSNotification.Name.AVPlayerItemDidPlayToEndTime,
//            object: currentPlayingCell?.player?.currentItem)
//        
//        if currentPlayingCell?.player?.observationInfo != nil {
//            // currentPlayingCell?.player?.removeObserver(
//                // self, forKeyPath: "timeControlStatus", context: nil)
//        }
//        
//    }
//    
//    @objc func playerDidFinishPlaying(_ notification: NSNotification) {
//        
//        if currentPlayingCell?.mini.quiz?.question != nil
//            && (currentPlayingCell?.mini.quiz?.options!.count)! > 0 {
//            // If quiz is available, pause the player and show quiz screen
//            
//            currentPlayingCell?.player?.pause()
//            currentPlayingCell?.showQuizView()
//
//            // hide back button before showing quiz cross button
//            self.backButton.isHidden = true
//            currentPlayingCell?.quizVC?.cancelButton.isHidden = false
//
//        } else { // If quiz is not available, seek the player to start and play again
//
//            currentPlayingCell?.player?.seek(to: .zero)
//            currentPlayingCell?.player?.play()
//        }
//        
//    }
//    
//    @IBAction func Action_Back(_ sender: UIButton) {
//        print("$$$$ back:")
//        self.backActionPerformed = true
//        
//        if fromHomeVC {
//            self.dismiss(animated: false, completion: nil)
//        } else {
//            self.navigationController?.popViewController(animated: false)
//        }
//    }
//    
//    @IBAction func Action_LikeDislike(_ sender: UIButton) {
//        // TODO :- Like Unlike Actions
//        
//        //--Anu
//        let userDetails = User()
//        var parameter:Dictionary<String,String> = [
//            "authtoken"                             : appDelegate.authToken,
//            User.CodingKeys.userId.rawValue         : userDetails.userId,
//            Mini.CodingKeys.movieUniqueId.rawValue  : movieUniqueId,
//            User.CodingKeys.langCode.rawValue       : userDetails.langCode]
//    
//        if isVideoLiked {
//            currentPlayingCell?.likeButton.tintColor = .white
//            
//            //--Anu
//            parameter.updateValue("2", forKey: "action_type") //dislike
//        } else {
//            currentPlayingCell?.likeButton.tintColor = UIColor.linkcolor()
//            
//            //--Anu
//            parameter.updateValue("1", forKey: "action_type") //like
//        }
//        isVideoLiked = !isVideoLiked
//        
//        //--Anu
//        getMinisLikeDislikeWS(params: parameter) { succeeded, msg in
//           
//            if succeeded {
//                var likecount = Int()
//                
//                DispatchQueue.main.async {
//                    let current_likecount = self.currentPlayingCell!.likesCountLabel.text
//                    
//                    if self.isVideoLiked {
//                        //Increment for like
//                        likecount = current_likecount!.integer + 1
//                    }
//                    else {
//                        //Decrement like
//                        likecount = current_likecount!.integer - 1
//                    }
//                    
//                    self.currentPlayingCell?.likesCountLabel.text = "\(likecount)"
//                }
//            }
//        }
//    }
//    
//    @IBAction func Action_Comment(_ sender: UIButton) {
//        // TODO :- Comment Actions
//        commentListApi()
//        addCommentApi()
//        
//        let minisCommentVC = CustomModalViewController()
//        minisCommentVC.modalPresentationStyle = .overCurrentContext
//        self.present(minisCommentVC, animated: false)
//    }
//    
//    @IBAction func Action_Share(_ sender: UIButton) {
//        // TODO :- Share Actions
//
//       
//    }
//    
//    @IBAction func Action_AddNewMini(_ sender: UIButton) {
//
//        // Dheeraj
//        
//        guard UserDefaults.standard.string(forKey: "id") != nil else {
//            // Show Login Screen
//            
//            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
//            let signInVC = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
//                        
//            signInVC.mainPageComing = "mainPage"
//            signInVC.isShowingGuestUser = false
//
//            signInVC.backAction = { _ in
//                signInVC.dismiss(animated: false) {
//                    self.addNewMini()
//                }
//            }
//            
//            let navigationController = UINavigationController(rootViewController: signInVC)
//             navigationController.modalPresentationStyle = .fullScreen
//            self.present(navigationController, animated: false)
//
//            return
//        }
//        
//        self.addNewMini()
//        
//
//    }
//    
//    func addNewMini() {
//        
//        let minisStoryboard = UIStoryboard(name: "Minis", bundle: nil)
//
//        if let createMiniVC = minisStoryboard.instantiateViewController(withIdentifier: "CreateMiniViewController") as? CreateMiniViewController {
//           let createMiniNavC = UINavigationController(rootViewController: createMiniVC)
//           createMiniNavC.modalPresentationStyle = .fullScreen
//           self.present(createMiniNavC, animated: true, completion: nil)
//           // createMiniVC.isViewPresented = false
//           // self.navigationController?.pushViewController(createMiniVC, animated: true)
//
//       }
//    }
//    
//
//}
//
//extension MiniPlayer1ViewController: UICollectionViewDataSource,
//                                        UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
//    
//    func collectionView(_ collectionView: UICollectionView,
//                        numberOfItemsInSection section: Int) -> Int {
//        
//        return minisList.count
//    }
//    
//    func getUrlString(for resolutions: [MiniResolution]?, with defaultResolution: String) -> String? {
//        return resolutions?.first?.urlString
//        
//        if let filteredResolution: MiniResolution = resolutions?.filter({ $0.type == defaultResolution }).last {
//            return filteredResolution.urlString
//        }
//        return resolutions?.last?.urlString
//    }
//    
//    func collectionView(_ collectionView: UICollectionView,
//                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
//        
//        if (indexPath.item == 0) {
//            
//        }
//        let cell = collectionView.dequeueReusableCell(
//            withReuseIdentifier: "PlayerCollectionViewCell",
//            for: indexPath) as! PlayerCollectionViewCell
//        
//        // get current mini from list
//        let currentMini = self.minisList[indexPath.item]
//        
//        // Setup player cell
//        cell.setupUI(currentMini)
//        
//        if cell.player != nil {
//            cell.player = nil
//        }
//        // Initialize AVPlayer
//        if let defaultResolution = currentMini.defaultMiniResolution,
//           let urlString = getUrlString(for: currentMini.resolutions, with: defaultResolution) { //currentMini.resolutions?.last!.urlString {
//            cell.player = AVPlayer(url: URL(string: urlString)!)
//        } else {
//            
//            let noVideoAlert = UIAlertController(title: "Alert", message: "Video is not avilable.", preferredStyle: .alert)
//            let okAction = UIAlertAction(title: "Ok", style: .default)
//            noVideoAlert.addAction(okAction)
//            self.present(noVideoAlert, animated: true)
//        }
//        
//        // Setup player layer and add to playerContainerView as a subView
//        
//        if cell.playerContainerView.playerLayer != nil {
//            cell.playerContainerView.playerLayer?.removeFromSuperlayer()
//            cell.playerContainerView.playerLayer = nil
//        }
//        let playerLayer = AVPlayerLayer(player: cell.player)
//        playerLayer.frame = cell.playerContainerView.bounds
//        playerLayer.videoGravity = .resizeAspect
//        playerLayer.layoutIfNeeded()
//        cell.playerContainerView.layer.addSublayer(playerLayer)
//        cell.playerContainerView.playerLayer = playerLayer
//        cell.playerContainerView.frame.size.width = UIScreen.main.bounds.size.width
//        cell.playerContainerViewWidthConstraint.constant = UIScreen.main.bounds.size.width
//
//        // For the first time, add player observers and play the video
//        if isFirstTime && indexPath.row == selectedIndex {
//            cell.player?.play()
//            currentPlayingCell = cell
//            self.addObserverToCurrentPlayingCell()
//            isFirstTime = false
//        }
//        
//        // setup quiz
//        if let quiz: Quiz = currentMini.quiz, quiz.options!.count > 0 {
//            self.setupQuizVC(for: cell, currentMini: currentMini)
//        }
//        return cell
//    }
//    
//    func setupQuizVC(for cell: PlayerCollectionViewCell, currentMini: Mini) {
//                
//        // if quiz view is already setup, return
//        guard cell.quizVC == nil else {
//            return
//        }
//        
//        // get quiz vc from storyboard
//        let minisStoryboard = UIStoryboard(name: "Minis", bundle: nil)
//        cell.quizVC = minisStoryboard.instantiateViewController(
//            withIdentifier: "QuizViewController") as? QuizViewController
//        cell.quizVC?.quiz = currentMini.quiz
//        cell.quizVC?.currentMini = currentMini
//        
//        // setup quiz view background
//        let quizContentView = cell.quizVC?.view
//        quizContentView?.backgroundColor = .clear
//
//        // update quiz view frames
//        quizContentView?.frame = cell.bounds
//        cell.quizContainerView?.contentView.addSubview(quizContentView!)
//        quizContentView?.frame.size.height = cell.quizContainerView.frame.size.height
//        quizContentView?.frame.size.width = cell.quizContainerView.frame.size.width
//
//        // hide quiz cancel button
//        cell.quizVC?.cancelButton.isHidden = true
//        
//        // add closure for quiz finish action
//        cell.quizVC?.quizFinished = { isAnswerRight, needToWait in
//
//            // hide quiz cancel button
//            cell.quizVC?.cancelButton.isHidden = true
//
//            if isAnswerRight {
//                // show success view for selecting right option
//                cell.quizVC?.successView.isHidden = false
//            }
//            
//            // wait for a viewing time hide the quiz view
//            DispatchQueue.main.asyncAfter(deadline: .now() + (needToWait ? self.waitingTime : 0.0)) {
//                cell.hideQuizView()
//                self.backButton.isHidden = false
//            }
//            
//        }
//        
//        
//    }
//    
//    func collectionView(_ collectionView: UICollectionView,
//                        willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
//        
//        let currentPlayingMini: Mini = minisList[indexPath.row]
//
//        guard let movieUniqueId = currentPlayingMini.movieUniqueId ?? currentPlayingMini.muviUniqueId else { return }
//        if indexPath.row == 0 {
//            self.getMinisQueueAndSetupPlayer(movieUniqueId, queueFlag: .prev)
//
//        } else if indexPath.row != 0 && indexPath.row == minisList.count - 1 {
//            // Load Data
//            self.getMinisQueueAndSetupPlayer(movieUniqueId, queueFlag: .next)
//        }
//        
//    }
//    
//    func collectionView(_ collectionView: UICollectionView,
//                        layout collectionViewLayout: UICollectionViewLayout,
//                        sizeForItemAt indexPath: IndexPath) -> CGSize {
//        
//        return UIScreen.main.bounds.size
//    }
//    
//    func scrollViewDidScroll(_ scrollView: UIScrollView) {
//        
//        if currentPlayingCell?.player != nil {
//            // currentPlayingCell?.player?.pause()
//        }
//        
//        let visibleRect = CGRect(origin: minisCollectionView.contentOffset,
//                                 size: minisCollectionView.bounds.size)
//        let visiblePoint = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
//        
//        // Get visible indexpath
//        let visibleIndexPath = minisCollectionView.indexPathForItem(at: visiblePoint)
//        let currentVisibleCell = self.minisCollectionView.cellForItem(at: visibleIndexPath!) as? PlayerCollectionViewCell
//
//        if !(currentPlayingCell?.player?.isPlaying ?? true) && !(currentVisibleCell?.player?.isPlaying ?? true){
//            currentPlayingCell?.player?.play()
//        }
//
//    }
//    
//    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
//        
//        let visibleRect = CGRect(origin: minisCollectionView.contentOffset,
//                                 size: minisCollectionView.bounds.size)
//        let visiblePoint = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
//        
//        // Get visible indexpath
//        let visibleIndexPath = minisCollectionView.indexPathForItem(at: visiblePoint)
//        
//        // Get Visible cell
//        let currentVisibleCell = self.minisCollectionView.cellForItem(at: visibleIndexPath!) as? PlayerCollectionViewCell
//
//        // Compare if old player cell and new player cell are same
//        guard currentPlayingCell != currentVisibleCell else {
//            currentVisibleCell?.player?.play()
//            return
//        }
//        
//        // Remove old player cell
//        if currentPlayingCell?.player != nil {
//            currentPlayingCell?.player?.pause()
//            currentPlayingCell?.player?.seek(to: .zero)
//            
//            // Need to Hide Quiz View on scroll end if visible
//            currentPlayingCell?.quizContainerView.isHidden = true
//            
//            if let isExpanded = currentPlayingCell?.isDescriptionExpanded, isExpanded == true {
//                currentPlayingCell?.manageDescription(currentPlayingCell!.isDescriptionExpanded)
//            }
//            self.removeObserverFromCurrentPlayingCell()
//            currentPlayingCell = nil
//        }
//
//        // Add new player cell
//        currentPlayingCell = currentVisibleCell
//        currentPlayingCell?.player?.seek(to: .zero)
//        currentPlayingCell?.player?.play()
//        print("play video for index: \(visibleIndexPath!.item)")
//        self.backButton.isHidden = false
//        self.addObserverToCurrentPlayingCell()
//
//    }
//    
//    
//}
//
//enum QueueFlag: Int {
//    case next = 1
//    case prev = 2
//    case both = 3
//}
//
//extension MiniPlayer1ViewController { // Web Call
//    
//    func getMinisQueueWS(_ params: Dictionary<String, String>,
//                         queueFlag: QueueFlag,
//                         postCompleted: @escaping ( _ succeeded: Bool,
//                                                    _ minisQueue: MinisQueue,
//                                                    _ queueFlag: QueueFlag,_ message:String ) -> ()) {
//        
//        
//        let appDelegate = UIApplication.shared.delegate as! AppDelegate
//        
//        let url = appDelegate.appBaseUrl + "GetMinisQueue"
//        
//        var request = URLRequest(url: URL(string: url)!)
//        let session = URLSession.shared
//        request.httpMethod = "GET"
//        
//        request.setValue(appDelegate.authToken, forHTTPHeaderField: "authToken")
//        
//        for (key, value) in params {
//            request.setValue(value, forHTTPHeaderField: key)
//        }
//        request.setValue(String(queueFlag.rawValue), forHTTPHeaderField: "queue_flag")
//
//        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//        
//        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
//            var jsonObject : NSDictionary!
//            guard let data = data else {
//                // postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
//                return
//            }
//            do {
//                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
//                
//            } catch let myJSONError {
////                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
//                return
//            }
//            do {
//                let msg = jsonObject.value(forKey: "msg") as? String
//                if let success = jsonObject.value(forKey: "code") as? Int {
//                   
//                    if success == 200 {
//                        let decoder = JSONDecoder()
////                        decoder.keyDecodingStrategy = .convertFromSnakeCase
//                        let parseModel = try decoder.decode(MinisQueue.self, from: data)
//                        postCompleted(true, parseModel, queueFlag, msg ?? "")
//                    }
//                    else
//                    {
////                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
//                        postCompleted(false, MinisQueue(), queueFlag, msg ?? "")
//                    }
//                } else {
////                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
//                    postCompleted(false, MinisQueue(), queueFlag, msg ?? "")
//                }
//            }
//            catch let error{
////                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
//                postCompleted(false, MinisQueue(), queueFlag, error.localizedDescription)
//                return
//            }
//        })
//        task.resume()
//    }
//    
//    
//}
//
//extension UIViewController {
//
//    var topbarHeight: CGFloat {
//        let topInset = UIApplication.shared.keyWindow?.safeAreaInsets.top ?? 0.0
//        return (self.navigationController?.navigationBar.frame.height ?? 0.0) + (topInset == 0.0 ? 20.0 : topInset)
//
////        if #available(iOS 13.0, *) {
////            return 20.0 + (self.navigationController?.navigationBar.frame.height ?? 0.0) + (UIApplication.shared.keyWindow?.safeAreaInsets.top)!
////
////        } else {
////            let topBarHeight = UIApplication.shared.statusBarFrame.size.height +
////            (self.navigationController?.navigationBar.frame.height ?? 0.0) + self.view.safeAreaInsets.top
////            return topBarHeight
////        }
//    }
//    
//}
//
//
////--Anu
//extension MiniPlayer1ViewController {
//    
//    func getMinisLikeDislikeWS(params: Dictionary<String, String>, postCompleted : @escaping (  _ succeeded: Bool,  _ msg: String) -> ()) {
//        
//        let appDelegate = UIApplication.shared.delegate as! AppDelegate
//        let url = appDelegate.appBaseUrl + "minisLikeDislike"
//        
//        var request = URLRequest(url: URL(string: url)!)
//        request.httpMethod = "POST"
//
//        let postString = Controller().getPostString(params: params)
//        request.httpBody = postString.data(using: .utf8)
//        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//         
//        let session = URLSession.shared
//        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
//           
//            guard let data = data else {
//                postCompleted(false, "Error")
//                return
//            }
//            
//            var json:NSDictionary!
//            
//            do {
//                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
//                
//                if let parseJSON = json {
//                
//                    if let success = parseJSON["code"] as? Int {
//                        let isEqual = (success != 200)
//                        
//                        if isEqual == true {
//                            postCompleted(false, "Sorry, Something Wrong.")
//                        }
//                        else {
//                            postCompleted(true, "Mini deleted successfully")
//                        }
//                    }
//                    else {
//                        postCompleted(false, "Wrong")
//                    }
//                }
//                else {
//                    postCompleted(false, "Wrong")
//                }
//            }
//            catch {
//                postCompleted(false, "Wrong")
//            }
//        })
//        
//        task.resume()
//    }
//    
//}
//
////--Anu
//extension MiniPlayer1ViewController {
//    
//    func addCommentApi() {
//        let userDetails = User()
//        let parameter:Dictionary<String,String> = [
//            "authToken"                             : appDelegate.authToken,
//            User.CodingKeys.userId.rawValue         : userDetails.userId,
//            User.CodingKeys.langCode.rawValue       : userDetails.langCode,
//            Mini.CodingKeys.movieUniqueId.rawValue  : movieUniqueId,
//            "message"                               : "test comment"]
//        
//        addCommentWS(params: parameter) { status, message in
//           
//        }
//    }
//    
//    func addCommentWS(params: Dictionary<String, String>, postCompleted : @escaping (  _ succeeded: Bool,  _ msg: String) -> ()) {
//        
//        let appDelegate = UIApplication.shared.delegate as! AppDelegate
//        let url = appDelegate.appBaseUrl + "addComment"
//        
//        var request = URLRequest(url: URL(string: url)!)
//        request.httpMethod = "POST"
//
//        for (key, value) in params {
//            request.setValue(value, forHTTPHeaderField: key)
//        }
//        
//        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//         
//        let session = URLSession.shared
//        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
//           
//            guard let data = data else {
//                postCompleted(false, "Error")
//                return
//            }
//            
//            var json:NSDictionary!
//            
//            do {
//                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
//                
//                if let parseJSON = json {
//                
//                    if let success = parseJSON["code"] as? Int {
//                        let isEqual = (success != 200)
//                        
//                        if isEqual == true {
//                            postCompleted(false, "Sorry, Something Wrong.")
//                        }
//                        else {
//                            postCompleted(true, "Comment added successfully")
//                        }
//                    }
//                    else {
//                        postCompleted(false, "Wrong")
//                    }
//                }
//                else {
//                    postCompleted(false, "Wrong")
//                }
//            }
//            catch {
//                postCompleted(false, "Wrong")
//            }
//        })
//        
//        task.resume()
//    }
//    
//    func commentListApi() {
//        let userDetails = User()
//        let parameter:Dictionary<String,String> = [
//            "authtoken"                             : appDelegate.authToken,
//            Mini.CodingKeys.movieUniqueId.rawValue  : movieUniqueId,
//            User.CodingKeys.langCode.rawValue       : userDetails.langCode,
//            "offset"                                : "1",
//            "limit"                                 : "8"]
//        
//        getCommentListWS(params: parameter) { status, message in
//            print("$$$$ getCommentListWS status", status)
//            print("$$$$ getCommentListWS message", message)
//        }
//    }
//    
//    func getCommentListWS(params: Dictionary<String, String>, postCompleted : @escaping (  _ succeeded: Bool,  _ msg: String) -> ()) {
//        
//        let appDelegate = UIApplication.shared.delegate as! AppDelegate
//        let url = appDelegate.appBaseUrl + "commentList"
//        
//        var request = URLRequest(url: URL(string: url)!)
//        request.httpMethod = "GET"
//
//        for (key, value) in params {
//            request.setValue(value, forHTTPHeaderField: key)
//        }
//        
//        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//         
//        let session = URLSession.shared
//        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
//           
//            guard let data = data else {
//                postCompleted(false, "Error")
//                return
//            }
//            
//            var json:NSDictionary!
//            
//            do {
//                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
//                
//                if let parseJSON = json {
//                
//                    if let success = parseJSON["code"] as? Int {
//                        let isEqual = (success != 200)
//                        
//                        if isEqual == true {
//                            postCompleted(false, "Sorry, Something Wrong.")
//                        }
//                        else {
//                            postCompleted(true, "Comment listed")
//                        }
//                    }
//                    else {
//                        postCompleted(false, "Wrong")
//                    }
//                }
//                else {
//                    postCompleted(false, "Wrong")
//                }
//            }
//            catch {
//                postCompleted(false, "Wrong")
//            }
//        })
//        
//        task.resume()
//    }
//    
//}
//
//
/////////********************************************************
///////
/////
/////
//
//struct Mini {
//        
//    var movieStreamUniqueId: String?
//
//    var movieUniqueId: String?
//    
//    var muviUniqueId: String?
//
//    var contentTypesId: String?
//
//    var permalink: String?
//    
//    var contentTitle: String?
//    
//    var title: String?
//    
//    var contentName: String?
//    
//    var description: String?
//    
//    var userFullName: String?
//    
//    var userProfileImage: String?
//
//    var isConverted: String?
//
//    var isApproved: Int?
//    
//    var categoryId: String?
//    
//    var subCategoryId: String?
//
//    var posterUrl: String?
//
//    var likeCount: Int?
//
//    var commentCount: Int?
//
//    var dislikeCount: Int?
//
//    var isLike: Int?
//
//    var defaultMiniResolution: String?
//
//    var resolutions: [MiniResolution]?
//
//    var videoDuration: String?
//    
//    
//    enum CodingKeys : String, CodingKey {
//
//        case movieStreamUniqueId = "movie_stream_unique_id"
//
//        case movieUniqueId = "movie_unique_id"
//
//        case muviUniqueId = "muvi_uniq_id"
//        
//        case contentTypesId = "content_types_id"
//
//        case permalink = "permalink"
//        
//        case contentTitle = "content_title"
//        
//        case title
//        
//        case contentName = "content_name"
//        
//        case description = "description"
//        
//        case userFullName = "display_name"
//        
//        case userProfileImage = "profile_image"
//        
//        case isConverted = "is_converted"
//
//        case isApproved = "is_approved"
//        
//        case categoryId = "category_id"
//        
//        case subCategoryId = "sub_category_id"
//
//        case posterUrl = "poster_url"
//
//        case likeCount = "like_count"
//
//        case commentCount = "comment_count"
//
//        case dislikeCount = "dislike_count"
//
//        case isLike = "is_like"
//        
//        case quiz = "quiz"
//        
//        case defaultMiniResolution = "default_mini_resolution"
//        
//        case resolutions = "resolution_details"
//        
//        case videoDuration = "video_duration"
//
//    }
//    
//}
//
//struct MiniResolution {
//    
//    var type: String?
//    
//    var urlString: String?
//    
//    enum CodingKeys : String, CodingKey {
//
//        case type = "resolution"
//        
//        case urlString = "url"
//    }
//    
//}
