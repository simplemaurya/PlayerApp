//
//  PlaylistStoryboard.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import UIKit

struct PlayListStoryboardManager {
    
    //Storyboards
    enum StoryboardName: String {
        case Playlist      =     "Playlist"
    }
    
    //ViewControllers
    enum ViewControllerIdentifier: String {
        case  MyPlaylistListViewController     =    "MyPlaylistListViewController"
        case CreateMyPlaylistsViewController = "CreateMyPlaylistsViewController"
        case SelectPlaylistTypeViewController = "SelectPlaylistTypeViewController"
        case EditMyPlaylistSheetViewController = "EditMyPlaylistSheetViewController"
        case AudioUserPlaylistDeatilsViewController = "AudioUserPlaylistDeatilsViewController"
        case VideoUserPlaylistDetailsViewController = "VideoUserPlaylistDetailsViewController"
        case AddToPlaylistViewController = "AddToPlaylistViewController"
        case ChoosePlaylistListsViewController = "ChoosePlaylistListsViewController"
        case PlaylistActionSheetViewController = "PlaylistActionSheetViewController"
        case AudioPlayerMenuSheetViewController = "AudioPlayerMenuSheetViewController"
        case DocumentMenuSheetViewController = "DocumentMenuSheetViewController"
        case RaidenVideoUserPlaylistViewController = "RaidenVideoUserPlaylistViewController"
        case RaidenAudioUserPlaylistViewController = "RaidenAudioUserPlaylistViewController"
    }
    
    //TableView Cells - Add more table view cell identifiers
    enum TableViewCellIdentifier: String {
        case AudioPlaylistContentTableViewCell = "AudioPlaylistContentTableViewCell"
        case AudioNewPlaylistCreateTableViewCell = "AudioNewPlaylistCreateTableViewCell"
        case VideoPlaylistContentTableViewCell = "VideoPlaylistContentTableViewCell"
        case VideoPlayListCreateTableViewCell = "VideoPlayListCreateTableViewCell"
        case SelectPlaylistTypeTableViewCell = "SelectPlaylistTypeTableViewCell"
        case MyPlaylistInfoDetailsTableViewCell = "MyPlaylistInfoDetailsTableViewCell"
        case PhoenixDetailsPageInfoCell = "PhoenixDetailsPageInfoCell"
        case PhoenixAudioHeaderTableViewCell = "PhoenixAudioHeaderTableViewCell"
        case PhoenixSeasonDetailsAudioTableViewCell = "PhoenixSeasonDetailsAudioTableViewCell"
        case PhoenixRelatedContentTableViewCell = "PhoenixRelatedContentTableViewCell"
        case PhoenixDetailsPageHeaderCell = "PhoenixDetailsPageHeaderCell"
        case VideoPlaylistSeasonContentTableViewCell = "VideoPlaylistSeasonContentTableViewCell"
        case PlaylistAddRemoveTableViewCell = "PlaylistAddRemoveTableViewCell"
        case AddToPlaylistActionTableViewCell = "AddToPlaylistActionTableViewCell"
        case ChoosePlaylistContentListsTableViewCell = "ChoosePlaylistContentListsTableViewCell"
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

