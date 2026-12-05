//
//  MaturityRatingListViewController.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 05/03/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

protocol MaturiytRatingDelegate:AnyObject{
    func selectedMaturity(maturiytData:MaturityListModel)
}

class MaturityRatingListViewController: UIViewController {

    @IBOutlet weak var tableHeight: NSLayoutConstraint!
    @IBOutlet weak var tableView: UITableView!
    
    var delegate : MaturiytRatingDelegate?
    let multipleProfileViewModel = MultipleProfileViewModel()
    var maturityList = [MaturityListModel]()
    var maturityUuid : String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        setCallBacks()        
    }
    
    func initialSetup(){
        let maturityIndex = self.maturityList.firstIndex(where: {$0.maturityRatingUuid == maturityUuid})
        if let index = maturityIndex{
            self.maturityList[index].isSelected = true
        }
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        self.tableView.backgroundColor = .tabBarColor()
      //  self.multipleProfileViewModel.getMaturityList()
        self.tableHeight.constant = (self.maturityList.count > 0 ?  (CGFloat(self.maturityList.count * 45) + 50.0)  : 0) + (UIApplication.shared.windows.first?.safeAreaInsets.bottom ?? 0.0)
        self.tableView.layoutIfNeeded()
        self.tableView.reloadData()
      //  self.tableView.separatorColor = .clear
        
        
    }

    func setCallBacks(){
        self.multipleProfileViewModel.reloadTableview = {success in
            self.tableHeight.constant = (self.multipleProfileViewModel.maturityList.count > 0 ?  (CGFloat(self.multipleProfileViewModel.maturityList.count * 45) + 50.0)  : 0) + (UIApplication.shared.windows.first?.safeAreaInsets.bottom ?? 0.0)
            self.tableView.layoutIfNeeded()
            self.tableView.reloadData()
        }
    }
    
    @objc func closeButtonTapped(sender:UIButton){
        self.dismiss(animated: false)
    }
}

extension MaturityRatingListViewController:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
      return self.maturityList.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
      return 45
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
      let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.MATURITY_RATING_TABLEVIEW_CELL, for: indexPath) as! MaturityRatingTableViewCell
      cell.selectionStyle = .none
      cell.maturityName.text = self.maturityList[indexPath.row].maturityRatingName
      cell.tickButton.isHidden = self.maturityList[indexPath.row].isSelected ? false : true
      if self.maturityList[indexPath.row].isSelected{
          cell.backgroundColor = UIColor.placeHolderColor()
          cell.maturityName.textColor = UIColor.textColor()
      }else{
          cell.backgroundColor = UIColor.tabBarColor()
          cell.maturityName.textColor = UIColor.descriptionTextColor()
      }
//        let checkButton = UIButton(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
//        checkButton.setImage(UIImage(named: "icon_tick")?.withRenderingMode(.alwaysTemplate), for: .normal)
//        checkButton.tintColor = .white
//        cell.tintColor = .textColor()
//        checkButton.backgroundColor = UIColor.buttonColor()
//        checkButton.layer.cornerRadius = 10
//      cell.accessoryView = checkButton
        
      return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print(indexPath.row)
        for index in 0..<self.maturityList.count{
            if index == indexPath.row{
                self.maturityList[index].isSelected = true
                self.delegate?.selectedMaturity(maturiytData: self.maturityList[indexPath.row])
            }else{
                self.maturityList[index].isSelected = false
            }
        }
        self.tableView.reloadData()
        self.dismiss(animated: false)
        
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        let headerButton = UIButton()
        let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
        headerView.addSubview(headerButton)
        headerView.addSubview(headerLabel)
        headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 0, leftConstant: 0, bottomConstant: 0, rightConstant: 20, widthConstant: 30, heightConstant: 0)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 0, leftConstant: 20, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
        headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MATURITY_SETTINGS)
        headerLabel.textColor = UIColor.textColor()
        if UIDevice.current.userInterfaceIdiom == .pad{
            headerLabel.font = UIFont.lblHeader().withSize(20)
        }else{
            headerLabel.font = UIFont.lblHeader().withSize(17)
        }
        headerButton.clipsToBounds = true
        headerButton.backgroundColor = UIColor.clear
        headerButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 16, bottom: 5, right: 4)
        //View All Button Icon Image
        let viewAllOriginalImg = UIImage(named: "IconClose")
        let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
        headerButton.setImage(viewAllTintedImage , for: .normal)
        headerButton.tintColor = UIColor.textColor()
        headerButton.imageEdgeInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
        headerButton.imageView?.contentMode = .scaleAspectFill
        headerButton.addTarget(self, action: #selector(closeButtonTapped(sender:)), for: .touchUpInside)
        headerView.backgroundColor = .tabBarColor()
        return headerView
        
    }
}
