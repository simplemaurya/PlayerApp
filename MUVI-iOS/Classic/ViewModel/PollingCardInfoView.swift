//
//  PollingCardInfoView.swift
//  MUVI-iOS
//
//  Created by Muvi on 05/11/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import UIKit
import AVFoundation
import MediaPlayer
class PollingCardInfoView: UIView, UITableViewDataSource, UITableViewDelegate{
   
    
    @IBOutlet weak var survayTitle: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var dissmissButton: UIButton!
    @IBOutlet weak var heightconstraint: NSLayoutConstraint!
    @IBOutlet weak var tableviewleftconstraint: NSLayoutConstraint!
    var questionArray:[PollInfoModel] = [PollInfoModel]()
    var pollInfoArray: PollInfoModel?
    var objectC = Controller()
    var stream_unique_id : String?
    var pollingType = "3"
    var pollingId = ""
    var optionId = ""
    /// Player variable use to play video
    var cardPlayer : AVPlayer!
    // app deligate
    let appD = UIApplication.shared.delegate as! AppDelegate
    class func instanceFromNib() -> UIView {
       //  dissmissButton.addTarget(self, action: #selector(dismisss), for: .touchUpInside)
        return UINib(nibName: "PollingCardInfo", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! UIView
        
    }
//    override func awakeFromNib() {
//        super.awakeFromNib()
//       // self.view.backgroundColor =  .clear
//        self.tableView.register(UINib(nibName:"VideoCardCell",bundle:nil), forCellReuseIdentifier: "VideoCardCell")
//        self.tableView.register(UINib(nibName:"CardExternalLinkCell",bundle:nil), forCellReuseIdentifier: "CardExternalLinkCell")
//        self.SaveCardInfo()
//        dissmissButton.addTarget(self, action: #selector(dismisss), for: .touchUpInside)
//
//        if UIDevice.current.orientation.isFlat {
//            heightconstraint.constant = 220
//        }else if UIDevice.current.orientation.isPortrait{
//            heightconstraint.constant = 220
//            tableviewleftconstraint.constant = 0
//        }
//        else{
//            tableviewleftconstraint.constant = 400
//            heightconstraint.constant = 20
//        }
//    }
    @objc func dismisss()
    {
        
            
            self.removeFromSuperview()
//            self.dismiss(animated: false, completion: {
//                let transition = CATransition()
//                transition.duration = 0.5
//                transition.type = CATransitionType.push
//                transition.subtype = CATransitionSubtype.fromLeft
//                transition.timingFunction = CAMediaTimingFunction(name:CAMediaTimingFunctionName.easeOut)
//                self.view.layer.add(transition, forKey: kCATransition)
//            })
//        }else{
//            self.dismiss(animated: true, completion: nil)
//        }
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        
        return questionArray.count
        
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if questionArray[section].poll_type == "1"{
            return questionArray[section].answers.count
        }
        return 1
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return questionArray[section].question
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: UITableViewCell? = nil
        if questionArray[indexPath.section].poll_type == "1"{
            let cell = tableView.dequeueReusableCell(withIdentifier: "VideoCardCell", for: indexPath) as! VideoCardCell
            
            cell.responceName.text = questionArray[indexPath.section].answers[indexPath.row].option
            cell.answerButton.accessibilityValue = String(indexPath.section)
            cell.answerButton.tag = indexPath.row
            cell.answerButton.addTarget(self, action: #selector(ratioButtonClicked(sender:)), for: .touchUpInside)
            if self.questionArray[indexPath.section].selectedAnswer.option_id == self.questionArray[indexPath.section].answers[indexPath.row].option_id{
                cell.answerButton.isSelected = true
            }else{
                cell.answerButton.isSelected = false
            }
            return cell
        }else{
            let cell = tableView.dequeueReusableCell(withIdentifier: "CardExternalLinkCell", for: indexPath) as! CardExternalLinkCell
            cell.externallinkName.text =  questionArray[indexPath.section].titTle
            cell.externallinkImage.kf.setImage(with: URL(string: questionArray[indexPath.section].imageUrl))
            return cell
        }
        
        return cell!
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if questionArray[indexPath.section].poll_type == "1"{
            return 50
        }
        return 100
        
        
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if questionArray[section].poll_type == "1"{
            return 50
        }
        return 0
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if  questionArray[indexPath.section].poll_type == "1"{
            
        }else if questionArray[indexPath.section].poll_type == "2"{
            
            let mainViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
            if self.cardPlayer != nil{
                self.cardPlayer.pause()
            }
            mainViewController.permalink = self.questionArray[indexPath.section].Link
            mainViewController.tileName = self.questionArray[indexPath.section].titTle
            
            mainViewController.linkType = "2"
            let navBar = UINavigationController(rootViewController: mainViewController)
             navBar.modalPresentationStyle = .fullScreen
            self.appD.topViewController()?.present(navBar, animated: false, completion: nil)
            
        }else{
            self.pollingType = "3"
        }
    }
    @objc func ratioButtonClicked(sender: UIButton){
        print("sender.tag\(sender.tag)")
        self.pollingType = "1"
        let currentSection = Int(sender.accessibilityValue ?? "0") ?? 0
        self.pollingId = questionArray[currentSection].poll_id
        self.questionArray[currentSection].selectedAnswer.option_id = self.questionArray[currentSection].answers[sender.tag].option_id
        self.optionId =  questionArray[currentSection].selectedAnswer.option_id
        self.SaveCardInfo()
        
        
        
    }
    func SaveCardInfo()
    {
        self.objectC.SaveCardInfoApi(["authToken": (self.appD.authToken),"stream_unique_id": self.stream_unique_id ?? "" ,"poll_type": self.pollingType,"poll_id": self.pollingId,"option_id" : self.optionId,"user_id": UserDefaults.standard.string(forKey: "id") ?? "","lang_code": (self.appD.lang) ?? "en"], url: (self.appD.appBaseUrl) + "saveVideoPoll") {
            (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded)
                {
                    self.tableView.reloadData()
                }
                else
                {
                    self.tableView.reloadData()
                    //self.questionArray = data
                }
                
            })
        }
    }

}
