//
//  ViewallShimmer.swift
//  MUVI-iOS
//
//  Created by Muvi on 02/08/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import Foundation
class ViewallShimmer: UIView,UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 30
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "viewAllShimmer", for: indexPath)
        cell.backgroundColor = UIColor.gray
        cell.layer.cornerRadius = 5.0
        cell.clipsToBounds = true
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellSize = CellSize.shared.getPortrateCellSize(forShorts: forShorts)
        let width = cellSize.width
        let height = cellSize.height
        return CGSize(width: width, height: height);
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
      return 12
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
      return 10
    }
   
    @IBOutlet var mainViews: UIView!
    
    @IBOutlet weak var collectionViews: UICollectionView!
  
    var forShorts = false
    init(frame: CGRect,fromShorts:Bool = false)
    {
        super.init(frame: frame)
        self.forShorts = fromShorts
        initialSetUp()
    }
    
    func initialSetUp(){
        setUpUI()
       
    }
    

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setUpUI(){
        
        Bundle.main.loadNibNamed("ViewallShimmer", owner: self, options: nil)
        addSubview(mainViews)
        mainViews.frame = self.bounds
        mainViews.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        self.mainViews.backgroundColor = UIColor.appbackgroundColor()
        collectionViews.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "viewAllShimmer")
       
     
    }
    /// This method is used to get the size of cells for collection view.
    ///
    /// - Parameters:
    ///   - imageUrl: Image Url for calculating the size
    ///   - numberOfColumns: (Optional) It is required to show the number of colums for vertical scrolling.
    /// - Returns: It returns the cell size
    func getCollectionViewCellSizes(imageUrl: String, _ isSeasonPage:Bool = false) -> CGSize{
        
        var portraitImageRatio: CGFloat = 10 / 7
        
       // if imageUrl == ""{
            
            var width: CGFloat = 0.0
            var height: CGFloat = 0.0
            
            if UIDevice.current.userInterfaceIdiom == .pad {
                
                let cellSpacing = CGFloat(8) //Define the space between each cell
                let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(5) //The total number of columns you want
                let totalCellSpace = cellSpacing * (numColumns - 1)
                let screenWidth = UIScreen.main.bounds.width
                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                //height = 400.0 //whatever height you want
                height = (portraitImageRatio  * width )
                
            } else {
                
                let cellSpacing = CGFloat(5) //Define the space between each cell
                let leftRightMargin = CGFloat(6) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(3) //The total number of columns you want
                
                let totalCellSpace = cellSpacing * (numColumns - 2)
                let screenWidth = UIScreen.main.bounds.width - 10
                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                
                height = (portraitImageRatio  * width )
            }
            print("Width and height ####\(width) , \(height)")
            return CGSize(width: width, height: height)
       
    }
}
