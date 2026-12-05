//
//  LoadingButton.swift
//  MiniViewTest
//
//  Created by Manoranjan on 20/07/21.
//

import UIKit

class LoadingButton: UIButton {

    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    
    var indicator: CustomInfiniteIndicator!
    
    var buttonTintColor: UIColor = .white {
        didSet {
            self.setTitleColor(buttonTintColor, for: .normal)
            self.setTitleColor(.gray, for: .highlighted)
            self.tintColor = buttonTintColor
        }
    }
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        indicator = CustomInfiniteIndicator(frame: CGRect(x: 10, y: 10, width: 25, height: 25))
        indicator.center = CGPoint(x: 20, y: frame.height/2)
        indicator.isHidden = true
        self.addSubview(indicator)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public enum ButtonStyle {
        case fill
        case outline
    }
    
    open func setImage(_ image: UIImage?, with text: String) {
        for state : UIControl.State in [.normal, .highlighted, .disabled, .selected, .focused, .application, .reserved] {
            indicator.stopAnimationg()
            indicator.isHidden = true
            self.setImage(image, for: state)
            self.setTitle(text, for: state)
//            self.setTitleColor(.red, for: .normal)
            self.titleLabel?.adjustsFontSizeToFitWidth = true
            self.titleEdgeInsets = UIEdgeInsets(top: 0, left: -5, bottom: 0, right: 5)
        }
    }
    
    open func setLoader(with text: String) {
        for state : UIControl.State in [.normal, .highlighted, .disabled, .selected, .focused, .application, .reserved] {
            self.setImage(UIImage(), for: state)
            self.setTitle(text, for: state)
            indicator.isHidden = false
            indicator.startAnimating()
            self.titleEdgeInsets = UIEdgeInsets(top: 0, left: 5, bottom: 0, right: 0)
        }
    }
    
    open func setText(text: String) {
        for state : UIControl.State in [.normal, .highlighted, .disabled, .selected, .focused, .application, .reserved] {
            self.setImage(nil, for: state)
            self.setTitle(text, for: state)
            indicator.isHidden = true
            indicator.stopAnimationg()
        }
    }

}
