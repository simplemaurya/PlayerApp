//
//  UIFont.swift
//  Vishwam.tv
//
//  Created by Muvi on 27/09/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
extension UIFont
{
    
    class func pendinglable() -> UIFont
    {
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            return UIFont(name: "Roboto-Bold", size: 20)!
        }else{
            return UIFont(name: "Roboto-Bold", size: 18)!
        }
        
    }
    class func headerlable() -> UIFont
    {
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            return UIFont(name: "Roboto-Bold", size: 20)!
        }else{
            return UIFont(name: "Roboto-Bold", size: 18)!
        }
        
    }
    
    class func btnSignIn() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 16)! //Arial-Bold
    }
    
    //Appstorecollectionview page
    class func btnViewAll() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 15)!
    }
    class func navBarFont() -> UIFont
    {
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            return UIFont(name: "ROBOTO-REGULAR", size: 20)! //-Bold
        }
        else
        {
            return UIFont(name: "ROBOTO-REGULAR", size: 17)! //-Bold
        }
        
    }
    
    class func lblNormal() -> UIFont
    {
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            return UIFont(name: "ROBOTO-REGULAR", size: 19)!
        }else{
            return UIFont(name: "ROBOTO-REGULAR", size: 14)!
        }
        
    }
    class func filterlblNormal() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 17)!//14
    }

    class func lblBold() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 14)!//14 //-Bold
    }

    class func btnReview() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 16)!//14
    }
    
    class func optionMenu() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 16)!//14
    }
    
    class func btnCancel() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 16)!//14 -Bold
    }
    
    //Appstorecollection view page
    class func lblHeader() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 16)!//14 -Bold
    }
    
    //Appstorecollection view page
    class func btnTitleLabel() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 16)! //-Bold
    }
    class func regidter_btn() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 20)! //-Bold
    }
    
    //CastViewController
    class func castName() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 15)! //-Bold
    }
    class func btnCastCrew() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 15)!
    }

    //CastViewController
    class func castText() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 10)! //-Bold
    }

    //DetailsPage
    class func subtitleLabel() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 17)! //-Bold
    }
    
    //DetailsPage
    class func trailerButton() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 15)! //-Bold
    }

    //DetailsPage
    class func showLabel() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 15)! //-Bold
    }

    
    class func genereLabel() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 15)! //-Bold
    }

    class func textSeason() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 16)! //-Bold
    }

    //DetailsPage
    class func ratingFont() -> UIFont
    {
        return UIFont(name: "ROBOTO-REGULAR", size: 15)!
    }


    class func normalText() -> UIFont
    {
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            return UIFont(name: "ROBOTO-REGULAR", size: 20)!
        }
        else
        {
            return UIFont(name: "ROBOTO-REGULAR", size: 17)!
        }
        
    }

    
}
