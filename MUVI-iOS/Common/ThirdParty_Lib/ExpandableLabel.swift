//
//  ExpandableLabel.swift
//  IODModels
//
//  Created by Keshav Tiwari on 29/12/17.
//  Copyright © 2017 Keshav Tiwari. All rights reserved.
//

import UIKit

class ExpandableLabel :UILabel {
    
    override var text: String? {
        didSet {
            if let text = text {
                let buttonAray =  self.superview?.subviews.filter({ (subViewObj) -> Bool in
                    return subViewObj.tag ==  9090
                })
                if text.isEmpty{
                    buttonAray?.forEach({ (button) in
                        button.removeFromSuperview()
                    })
                }else{
                    if buttonAray?.isEmpty ?? false {
                        self.addReadMoreButton()
                    }else{
                        if let subviews = self.superview?.subviews{
                            let theNumberOfLines = numberOfLinesInLabel(yourString: self.text ?? "", labelWidth: self.frame.width, labelHeight: self.frame.height, font: self.font)
                            if theNumberOfLines <= 3{
                                for subview in subviews {
                                    if subview.tag == 9090 {
                                        subview.removeFromSuperview()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    var isExpaded = false
    var numoflines = Bool()
    
//    override func draw(_ rect: CGRect) {
//        super.draw(rect)
//
//        let buttonAray =  self.superview?.subviews.filter({ (subViewObj) -> Bool in
//            return subViewObj.tag ==  9090
//        })
//
//        if buttonAray?.isEmpty == true {
//            self.addReadMoreButton()
//        }
//    }
  
    override func layoutSubviews() {
        super.layoutSubviews()

        guard !isHidden else { return }

        let buttons = superview?.subviews.filter {
            $0.tag == 9090
        } ?? []

        if buttons.isEmpty {
            addReadMoreButton()
        }
    }
    
    func hideReadMoreButton() {
        superview?.subviews
            .filter { $0.tag == 9090 }
            .forEach { $0.removeFromSuperview() }
    }
  
    //Add readmore button in the label.
    func addReadMoreButton() {
        print("addReadMoreButton")
        let theNumberOfLines = numberOfLinesInLabel(yourString: self.text ?? "", labelWidth: self.frame.width, labelHeight: self.frame.height, font: self.font)
        let height = self.frame.height
        self.numberOfLines =  self.isExpaded ? 0 : 3
        
        if theNumberOfLines > 3{
            self.numberOfLines = 3
            numoflines = true
            let button = UIButton(frame: CGRect(x: 0, y: height+15, width: 70, height: 15))
            button.tag = 9090
            button.frame = self.frame
            button.frame.origin.y =  self.frame.origin.y  +  self.frame.size.height + 25
            let viewMoreText = LanguageTranslation.shared.getLangString(key: LanguageKey.VIEW_MORE)
            print("viewMoreText: ", viewMoreText)
            button.setTitle(viewMoreText, for: .normal)
            button.titleLabel?.font = UIFont.lblNormal().withSize(13)
            button.backgroundColor = .clear
            button.setTitleColor(UIColor.buttonColor(), for: .normal)
            //Add Icon On View More for Raiden
            if MuviTemplate.shared.activeTemplate == .Raiden {
              button.setImage(UIImage(named: "viewMoreText")?.withRenderingMode(.alwaysTemplate), for: .normal)
              button.setImage(UIImage(named: "viewLessText")?.withRenderingMode(.alwaysTemplate), for: .selected)
              button.tintColor = UIColor.buttonColor()
              //Set the semantic content attribute to .forceRightToLeft
              if #available(iOS 9.0, *) {
                button.semanticContentAttribute = .forceRightToLeft
              }
              //Add spacing between the title and image
              button.imageEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
            }

            button.addTarget(self, action: #selector(ExpandableLabel.buttonTapped(sender:)), for: .touchUpInside)
            self.superview?.addSubview(button)
            self.superview?.bringSubviewToFront(button)
            let viewLessText =  LanguageTranslation.shared.getLangString(key: LanguageKey.VIEW_LESS)
            print("viewMoreText: ", viewLessText)
            button.setTitle(viewLessText, for: .selected)
            button.isSelected = self.isExpaded
            button.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                button.leadingAnchor.constraint(equalTo: self.leadingAnchor),
                button.bottomAnchor.constraint(equalTo:  self.bottomAnchor, constant: +25)
                ])
        }else{
            self.numberOfLines = 3
            numoflines = false
        }
    }
    
    //Calculating the number of lines. -> Int
    func numberOfLinesInLabel(yourString: String, labelWidth: CGFloat, labelHeight: CGFloat, font: UIFont) -> Int {
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = labelHeight
        paragraphStyle.maximumLineHeight = labelHeight
        paragraphStyle.lineBreakMode = .byWordWrapping
        
        let attributes: [NSAttributedString.Key: AnyObject] = [NSAttributedString.Key(rawValue: NSAttributedString.Key.font.rawValue): font, NSAttributedString.Key(rawValue: NSAttributedString.Key.paragraphStyle.rawValue): paragraphStyle]
        
        let constrain = CGSize(width: labelWidth, height: CGFloat(Float.infinity))
        
        let size = yourString.size(withAttributes: attributes)
        
        let stringWidth = size.width
        
        let trimmedString = yourString.trimmingCharacters(in: .whitespacesAndNewlines)
        
        print("your string here$\(yourString)$")
       
        if trimmedString.contains("\n"){
            
            let firstString = trimmedString.components(separatedBy: .newlines)
            
            var maximumWidth = CGFloat(1.0)
            
            firstString.forEach { currentString in
                
                let dummyLabel = UILabel()
                
                dummyLabel.attributedText = NSMutableAttributedString(string: currentString, attributes: attributes)
                
                dummyLabel.sizeToFit()
                if currentString != ""{
                 //   maximumHeight = (dummyLabel.frame.height > maximumHeight) ? dummyLabel.frame.height : maximumHeight
                  maximumWidth = dummyLabel.frame.width + maximumWidth
                }
            }
            
            let numberOfLines = ceil(Double(maximumWidth/constrain.width))
            
            
            return Int(numberOfLines)
            
        }
        
          let numberOfLines = ceil(Double(stringWidth/constrain.width))
        
        guard !(numberOfLines.isNaN || numberOfLines.isInfinite) else {
            return 0
        }
        return Int(numberOfLines)
    }
    
    //ReadMore Button Action
    @objc func buttonTapped(sender : UIButton) {
        
        self.isExpaded = !isExpaded
        sender.isSelected =   self.isExpaded
        
        self.numberOfLines =  sender.isSelected ? 0 : 3
        
        self.layoutIfNeeded()
        
        var viewObj :UIView?  = self
        var cellObj :UITableViewCell?
        while viewObj?.superview != nil  {
            
            if let cell = viewObj as? UITableViewCell  {
                
                cellObj = cell
            }
            
            if let tableView = (viewObj as? UITableView)  {
                
                if let indexPath = tableView.indexPath(for: cellObj ?? UITableViewCell()){
                    
                    tableView.beginUpdates()
                    tableView.endUpdates()
                    //print(indexPath)
                    // tableView.reloadData()
                    
                }
                return
            }
            
//            if let label = viewObj as? UILabel{
//                if let cell = (((label.superview)?.superview as? UIStackView)?.superview)?.superview as? UITableViewCell{
//                    let tableview = cell.superview as? UITableView
//                    if let indexPath = tableview!.indexPath(for: cell){
//                        tableview!.reloadRows(at:[indexPath], with: .none)
//                        tableview!.beginUpdates()
//                        tableview!.endUpdates()
//                       // tableview!.reloadData()
//                    }
//                }
//            }
            
            viewObj = viewObj?.superview
        }
        
        
    }
    
}

