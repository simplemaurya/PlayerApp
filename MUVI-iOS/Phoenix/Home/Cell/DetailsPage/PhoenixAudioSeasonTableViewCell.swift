//
//  PhoenixAudioSeasonTableViewCell.swift
//  Vishwam.tv
//
//  Created by Muvi on 23/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixAudioSeasonTableViewCell: UITableViewCell, UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        return self.configAudioEpisodeCell(tableView, cellForRowAt: indexPath)
    }
    
    
    //MARK: - IBOutlets and Variables
    
    @IBOutlet weak var seasonButton: UIButton!
    @IBOutlet weak var episodeAudioListTableView: UITableView!
    @IBOutlet weak var viewAllButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.episodeAudioListTableView.delegate = self
        self.episodeAudioListTableView.dataSource = self
        self.episodeAudioListTableView.backgroundColor = .clear
        self.episodeAudioListTableView.register(UINib(nibName: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL)
        
        
        
    }
    
    //MARK: - config Episode List Audio
    func configAudioEpisodeCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixAudioMultipartEpisodeTableViewCell{
        let cell : PhoenixAudioMultipartEpisodeTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, for: indexPath) as! PhoenixAudioMultipartEpisodeTableViewCell
        cell.backgroundColor = .red
        return cell
    }

}
