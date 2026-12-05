//
//  ABVideoRangeSlider.swift
//  Sapphire
//
//  Created by Anshuman Das on 18/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

public protocol ABVideoRangeSliderDelegate {
    func didChangeValue(videoRangeSlider: ABVideoRangeSlider, startTime: Float64, endTime: Float64)
    func indicatorDidChangePosition(videoRangeSlider: ABVideoRangeSlider, position: Float64)
    func getTotalEndTime(_ endtime: CGFloat)
    func getEndTime(endtime: CGFloat)
    func getDraggedEndTime(endtime: CGFloat)
}

public class ABVideoRangeSlider: UIView {
    
    public var delegate: ABVideoRangeSliderDelegate? = nil
    
    var startIndicator      = ABStartIndicator()
    var endIndicator        = ABEndIndicator()
    var topLine             = ABBorder()
    var bottomLine          = ABBorder()
    var progressIndicator   = ABProgressIndicator()
    var draggableView       = UIView()
    
    public var startTimeView       = ABTimeView()
    public var endTimeView         = ABTimeView()
    
    let thumbnailsManager   = ABThumbnailsManager()
    var duration: Float64   = 0.0
    var videoURL            : URL!
    
    var progressPercentage: CGFloat = 0         // Represented in percentage
    var startPercentage: CGFloat    = 0         // Represented in percentage
    var endPercentage: CGFloat      = 100       // Represented in percentage
    
    let topBorderHeight: CGFloat      = 2
    let bottomBorderHeight: CGFloat   = 2
    
    let indicatorWidth: CGFloat = 12.0
    
    public var minSpace: Float = 1              // In Seconds
    public var maxSpace: Float = 60              // In Seconds
    
    var isUpdatingThumbnails = false
    var firstTimeLoaded = true
    
    public enum ABTimeViewPosition{
        case top
        case bottom
    }
    
    override public func awakeFromNib() {
        super.awakeFromNib()
        self.setup()
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.setup()
    }
    
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    private func setup(){
        self.isUserInteractionEnabled = true
        
        // Setup Start Indicator
        
        let startDrag = UIPanGestureRecognizer(target:self,
                                               action: #selector(startDragged(recognizer:)))
        
        startIndicator = ABStartIndicator(frame: CGRect(x: 0,
                                                        y: -(topBorderHeight+2.5),
                                                        width: indicatorWidth,
                                                        height: self.frame.size.height + bottomBorderHeight + topBorderHeight + 5))
        startIndicator.layer.anchorPoint = CGPoint(x: 0, y: 0.5)//CGPoint(x: 1, y: 0.5)
        startIndicator.addGestureRecognizer(startDrag)
        self.addSubview(startIndicator)
        
        // Setup End Indicator
        
        let endDrag = UIPanGestureRecognizer(target:self,
                                             action: #selector(endDragged(recognizer:)))
        
        endIndicator = ABEndIndicator(frame: CGRect(x: 0,
                                                    y: -(topBorderHeight+2.5),
                                                    width: indicatorWidth,
                                                    height: self.frame.size.height + bottomBorderHeight + topBorderHeight + 5))
        endIndicator.layer.anchorPoint = CGPoint(x: 1, y: 0.5)//CGPoint(x: 0, y: 0.5)
        endIndicator.addGestureRecognizer(endDrag)
        self.addSubview(endIndicator)


        // Setup Top and bottom line
        
        topLine = ABBorder(frame: CGRect(x: 0,
                                         y: -topBorderHeight,
                                         width: indicatorWidth,
                                         height: topBorderHeight))
        self.addSubview(topLine)
        
        bottomLine = ABBorder(frame: CGRect(x: 0,
                                            y: self.frame.size.height,
                                            width: indicatorWidth,
                                            height: bottomBorderHeight))
        self.addSubview(bottomLine)
        
        self.addObserver(self,
                         forKeyPath: "bounds",
                         options: NSKeyValueObservingOptions(rawValue: 0),
                         context: nil)
        
        // Setup Progress Indicator
        
//        let progressDrag = UIPanGestureRecognizer(target:self,
//                                                  action: #selector(progressDragged(recognizer:)))
//
//        progressIndicator = ABProgressIndicator(frame: CGRect(x: 0,
//                                                              y: -topBorderHeight,
//                                                              width: 10,
//                                                              height: self.frame.size.height + bottomBorderHeight + topBorderHeight))
//        progressIndicator.addGestureRecognizer(progressDrag)
//        self.addSubview(progressIndicator)
       // progressIndicator.isHidden = true
        // Setup Draggable View
        
        let viewDrag = UIPanGestureRecognizer(target:self,
                                              action: #selector(viewDragged(recognizer:)))
        draggableView.addGestureRecognizer(viewDrag)
        self.draggableView.backgroundColor = .clear
        self.addSubview(draggableView)
        self.sendSubviewToBack(draggableView)
        
        // blackish transparent outside the slider frame
        let newView = UIView()
        newView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        self.addSubview(newView)

        newView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint(item: newView,
                           attribute: NSLayoutConstraint.Attribute.leading,
                           relatedBy: NSLayoutConstraint.Relation.equal,
                           toItem: self,
                           attribute: NSLayoutConstraint.Attribute.leading,
                           multiplier: 1,
                           constant: 0).isActive = true
        
        NSLayoutConstraint(item: newView,
                           attribute: NSLayoutConstraint.Attribute.trailing,
                           relatedBy: NSLayoutConstraint.Relation.equal,
                           toItem: startIndicator,
                           attribute: NSLayoutConstraint.Attribute.leading,
                           multiplier: 1,
                           constant: 0).isActive = true
        
        NSLayoutConstraint(item: newView,
                           attribute: NSLayoutConstraint.Attribute.top,
                           relatedBy: NSLayoutConstraint.Relation.equal,
                           toItem: self,
                           attribute: NSLayoutConstraint.Attribute.top,
                           multiplier: 1,
                           constant: 0).isActive = true
        
        NSLayoutConstraint(item: newView,
                           attribute: NSLayoutConstraint.Attribute.bottom,
                           relatedBy: NSLayoutConstraint.Relation.equal,
                           toItem: self,
                           attribute: NSLayoutConstraint.Attribute.bottom,
                           multiplier: 1,
                           constant: 0).isActive = true
                
        let newView2 = UIView()
        newView2.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        self.addSubview(newView2)

        newView2.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint(item: newView2,
                           attribute: NSLayoutConstraint.Attribute.leading,
                           relatedBy: NSLayoutConstraint.Relation.equal,
                           toItem: endIndicator,
                           attribute: NSLayoutConstraint.Attribute.trailing,
                           multiplier: 1,
                           constant: 0).isActive = true
        
        NSLayoutConstraint(item: newView2,
                           attribute: NSLayoutConstraint.Attribute.trailing,
                           relatedBy: NSLayoutConstraint.Relation.equal,
                           toItem: self,
                           attribute: NSLayoutConstraint.Attribute.trailing,
                           multiplier: 1,
                           constant: 0).isActive = true
        
        NSLayoutConstraint(item: newView2,
                           attribute: NSLayoutConstraint.Attribute.top,
                           relatedBy: NSLayoutConstraint.Relation.equal,
                           toItem: self,
                           attribute: NSLayoutConstraint.Attribute.top,
                           multiplier: 1,
                           constant: 0).isActive = true
        
        NSLayoutConstraint(item: newView2,
                           attribute: NSLayoutConstraint.Attribute.bottom,
                           relatedBy: NSLayoutConstraint.Relation.equal,
                           toItem: self,
                           attribute: NSLayoutConstraint.Attribute.bottom,
                           multiplier: 1,
                           constant: 0).isActive = true
        // Setup time labels
        
        startTimeView = ABTimeView(size: CGSize(width: 60, height: 30), position: 1)
        startTimeView.layer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        // self.addSubview(startTimeView)
        
        endTimeView = ABTimeView(size: CGSize(width: 60, height: 30), position: 1)
        endTimeView.layer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        // self.addSubview(endTimeView)
    }

    public override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "bounds"{
           // self.updateThumbnails()
        }
    }
    
    // MARK: Public functions
    
    public func setProgressIndicatorImage(image: UIImage){
        self.progressIndicator.imageView.image = image
    }
    
    public func hideProgressIndicator(){
        self.progressIndicator.isHidden = true
    }
    
    public func showProgressIndicator(){
        self.progressIndicator.isHidden = false
    }
    
    public func updateProgressIndicator(seconds: Float64){
        self.progressPercentage = self.valueFromSeconds(seconds: Float(seconds))
        layoutSubviews()
    }
    
    public func setStartIndicatorImage(image: UIImage){
        self.startIndicator.imageView.image = image
    }
    
    public func setEndIndicatorImage(image: UIImage){
        self.endIndicator.imageView.image = image
    }
    
    public func setBorderImage(image: UIImage){
        self.topLine.imageView.image = image
        self.bottomLine.imageView.image = image
    }
    
    public func setTimeView(view: ABTimeView){
        self.startTimeView = view
        self.endTimeView = view
    }
    
    public func setTimeViewPosition(position: ABTimeViewPosition){
        switch position {
        case .top:
            
            break
        case .bottom:
            
            break
        }
    }
    
    public func setVideoURL(videoURL: URL){
        self.startPercentage = 0
        self.endPercentage = 100
        self.firstTimeLoaded = true
        self.duration = ABVideoHelper.videoDuration(videoURL: videoURL)
        self.videoURL = videoURL
        self.superview?.layoutSubviews()
       // inititalSetup()
        self.updateThumbnails()
    }
    
    public func updateThumbnails(){
        if !isUpdatingThumbnails{
            self.isUpdatingThumbnails = true
            let backgroundQueue = DispatchQueue(label: "com.app.queue",
                                                qos: .background,
                                                target: nil)
            backgroundQueue.async {
            
                    self.thumbnailsManager.updateThumbnails(view: self,
                                                            videoURL: self.videoURL,
                                                            duration: self.duration)
                    self.isUpdatingThumbnails = false

                    
                
                
            }
        }
    }
    
    public func setStartPosition(seconds: Float){
        self.startPercentage = self.valueFromSeconds(seconds: seconds)
        self.progressPercentage = self.valueFromSeconds(seconds: seconds)
        layoutSubviews()
    }
    
    public func setEndPosition(seconds: Float){
        self.endPercentage = self.valueFromSeconds(seconds: seconds)
        layoutSubviews()
    }
    
    // MARK: Private functions
    
    private func positionFromValue(value: CGFloat) -> CGFloat{
        let position = value * self.frame.size.width / 100
        return position
    }
    
    @objc func startDragged(recognizer: UIPanGestureRecognizer){
        firstTimeLoaded = false
        let translation = recognizer.translation(in: self)
        
        var progressPosition = positionFromValue(value: self.progressPercentage)
        var position = positionFromValue(value: self.startPercentage)
        position = position + translation.x
//        var endPosition = positionFromValue(value: self.endPercentage)
//        endPosition = position + translation.x
        
        if position < 0{
            position = 0
        }
        
        if position > self.frame.size.width{
            position = self.frame.size.width
        }
        
        if progressPosition < position{
            progressPosition = position
        }
        
        let positionLimit = positionFromValue(value: self.endPercentage - valueFromSeconds(seconds: minSpace))
        
        if Float(self.duration) < self.minSpace {
            position = 0
        }else{
            if position > positionLimit {
                position = positionLimit
            }
        }
        
//        let positionLimitMax = positionFromValue(value: self.endPercentage - valueFromSeconds(seconds: maxSpace))
//        var updateEndPos : CGFloat!
//        if Float(self.duration) > self.maxSpace && self.maxSpace > 0{
//            if position < positionLimitMax{
//                position = positionLimitMax
//                let endPos = positionFromValue(value: self.endPercentage)
//                updateEndPos = endPos + translation.x - positionLimitMax
//                endIndicator.center = CGPoint(x: updateEndPos, y: endIndicator.center.y)
//
//            }
//        }
        
        startTimeView.timeLabel.text = self.secondsToFormattedString(totalSeconds: secondsFromValue(value: self.startPercentage))
        let secondsDiff = secondsFromValue(value: self.endPercentage - self.startPercentage)
        if Float(secondsDiff) > maxSpace{
            let endPos = positionFromValue(value: self.startPercentage + valueFromSeconds(seconds: maxSpace))
            endIndicator.center = CGPoint(x: endPos, y: endIndicator.center.y)
            endTimeView.timeLabel.text = self.secondsToFormattedString(totalSeconds: secondsFromValue(value: self.startPercentage + valueFromSeconds(seconds: maxSpace)))
        }else{
            endTimeView.timeLabel.text = self.secondsToFormattedString(totalSeconds: secondsFromValue(value: self.endPercentage))
        }
        
        recognizer.setTranslation(CGPoint.zero, in: self)
        progressIndicator.center = CGPoint(x: progressPosition , y: progressIndicator.center.y)
        startIndicator.center = CGPoint(x: position , y: startIndicator.center.y)
        
        let percentage = startIndicator.center.x * 100 / self.frame.width
        let progressPercentage = progressIndicator.center.x * 100 / self.frame.width
        let endPercentage = endIndicator.center.x * 100 / self.frame.width
        
        let startSeconds = secondsFromValue(value: startPercentage)
        let endSeconds = secondsFromValue(value: endPercentage)
        
        self.delegate?.didChangeValue(videoRangeSlider: self, startTime: startSeconds, endTime: endSeconds)
    
        if self.progressPercentage != progressPercentage{
            let progressSeconds = secondsFromValue(value: progressPercentage)
            self.delegate?.indicatorDidChangePosition(videoRangeSlider: self, position: progressSeconds)
        }
        
        self.startPercentage = percentage
        self.progressPercentage = progressPercentage
        self.endPercentage = endPercentage
 
        layoutSubviews()
    }
    
    
    @objc func endDragged(recognizer: UIPanGestureRecognizer){
        firstTimeLoaded = false
        let translation = recognizer.translation(in: self)
        
        var progressPosition = positionFromValue(value: self.progressPercentage)
        var position = positionFromValue(value: self.endPercentage)
    // var position = positionFromValue(value: self.startPercentage + valueFromSeconds(seconds: maxSpace))
        position = position + translation.x
        
        if position < 0{
            position = 0
        }
        
        if position > self.frame.size.width{
            position = self.frame.size.width
        }
        
        if progressPosition > position{
            progressPosition = position
        }
        
        let positionLimit = positionFromValue(value: valueFromSeconds(seconds: minSpace) + self.startPercentage)
        
        if Float(self.duration) < self.minSpace {
            position = self.frame.size.width
        }else{
            if position < positionLimit {
                position = positionLimit
            }
        }
        
//        let positionLimitMax = positionFromValue(value: self.startPercentage + valueFromSeconds(seconds: maxSpace))
//        if Float(self.duration) > self.maxSpace && self.maxSpace > 0{
//            if position > positionLimitMax{
//                position = positionLimitMax
//            }
//        }
        
        let secondsDiff = secondsFromValue(value: self.endPercentage - self.startPercentage)
        if Float(secondsDiff) > maxSpace{
            let startPos = positionFromValue(value: self.endPercentage - valueFromSeconds(seconds: maxSpace))
            startIndicator.center = CGPoint(x: startPos, y: startIndicator.center.y)
        }
        
        recognizer.setTranslation(CGPoint.zero, in: self)
        progressIndicator.center = CGPoint(x: progressPosition , y: progressIndicator.center.y)
        endIndicator.center = CGPoint(x: position , y: endIndicator.center.y)

        let percentage = endIndicator.center.x * 100 / self.frame.width
        let progressPercentage = progressIndicator.center.x * 100 / self.frame.width
        let startPercentage = startIndicator.center.x * 100 / self.frame.width
        
        let startSeconds = secondsFromValue(value: startPercentage)
        let endSeconds = secondsFromValue(value: endPercentage)
        
        self.delegate?.getDraggedEndTime(endtime: endSeconds)
        
        self.delegate?.didChangeValue(videoRangeSlider: self, startTime: startSeconds, endTime: endSeconds)
        
        if self.progressPercentage != progressPercentage{
            let progressSeconds = secondsFromValue(value: progressPercentage)
            self.delegate? .indicatorDidChangePosition(videoRangeSlider: self, position: progressSeconds)
        }
        
        self.endPercentage = percentage
        self.progressPercentage = progressPercentage
        self.startPercentage = startPercentage

        layoutSubviews()
    }
    
    @objc func progressDragged(recognizer: UIPanGestureRecognizer){
        let translation = recognizer.translation(in: self)
        
        let positionLimitStart  = positionFromValue(value: self.startPercentage)
        let positionLimitEnd    = positionFromValue(value: self.endPercentage)
        
        var position = positionFromValue(value: self.progressPercentage)
        position = position + translation.x
        
        if position < positionLimitStart{
            position = positionLimitStart
        }
        
        if position > positionLimitEnd{
            position = positionLimitEnd
        }
        
        recognizer.setTranslation(CGPoint.zero, in: self)
        
        progressIndicator.center = CGPoint(x: position , y: progressIndicator.center.y)
        
        let percentage = progressIndicator.center.x * 100 / self.frame.width
        
        let progressSeconds = secondsFromValue(value: progressPercentage)
        
        self.delegate?.indicatorDidChangePosition(videoRangeSlider: self, position: progressSeconds)
        
        self.progressPercentage = percentage
        
        layoutSubviews()
    }
    
    @objc func viewDragged(recognizer: UIPanGestureRecognizer){
        firstTimeLoaded = false
        let translation = recognizer.translation(in: self)
        
        var progressPosition = positionFromValue(value: self.progressPercentage)
        var startPosition = positionFromValue(value: self.startPercentage)
        var endPosition = positionFromValue(value: self.endPercentage)
        
        startPosition = startPosition + translation.x
        endPosition = endPosition + translation.x
       // endPosition = positionFromValue(value: self.startPercentage + valueFromSeconds(seconds: maxSpace))
       // endIndicator.center = CGPoint(x: endPos, y: endIndicator.center.y)
        progressPosition = progressPosition + translation.x
        
        if startPosition < 0 {
            startPosition = 0
            endPosition = endPosition - translation.x
            progressPosition = progressPosition - translation.x
        }
        
        if endPosition > self.frame.size.width{
           // endPosition = self.frame.size.width
            endPosition = endPosition - translation.x
            startPosition = startPosition - translation.x
            progressPosition = progressPosition - translation.x
        }
        
        recognizer.setTranslation(CGPoint.zero, in: self)
        
        progressIndicator.center = CGPoint(x: progressPosition , y: progressIndicator.center.y)
        startIndicator.center = CGPoint(x: startPosition , y: startIndicator.center.y)
        endIndicator.center = CGPoint(x: endPosition , y: endIndicator.center.y)
        
        let startPercentage = startIndicator.center.x * 100 / self.frame.width
        let endPercentage = endIndicator.center.x * 100 / self.frame.width
        let progressPercentage = progressIndicator.center.x * 100 / self.frame.width
        print("View Dragged start \(startPercentage) \(endPercentage)")
        let startSeconds = secondsFromValue(value: startPercentage)
        let endSeconds = secondsFromValue(value: endPercentage)
        
        self.delegate?.didChangeValue(videoRangeSlider: self, startTime: startSeconds, endTime: endSeconds)

        if self.progressPercentage != progressPercentage{
            let progressSeconds = secondsFromValue(value: progressPercentage)
            self.delegate? .indicatorDidChangePosition(videoRangeSlider: self, position: progressSeconds)
        }

        self.startPercentage = startPercentage
        self.endPercentage = endPercentage
        self.progressPercentage = progressPercentage
        print("View Dragged start 1\(startPercentage) \(endPercentage)")
        layoutSubviews()
    }
    
    private func secondsFromValue(value: CGFloat) -> Float64{
        return duration * Float64((value / 100))
    }
    
    private func valueFromSeconds(seconds: Float) -> CGFloat{
        return CGFloat(seconds * 100) / CGFloat(duration)
    }
    
   
    // MARK:
    
    override public func layoutSubviews() {
        super.layoutSubviews()

//        startTimeView.timeLabel.text = self.secondsToFormattedString(totalSeconds: secondsFromValue(value: self.startPercentage))
//        endTimeView.timeLabel.text = self.secondsToFormattedString(totalSeconds: secondsFromValue(value: self.endPercentage))
        if videoURL != nil{
        let startPosition = positionFromValue(value: self.startPercentage)
        let endPosition = positionFromValue(value: self.endPercentage)
        let progressPosition = positionFromValue(value: self.progressPercentage)
        
        
        startIndicator.center = CGPoint(x: startPosition, y: startIndicator.center.y)
        if firstTimeLoaded{
            var endPos = positionFromValue(value: self.startPercentage + valueFromSeconds(seconds: maxSpace))
            if endPos > self.frame.size.width{
                endPos = self.frame.size.width
                endTimeView.timeLabel.text = self.secondsToFormattedString(totalSeconds: self.duration)
            }else{
                endTimeView.timeLabel.text = self.secondsToFormattedString(totalSeconds: secondsFromValue(value: self.startPercentage + valueFromSeconds(seconds: maxSpace)))
            }
            endIndicator.center = CGPoint(x: endPos, y: endIndicator.center.y)
            
            
            let percentage = endIndicator.center.x * 100 / self.frame.width
            self.endPercentage = percentage
            let startSeconds = secondsFromValue(value: startPercentage)
            let endSeconds = secondsFromValue(value: endPercentage)
            
            self.delegate?.getTotalEndTime(self.duration)
            self.delegate?.getEndTime(endtime: endSeconds)
            self.delegate?.getDraggedEndTime(endtime: endSeconds)
            
            self.delegate?.didChangeValue(videoRangeSlider: self, startTime: startSeconds, endTime: endSeconds)
        }else{
            endIndicator.center = CGPoint(x: endPosition, y: endIndicator.center.y)
            endTimeView.timeLabel.text = self.secondsToFormattedString(totalSeconds: secondsFromValue(value: self.endPercentage))
        }
       
       // endIndicator.center = CGPoint(x: endPosition, y: endIndicator.center.y)
        progressIndicator.center = CGPoint(x: progressPosition, y: progressIndicator.center.y)
        
        startTimeView.timeLabel.text = self.secondsToFormattedString(totalSeconds: secondsFromValue(value: self.startPercentage))
        
        
        draggableView.frame = CGRect(x: startIndicator.frame.origin.x + startIndicator.frame.size.width,
                                     y: 0,
                                     width: endIndicator.frame.origin.x - startIndicator.frame.origin.x - endIndicator.frame.size.width,
                                     height: self.frame.height)

        
        topLine.frame = CGRect(x: startIndicator.frame.origin.x + startIndicator.frame.width,
                               y: -topBorderHeight,
                               width: endIndicator.frame.origin.x - startIndicator.frame.origin.x - endIndicator.frame.size.width,
                               height: topBorderHeight)
        
        bottomLine.frame = CGRect(x: startIndicator.frame.origin.x + startIndicator.frame.width,
                                  y: self.frame.size.height,
                                  width: endIndicator.frame.origin.x - startIndicator.frame.origin.x - endIndicator.frame.size.width,
                                  height: bottomBorderHeight)
        
        // Update time view
        startTimeView.center = CGPoint(x: startIndicator.center.x, y: startTimeView.center.y)
        endTimeView.center = CGPoint(x: endIndicator.center.x, y: endTimeView.center.y)
        }
    }

    
    override public func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let extendedBounds = CGRect(x: -startIndicator.frame.size.width,
                                    y: -topLine.frame.size.height,
                                    width: self.frame.size.width + startIndicator.frame.size.width + endIndicator.frame.size.width,
                                    height: self.frame.size.height + topLine.frame.size.height + bottomLine.frame.size.height)
        return extendedBounds.contains(point)
    }
    

    private func secondsToFormattedString(totalSeconds: Float64) -> String{
        let hours:Int = Int(totalSeconds.truncatingRemainder(dividingBy: 86400) / 3600)
        let minutes:Int = Int(totalSeconds.truncatingRemainder(dividingBy: 3600) / 60)
        let seconds:Int = Int(totalSeconds.truncatingRemainder(dividingBy: 60))
        
        if hours > 0 {
            return String(format: "%i:%02i:%02i", hours, minutes, seconds)
        } else {
            return String(format: "%02i:%02i", minutes, seconds)
        }
    }
    
}

class ABStartIndicator: UIView {
    
    var imageView = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = true
        
        let bundle = Bundle(for: ABStartIndicator.self)
        let image = UIImage(named: "minis_left_frame", in: bundle, compatibleWith: nil)
        
        imageView.frame = self.bounds
        imageView.image = image
        imageView.contentMode = UIView.ContentMode.scaleToFill
        self.addSubview(imageView)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}

class ABEndIndicator: UIView {
    
    public var imageView = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = true
        
        let bundle = Bundle(for: ABStartIndicator.self)
        let image = UIImage(named: "minis_right_frame", in: bundle, compatibleWith: nil)
        
        imageView.frame = self.bounds
        imageView.image = image
        imageView.contentMode = UIView.ContentMode.scaleToFill
        self.addSubview(imageView)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}

class ABBorder: UIView {

    var imageView = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        let bundle = Bundle(for: ABStartIndicator.self)
        let image = UIImage(named: "minis_border_line", in: bundle, compatibleWith: nil)
        
        imageView.frame = self.bounds
        imageView.image = image
        imageView.contentMode = UIView.ContentMode.scaleToFill
        self.addSubview(imageView)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        imageView.frame = self.bounds
    }

}

class ABProgressIndicator: UIView {
    
    var imageView = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        let bundle = Bundle(for: ABStartIndicator.self)
        let image = UIImage(named: "minis_progress_bar", in: bundle, compatibleWith: nil)
        imageView.frame = self.bounds
        imageView.image = image
        imageView.contentMode = UIView.ContentMode.scaleToFill
        self.addSubview(imageView)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        imageView.frame = self.bounds
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let frame = CGRect(x: -self.frame.size.width / 2,
                           y: 0,
                           width: self.frame.size.width * 2,
                           height: self.frame.size.height)
        if frame.contains(point){
            return self
        }else{
            return nil
        }
    }
}
