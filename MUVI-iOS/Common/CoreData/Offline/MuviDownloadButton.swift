//
//  MuviDownloadButton.swift
//  MuviDownloadButton
//
//  Created by Apple on 25/03/20.
//  Copyright © 2020 Apple. All rights reserved.
//

import Foundation
import UIKit

@IBDesignable
class MuviDownloadButton: UIView{
    
    private let shapeLayer = CAShapeLayer()
    private var borderLayer = CAShapeLayer()
    private var tap = UITapGestureRecognizer()
    private var parentUuid = ""
    private var setupIdentifier = UUID()

    @objc private func bulkDownloadQueueDidSave(_ notification: Notification) {
        guard !isForOffline,
              let contents = notification.object as? [ContentDetailsEntityModel],
              contents.contains(where: {
                  $0.movieStreamUniqueId == movieStreamUniqueId && $0.contentParentUuid == parentUuid
              }) else { return }

        // Ignore any older asynchronous lookup that still sees the pre-queue state.
        setupIdentifier = UUID()
        status = .intermediate
        setNeedsLayout()
    }

    @objc private func downloadDidComplete(_ notification: Notification) {
        guard !isForOffline,
              let content = notification.object as? ContentDetailsEntityModel,
              content.movieStreamUniqueId == movieStreamUniqueId,
              content.contentParentUuid == parentUuid else { return }

        setupIdentifier = UUID()
        status = .downloaded
        setNeedsLayout()
    }

    deinit {
        NotificationCenter.default.removeObserver(self, name: .bulkDownloadQueueDidSave, object: nil)
        NotificationCenter.default.removeObserver(self, name: .downloadDidComplete, object: nil)
    }
       
    public var delegate: MuviDownloadButtonDelegate?
    public let backgroundView               = UIView()
    public let percentageLabel              = UILabel()
    public var statusLabel                  : UILabel?
    public let downloadImageView            = UIImageView()
    public var isForOffline                 = false
    public var movieStreamUniqueId: String! = nil
    public var isChild                      = false
    
    @IBInspectable
    open var progressColor: UIColor = .white{
        didSet{
            updateDownloadButton()
        }
    }
    
    @IBInspectable
    open var progressTextColor: UIColor = .black{
        didSet{
            updateDownloadButton()
        }
    }
    
    @IBInspectable
    open var outlineColor: UIColor = .clear{
        didSet{
            updateDownloadButton()
        }
    }
    
    @IBInspectable
    open var downloadImageColor: UIColor = .textColor(){
        didSet{
            updateDownloadButton()
        }
    }
    
    @IBInspectable
    open var downloadImage: UIImage?{
        didSet{
            updateDownloadButton()
        }
    }
    
    @IBInspectable
    open var downloadingImage: UIImage?{
        didSet{
            updateDownloadButton()
        }
    }
    
    @IBInspectable
    open var downloadCompleteImage: UIImage?{
        didSet{
            updateDownloadButton()
        }
    }
    
    @IBInspectable
    open var outlineWidth: CGFloat = 0 {
        didSet{
            updateDownloadButton()
        }
    }
    
    @IBInspectable
    open var showProgress: Bool = false{
        didSet{
            updateDownloadButton()
        }
    }

    
    var progress: Float = 0{
         willSet(newValue)
         {
            if showProgress{
                let currentProgress = Int(newValue * 100)
                percentageLabel.text = "\(currentProgress)%"
                percentageLabel.textColor = progressTextColor
                downloadImageView.image = nil
            }else{
                downloadImageView.image = downloadingImage
            }
                
            startLoading(from: progress, value: newValue)
        }
        
    }
    
    var status: DownloadButtonStatus = .download{
        willSet(newStatus){
            switch newStatus {
            case .download:
                borderLayer.removeFromSuperlayer()
                shapeLayer.removeFromSuperlayer()
                downloadImageView.image = downloadImage
                percentageLabel.text = ""
                if statusLabel != nil { statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD) }
                break;
            case .intermediate:
                downloadImageView.image = downloadingImage
                percentageLabel.text = ""
                if statusLabel != nil { statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING) }
                shapeLayer.removeAllAnimations()
                shapeLayer.removeFromSuperlayer()
                repeatLoading()
                break;
            case .downloading:
                self.layer.addSublayer(borderLayer)
                self.layer.addSublayer(shapeLayer)
                if statusLabel != nil { statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING) }
                break;
            case .downloaded:
                downloadImageView.image = downloadCompleteImage
                percentageLabel.text = ""
                if statusLabel != nil { statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED) }
                borderLayer.removeFromSuperlayer()
                shapeLayer.removeFromSuperlayer()
                break;
            }
        }
//        didSet{
//            delegate?.downloadAction(state: status, sender: self)
//        }
    }
    
    fileprivate func updateDownloadButton(){
        shapeLayer.strokeColor = progressColor.cgColor
        borderLayer.borderColor = outlineColor.cgColor
        shapeLayer.borderColor = outlineColor.cgColor
        
        downloadImageView.tintColor = downloadImageColor
      
        
    }
    
    fileprivate func startLoading(from: Float, value: Float){
        let basicAnimation = CABasicAnimation(keyPath: "strokeEnd")
        basicAnimation.fromValue = from
        basicAnimation.toValue = value
        basicAnimation.duration = 1.0 //Set the progress Speed
        basicAnimation.fillMode = CAMediaTimingFillMode.forwards
        basicAnimation.isRemovedOnCompletion = false
        shapeLayer.add(basicAnimation, forKey: "urSoBasic")
    }
    
    fileprivate func repeatLoading(){
        borderLayer.removeFromSuperlayer()
        let beginTime: Double = 0.5
        let strokeStartDuration: Double = 1.2
        let strokeEndDuration: Double = 0.7

        let rotationAnimation = CABasicAnimation(keyPath: "transform.rotation")
        rotationAnimation.byValue = Float.pi * 2
        rotationAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
        

        let strokeEndAnimation = CABasicAnimation(keyPath: "strokeEnd")
        strokeEndAnimation.duration = strokeEndDuration
        strokeEndAnimation.timingFunction = CAMediaTimingFunction(controlPoints: 0.4, 0.0, 0.2, 1.0)
        strokeEndAnimation.fromValue = 0
        strokeEndAnimation.toValue = 1

        let strokeStartAnimation = CABasicAnimation(keyPath: "strokeStart")
        strokeStartAnimation.duration = strokeStartDuration
        strokeStartAnimation.timingFunction = CAMediaTimingFunction(controlPoints: 0.4, 0.0, 0.2, 1.0)
        strokeStartAnimation.fromValue = 0
        strokeStartAnimation.toValue = 1
        strokeStartAnimation.beginTime = beginTime

        let groupAnimation = CAAnimationGroup()
        groupAnimation.animations = [rotationAnimation, strokeEndAnimation, strokeStartAnimation]
        groupAnimation.duration = strokeStartDuration + beginTime
        groupAnimation.repeatCount = .infinity
        groupAnimation.isRemovedOnCompletion = false
        groupAnimation.fillMode = .forwards
      
        let center = CGPoint(x: self.frame.width / 2, y: (self.frame.height / 2))
        let path = UIBezierPath(arcCenter: center, radius: self.frame.width / 2, startAngle: -(.pi / 2), endAngle: .pi + .pi / 2, clockwise: true)
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = progressColor.cgColor
        shapeLayer.lineWidth = outlineWidth
        shapeLayer.path = path.cgPath
        
        shapeLayer.frame = self.bounds
        shapeLayer.add(groupAnimation, forKey: "urSoBasic")
        self.layer.addSublayer(shapeLayer)
    }
    
    override func layoutSubviews() {
        let center = CGPoint(x: self.frame.width / 2, y: (self.frame.height / 2))
        let path = UIBezierPath(arcCenter: center, radius: ((self.frame.width / 2)), startAngle: -(.pi / 2), endAngle: .pi + .pi / 2, clockwise: true)
        borderLayer.strokeColor = outlineColor.cgColor
        borderLayer.lineWidth = 2
        borderLayer.path = path.cgPath
        borderLayer.fillColor = UIColor.clear.cgColor
        
        let centerShape = CGPoint(x: self.frame.width / 2, y: (self.frame.height / 2))
        let pathShape = UIBezierPath(arcCenter: centerShape, radius: self.frame.width / 2, startAngle: -(.pi / 2), endAngle: .pi + .pi / 2, clockwise: true)
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = progressColor.cgColor
        shapeLayer.lineWidth = outlineWidth
        shapeLayer.path = pathShape.cgPath
        shapeLayer.frame = self.bounds
        
        percentageLabel.removeFromSuperview()
        downloadImageView.removeFromSuperview()
        
        percentageLabel.frame = CGRect(x: 0, y: 0, width: (self.bounds.width - 10), height: (self.bounds.height - 10))
        percentageLabel.center = CGPoint(x: (self.bounds.width / 2), y: (self.bounds.height / 2))
        percentageLabel.textAlignment = .center
        //        percentageLabel.adjustsFontSizeToFitWidth = true
        percentageLabel.font = UIFont.normalText().withSize(11)
        self.addSubview(percentageLabel)
        self.sendSubviewToBack(percentageLabel)
        
        if isForOffline {
            backgroundView.frame = CGRect(x: 0, y: 0, width: (self.bounds.width - outlineWidth), height: (self.bounds.height - outlineWidth))
            backgroundView.center = CGPoint(x: (self.bounds.width / 2), y: (self.bounds.height / 2))
            backgroundView.backgroundColor = .white.withAlphaComponent(0.6)
            backgroundView.layer.cornerRadius = backgroundView.frame.width / 2.0
            backgroundView.layer.masksToBounds = true
            self.addSubview(backgroundView)
            self.sendSubviewToBack(backgroundView)
        }
        
        downloadImageView.center = CGPoint(x: (self.bounds.width / 2), y: (self.bounds.height / 2))
        downloadImageView.contentMode = .scaleAspectFit
        self.addSubview(downloadImageView)
        
        self.gestureRecognizers?.removeAll()
        tap = UITapGestureRecognizer(target: self, action: #selector(handleTapEvent))
        tap.numberOfTapsRequired = 1
        self.addGestureRecognizer(tap)
        
        let tapLabel = UITapGestureRecognizer(target: self, action: #selector(handleTapEvent))
        percentageLabel.isUserInteractionEnabled = true
        tapLabel.numberOfTapsRequired = 1
        self.percentageLabel.addGestureRecognizer(tapLabel)
        
        let tapImage = UITapGestureRecognizer(target: self, action: #selector(handleTapEvent))
        downloadImageView.isUserInteractionEnabled = true
        tapImage.numberOfTapsRequired = 1
        self.downloadImageView.addGestureRecognizer(tapImage)
    }
    
    @objc private func handleTapEvent(sender: UITapGestureRecognizer){
//        delegate?.tapAction(state: status)
        debugPrint("Download Button Clicked")
        delegate?.tapAction(state: status, sender: (self))
    }
    
}

protocol MuviDownloadButtonDelegate {
    func downloadAction(state: DownloadButtonStatus, sender: MuviDownloadButton)
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton)
}

extension MuviDownloadButtonDelegate{
    func downloadAction(state: DownloadButtonStatus, sender: MuviDownloadButton){}
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton){}
}

enum DownloadButtonStatus{
    case download, intermediate, downloading, downloaded
}

extension MuviDownloadButton {
    
    func setup(for contentUuid: String?, parentUuid: String?, delegate: MuviDownloadButtonDelegate?, with downloadTextLabel: UILabel? = nil, isOffline: Bool = false, isChild: Bool = false) {
        setupIdentifier = UUID()
        let identifier = setupIdentifier
        self.parentUuid = parentUuid ?? ""
        NotificationCenter.default.removeObserver(self, name: .bulkDownloadQueueDidSave, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(bulkDownloadQueueDidSave(_:)), name: .bulkDownloadQueueDidSave, object: nil)
        NotificationCenter.default.removeObserver(self, name: .downloadDidComplete, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(downloadDidComplete(_:)), name: .downloadDidComplete, object: nil)

        guard !isOffline else {
            self.isForOffline = true
            self.progressColor = UIColor.buttonColor()
            self.progressTextColor = .black
            self.outlineWidth = 7.0
            self.delegate = delegate
            self.showProgress = true
            self.backgroundColor = .clear
            self.layer.cornerRadius = (self.frame.height)/2
            self.layer.masksToBounds = true
            return
        }
        
        self.isForOffline = false
        self.progressColor = .clear
        self.outlineColor = .clear
        self.progressTextColor = .clear
        self.downloadImageColor = UIColor.textColor()
        self.progress = 0.0
        self.downloadImage = UIImage.gifImageWithName("downloading_icon")?.images?.first?.withRenderingMode(.alwaysTemplate)
        self.downloadingImage = UIImage.gifImageWithName("downloading_icon")?.withRenderingMode(.alwaysTemplate)
        self.downloadCompleteImage = UIImage(named: "downloaded.png")?.withRenderingMode(.alwaysTemplate)
        
        if #available(iOS 13.0, *) {
            if let gifFrames = UIImage.gifImageWithName("downloading_icon")?.images {
                let tintedFrames = gifFrames.map { frame in
                    frame.withRenderingMode(.alwaysTemplate).withTintColor(UIColor.textColor())
                }
                self.downloadingImage = UIImage.animatedImage(with: tintedFrames, duration: 1.5)
            }
        }
        
        self.delegate = delegate
        self.showProgress = true
        self.percentageLabel.backgroundColor = UIColor.appbackgroundColor()
        self.movieStreamUniqueId = contentUuid
        self.isChild = isChild
        
        self.statusLabel = downloadTextLabel
        self.statusLabel?.textColor = UIColor.descriptionTextColor()

        CoreDataHelper.fetchVideoForUniqueId(with: contentUuid ?? "", parentUuid: parentUuid ?? "") { [weak self] videodata in
            guard let self = self, self.setupIdentifier == identifier else { return }
            let offlineVideoContent = videodata
            
            if offlineVideoContent != nil{
                if(offlineVideoContent?.videoURL?.starts(with: "http") ?? true){
                    
                    CoreDataHelper.fetchDownloadModelsForUniqueId(with: contentUuid ?? "", parentUuid: parentUuid ?? "") { [weak self] downloaddata in
                        guard let self = self, self.setupIdentifier == identifier else { return }
                        if downloaddata != nil {
                            self.status = .intermediate
                        }
                        else {
                            VideoDetailsEntity.deleteData(with: contentUuid ?? "", parentUuid: parentUuid ?? "")
                            self.status = .downloaded
                        }
                    }
                    
                } else{
                    self.status = .downloaded
                }
            }else{
                // Bulk downloads persist the queue before creating media records.
                // Check that queue as well so recycled/offscreen cells show the same state.
                CoreDataHelper.fetchModelsForUniqueId(with: contentUuid ?? "", parentUuid: parentUuid ?? "") { [weak self] content in
                    guard let self = self, self.setupIdentifier == identifier else { return }
                    self.downloadImageColor = UIColor.textColor()
                    self.status = content == nil ? .download : .intermediate
                }
            }
        }
    }
}
