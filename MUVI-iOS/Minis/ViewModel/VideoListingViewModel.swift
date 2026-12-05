//
//  VideoListingViewModel.swift
//  MUVI-iOS
//
//  Created by Dheeraj Kumar Mani on 07/08/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Photos

class VideoListingViewModel {
    
    var videos: PHFetchResult<PHAsset>!

    var didFetchedData: ((_ didFetched: Bool?, _ message: String? ) -> ())?
    
    // MARK: - Private methods
    
    func checkAutorizationAndFetchPhotos() {
        PHPhotoLibrary.checkAuthorizationStatus {
            if $0 {
                self.fetchAlbums(for: .smartAlbumVideos)
            } else {
                self.didFetchedData?(false, "Please authorize gallery access.")
                //self.showAlertWith(message: AlertMessage(title: "Error", body: "Please authorize gallery access."))
            }
        }
    }
    
    private func fetchAlbums(for subType: PHAssetCollectionSubtype) {
        
        var albums: [PHAssetCollection] = []
        let result = PHAssetCollection.fetchAssetCollections(with: .smartAlbum, subtype: subType, options: nil)
        result.enumerateObjects({ (collection, _, _) in
            if (collection.hasAssets()) {
                albums.removeAll()
                albums.append(collection)
            }
        })
        
        self.fetchVideossFromPhotos(collection: albums.first)
    }
    
    private func fetchVideossFromPhotos(collection: PHAssetCollection?) {
        DispatchQueue.main.async {
            let fetchOptions = PHFetchOptions()
            fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            fetchOptions.predicate = NSPredicate(format: "mediaType = %d", PHAssetMediaType.video.rawValue)
            if let collection = collection {
                self.videos = PHAsset.fetchAssets(in: collection, options: fetchOptions)
            } else {
                self.videos = PHAsset.fetchAssets(with: fetchOptions)
            }
            self.didFetchedData?(true, nil)
        }
    }
    
}
