//
//  EPGChannelDetailsProgramTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 05/12/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class EPGChannelDetailsProgramTableViewCell: UITableViewCell,  UITableViewDelegate, UITableViewDataSource  {
    
    @IBOutlet weak var daysCollectionView: UICollectionView!
    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var tableView:UITableView!
    @IBOutlet weak var collectionView:UICollectionView!
    
    let formatter = DateFormatter()
    var channelDetails: [ChannelModel] = [ChannelModel]()
    var programmArray: [Program] = [] {
        didSet {
            self.collectionView.reloadData()
        }
    }
    var programTimesArray : [Date] = [] {
        didSet {
            self.collectionView.reloadData()
        }
    }
    var programDaysData : [String] = [] {
        didSet {
            self.daysCollectionView.reloadData()
        }
    }
    var selectedDayIndex = 0
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.daysCollectionView.delegate = self
        self.daysCollectionView.dataSource = self
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        EPGStoryboardManager.registerCollectionViewCell(.EPGDaysCollectionViewCell, in: self.daysCollectionView)
        EPGStoryboardManager.registerCollectionViewCell(.EPGParentCollectionViewCell, in: self.collectionView)
        
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.backgroundColor = .clear
        self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        self.tableView.showsVerticalScrollIndicator = false
        self.tableView.showsVerticalScrollIndicator = false
        self.tableView.separatorStyle = .none
        if #available(iOS 15.0, *) {
            self.tableView.sectionHeaderTopPadding = 0
        }
        EPGStoryboardManager.registerTableViewCell(.EPGChannelTableViewCell, in: self.tableView)
    }
    
    func setData(channelData: ChannelModel, timeData:  [Date], dateData:  [String]){
        self.channelDetails = [channelData]
        self.programTimesArray = timeData
        self.programDaysData = dateData
        let key = "\(self.selectedDayIndex)"
        if self.channelDetails.count > 0 {
            if let data = self.channelDetails.first {
                if let daySchedule  = data.groupedSchedule[key] {
                    self.programmArray = daySchedule
                }
            }
        }
        self.tableView.reloadData()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.scrollToCurrentTime()
        }
    }
    
    
    func getCurrentTimeIndex(timeArray: [Date], interval: TimeInterval = 30 * 60) -> Int {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        dateFormatter.timeZone = TimeZone.current
        let currentTimeString = dateFormatter.string(from: Date())
        guard let currentTimeDate = dateFormatter.date(from: currentTimeString) else {
            return 0
        }
        for (index, time) in timeArray.enumerated() {
            let timeString = dateFormatter.string(from: time)
            if let timeDate = dateFormatter.date(from: timeString) {
                let timeDifference = abs(currentTimeDate.timeIntervalSince(timeDate))
                if timeDifference <= interval {
                    return index
                }
            }
        }
        return 0
    }
    
    
    
    private func scrollToCurrentTime() {
        
        guard self.selectedDayIndex == 0 else {
            removeLineView(from: self.collectionView)
            return
        }
        
        let currentTime = Date()
        let offset = self.calculateOffset(for: currentTime)
        indicatorOffset = offset
        
        if  self.programmArray.count <= 0 {
            self.removeLineView(from: self.collectionView)
            return
        }
        
        //Line at the Current Time
        self.addLineViewIndicator(containerView: self.collectionView, offSet: offset)
        
        
        //Scroll to the program's position
        let scrollX = max (offset - 200, 0)
        self.collectionView.setContentOffset(CGPoint(x: scrollX, y: 0), animated: true)
        
        ProgressIndicator.shared.activityIndicator.stopAnimating()
    }
    
    //Remove Line
    private func removeLineView(from containerView: UICollectionView) {
        DispatchQueue.main.async {
            if let lineView = containerView.viewWithTag(1002) {
                lineView.removeFromSuperview()
            }
            ProgressIndicator.shared.activityIndicator.stopAnimating()
        }
    }
    
    func addLineViewIndicator(containerView: UICollectionView, offSet: CGFloat) {
        DispatchQueue.main.async {
            if let lineView = containerView.viewWithTag(1002) {
                lineView.removeFromSuperview()
            }
            
            let indicatorX = max (offSet - 8, 0)
            
            let lineContainer = UIView(frame: CGRect(
                origin: CGPoint(x:  indicatorX, y: 60),
                size: CGSize(width: 8, height: 44)
            ))
            lineContainer.tag = 1002
            let verticalLine = UIView(frame: CGRect(
                origin: CGPoint(x: (lineContainer.frame.width - 2) / 2, y: 0),
                size: CGSize(width: 1, height: 44)
            ))
            verticalLine.backgroundColor = .red
            let horizontalLine = UIView(frame: CGRect(
                origin: CGPoint(x: (lineContainer.frame.width - 20) / 2, y: -2),
                size: CGSize(width: 20, height: 1)
            ))
            horizontalLine.backgroundColor = .red
            lineContainer.addSubview(verticalLine)
            lineContainer.addSubview(horizontalLine)
            containerView.addSubview(lineContainer)
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.channelDetails.count
    }
    
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.width, height: 55))
        headerView.backgroundColor = .appbackgroundColor()
        
        let innerView = UIView()
        innerView.backgroundColor = .placeHolderColor()
        innerView.layer.cornerRadius = 8
        innerView.layer.masksToBounds = true
        headerView.addSubview(innerView)
        
        innerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            innerView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 10),
            innerView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -10),
            innerView.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 5),
            innerView.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -5)
        ])
        
        let titleLabel = UILabel()
        titleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.CHANNEL)
        titleLabel.textColor = .textColor()
        titleLabel.font = .normalText().withSize(14)
        titleLabel.textAlignment = .center
        innerView.addSubview(titleLabel)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: innerView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: innerView.centerYAnchor)
        ])
        
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 55
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = EPGStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .EPGChannelTableViewCell, for: indexPath) as? EPGChannelTableViewCell else {
            return UITableViewCell()
        }
       
        let channel = self.channelDetails[indexPath.row]
        cell.backgroundColor = .clear
        cell.dayTitleLabel.isHidden = true
        cell.channelLogoImageView.isHidden = true
        cell.innerView.backgroundColor = .gray
        
        if let logoURL = URL(string: channel.channelLogo), !channel.channelLogo.isEmpty {
            cell.channelLogoImageView.isHidden = false
            cell.channelLogoImageView.kf.setImage(with: logoURL)
        } else {
            cell.dayTitleLabel.isHidden = false
            cell.dayTitleLabel.text = channel.channelName
        }
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 55
    }
    
    func formatTime(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        dateFormatter.timeZone = TimeZone.current
        return dateFormatter.string(from: date)
    }
    
    func calculateOffset(for time: Date) -> CGFloat {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: time)
        let minute = calendar.component(.minute, from: time)
        let totalMinutes = CGFloat(hour * 60 + minute)
        let pointsPerMinute = (defaultSlotWidth + programCellSpacing) / 30.0

        return totalMinutes * pointsPerMinute
//        let totalMinutes = hour * 60 + minute
//        let totalSlots = CGFloat(totalMinutes) / 30.0
//        return totalSlots * (defaultSlotWidth + programCellSpacing)
    }
    
}


extension EPGChannelDetailsProgramTableViewCell : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == self.daysCollectionView {
            return self.programDaysData.count
        } else {
           return 1
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == self.daysCollectionView {
            guard let cell = EPGStoryboardManager.dequeueCollectionViewCell(in: collectionView, identifier: .EPGDaysCollectionViewCell, for: indexPath) as? EPGDaysCollectionViewCell else {
                return UICollectionViewCell()
            }
            cell.backgroundColor = .placeHolderColor()
            let dayName = self.programDaysData[indexPath.item]
            let combinedText = getDayWithFormattedDate(for: dayName, at: indexPath.item)
           
            cell.titleLabel.text = combinedText
            cell.titleLabel.font = .normalText()
            cell.titleLabel.textColor = .textColor()
            cell.backgroundColor = indexPath.item == self.selectedDayIndex ? .buttonColor() : .placeHolderColor()
            cell.layer.cornerRadius = 4
            cell.clipsToBounds = true
            cell.tag = indexPath.item
         
            return cell
        } else {
            guard let cell = EPGStoryboardManager.dequeueCollectionViewCell(in: collectionView, identifier: .EPGParentCollectionViewCell, for: indexPath) as? EPGParentCollectionViewCell else {
                return UICollectionViewCell()
            }
            cell.timesArray = self.programTimesArray
            cell.setData(epgChannelData: self.channelDetails, dayIndex: self.selectedDayIndex)
            cell.programDataTableViewCell.reloadData()
            cell.programTimeCollectionViewCell.reloadData()
            cell.backgroundColor = UIColor.clear
           
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == self.daysCollectionView {
            let dayName = self.programDaysData[indexPath.item]
            let combinedText = getDayWithFormattedDate(for: dayName, at: indexPath.item)
            
            let textSize = (combinedText as NSString).size(withAttributes: [
                NSAttributedString.Key.font: UIFont.normalText()
            ])
            
            let padding: CGFloat = 20.0
            let totalWidth = textSize.width + padding
            
            return CGSize(width: totalWidth, height: 35)
        } else {
            let cellDefaultWidth: CGFloat = defaultSlotWidth
            let spacing: CGFloat = 5.0
            let totalSlots = 48
            
            // Calculate total width
            let totalSlotWidth = cellDefaultWidth * CGFloat(totalSlots)
            let totalSpacingWidth = spacing * CGFloat(totalSlots - 1)
            let totalWidth = totalSlotWidth + totalSpacingWidth
            return CGSize(width: totalWidth, height: self.collectionView.frame.height)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if collectionView == self.daysCollectionView {
            return 10
        } else {
            return programCellSpacing
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        if collectionView == self.daysCollectionView {
            return 10
        } else {
            return programCellSpacing
        }
    }
    
    func getDayWithFormattedDate(for dayName: String, at index: Int) -> String {
        let today = Date()
        let calendar = Calendar.current
        var formattedDate = ""
        var dayPrefix = dayName
        
        if let targetDate = calendar.date(byAdding: .day, value: index, to: today) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd MMM"
            formattedDate = dateFormatter.string(from: targetDate)
            if index == 0 {
                dayPrefix = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.TODAY))"
            } else {
                dateFormatter.dateFormat = "E" // Abbreviated day name (e.g., Mon, Tue)
                dayPrefix = dateFormatter.string(from: targetDate)
            }
        }
        
        return "\(dayPrefix)/\(formattedDate)"
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == self.daysCollectionView {
            if self.selectedDayIndex == indexPath.item {
                return
            }
            
            self.selectedDayIndex = indexPath.item
            self.daysCollectionView.reloadData()
            self.collectionView.reloadData()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.scrollToCurrentTime()
            }
        }
    }
    
}
