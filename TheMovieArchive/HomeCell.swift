//
//  HomeCell.swift
//  TheMovieArchive
//
//  Created by Mevlüt Akküyün on 31.12.2024.
//

import UIKit

class HomeCell: UITableViewCell {
    
    

    @IBOutlet weak var NameLabel: UILabel!
    @IBOutlet weak var UserImageView: UIImageView!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

      
    }
 
}
