//
//  AudioSleepTimerViewController.swift
//  Sapphire
//
//  Created by Shivam'Muvi Mac on 17/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class AudioSleepTimerViewController: UIViewController {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var sepratorView: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var backgroundView :UIView!
    
    var closeMiniPlayer :(()->())?
    
    var showTurnOff = false
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var targetName:String = ""
    var currentTimerIs : [String:Any] = ["":""]
    var timerArry : [[String : Any]] = [["name":"5 Minutes","time": 5],["name":"10 Minutes","time": 10],["name":"15 Minutes","time": 15],["name":"30 Minutes","time": 30],["name":"45 Minutes","time": 45],["name":"1 Hour","time": 60],["name":"End Of Track","time": 0],["name":"Turn Off Timer","time": 0]]
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Chilling"{
            self.timerArry = [["name":"15 Minutes","time": 15],["name":"30 Minutes","time": 30],["name":"45 Minutes","time": 45],["name":"1 Hour","time": 60],["name":"2 Hours","time": 2*60],["name":"4 Hours","time": 4*60],["name":"6 Hours","time": 6*60],["name":"8 Hours","time": 8*60],["name":"End Of Track","time": 0],["name":"Turn Off Timer","time": 0]]
        }
        self.backgroundView.backgroundColor = UIColor.appbackgroundColor()
        self.tableView.backgroundColor = UIColor.appbackgroundColor()
        self.titleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.STOP_AUDIO_IN)
        self.titleLabel.font = .lblBold().withSize(16)
        self.titleLabel.textColor = UIColor.textColor()
        guard  let savedTimer = UserDefaults.standard.value(forKey: "TimerValue") as? [String:Any]else {
            if self.appd.targetName == Target.Chilling{
                
                self.currentTimerIs = self.timerArry[9]
            }else{
                self.currentTimerIs = self.timerArry[7]
            }
            return
        }
            self.currentTimerIs = savedTimer
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
}

extension AudioSleepTimerViewController : UITableViewDelegate,UITableViewDataSource{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if self.currentTimerIs["name"] as? String ?? "" == "" || self.currentTimerIs["name"] as? String ?? "" == "Turn Off Timer"{
            return timerArry.count-1
        }
        return timerArry.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.AUDIO_SLEEP_TIMER_TABLE_VIEW_CELL, for: indexPath) as! AudioSleepTimerTableViewCell
        cell.backgroundColor =  UIColor.appbackgroundColor()
        cell.titleLabel.text = self.timerArry[indexPath.row]["name"] as? String ?? ""
        if self.timerArry[indexPath.row]["name"] as? String ?? "" == currentTimerIs["name"] as? String ?? "" && currentTimerIs["name"] as? String ?? "" != "Turn Off Timer" {
            cell.checkImage.isHidden = false
        }
        else{
            cell.checkImage.isHidden = true
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        UserDefaults.standard.setValue(timerArry[indexPath.row], forKey: "TimerValue")
        self.appd.sleepTimerTime = 0
         self.appd.sleepTimer?.invalidate()
        if self.timerArry[indexPath.row]["name"] as? String ?? "" != "Turn Off Timer" && self.timerArry[indexPath.row]["name"] as? String ?? "" != "End Of Track" {
            self.appd.sleepTimerTime = (self.timerArry[indexPath.row]["time"] as? Int ?? 0)*60
            self.appd.sleepTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.closeAudioPlayer), userInfo: nil, repeats: true)
        }
        self.tableView.reloadData()
        self.dismiss(animated: true)
    }
}

extension AudioSleepTimerViewController{
    @objc func closeAudioPlayer (){
        if self.appd.sleepTimerTime == 0 && self.appd.sleepTimer?.isValid ?? false == true{
            AudioPlayerManager.shared.stop()
            self.closeMiniPlayer?()
            self.appd.isAudioPlaying = false
            self.appd.currentAudioPlayingId = ""
            self.appd.sleepTimer?.invalidate()
        }
        else{
            self.appd.sleepTimerTime =  self.appd.sleepTimerTime-1
            print ("Sleep Timer Time Left :- \(self.appd.sleepTimerTime)")
        }
    }
}
