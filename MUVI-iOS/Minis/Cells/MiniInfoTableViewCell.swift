//
//  MiniInfoTableViewCell.swift
//  Sapphire
//
//  Created by Anshuman Das on 11/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import IQDropDownTextField
import Muvi6APISDK

protocol MiniInfoDelegate: AnyObject {}

class MiniInfoTableViewCell: UITableViewCell {

    @IBOutlet var titleLbl: UILabel!
    @IBOutlet var titleTxt: UITextField!
    @IBOutlet var descriptionLbl: UILabel!
    @IBOutlet var descriptionView: UIView!
    @IBOutlet var descriptionTxt: UITextView!
    @IBOutlet var categoryLbl: UILabel!
    @IBOutlet var categoryView: UIView!
    @IBOutlet var uploadBtn: UIButton!
    @IBOutlet var categoryTxt: IQDropDownTextField!
    @IBOutlet var categoryTxtField: UITextField!
    @IBOutlet var arrow: UIButton!
    
    weak var miniInfoDelegate: MiniInfoDelegate?
    
    var selectedCategoryId = 0
    var categoryItems = [String]()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setUpUI()
        
        self.titleTxt.delegate = self
        self.titleTxt.enablesReturnKeyAutomatically = true
        self.titleTxt.isEnabled = true
        self.descriptionTxt.delegate = self
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIWindow.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIWindow.keyboardWillHideNotification, object: nil)
                
    }
    
    func setUpUI() {
        self.contentView.backgroundColor = UIColor.appbackgroundColor()
        self.titleLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.TITLE),font: UIFont.lblNormal().withSize(15),textColor: UIColor.textColor(),textAlignment: .left)
        self.descriptionLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.DESCRIPTION),font: UIFont.lblNormal().withSize(15),textColor: UIColor.textColor(),textAlignment: .left)
        self.categoryLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.CATEGORY),font: UIFont.lblNormal().withSize(15),textColor: UIColor.textColor(),textAlignment: .left)
        self.descriptionView.layer.cornerRadius = 6.0
        self.descriptionView.backgroundColor = UIColor.placeHolderColor()
        self.categoryView.backgroundColor = UIColor.placeHolderColor()
        self.categoryView.layer.cornerRadius = 6.0
        
        //MARK: Title
        self.titleTxt.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(15),backgroundColor: UIColor.placeHolderColor(), attributedPlaceholder: NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_A_TITLE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        self.titleTxt.addDoneButtonOnKeyboard()
        
        //MARK: Description
        self.descriptionTxt.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_A_DESCRIPTION)
        self.descriptionTxt.textColor = UIColor.textColor().withAlphaComponent(0.5)
        self.descriptionTxt.font = UIFont.normalText().withSize(15)
        self.descriptionTxt.selectedTextRange = self.descriptionTxt.textRange(from: self.descriptionTxt.beginningOfDocument, to: self.descriptionTxt.beginningOfDocument)
        self.descriptionTxt.addDoneButtonOnKeyboard()
       
        //MARK: Category
        self.categoryTxt.font = UIFont.normalText().withSize(15)
        self.categoryTxt.textColor = UIColor.textColor().withAlphaComponent(0.5)
        self.categoryTxt.isUserInteractionEnabled = true
        self.categoryTxt.showDismissToolbar = false
        self.categoryTxt.isOptionalDropDown = true
        self.categoryTxt.optionalItemText = LanguageTranslation.shared.getLangString(key: LanguageKey.CHOOSE)
        self.categoryTxt.dataSource = self
        self.categoryTxt.delegate = self
        self.categoryTxt.textColor = UIColor.clear
        
        self.categoryTxtField.isUserInteractionEnabled = false
        self.categoryTxtField.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(15),backgroundColor: UIColor.placeHolderColor(), attributedPlaceholder: NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.CHOOSE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        
        //MARK: Upload
        self.uploadBtn.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.UPLOAD), font:UIFont.lblBold().withSize(15),textColor:UIColor.textColor(),backgroundColor:UIColor.buttonColor(),cornerRadius: self.uploadBtn.frame.height/2)
        self.uploadBtn.tintColor = UIColor.textColor()
        
        let toolBar = UIToolbar()
        toolBar.barStyle = UIBarStyle.default
        toolBar.isTranslucent = true
        toolBar.tintColor = UIColor.textColor()
        toolBar.sizeToFit()
        let doneButton = UIBarButtonItem(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DONE), style: UIBarButtonItem.Style.done, target: self, action: #selector(self.done))
        doneButton.tintColor = .black
        toolBar.setItems([doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        self.categoryTxt.inputAccessoryView = toolBar
        
        self.arrow.tintColor = UIColor.textColor().withAlphaComponent(0.5)
    }
    
    @objc func done() {
        if self.categoryTxtField.text == LanguageTranslation.shared.getLangString(key: LanguageKey.CHOOSE) {
            self.categoryTxtField.textColor = UIColor.textColor().withAlphaComponent(0.5)
        }
        else {
            self.categoryTxtField.textColor = UIColor.textColor()
        }
        self.contentView.endEditing(true)
            
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
}

//MARK: - TextView delegates
extension MiniInfoTableViewCell: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText:String = textView.text
        let updatedText = (currentText as NSString).replacingCharacters(in: range, with: text)

        if updatedText.isEmpty {
            let con = LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_A_DESCRIPTION)
            textView.text = con
            textView.textColor = UIColor.textColor().withAlphaComponent(0.5)
            textView.selectedTextRange = textView.textRange(from: textView.beginningOfDocument, to: textView.beginningOfDocument)
            
            return true
        }
        else if textView.textColor == UIColor.textColor().withAlphaComponent(0.5) && !text.isEmpty {
            textView.textColor = UIColor.textColor()
            textView.text = ""

            return true
        }
        else {
            return true
        }
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView == self.descriptionTxt {
            self.descriptionTxt.becomeFirstResponder()
        }
    }

    func textViewDidEndEditing (_ textView: UITextView) {
        if textView == self.descriptionTxt {
        }
    }
    
    func textViewDidChange(_ textView: UITextView) {
       
    }

    func textViewDidChangeSelection(_ textView: UITextView) {
        if textView.textColor == UIColor.textColor().withAlphaComponent(0.5) {
            textView.selectedTextRange = textView.textRange(from: textView.beginningOfDocument, to: textView.beginningOfDocument)
        }
    }
}

//MARK: - TextField delegates
extension MiniInfoTableViewCell: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.titleTxt.resignFirstResponder()
        self.contentView.endEditing(true)
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
}

//MARK: - IQDropDownTextField Delegate/DataSource
extension MiniInfoTableViewCell: IQDropDownTextFieldDelegate, IQDropDownTextFieldDataSource {
    func textField(_ textField: IQDropDownTextField, didSelectItem item: String?, row: Int) {
        self.categoryTxtField.text = item
        self.selectedCategoryId = row
        self.categoryTxtField.textColor = UIColor.textColor().withAlphaComponent(0.5)
    }
    
    func textField(_ textField: IQDropDownTextField, canSelectItem item: String, row: Int) -> Bool {
        return true
    }
    
    @objc override func keyboardWillShow(notification: NSNotification) {
        
    }

    @objc override func keyboardWillHide(notification: NSNotification) {
        if let window = (UIApplication.shared.delegate?.window)! as UIWindow? {
            window.backgroundColor = UIColor.appbackgroundColor()
        }
    }
    
}
