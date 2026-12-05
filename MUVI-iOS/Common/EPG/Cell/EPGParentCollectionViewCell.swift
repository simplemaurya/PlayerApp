//
//  EPGParentCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 24/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class EPGParentCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var programDataTableViewCell: UITableView!
    @IBOutlet weak var programTimeCollectionViewCell: UICollectionView!
    

    let formatter = DateFormatter()
    var timesArray = [Date]()
    var channelData : [ChannelModel] = [ChannelModel]()
    var selectedDayIndex : Int = 0
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        self.formatter.dateFormat = "hh:mm a"
        
        self.programDataTableViewCell.delegate = self
        self.programDataTableViewCell.dataSource = self
        self.programDataTableViewCell.backgroundColor = .clear
        EPGStoryboardManager.registerTableViewCell(.EPGParentProgramTableViewCell, in: self.programDataTableViewCell)
        
        self.programTimeCollectionViewCell.delegate = self
        self.programTimeCollectionViewCell.dataSource = self
      
        NotificationCenter.default.addObserver(self, selector: #selector(updateView(_:)), name: Notification.Name("updateProgramCellView"), object: nil)
      
        EPGStoryboardManager.registerCollectionViewCell(.EPGTimeCollectionViewCell, in: self.programTimeCollectionViewCell)
    }
    
    func setData(epgChannelData: [ChannelModel], dayIndex: Int){
        self.channelData = epgChannelData
        self.selectedDayIndex = dayIndex
        self.programDataTableViewCell.reloadData()
        self.programTimeCollectionViewCell.reloadData()
    }
}

extension EPGParentCollectionViewCell: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.channelData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = EPGStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .EPGParentProgramTableViewCell, for: indexPath) as? EPGParentProgramTableViewCell else {
            return UITableViewCell()
        }
        cell.setData(index: indexPath.row, channelData: self.channelData, timeArray: self.timesArray, selectedDateIndex: self.selectedDayIndex)
        cell.dataCollectionView.reloadData()
        cell.backgroundColor = .clear
        cell.contentView.backgroundColor = .clear
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 55
    }
}

extension  EPGParentCollectionViewCell : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.timesArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: defaultSlotWidth, height: 50)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = EPGStoryboardManager.dequeueCollectionViewCell(in: collectionView, identifier: .EPGTimeCollectionViewCell, for: indexPath) as? EPGTimeCollectionViewCell else{
            return UICollectionViewCell()
        }
        cell.timeLabel.text = "\(formatter.string(from: self.timesArray[indexPath.item]))"
        cell.backgroundColor = .clear
        cell.layer.cornerRadius = 5
        cell.clipsToBounds = true
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return programCellSpacing
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return programCellSpacing
    }
}

extension  EPGParentCollectionViewCell: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if (scrollView == self.programDataTableViewCell) {
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"updateView"), object: self, userInfo : ["data" : self.programDataTableViewCell.contentOffset.y])
        }
    }
}

extension  EPGParentCollectionViewCell{
  @objc func updateView(_ notification : Notification) {
    if let data = notification.userInfo as? [String: CGFloat]{
        let check = data["data"] ?? 0.0
        self.programDataTableViewCell.contentOffset = CGPoint(x: programDataTableViewCell.contentOffset.x, y: check)
    }
  }
}
