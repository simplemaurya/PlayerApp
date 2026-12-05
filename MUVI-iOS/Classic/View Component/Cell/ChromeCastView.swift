//
//  ChromeCastView.swift
//  Sapphire
//
//  Created by Muvi on 17/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import UIKit

class ChromeCastView: UIView {
    @IBOutlet var Contentview: UIView!
    @IBOutlet weak var castTitle: UILabel!
    @IBOutlet weak var castSeason: UILabel!
    @IBOutlet weak var castSubTitlebtn: UIButton!
    @IBOutlet weak var castPlaybtn: UIButton!
    @IBOutlet weak var castPoster: UIImageView!
    @IBOutlet weak var castProgressbar: UIProgressView!
    @IBOutlet weak var castPriviousBtn: UIButton!
    @IBOutlet weak var castNextBtn: UIButton!
    @IBOutlet weak var castExpandedbtn: UIButton!
    @IBOutlet weak var castStrockview: UIView!
    
    /*
     // Only override draw() if you perform custom drawing.
     // An empty implementation adversely affects performance during animation.
     override func draw(_ rect: CGRect) {
     // Drawing code
     }
     */
    var semiCircleLayer   = CAShapeLayer()
    override init(frame: CGRect) {
        super.init(frame: frame)
        commomInit()
    }
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commomInit()
    }
    private func commomInit(){
        Bundle.main.loadNibNamed("ChromeCastView", owner: self, options: nil)
        addSubview(Contentview)
        Contentview.frame = self.bounds
        Contentview.autoresizingMask = [.flexibleHeight ,.flexibleWidth]
        self.castStrockview.backgroundColor = UIColor.episodeCardColor()
        
    }
    
}
