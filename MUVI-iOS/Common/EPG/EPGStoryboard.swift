//
//  EPGStoryboard.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 21/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation


struct EPGStoryboardManager {
    
    //Storyboards
    enum StoryboardName: String {
        case EPG      =     "EPG"
    }
    
    //ViewControllers
    enum ViewControllerIdentifier: String {
        case  EPGViewController     =    "EPGViewController"
        case EPGDetailsPageViewController = "EPGDetailsPageViewController"
        case EPGDetailsRaidenViewController = "EPGDetailsRaidenViewController"
    }
    
    //Table View
    enum TableViewCellIdentifier: String {
        case EPGChannelTableViewCell = "EPGChannelTableViewCell"
        case EPGParentProgramTableViewCell = "EPGParentProgramTableViewCell"
        case EPGDetailsPageInfoTableViewCell = "EPGDetailsPageInfoTableViewCell"
        case EPGChannelDetailsProgramTableViewCell = "EPGChannelDetailsProgramTableViewCell"
    }
    
    enum CollectionViewCellIdentifier: String {
        case EPGParentCollectionViewCell = "EPGParentCollectionViewCell"
        case EPGDataCollectionViewCell = "EPGDataCollectionViewCell"
        case EPGTimeCollectionViewCell = "EPGTimeCollectionViewCell"
        case EPGDaysCollectionViewCell = "EPGDaysCollectionViewCell"
        case EPGProgramDetailsCollectionViewCell = "EPGProgramDetailsCollectionViewCell"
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

