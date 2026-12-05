//
//  PPVManager.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 19/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

//MARK: - PPV TableView
extension PhoenixChoosePlanViewController {
    
    func configPayPerViewCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixPayPerViewTableViewCell{
        let cell :  PhoenixPayPerViewTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_PAYPERVIEW_TABLEVIEW_CELL, for: indexPath) as! PhoenixPayPerViewTableViewCell
        
        cell.backgroundColor = UIColor.clear
        cell.clipsToBounds = true
        cell.payPerViewDelegate = self
        
        cell.planName = self.planName
        cell.isCheckLevel0 = self.checkLevel0
        cell.isCheckLevel1 = self.checkLevel1
        cell.isChecklevel2 = self.checkLevel2
        
        cell.level0StackView.isHidden = true
        cell.level1StackView.isHidden = true
        cell.level2StackView.isHidden = true
        
        cell.ppvDropTopBottomConstraint.constant = -20
        cell.contentnameStackView.isHidden = true
        
        /// Hide PPV category title if only one ppv category is available
        cell.planNameView.isHidden = false
        
        if hidePPVCategoryTitle {
            cell.planNameViewHeight.constant = 0
            cell.planNameView.isHidden = true
            cell.ppvDropDownBottomConstraint.constant = 0
        }
        
        /// Get selected PPV category data
        let selectedPPVCategoryData = self.ppvDict.filter{$0.key == cell.planName}
        
        if !selectedPPVCategoryData.isEmpty {
            let ppvInd = selectedPPVCategoryData.index(selectedPPVCategoryData.startIndex, offsetBy: 0)
            for index in 0..<selectedPPVCategoryData.values[ppvInd].count{
                
                /// Single part content
                if selectedPPVCategoryData.values[ppvInd][index].planLevel == 0 {
                    cell.level0Label.text = appD.contentName
                    cell.level0StackView.isHidden = false
                    cell.showPriceLabel.text = "\(selectedPPVCategoryData.values[ppvInd][index].currency_symbol)\(selectedPPVCategoryData.values[ppvInd][index].price_for_content)"
                    totalAmountLabel.text = "\(selectedPPVCategoryData.values[ppvInd][index].currency_symbol)\(selectedPPVCategoryData.values[ppvInd][index].price_for_content)"
                }
                else {
                    /// Multi part content
                    if selectedPPVCategoryData.values[ppvInd][index].planLevel == 1 {
                        cell.level0StackView.isHidden = false
                        
                        /// Bulk Download
                        if self.bulkdownload {
                            cell.level0Label.text = self.planName
                        }
                        else {
                            cell.level0Label.text = selectedPPVCategoryData.values[ppvInd][index].title
                        }
                        
                        cell.showPriceLabel.text = "\(selectedPPVCategoryData.values[ppvInd][index].currency_symbol)\(selectedPPVCategoryData.values[ppvInd][index].price_for_content)"
                        
                        if self.checkLevel0 {
                            totalAmountLabel.text = "\(selectedPPVCategoryData.values[ppvInd][index].currency_symbol)\(selectedPPVCategoryData.values[ppvInd][index].price_for_content)"
                            
                            self.appD.selectedPlanID = selectedPPVCategoryData.values[ppvInd][index].externalProductId
                            self.appD.outsourcePlanID = selectedPPVCategoryData.values[ppvInd][index].outSourcePlanId
                            self.appD.planID = selectedPPVCategoryData.values[ppvInd][index].id
                            self.appD.pricingId = selectedPPVCategoryData.values[ppvInd][index].pricing_id
                            self.appD.selectedPlan = selectedPPVCategoryData.values[ppvInd][index].title
                            self.appD.currencyID = selectedPPVCategoryData.values[ppvInd][index].currency_symbol
                            self.appD.contentPrice = selectedPPVCategoryData.values[ppvInd][index].price_for_content
                            self.appD.selectPaymentType = "PPV"
                        }
                    }
                    else if selectedPPVCategoryData.values[ppvInd][index].planLevel == 2 {
                        cell.level1StackView.isHidden = false
                        cell.level1Label.text = selectedPPVCategoryData.values[ppvInd][index].title
                        cell.seasonPriceLabel.text = "\(selectedPPVCategoryData.values[ppvInd][index].currency_symbol)\(selectedPPVCategoryData.values[ppvInd][index].price_for_content)"
                        
                        if self.checkLevel1 {
                            totalAmountLabel.text = "\(selectedPPVCategoryData.values[ppvInd][index].currency_symbol)\(selectedPPVCategoryData.values[ppvInd][index].price_for_content)"
                            
                            self.appD.selectedPlanID = selectedPPVCategoryData.values[ppvInd][index].externalProductId
                            self.appD.outsourcePlanID = selectedPPVCategoryData.values[ppvInd][index].outSourcePlanId
                            self.appD.planID = selectedPPVCategoryData.values[ppvInd][index].id
                            self.appD.pricingId = selectedPPVCategoryData.values[ppvInd][index].pricing_id
                            self.appD.selectedPlan = selectedPPVCategoryData.values[ppvInd][index].title
                            self.appD.currencyID = selectedPPVCategoryData.values[ppvInd][index].currency_symbol
                            self.appD.contentPrice = selectedPPVCategoryData.values[ppvInd][index].price_for_content
                            self.appD.selectPaymentType = "PPV"
                        }
                    }
                    else if selectedPPVCategoryData.values[ppvInd][index].planLevel == 3 {
                        cell.level2StackView.isHidden = false
                        cell.level2Label.text = selectedPPVCategoryData.values[ppvInd][index].title
                        cell.episodePriceLabel.text = "\(selectedPPVCategoryData.values[ppvInd][index].currency_symbol)\(selectedPPVCategoryData.values[ppvInd][index].price_for_content)"
                        
                        if self.checkLevel2 {
                            totalAmountLabel.text = "\(selectedPPVCategoryData.values[ppvInd][index].currency_symbol)\(selectedPPVCategoryData.values[ppvInd][index].price_for_content)"
                            
                            self.appD.selectedPlanID = selectedPPVCategoryData.values[ppvInd][index].externalProductId
                            self.appD.outsourcePlanID = selectedPPVCategoryData.values[ppvInd][index].outSourcePlanId
                            self.appD.planID = selectedPPVCategoryData.values[ppvInd][index].id
                            self.appD.pricingId = selectedPPVCategoryData.values[ppvInd][index].pricing_id
                            self.appD.selectedPlan = selectedPPVCategoryData.values[ppvInd][index].title
                            self.appD.currencyID = selectedPPVCategoryData.values[ppvInd][index].currency_symbol
                            self.appD.contentPrice = selectedPPVCategoryData.values[ppvInd][index].price_for_content
                            self.appD.selectPaymentType = "PPV"
                        }
                    }
                    
                    /// Bulk Download
                    if self.bulkdownload {
                        cell.level2StackView.isHidden = true
                        
                        if self.allowedlevel == 2 {
                            cell.level1StackView.isHidden = true
                        }
                    }
                }
            }
        }
        
        cell.level0CheckBtn.addTarget(self, action: #selector(level0Action), for: .touchUpInside)
        cell.level1CheckBtn.addTarget(self, action: #selector(level1Action), for: .touchUpInside)
        cell.level2CheckBtn.addTarget(self, action: #selector(level2Action), for: .touchUpInside)
        
        return cell
    }
    
    // Check Mark Func for Entire Show
    @objc func level0Action(){
        if !self.checkLevel0 {
            self.checkLevel0 = true
            self.checkLevel1 = false
            self.checkLevel2 = false
            
            if paymentViewModel.isMultipartContent, self.multiPartContentUUIDs.indices.contains(0) {
                self.appD.selectedContentUUID = self.multiPartContentUUIDs[0]
            }
        }
        self.payPerViewTableView.reloadData()
    }
    
    // Check Mark Func for Entire Season
    @objc func level1Action(){
        if !self.checkLevel1 {
            self.checkLevel0 = false
            self.checkLevel1 = true
            self.checkLevel2 = false
            
            if paymentViewModel.isMultipartContent, self.multiPartContentUUIDs.indices.contains(1) {
                self.appD.selectedContentUUID = self.multiPartContentUUIDs[1]
            }
        }
        self.payPerViewTableView.reloadData()
    }
    
    //  Check Mark Func for Entire Episode
    @objc func level2Action(){
        if !self.checkLevel2 {
            self.checkLevel0 = false
            self.checkLevel1 = false
            self.checkLevel2 = true
            
            if paymentViewModel.isMultipartContent, self.multiPartContentUUIDs.indices.contains(2) {
                self.appD.selectedContentUUID = self.multiPartContentUUIDs[2]
            }
        }
        self.payPerViewTableView.reloadData()
    }
    
    @objc func checkOutBtnTapped(){
        buyPlan()
    }
    
    @objc func onDoneButtonTapped() {
        self.pickerContainerView.removeFromSuperview()

        guard !self.ppvDict.isEmpty,
              self.selectedPickerIndex >= 0,
              self.selectedPickerIndex < self.ppvDict.count else {
            self.payPerViewTableView.reloadData()
            return
        }

        self.checkLevel0 = true
        self.checkLevel1 = false
        self.checkLevel2 = false

        let index = self.ppvDict.index(
            self.ppvDict.startIndex,
            offsetBy: self.selectedPickerIndex
        )

        guard let selectedPlan = self.ppvDict.values[index].first else {
            self.payPerViewTableView.reloadData()
            return
        }

        self.appD.planID = selectedPlan.id
        self.appD.pricingId = selectedPlan.pricing_id
        self.appD.outsourcePlanID = selectedPlan.outSourcePlanId
        self.appD.selectedPlanID = selectedPlan.externalProductId

        if bulkdownload {
            if let firstUUID = self.multiPartContentUUIDs.first {
                self.appD.selectedContentUUID = firstUUID
            }

            self.payPerViewTableView.reloadData()
            return
        }

        if isMultipartContent ?? false,
           let firstUUID = self.multiPartContentUUIDs.first {
            self.appD.selectedContentUUID = firstUUID
        }

        self.payPerViewTableView.reloadData()
    }
    
    func showPPVPicker() {
        guard pickerContainerView.superview == nil else { return }

        let options = Array(ppvDict.keys)
        guard !options.isEmpty else { return }

        customPickerView.configure(
            items: options,
            selectedIndex: min(max(selectedPickerIndex, 0), options.count - 1)
        )

        view.addSubview(pickerContainerView)
        NSLayoutConstraint.activate([
            pickerContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pickerContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pickerContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

//MARK: - PPV Delegate
extension PhoenixChoosePlanViewController : PayPerViewDelegate {
    func planNameButtonClicked() {
        self.selectedForPicker = 1
        showPPVPicker()
    }
    
    func seasonNameButton() {
        self.selectedForPicker = 2
        showPPVPicker()
    }
    
    func episodeNameButton() {
        self.selectedForPicker = 3
        showPPVPicker()
    }
}
