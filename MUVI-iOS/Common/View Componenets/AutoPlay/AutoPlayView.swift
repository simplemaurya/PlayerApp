//
//  AutoPlayView.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/06/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import UIKit
class AutoPlayView: UIView {
    
    @IBOutlet weak var labelNext: UILabel!
    @IBOutlet weak var labelTitle: UILabel!
    @IBOutlet weak var btnCancel: UIButton!
    @IBOutlet weak var videoTitle: UILabel!
    @IBOutlet weak var backgroundImage: UIImageView!
    @IBOutlet weak var prevButton: UIButton!
    @IBOutlet weak var playButton: UIButton!
    @IBOutlet weak var nextButton: UIButton!
    
    @IBOutlet var mainView: UIView!
    public var delegate: AutoPlayDelegate?
    
    var bannerImage = ""
    var currentVideo = 0
    var isPreviousAvailable = false
    var isNextAvailable = false
    
//    public var shared = AutoPlayView()
    let appD = UIApplication.shared.delegate as! AppDelegate
    let shapeLayer = CAShapeLayer()
    
    var workItem: DispatchWorkItem!
    
    override init(frame: CGRect)
    {
        super.init(frame: frame)
        initialSetUp()
    }
    
    func initialSetUp(){
        setUpUI()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        let center = self.center//mainView.center
        let circularPath = UIBezierPath(arcCenter: center, radius: 32, startAngle: -(.pi / 2), endAngle: .pi + .pi / 2, clockwise: true)
        
        shapeLayer.path = circularPath.cgPath
    }
    
    private func setUpUI(){
        Bundle.main.loadNibNamed("AutoPlayView", owner: self, options: nil)
        addSubview(mainView)
        mainView.frame = self.bounds
        mainView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        
        // Hiding next and previous button
        prevButton.isHidden = true
        nextButton.isHidden = true
        
        self.playButton.layer.cornerRadius = self.playButton.frame.height / 2
        self.playButton.clipsToBounds = true
        
        btnCancel.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        btnCancel.setTitle(UserDefaults.standard.string(forKey: "btn_cancel") ?? "Cancel", for: .normal)
        btnCancel.setTitleColor(UIColor.white, for: .normal)
        btnCancel.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)
        btnCancel.layer.cornerRadius = self.appD.cornerRadius
        btnCancel.clipsToBounds = true
        
        self.labelTitle.textColor = UIColor.white
        self.labelTitle.font = UIFont.headerlable().withSize(16)
        
        self.labelNext.textColor = UIColor.white
        self.labelNext.font = UIFont.headerlable().withSize(16)
        
        //Set Up circular progress bar
        let center = self.center//mainView.center
        let circularPath = UIBezierPath(arcCenter: center, radius: 32, startAngle: -(.pi / 2), endAngle: .pi + .pi / 2, clockwise: true)
        
        shapeLayer.path = circularPath.cgPath
        shapeLayer.strokeColor = UIColor.white.cgColor
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.lineCap = CAShapeLayerLineCap.round
        
        shapeLayer.strokeEnd = 0
        shapeLayer.lineWidth = 5
        
        mainView.layer.addSublayer(shapeLayer)
        
        playButton.addTarget(self, action: #selector(hideAutoPlayView), for: .touchUpInside)
        btnCancel.addTarget(self, action: #selector(cancelAction), for: .touchUpInside)
    }
    
    @objc func startLoadingView(){
        let circularPath = UIBezierPath(arcCenter: self.center, radius: 32, startAngle: -(.pi / 2), endAngle: .pi + .pi / 2, clockwise: true)
        shapeLayer.path = circularPath.cgPath
        
        startLoading(duration: 7, value: 1.0)
        workItem = DispatchWorkItem { self.hideAutoPlayView() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 7, execute: workItem)
    }
    
    func reloadData(){
        let autoPlayData =  delegate?.reloadData()
        self.labelTitle.text = autoPlayData?.titleText ?? ""
        self.labelNext.text = autoPlayData?.labelNextPreviousText ?? "Up Next"
        let imageURL = autoPlayData?.backgroundImage ?? ""
        self.backgroundImage.kf.setImage(with: URL(string: imageURL), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cache, url) in
            
            self.backgroundImage.contentMode = .scaleAspectFill
        }
        startLoadingView()
    }
    
    
    @objc func cancelAction(){
        self.isHidden = true
        workItem.cancel()
        delegate?.cancelAction()
    }
    
    @objc func startLoading(duration: TimeInterval, value: Float){
        let basicAnimation = CABasicAnimation(keyPath: "strokeEnd")
        basicAnimation.toValue = value
        basicAnimation.duration = duration //Set the progress Speed
    
        basicAnimation.fillMode = CAMediaTimingFillMode.forwards
        basicAnimation.isRemovedOnCompletion = false
        
        shapeLayer.add(basicAnimation, forKey: "urSoBasic")
    }
    
    @objc func hideAutoPlayView(){
        print("Auto Play View will hide")
        workItem.cancel()
        delegate?.autoPlayAction()
        self.isHidden = true
    }
    
}
protocol AutoPlayDelegate {
    
    func autoPlayAction()
    func previousAction()
    func nextAction()
    func cancelAction()
    
    func reloadData() ->AutoPlayData
}
extension AutoPlayDelegate {
    func reloadData() -> AutoPlayData{
        return AutoPlayData()
    }
}

class AutoPlayData{
    var titleText               : String
    var backgroundImage         : String
    var labelNextPreviousText   : String
    var seasonText              : String
    var isNext                  : Bool
    
    init(titleText: String = "", backgroundImage: String = "", labelNextPreviousText: String = "", seasonText: String = "", isNext: Bool = true){
        self.titleText = titleText
        self.backgroundImage = backgroundImage
        self.labelNextPreviousText = labelNextPreviousText
        self.seasonText = seasonText
        self.isNext = isNext
    }
}
