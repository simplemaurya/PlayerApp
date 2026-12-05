//
//  EPGParentProgramTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 24/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class EPGParentProgramTableViewCell: UITableViewCell {
    
    @IBOutlet weak var dataCollectionView: UICollectionView!
    var timesArray = [Date]()
    var channelData : [ChannelModel] = [ChannelModel]()
    var selectedDayIndex : Int = 0
    var programArray: [Program] = [] {
        didSet {
            DispatchQueue.main.async {
                self.dataCollectionView.reloadData()
            }
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.dataCollectionView.delegate = self
        self.dataCollectionView.dataSource = self
        EPGStoryboardManager.registerCollectionViewCell(.EPGDataCollectionViewCell, in: self.dataCollectionView)
        self.dataCollectionView.backgroundColor = .clear
        self.collectionViewRelated()
    }
    
    func setData(index : Int, channelData: [ChannelModel], timeArray: [Date], selectedDateIndex: Int){
        self.timesArray = timeArray
        self.channelData = channelData
        self.dataCollectionView.tag = index
        self.selectedDayIndex = selectedDateIndex
        
        guard selectedDateIndex >= 0, selectedDateIndex <= 6 , index < self.channelData.count else {
            return
        }
        
        let key = "\(selectedDateIndex)"
        let daySchedule = self.channelData[index].groupedSchedule[key]
        self.programArray = daySchedule ?? []
        self.dataCollectionView.reloadData()
    }

    //MARK: - Method to set collection view section inset.
    private func collectionViewRelated() {
        let layout: UICollectionViewFlowLayout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        layout.scrollDirection = .horizontal
        self.dataCollectionView!.collectionViewLayout = layout
    }
}

extension  EPGParentProgramTableViewCell : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.programArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let channelIndex = self.dataCollectionView.tag
        guard channelIndex < channelData.count else {
            return CGSize(width: defaultSlotWidth, height: 44)
        }
        guard indexPath.item < programArray.count else {
            return CGSize(width: defaultSlotWidth, height: 44)
        }
        
        let baseWidth: CGFloat = defaultSlotWidth
        let minutesPerBaseWidth: CGFloat = 30.0
        let spacing: CGFloat = programCellSpacing
        
        let program = programArray[indexPath.item]
        guard let startString = program.start,
              let endString = program.end,
              let startTime = DateFormatter.epgDateFormatter.date(from: startString),
              let endTime = DateFormatter.epgDateFormatter.date(from: endString) else {
            return CGSize(width: defaultSlotWidth, height: 44)
        }
        
        // Calculate duration in minutes
        let durationInSeconds = endTime.timeIntervalSince(startTime)
        guard durationInSeconds > 0 else {
            return CGSize(width: defaultSlotWidth, height: 44)
        }
        let durationInMinutes = CGFloat(durationInSeconds) / 60.0
        let totalWidth = CGFloat(durationInMinutes) / minutesPerBaseWidth * baseWidth
        let numberOfGaps = floor(CGFloat(durationInMinutes) / minutesPerBaseWidth) - 1
        let totalSpacing = max(0, numberOfGaps * spacing)
        let width = max(totalWidth + totalSpacing - spacing, 1)
        return CGSize(width: width, height: 44)
    }

    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = EPGStoryboardManager.dequeueCollectionViewCell(in: collectionView, identifier: .EPGDataCollectionViewCell, for: indexPath) as? EPGDataCollectionViewCell else{
            return UICollectionViewCell()
        }
        
        if indexPath.item < programArray.count {
            let program = programArray[indexPath.item]
            cell.titleLabel.text = program.title ?? "No Title"
        } else {
            cell.titleLabel.text = "No Program"
        }
        
        cell.backgroundColor = .clear
        //Update the Layout
        if self.selectedDayIndex == 0 {
            if let layoutAttributes = collectionView.layoutAttributesForItem(at: indexPath) {
                let cellFrame = layoutAttributes.frame
                cell.cellFrame = cellFrame
                if currentPositionFrame.intersects(cellFrame){
                    cell.innerView.backgroundColor = .placeHolderColor().withAlphaComponent(0.5)
                } else {
                    cell.innerView.backgroundColor = .placeHolderColor()
                }
            }
        } else {
            cell.innerView.backgroundColor = .placeHolderColor()
        }
        cell.clipsToBounds = true
        cell.layer.cornerRadius = 4
        cell.rowIndex = self.dataCollectionView.tag
        cell.columnIndex = indexPath.item
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return programCellSpacing
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return programCellSpacing
    }
}
