//
//  ImageSize+CoreDataClass.swift
//  Vishwam.tv
//
//  Created by Muvi on 20/10/20.
//  Copyright © 2020 Muvi. All rights reserved.
//
//

import Foundation
import CoreData

@objc(ImageSize)
public class ImageSize: NSManagedObject {
    
    class var context : NSManagedObjectContext{
        return CacheOperation.standard.persistentContainer.viewContext
    }
    
    public class func getImageSize(with name: String) -> CGSize {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "ImageSize")
        fetchRequest.predicate = NSPredicate(format: "apiName == %@", name)
        do{
            let cacheImageSizeArr = try context.fetch(fetchRequest) as! [ImageSize]
            
            if cacheImageSizeArr.count > 0 {
                
                let width = cacheImageSizeArr[0].imageWidth
                let height = cacheImageSizeArr[0].imageHeight
            
                return CGSize(width: CGFloat(width), height: CGFloat(height))
            }
            
        }catch{
            print("Error in Data fetching")
        }
        return CGSize(width: 170, height: 95)
    }
    
    public class func saveImageSize(with name: String, size: CGSize){
        if isSizeAvailable(with: name) {
            // update
            updateImageSize(with: name, size: size)
            
        } else {
            let cacheImgSize = NSEntityDescription.insertNewObject(forEntityName: "ImageSize", into: context) as! ImageSize
            cacheImgSize.apiName = name
            cacheImgSize.imageWidth = Float(size.width)
            cacheImgSize.imageHeight = Float(size.height)
        }
        context.saveContext()
    }

    public class func isSizeAvailable(with name: String) -> Bool {
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "ImageSize")
        fetchRequest.predicate = NSPredicate(format: "apiName == %@", name)

        do{
            let cacheData = try context.fetch(fetchRequest) as! [ImageSize]
            
            if cacheData.count > 0 {
                return true
            }
        }catch{
            print("Error in Data fetching")
        }
        
        return false
    }
    
    fileprivate class func updateImageSize(with name: String, size: CGSize){
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "ImageSize")
        do{
            if let result = try context.fetch(fetchRequest) as? [ImageSize] {
                for object in result {
                    if object.apiName == name {
                        object.imageWidth = Float(size.width)
                        object.imageHeight = Float(size.height)
                    }
                }
            }
            context.saveContext()
        }
        catch{
            print("Error in Data fetching")
        }
    }
    
}
