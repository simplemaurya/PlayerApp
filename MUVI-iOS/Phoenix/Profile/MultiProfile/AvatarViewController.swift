//
//  AvatarViewController.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 06/03/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

protocol AvatarViewDelegate{
    func avatarSelected(avatarData:AvatarListModel)
}

class AvatarViewController: UIViewController {
    
    let multipleProfileViewModel = MultipleProfileViewModel()
    
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var collectionView: UICollectionView!
    
    @IBOutlet weak var selectProfileLabel: UILabel!
    
    var delegate : AvatarViewDelegate?
    var selectedAvatar : AvatarListModel?
    var avatarUuid = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        setCallBacks()
        setupLabel()
        setupButton()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        ProgressIndicator.shared.show()
    }
    
    func initialSetup(){
        self.view.backgroundColor = .appbackgroundColor()
        self.collectionView.backgroundColor = .appbackgroundColor()
        self.collectionView.showsVerticalScrollIndicator = false
        self.multipleProfileViewModel.getProfileImage()
    }

    func setCallBacks(){
        self.multipleProfileViewModel.reloadCollectionview = {success in
            let maturityIndex = self.multipleProfileViewModel.avatarList.firstIndex(where: {$0.avatarUuid == self.avatarUuid})
            if let index = maturityIndex{
                self.selectedAvatar = self.multipleProfileViewModel.avatarList[index]
                self.multipleProfileViewModel.avatarList[index].isSelected = true
            }
            self.collectionView.reloadData()
        }
        
        self.multipleProfileViewModel.showProgressIndicator = { success in
            ProgressIndicator.shared.hide()
//            if success {
//                ProgressIndicator.shared.show()
//            } else {
//                ProgressIndicator.shared.hide()
//            }
        }
    }
    
    func setupLabel(){
        self.selectProfileLabel.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.SELECT_PROFILE_PICTURE),font: UIFont.lblBold().withSize(17),textColor: UIColor.textColor(),textAlignment: .center)
    }
    
    func setupButton(){
        
        saveButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.SAVE), font:UIFont.lblBold().withSize(15),backgroundColor: .clear, isEnabled: true)
        cancelButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), font:UIFont.lblBold().withSize(15),backgroundColor: .clear, isEnabled: true)
    }
    
    @IBAction func cancelButtonTapped(_ sender: UIButton) {
        self.dismiss(animated: false)
    }
    
    @IBAction func saveButtonTapped(_ sender: UIButton) {
        if let avatar = selectedAvatar{
            self.dismiss(animated: false){
                self.delegate?.avatarSelected(avatarData: avatar)
            }            
        }else{
            self.view.makeToast(message: "Please select your avatar",
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
        }
        
    }
}

extension AvatarViewController:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.multipleProfileViewModel.avatarList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.AVATAR_PROFILE_CELL, for: indexPath) as! AvatarProfileCell
        cell.backgroundColor = .clear
        if self.multipleProfileViewModel.avatarList.count > 0{
            cell.avatarList = self.multipleProfileViewModel.avatarList[indexPath.row]
        }
        
        cell.grayScaleView.layer.cornerRadius = cell.bounds.height/2
        cell.grayScaleView.layer.masksToBounds = true
        cell.grayScaleView.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        
        cell.avatarImage.layer.masksToBounds = true
        cell.avatarImage.layoutIfNeeded()
        cell.avatarImage.layer.cornerRadius = cell.avatarImage.bounds.height/2
        cell.avatarImage.layer.borderWidth = 2
        
        
        if self.multipleProfileViewModel.avatarList[indexPath.row].isSelected ?? false{
            cell.checkMark.isHidden = false
            cell.grayScaleView.isHidden = false
            cell.avatarImage.layer.borderColor = UIColor.textColor().cgColor
        }else{
            cell.checkMark.isHidden = true
            cell.grayScaleView.isHidden = true
            cell.avatarImage.layer.borderColor = UIColor.appbackgroundColor().cgColor
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        for index in 0..<self.multipleProfileViewModel.avatarList.count{
            if index == indexPath.row{
                self.selectedAvatar = self.multipleProfileViewModel.avatarList[index]
                self.multipleProfileViewModel.avatarList[index].isSelected = true
            }
            else{
                self.multipleProfileViewModel.avatarList[index].isSelected = false
            }
        }
        self.collectionView.reloadData()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize
    {
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 4 : 3
        let cellWidth : CGFloat = (UIScreen.main.bounds.width - CGFloat((60 + (numberOfItemInRow - 1)*25))) / numberOfItemInRow
        return CGSize(width: cellWidth , height: cellWidth)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 25
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 25
    }
}
