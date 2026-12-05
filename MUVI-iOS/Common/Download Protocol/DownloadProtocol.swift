//
//  DownloadProtocol.swift
//  Sapphire
//
//  Created by Anshuman Das on 17/07/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import Foundation

protocol DownloadTableViewCellDelegate: AnyObject {
    func didTapDownloadInCollection(at indexPath: IndexPath, inTable tableIndexPath: IndexPath, inCollection: UICollectionViewCell)
}

protocol DownloadCollectionViewCellDelegate: AnyObject {
    func didTapDownloadButton(in cell: UICollectionViewCell)
    func getdownloadProgress(in cell: UICollectionViewCell, progress: Float, content: CurrentDownloadEntityModel)
}
