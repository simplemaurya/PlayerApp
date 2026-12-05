//
//  CellSize.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 21/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation

class CellSize: NSObject {
    
    static let shared = CellSize()
    var cellSizeRelatedContent:CGSize?
    var cellSizeEpisodeVideo:CGSize?
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    let portraitScreenWidth = UIScreen.main.bounds.width
    
  func getPortrateCellSize(contentPartnerAvailable:Bool = false,forShorts:Bool = false) -> CGSize{
        
        switch MuviTemplate.shared.activeTemplate {
        case .Classic:
            return CGSize(width: 140, height: 200)
        case .Phoenix:
           
            let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3
            let cellWidth : CGFloat = (portraitScreenWidth - CGFloat((40 + (numberOfItemInRow - 1)*12))) / numberOfItemInRow
            if targetName == "Dambe Warriors"{
                return CGSize(width: cellWidth , height: (cellWidth * 1.5) + 50)
                //return CGSize(width: 120, height: 210)
            }
           // return CGSize(width: cellWidth , height:contentPartnerAvailable ? (cellWidth * 1.5) + 50 : cellWidth * 1.5)
          return CGSize(width: cellWidth , height:forShorts ? (cellWidth * 1.33) : cellWidth * 1.5)
        case .Raiden:
          let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3
          let cellWidth : CGFloat = (portraitScreenWidth - CGFloat((40 + (numberOfItemInRow - 1)*12))) / numberOfItemInRow
         // return CGSize(width: cellWidth , height:contentPartnerAvailable ? (cellWidth * 1.5) + 50 : cellWidth * 1.5)
          return CGSize(width: cellWidth , height:forShorts ? (cellWidth * 1.33) : cellWidth * 1.5)
        default:
            return CGSize(width: 140, height: 200)
        }
    }
    func getLandscapeCellSize(contentPartnerAvailable:Bool = false,forShorts:Bool = false) -> CGSize{
        switch MuviTemplate.shared.activeTemplate {
        case .Classic:
            return CGSize(width: 170, height: 95)
        case .Phoenix:
            if targetName == "Starrrt App" {
                return CGSize(width: 161, height:160)
            }
            return CGSize(width: 161, height:contentPartnerAvailable ? 140 : 90)
        case .Raiden:
          if forShorts{
            let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3
            let cellWidth : CGFloat = (portraitScreenWidth - CGFloat((40 + (numberOfItemInRow - 1)*12))) / numberOfItemInRow
            return CGSize(width: cellWidth , height:cellWidth * 1.33)
          }else{
            let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 4 : 2
            let cellWidth : CGFloat = (portraitScreenWidth - CGFloat((40 + (numberOfItemInRow - 1)*12))) / numberOfItemInRow
            return CGSize(width: cellWidth , height: contentPartnerAvailable ? (cellWidth * 0.685) + 50 : cellWidth * 0.685)
          }
        default:
            return CGSize(width: 161, height:contentPartnerAvailable ? 140 : 90)
        }
    }
    
    func checkPortrait(imageUrl: String) -> Bool{
        if MuviTemplate.shared.activeTemplate == .Raiden {
          return false
        }
        if imageUrl == "" {
          if MuviTemplate.shared.activeTemplate == .Phoenix {
            return true
          } else {
            return false
          }
        }
        var isPortrait = Bool()
        var imageSizeWidth: CGFloat = 0.0
        var imageSizeHeight: CGFloat = 0.0
      
      let encodedURL = imageUrl.addingPercentEncoding(
          withAllowedCharacters: .urlFragmentAllowed
      )

      if let encodedURL,
         let url = URL(string: encodedURL) {
  
        let nsd = NSData(contentsOf: url)
        if imageUrl == ""{
          imageSizeWidth = 170
          imageSizeHeight = 95
        }else{
          
        }
        if nsd != nil {
          let image = UIImage(data: nsd! as Data)
          imageSizeWidth = (image?.size.width) ?? 0.0
          imageSizeHeight = (image?.size.height) ?? 0.0
          if(((imageSizeWidth) / (imageSizeHeight)) < 1){
            
            isPortrait = true
          }
          else{
            isPortrait = false
          }
        } else {
          let image = UIImage(named: "logo")
          imageSizeWidth = (image?.size.width) ?? 170
          imageSizeHeight = (image?.size.height) ?? 95
          
          if(((imageSizeWidth) / (imageSizeHeight)) < 1){
            isPortrait = true
          }
          else{
            isPortrait = false
          }
        }
      }
      return isPortrait
    }
    
    //MARK: - Function to calculate the Cell Size dynamically
    /// This method is used to get the size of cells for collection view.
    ///
    /// - Parameters:
    ///   - imageUrl: Image Url for calculating the size
    ///   - numberOfColumns: (Optional) It is required to show the number of colums for vertical scrolling.
    /// - Returns: It returns the cell size
    func getCollectionViewDynamicCellSize(imageUrl: String,contentPartnerAvailable:Bool = false)-> CGSize{
        let portraitImageRatio: CGFloat = 1.5
        let landScapeImageRatio : CGFloat = 0.685
        if imageUrl == ""{
            var width: CGFloat = 0.0
            var height: CGFloat = 0.0
            if UIDevice.current.userInterfaceIdiom == .pad {
                let cellSpacing = CGFloat(12) //Define the space between each cell
                let leftRightMargin = CGFloat(20) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(5) //The total number of columns you want
                width = (portraitScreenWidth - CGFloat((leftRightMargin * 2) + (numColumns - 1)*cellSpacing)) / numColumns
                height = contentPartnerAvailable ? (portraitImageRatio  * width ) + 50 : (portraitImageRatio  * width )
            } else {
                let cellSpacing = CGFloat(12) //Define the space between each cell
                let leftRightMargin = CGFloat(20) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(3) //The total number of columns you want
                width = (portraitScreenWidth - CGFloat((leftRightMargin * 2) + (numColumns - 1)*cellSpacing)) / numColumns
                height = contentPartnerAvailable ? (portraitImageRatio  * width ) + 50 : (portraitImageRatio  * width )
            }
            print("Width and height ####\(width) , \(height)")
            return CGSize(width: width, height: height)
        }
        var numColumns: CGFloat = 0.0
        var width: CGFloat = 0.0
        var height: CGFloat = 0.0
        var isPotrait = true
        var imageSizeWidth: CGFloat = 0.0
        var imageSizeHeight: CGFloat = 0.0
        let url = URL(string: imageUrl)
        let nsd = NSData(contentsOf: url!)
        if nsd != nil {
            let image = UIImage(data: nsd! as Data)
            imageSizeWidth = (image?.size.width) ?? 0.0
            imageSizeHeight = (image?.size.height) ?? 0.0
            if(((imageSizeWidth) / (imageSizeHeight)) < 1){
                
                isPotrait = true
            }
            else{
                isPotrait = false
            }
        } else {
            let image = UIImage(named: "logo")
            imageSizeWidth = (image?.size.width) ?? 170
            imageSizeHeight = (image?.size.height) ?? 95

            if(((imageSizeWidth) / (imageSizeHeight)) < 1){
                isPotrait = true
            }
            else{
                isPotrait = false
            }
        }
        if isPotrait {
            if UIDevice.current.userInterfaceIdiom == .pad {
                let cellSpacing = CGFloat(12) //Define the space between each cell
                let leftRightMargin = CGFloat(20) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(5) //The total number of columns you want
                width = (portraitScreenWidth - CGFloat((leftRightMargin * 2) + (numColumns - 1)*cellSpacing)) / numColumns
                height = contentPartnerAvailable ? (portraitImageRatio  * width ) + 50 : (portraitImageRatio  * width )
            } else {
                let cellSpacing = CGFloat(12) //Define the space between each cell
                let leftRightMargin = CGFloat(20) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(3) //The total number of columns you want
                width = (portraitScreenWidth - CGFloat((leftRightMargin * 2) + (numColumns - 1)*cellSpacing)) / numColumns
                if targetName == "Dambe Warriors"{
//                    return CGSize(width: cellWidth , height: (cellWidth * 1.5) + 50)
                    //return CGSize(width: 120, height: 210)
                    height =  (portraitImageRatio  * width ) + 50
                } else {
                    height = contentPartnerAvailable ? (portraitImageRatio  * width ) + 50 : (portraitImageRatio  * width )
                }
            }
        } else {
            //Landscape
            if UIDevice.current.userInterfaceIdiom == .phone || UIDevice.current.deviceType == .notAvailable {
                let cellSpacing = CGFloat(12) //Define the space between each cell
                let leftRightMargin = CGFloat(20) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(2) //The total number of columns you want
                width = (portraitScreenWidth - CGFloat((leftRightMargin * 2) + (numColumns - 1)*cellSpacing)) / numColumns
                height = contentPartnerAvailable ? (landScapeImageRatio  * width ) + 50 : (landScapeImageRatio  * width )
            } else {
                let cellSpacing = CGFloat(12) //Define the space between each cell
                let leftRightMargin = CGFloat(20) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(2) //The total number of columns you want
                width = (portraitScreenWidth - CGFloat((leftRightMargin * 2) + (numColumns - 1)*cellSpacing)) / numColumns
                height = contentPartnerAvailable ? (landScapeImageRatio  * width ) + 50 : (landScapeImageRatio  * width )
            }
            if UIDevice.current.userInterfaceIdiom == .pad {
                let cellSpacing = CGFloat(12) //Define the space between each cell
                let leftRightMargin = CGFloat(20) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(3) //The total number of columns you want
                width = (portraitScreenWidth - CGFloat((leftRightMargin * 2) + (numColumns - 1)*cellSpacing)) / numColumns
                height = contentPartnerAvailable ? (landScapeImageRatio  * width ) + 50 : (landScapeImageRatio  * width )
            }
        }
     return CGSize(width: width, height: height)
    }
}
