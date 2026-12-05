//
//  CircularProgressView.swift
//  Sapphire
//
//  Created by Anshuman Das on 17/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit

class CircularProgressView: UIView {
    var progressLyr = CAShapeLayer()
    var trackLyr = CAShapeLayer()

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        makeCircularPath()
    }

    var progressClr = UIColor.white {
        didSet {
            progressLyr.strokeColor = progressClr.cgColor
        }
    }

    var trackClr = UIColor.white {
        didSet {
            trackLyr.strokeColor = trackClr.cgColor
        }
    }

    func makeCircularPath() {
        self.backgroundColor = UIColor.clear
        self.layer.cornerRadius = self.frame.size.width/2
        let circlePath = UIBezierPath(arcCenter: CGPoint(x: frame.size.width/2, y: frame.size.height/2), radius: (frame.size.width - 1.5)/2, startAngle: CGFloat(-0.5 * .pi), endAngle: CGFloat(1.5 * .pi), clockwise: true)
        trackLyr.path = circlePath.cgPath
        trackLyr.fillColor = UIColor.clear.cgColor
        trackLyr.strokeColor = trackClr.cgColor
        trackLyr.lineWidth = 2.0
        trackLyr.strokeEnd = 1.0
        layer.addSublayer(trackLyr)
        progressLyr.path = circlePath.cgPath
        progressLyr.fillColor = UIColor.clear.cgColor
        progressLyr.strokeColor = progressClr.cgColor
        progressLyr.lineWidth = 2.0
        progressLyr.strokeEnd = 0.0
        layer.addSublayer(progressLyr)
    }

    func setProgressWithAnimation(duration: TimeInterval, value: Float) {
        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.duration = duration
        animation.fromValue = 0
        animation.toValue = value
        animation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.linear)
        progressLyr.strokeEnd = CGFloat(value)
        progressLyr.add(animation, forKey: "animateprogress")
    }
    
    func progressAnimation(duration: TimeInterval, fromValue: Float, toValue: Float) {
        // created circularProgressAnimation with keyPath
        let circularProgressAnimation = CABasicAnimation(keyPath: "strokeEnd")
        // set the end time
        circularProgressAnimation.duration = duration
        circularProgressAnimation.fromValue = fromValue
        circularProgressAnimation.toValue = toValue//1.0
        circularProgressAnimation.fillMode = .forwards
        circularProgressAnimation.isRemovedOnCompletion = false
        progressLyr.add(circularProgressAnimation, forKey: "progressAnim")
    }
}


//class CircularProgressView: UIView {
//
//    override init(frame: CGRect) {
//        super.init(frame: frame)
//    }
//
//    required init?(coder: NSCoder) {
//        super.init(coder: coder)
//        createCircularPath()
//    }
//
//    private var circleLayer = CAShapeLayer()
//    private var progressLayer = CAShapeLayer()
//    private var startPoint = CGFloat(-Double.pi / 2)
//    private var endPoint = CGFloat(3 * Double.pi / 2)
//
//    func createCircularPath() {
//            // created circularPath for circleLayer and progressLayer
//            let circularPath = UIBezierPath(arcCenter: CGPoint(x: frame.size.width / 2.0, y: frame.size.height / 2.0), radius: 80, startAngle: startPoint, endAngle: endPoint, clockwise: true)
//            // circleLayer path defined to circularPath
//            circleLayer.path = circularPath.cgPath
//            // ui edits
//            circleLayer.fillColor = UIColor.clear.cgColor
//            circleLayer.lineCap = .round
//            circleLayer.lineWidth = 20.0
//            circleLayer.strokeEnd = 1.0
//            circleLayer.strokeColor = UIColor.white.cgColor
//            // added circleLayer to layer
//            layer.addSublayer(circleLayer)
//            // progressLayer path defined to circularPath
//            progressLayer.path = circularPath.cgPath
//            // ui edits
//            progressLayer.fillColor = UIColor.clear.cgColor
//            progressLayer.lineCap = .round
//            progressLayer.lineWidth = 10.0
//            progressLayer.strokeEnd = 0
//            progressLayer.strokeColor = UIColor.green.cgColor
//            // added progressLayer to layer
//            layer.addSublayer(progressLayer)
//        }
//
//    func progressAnimation(duration: TimeInterval, fromValue: Float, toValue: Float) {
//            // created circularProgressAnimation with keyPath
//            let circularProgressAnimation = CABasicAnimation(keyPath: "strokeEnd")
//            // set the end time
//            circularProgressAnimation.duration = duration
//            circularProgressAnimation.fromValue = fromValue
//            circularProgressAnimation.toValue = toValue//1.0
//            circularProgressAnimation.fillMode = .forwards
//            circularProgressAnimation.isRemovedOnCompletion = false
//            progressLayer.add(circularProgressAnimation, forKey: "progressAnim")
//        }
//}
