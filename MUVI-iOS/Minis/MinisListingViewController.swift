//
//  MinisListingViewController.swift
//  Vishwam.tv
//
//  Created by Dheeraj Kumar Mani on 08/12/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import UIKit
import Network

class MinisListingViewController: UIViewController {
    
    @IBOutlet weak var name: UILabel!
    // list of minis
    // Need to get it from API
    var minisList = [Mini]()
    
   // @IBOutlet weak var title: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        
        addBackButton()
        //self.title = "Minis"
        self.name.text = title
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.textColor()]
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // self.navigationController?.navigationBar.layer.opacity = 1.0
        self.navigationController?.isNavigationBarHidden = false
    }
    
    func addBackButton() {
        
        let crossButton = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(backAction))
        navigationItem.setLeftBarButton(crossButton, animated: true)
    }
    
    @objc func backAction() {
        self.navigationController?.popViewController(animated: true)
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func dismissCreateMiniView() {
        self.dismiss(animated: true) {
            
        }
    }

}

extension MinisListingViewController: UICollectionViewDataSource,
                                      UICollectionViewDelegate,
                                      UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        
        return minisList.count
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "MinisListingCollectionViewCell",
            for: indexPath) as! MinisListingCollectionViewCell
        
//        if let miniResolution = self.minisList[indexPath.item].resolutions?.first,
//                let urlString = miniResolution.urlString {
//
//            AVAsset(url: URL(string: urlString)!).generateThumbnail { [weak self] (image) in
//                DispatchQueue.main.async {
//                    guard let image = image else {
//                        cell.minisThumbnailImageView.backgroundColor = .darkGray
//                        return
//                    }
//                    cell.minisThumbnailImageView.image = image
//                }
//            }
//        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        
        let clickedMini = self.minisList[indexPath.item]
                
        let minisPlayerVC = UIStoryboard(name: "Minis", bundle: nil).instantiateViewController(withIdentifier: "MinisPlayerViewController") as! MinisPlayerViewController
        minisPlayerVC.minisList = self.minisList
        minisPlayerVC.selectedIndex = indexPath.item
        self.navigationController?.pushViewController(minisPlayerVC, animated: true)
    }
        
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            let width = (UIScreen.main.bounds.size.width - 20.0 - 20.0 - 40.0)/5
            return CGSize(width: width, height: 1.6 * width)
        }
        let width = (UIScreen.main.bounds.size.width - 20.0 - 20.0 - 16.0)/3
        return CGSize(width: width, height: 1.5 * width)
    }
    
    
}

extension AVAsset {
    
    func generateThumbnail(completion: @escaping (UIImage?) -> Void) {
        DispatchQueue.global().async {
            let imageGenerator = AVAssetImageGenerator(asset: self)
            let time = CMTime(seconds: 5.0, preferredTimescale: 600)
            let times = [NSValue(time: time)]
            imageGenerator.generateCGImagesAsynchronously(forTimes: times, completionHandler: { _, image, _, _, _ in
                if let image = image {
                    completion(UIImage(cgImage: image))
                } else {
                    completion(nil)
                }
            })
        }
    }
            
}
