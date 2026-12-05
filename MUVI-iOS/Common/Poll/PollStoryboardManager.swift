//
//  PollStoryboardManager.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 12/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation


struct PollStoryboard {
    
    //Storyboards
    enum StoryboardName: String {
        case Poll      =     "Poll"
    }
    
    //ViewControllers
    enum ViewControllerIdentifier: String {
        case  GetPollDetailsSheetViewController     =    "GetPollDetailsSheetViewController"
    }
    
    //TableView Cells - Add more table view cell identifiers
    enum TableViewCellIdentifier: String {
        case PollsQuestionDetailsTableViewCell = "PollsQuestionDetailsTableViewCell"
        case PollsQuestionOptionsTableViewCell = "PollsQuestionOptionsTableViewCell"
    }
    
    // Add more collection view cell identifiers
    enum CollectionViewCellIdentifier: String {
        case collectionViewCell = "CollectionViewCell"
    }
    
    //View Controller
    static func instantiateViewController(_ identifier: ViewControllerIdentifier, from storyboardName: StoryboardName) -> UIViewController {
        let storyboard = UIStoryboard(name: storyboardName.rawValue, bundle: nil)
        return storyboard.instantiateViewController(withIdentifier: identifier.rawValue)
    }
    
    //TableView
    static func registerTableViewCell(_ identifier: TableViewCellIdentifier, in tableView: UITableView) {
        let nib = UINib(nibName: identifier.rawValue, bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: identifier.rawValue)
    }
    
    //CollectionView
    static func registerCollectionViewCell(_ identifier: CollectionViewCellIdentifier, in collectionView: UICollectionView) {
        let nib = UINib(nibName: identifier.rawValue, bundle: nil)
        collectionView.register(nib, forCellWithReuseIdentifier: identifier.rawValue)
    }
    
    static func dequeueTableViewCell(in tableView: UITableView, identifier: TableViewCellIdentifier, for indexPath: IndexPath) -> UITableViewCell {
        return tableView.dequeueReusableCell(withIdentifier: identifier.rawValue, for: indexPath)
    }
    
    //Collection View
    static func dequeueCollectionViewCell(in collectionView: UICollectionView, identifier: CollectionViewCellIdentifier, for indexPath: IndexPath) -> UICollectionViewCell {
        return collectionView.dequeueReusableCell(withReuseIdentifier: identifier.rawValue, for: indexPath)
    }
}

