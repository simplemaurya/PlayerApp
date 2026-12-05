//
//  CountryCodePickerViewController.swift
//  MUVI-iOS
//
//  Created by Shivam'Muvi Mac on 28/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class CountryCodePickerViewController: UIViewController {
    @IBOutlet weak var backBTN : UIButton!
    @IBOutlet weak var tableView : UITableView!
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var titleLable : UILabel!
    @IBOutlet weak var headerView : UIView!

    var searchTimer: Timer!
    var selectedCountry = ""
    var selectedCountryCode = ""
    var searchData = [Any] ()
    var countryCodes = [Any] ()
    var codeCallback :((String,String)->())?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupView()
        self.searchBarDesign()
        self.setupTableView()
    }
    
    func setupView(){
        self.backBTN.setImage( UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.backBTN.tintColor = UIColor.textColor()
        self.headerView.backgroundColor = UIColor.navBarColor()
        self.countryCodes = Utility.shared.fetchCountries() ?? [Any]()
        self.searchData = self.countryCodes
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.tableView.backgroundColor = UIColor.appbackgroundColor()
    }
    
    func setupTableView(){
        self.tableView.delegate = self
        self.tableView.dataSource = self
    }

    //MARK: - Setup  Search Bar Design
    func searchBarDesign(){
        self.searchBar.searchBarStyle = .minimal
        
        //Search Text Field
        var searchTextField: UITextField?
        if #available(iOS 13.0, *) {
                searchTextField = searchBar.searchTextField
        } else {
            if let searchField = searchBar.value(forKey: "searchField") as? UITextField {
                searchTextField = searchField
            }
        }
        searchTextField?.delegate = self
        searchTextField?.backgroundColor = UIColor.placeHolderColor()
        searchTextField?.textColor = UIColor.textColor()
        searchTextField?.tintColor = UIColor.textColor()
        searchTextField?.frame = CGRect(x: 0, y: 0, width: self.view.frame.width - 40, height: 100)
        //Set The Placeholder for the Search Bar
        
        searchTextField?.attributedPlaceholder = NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.SEARCH_COUNTRY_PLACEHOLDER), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)])
        
        //Set The Icon For the UISearchBar
        let leftImageView = UIImageView()
        leftImageView.image = UIImage(named: "Icon_search")?.withRenderingMode(.alwaysTemplate)
        leftImageView.translatesAutoresizingMaskIntoConstraints = false
        leftImageView.widthAnchor.constraint(equalToConstant: 20.0).isActive = true
        leftImageView.heightAnchor.constraint(equalToConstant: 20.0).isActive = true
        leftImageView.tintColor = UIColor.textColor()
        searchTextField?.leftView = leftImageView
        
        
        if let clearButton = searchTextField?.value(forKey: "_clearButton")as? UIButton {
            let clearIcon = UIImage(named: "Icon_clear")
            clearButton.setImage( clearIcon, for: .normal)
            clearButton.addTarget(self, action: #selector(self.hideKeyboard), for: .primaryActionTriggered)
        }
    }
    
    @objc func hideKeyboard(){
         self.view.endEditing(true)
     }
    
   @objc func tapOnBackBTN(){
        self.codeCallback?(selectedCountry,selectedCountryCode)
        self.dismiss(animated: true)
        self.navigationController?.popViewController(animated: true)
    }
}

extension CountryCodePickerViewController : UISearchBarDelegate{
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText == ""{
            self.searchData = self.countryCodes
        }
        else{
            self.searchData.removeAll()
            for country in self.countryCodes {
                let _country = country as? [String:Any]
                let name = _country!["name"] as? String
                if name!.uppercased().contains(searchText.uppercased()){
                    self.searchData.append(country)
                }
            }
        }
        self.tableView.reloadData()
    }
}

//MARK: - Extension For Search Text Field
extension CountryCodePickerViewController: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.backgroundColor = UIColor.placeHolderColor()
        //self.noResultsLabelConstraint.constant = -120
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        textField.backgroundColor = UIColor.placeHolderColor()
      //  self.noResultsLabelConstraint.constant = 0
    }
}

extension CountryCodePickerViewController :UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return searchData.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.COUNTRY_CODE_CELL, for: indexPath) as! CountryCodeCell
        if let country = self.searchData[indexPath.row] as? [String:Any]{
            cell.countryCodeLBL.text = country["dial_code"] as? String ?? ""
            cell.countryName.text = country["name"] as? String ?? ""
            if self.selectedCountry == country["name"] as? String ?? ""{
                cell.checkImg.isHidden = false
            }
            else{
                cell.checkImg.isHidden = true
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let country = self.searchData[indexPath.row] as? [String:Any]{
            self.selectedCountry = country["name"] as? String ?? ""
            self.selectedCountryCode = country["dial_code"] as? String ?? ""
        }
        self.tapOnBackBTN()
        self.tableView.reloadData()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
}
