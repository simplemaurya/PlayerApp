//
//  MyListTableViewCell.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 21/09/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
class MyListTableViewCell:UITableViewCell
{
    
    @IBOutlet weak var bottomView: UILabel!
    @IBOutlet weak var deleteButtonFunc: UIButton!
    @IBOutlet weak var editButttonFunc: UIButton!
    @IBOutlet weak var images: UIImageView!
    @IBOutlet weak var genre: UILabel!
    @IBOutlet weak var songName: UILabel!
    
    var playlistViewModel:PlayListViewModel! {
        didSet{
            self.songName.text = playlistViewModel.list_name
            
            if playlistViewModel.playlist_poster.contains("/no-image.") {
                self.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    self.images.backgroundColor = UIColor.gray
                    self.images.contentMode = .scaleAspectFit
                })
                
            }else{
                self.images.kf.setImage(with: URL(string: playlistViewModel.playlist_poster)!,placeholder:UIImage(),options:nil,progressBlock: nil,completionHandler:{ image,error,catheType,ImageURL in
                    if let error = error {
                        
                        print("Error: \(error)")
                        self.images.backgroundColor = UIColor.gray
                        
                    }
                    else if image != nil {
                        self.images.backgroundColor = UIColor.clear
                        self.images.contentMode = .scaleAspectFit
                    }
                })
                
            }
            self.genre.text = playlistViewModel.genre
           
            
        }
       
     
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        self.bottomView.backgroundColor = UIColor.bottomviewColor()
        self.bottomView.text = ""
        self.songName.textColor = UIColor.textColor()
        self.genre.textColor = UIColor.textColor()
        self.deleteButtonFunc.tintColor = UIColor.buttonColor()
        self.editButttonFunc.tintColor = UIColor.buttonColor()
        
    }
}
