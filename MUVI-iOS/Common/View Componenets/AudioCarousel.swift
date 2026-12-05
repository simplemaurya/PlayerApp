//
//  AudioCarousel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 11/01/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit

public protocol AudioCarouselDelegate {
    func didSelectCarouselView(_ view:AudioCarousel, _ index:Int)
    func callBackFirstDisplayView(_ imageView:UIImageView, _ url:[String], _ index:Int)
    func downloadImages(_ url:String, _ index:Int)
    func moveToRight(_ scrollType:String)
    func repeatSameTrack()
}

let audioNeedDownload = "http"

public class AudioCarousel: UIView,UIScrollViewDelegate {
    public var delegate: AudioCarouselDelegate?
    public var scrollTotheIndexNo = 0
   
    public var images = [UIImage]()
    var codeExecuted = false
    public enum direction: Int {
        case left = -1, none, right
    }
    public enum pageControlPosition:Int {
        case top = 0, center = 1, bottom = 2, topLeft = 3, bottomLeft = 4, topRight = 5, bottomRight = 6
    }
    public enum displayModel:Int {
        case full = 0, halfFull = 1
    }
    
    //MARK:- private property
    private var scrollView:UIScrollView!
    private var describedLabel:UILabel!
    private var layerView:UIView!
    private var pageControl:UIPageControl!
    var beforeImageView:UIImageView!
    var currentImageView:UIImageView!
    var afterImageView:UIImageView!
    public  var currentIndex:NSInteger!
    private var describedString = [String]()
    private var timer:Timer?
    private var defaultImg:String?
    private var timerInterval:Double?
    private var indicatorPosition:pageControlPosition = pageControlPosition.bottom
    private var carouselMode:displayModel = displayModel.full
    
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var defaultimgIndex = [Int]()
    
    override public init(frame: CGRect) {
        super.init(frame: frame)
        initWithScrollView()
        initWithImageView()
        initWithLayerView()
        initWithLabel()
        initWithPageControl()
        initWithGestureRecognizer()
        setNeedsDisplay()
    }
    
    override public func layoutSubviews() {
        super.layoutSubviews()
        setScrollViewFrame()
        setImageViewFrame()
        setLayerViewFrame()
        setLabelFrame()
        setPageControlFrame()
    }
    
    //MARK:- Interface Builder(Xib,StoryBoard)
    override public func awakeFromNib() {
        super.awakeFromNib()
        initWithScrollView()
        initWithImageView()
        initWithLayerView()
        initWithLabel()
        initWithPageControl()
        initWithGestureRecognizer()
        setNeedsDisplay()
    }
    
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        //fatalError("init(coder:) has not been implemented")
    }
    
    //MARK:- initialize method
    fileprivate func initWithScrollView() {
        scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.isPagingEnabled = true
        scrollView.bounces = false
        scrollView.delegate = self
        addSubview(scrollView)
    }
    
    fileprivate func initWithLayerView() {
        layerView = UIView()
        layerView.backgroundColor = UIColor.black
        layerView.alpha = 0.6
        scrollView.addSubview(layerView)
    }
    
    fileprivate func initWithLabel() {
        describedLabel = UILabel()
        describedLabel.textAlignment = NSTextAlignment.left
        describedLabel.font = UIFont.boldSystemFont(ofSize: 18)
        describedLabel.numberOfLines = 2
        describedLabel.textColor = UIColor.white
        layerView.addSubview(describedLabel)
    }
    
    fileprivate func initWithPageControl() {
        pageControl = UIPageControl()
        pageControl.hidesForSinglePage = true
        pageControl.currentPageIndicatorTintColor = UIColor.white
        pageControl.pageIndicatorTintColor = UIColor.gray
        addSubview(pageControl)
    }
    fileprivate func initWithImageView() {
        beforeImageView = UIImageView()
        currentImageView = UIImageView()
        afterImageView = UIImageView()
        beforeImageView.contentMode = UIView.ContentMode.scaleToFill
        currentImageView.contentMode = UIView.ContentMode.scaleToFill
        afterImageView.contentMode = UIView.ContentMode.scaleToFill
        beforeImageView.clipsToBounds = true
        currentImageView.clipsToBounds = true
        currentImageView.backgroundColor = UIColor.placeHolderColor()
        afterImageView.clipsToBounds = true
        scrollView.addSubview(beforeImageView)
        scrollView.addSubview(currentImageView)
        scrollView.addSubview(afterImageView)
        
    }
    
    fileprivate func initWithGestureRecognizer() {
        let singleFinger = UITapGestureRecognizer(target: self, action: #selector(didSelectImageView(_:)))
        addGestureRecognizer(singleFinger)
    }
    
    fileprivate func initWithData(_ paths:[String],_ describedTitle:[String]) {
        currentIndex = 0
        images.removeAll()
        images.reserveCapacity(paths.count)
        
        //default image
        for _ in 0..<paths.count {
            images.append(UIImage(named: "default-aod-img") ?? UIImage())
        }
      
        //get all image
        defaultimgIndex.removeAll()
        for i in 0..<paths.count {
          if self.appd.isComingFromOffline{
            if paths[i].contains("defaultimg"){
              defaultimgIndex.append(i)
              images[i] = UIImage(named: paths[i]) ?? UIImage()
            }else{
              let imageURL = URL(fileURLWithPath: paths[i])
              images[i] = UIImage(contentsOfFile: imageURL.path) ?? UIImage()
            }
          }else{
            if paths[i].contains(needDownload) {
              downloadImages(paths[i], i)
            } else {
              defaultimgIndex.append(i)
              images[i] = UIImage(named: paths[i]) ?? UIImage()
            }
          }
        }
       
        //get all describeString
        var copyDescribedTitle:[String] = describedTitle
        if describedTitle.count < paths.count {
            let count = paths.count - describedTitle.count
            for _ in 0..<count {
                copyDescribedTitle.append("")
            }
        }
        describedString = copyDescribedTitle
    }
    
    
    //MARK:- frame method
    fileprivate func setScrollViewFrame() {
        scrollView.contentInset = UIEdgeInsets.zero
        scrollView.frame = CGRect.init(x: 0, y: 0, width: frame.size.width, height: frame.size.height)
        scrollView.contentSize = CGSize.init(width: frame.size.width * 5, height:0)
        scrollView.contentOffset = CGPoint.init(x: frame.size.width * 2, y: 0)
        scrollView.isScrollEnabled = false
        
        let view = UIView(frame: scrollView.bounds)
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isUserInteractionEnabled = true
        scrollView.addSubview(view)
        
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(handleGesture))
        swipeLeft.direction = .left
        view.addGestureRecognizer(swipeLeft)
           
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(handleGesture))
        swipeRight.direction = .right
        view.addGestureRecognizer(swipeRight)
    }
    
    @objc func handleGesture(gesture: UISwipeGestureRecognizer) -> Void {
        let repeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
        let shuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
        
        if repeatMode == .one {
            delegate?.repeatSameTrack()
            return
        }
        
        if images.count > 1 {
            if gesture.direction == .right {
                //audioModel.scrollTrack("right")
                
                if self.appd.currentIndex > 0 {
                    delegate?.moveToRight("right")
                }
                else if self.appd.currentIndex == 0 && (shuffleMode == .on || repeatMode == .all) {
                    delegate?.moveToRight("right")
                }
            }
            else if gesture.direction == .left {
                //audioModel.scrollTrack("left")

                if self.appd.currentIndex != images.count-1 {
                   delegate?.moveToRight("left")
                }
                else if self.appd.currentIndex == images.count-1 && (shuffleMode == .on || repeatMode == .all) {
                    delegate?.moveToRight("left")
                }
            }
        }
    }
    
    fileprivate func setLayerViewFrame() {
        
        layerView.frame = CGRect.init(x: 0 , y: scrollView.frame.size.height - 80, width: scrollView.frame.size.width * 5, height: 80)
        layerView.isUserInteractionEnabled = false
    }
    
    fileprivate func setImageViewFrame() {
        
        switch carouselMode {
        case .full:
            beforeImageView.frame = CGRect.init(x: scrollView.frame.size.width, y: 0, width: scrollView.frame.size.width, height: scrollView.frame.size.height)
            currentImageView.frame = CGRect.init(x: scrollView.frame.size.width * 2, y: 0, width: scrollView.frame.size.width , height: scrollView.frame.size.height)
            afterImageView.frame = CGRect.init(x: scrollView.frame.size.width * 3, y: 0, width: scrollView.frame.size.width, height: scrollView.frame.size.height)
            break
        case .halfFull:
            handleHalfFullImageViewFrame(false)
            beforeImageView.alpha = 0.6
            afterImageView.alpha = 0.6
            currentImageView.contentMode = .scaleAspectFill
            beforeImageView.contentMode = .scaleAspectFill
            afterImageView.contentMode = .scaleAspectFill
            break
        }
    }
    
    fileprivate func setLabelFrame() {
        
        describedLabel.frame = CGRect.init(x: scrollView.frame.size.width * 2 + 10 , y: layerView.frame.size.height - 75, width: scrollView.frame.size.width - 20, height: 70)
        
    }
    
    
    fileprivate func setPageControlFrame() {
        
        
        switch indicatorPosition {
        case .top:
            pageControl.center = CGPoint.init(x: scrollView.frame.size.width / 2, y: 10)
            break
        case .center:
            pageControl.center = CGPoint.init(x: scrollView.frame.size.width / 2, y: scrollView.frame.size.height / 2)
            break
        case .topLeft:
            pageControl.frame = CGRect.init(x: 8 * images.count, y: 5, width: 0, height: 10)
            break
        case .bottomLeft:
            pageControl.frame = CGRect.init(x: 8 * images.count, y: Int(scrollView.frame.size.height - 10), width: 0, height: 0)
            break
        case .topRight:
            pageControl.frame = CGRect.init(x: Int(scrollView.frame.size.width) - 8 * images.count, y: 5, width: 0, height: 10)
            break
        case .bottomRight:
            pageControl.frame = CGRect.init(x: Int(scrollView.frame.size.width) - 8 * images.count, y: Int(scrollView.frame.size.height - 10), width: 0, height: 0)
            break
        default:
            pageControl.frame = CGRect(x: 0, y: scrollView.frame.size.height - 20, width: scrollView.frame.size.width, height: 20)
            break
        }
    }
    
    //MARK:- set subviews layout method
    public func setCarouselLayout(displayStyle:Int, pageIndicatorPositon:Int, pageIndicatorColor:UIColor?, describedTitleColor:UIColor?, layerColor:UIColor?) {
        
        carouselMode = displayModel.init(rawValue: displayStyle) ?? .full
        indicatorPosition = pageControlPosition.init(rawValue: pageIndicatorPositon) ?? .bottom
        pageControl.currentPageIndicatorTintColor = pageIndicatorColor ?? .white
        describedLabel.textColor = describedTitleColor ?? .white
        layerView.backgroundColor = layerColor ?? .black
        setNeedsLayout()
    }
    
    //MARK:- set subviews show method
    public func setCarouselOpaque(layer:Bool, describedTitle:Bool, pageIndicator:Bool) {
        
        layerView.isHidden = layer
        describedLabel.isHidden = describedTitle
        pageControl.isHidden = pageIndicator
    }
    
    
    //MARK:- set data method
    public func setCarouselData(paths:[String],describedTitle:[String],isAutoScroll:Bool,timer:Double?,defaultImage:String?) {
        
        if paths.count == 0 {
            return
        }
        timerInterval = timer
        defaultImg = defaultImage
        initWithData(paths,describedTitle)
        setImage(paths, self.appd.currentIndex)
        setLabel(describedTitle, currentIndex)
        setScrollEnabled(paths, isAutoScroll)
        
        let shuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
      
        if shuffleMode == .on {
            self.updateCarasoulImageView(paths: paths)
        }
    }
    
    //MARK:- set scroll method
    fileprivate func setScrollEnabled(_ url:[String],_ isAutoScroll:Bool) {
        
        stopAutoScroll()
        //setting auto scroll & more than one
        if isAutoScroll && url.count > 1 {
            scrollView.isScrollEnabled = true
            startAutoScroll()
        } else if url.count == 1 {
            scrollView.isScrollEnabled = false
        }
        else if isAutoScroll == false{
           scrollView.isScrollEnabled = true
            
        }
    }
    
    //MARK:- set first display view
    fileprivate func setImage(_ imageUrl:[String], _ curIndex:NSInteger) {
        if imageUrl.count == 0 {
            return
        }
        
        var beforeIndex = curIndex - 1
        let currentIndex = curIndex
        var afterIndex = curIndex + 1
        if beforeIndex < 0 {
            beforeIndex = imageUrl.count - 1
        }
        if afterIndex > imageUrl.count - 1 {
            afterIndex = 0
        }
        
        //MARK: - NEW CHANGE FOR CARASOUL IMAGE
        beforeImageView.isHidden = true
        currentImageView.isHidden = true
        afterImageView.isHidden = true
        
        //Single part
        if beforeIndex == 0 && currentIndex == 0 && afterIndex == 0 {
            currentImageView.isHidden = false
        }
        //2 audios; selected first audio
        else if beforeIndex == 1 && currentIndex == 0 && afterIndex == 1 {
            currentImageView.isHidden = false
            afterImageView.isHidden = false
        }
        //2 audios; selected second audio
        else if beforeIndex == 0 && currentIndex == 1 && afterIndex == 0 {
            beforeImageView.isHidden = false
            currentImageView.isHidden = false
        }
        //3 audios or more; selected first audio
        else if beforeIndex > afterIndex && currentIndex == 0 && afterIndex == 1 {
            currentImageView.isHidden = false
            afterImageView.isHidden = false
        }
        //3 audios or more; selected between audio
        else if beforeIndex < afterIndex && currentIndex > 0 {
            beforeImageView.isHidden = false
            currentImageView.isHidden = false
            afterImageView.isHidden = false
        }
        //3 audios or more; selected last audio
        else if beforeIndex < currentIndex && currentIndex > 0 && afterIndex == 0 {
            beforeImageView.isHidden = false
            currentImageView.isHidden = false
        }
        
        let shuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
        let repeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
        
        if (imageUrl.count > 1) && (shuffleMode == .on || repeatMode == .all) {
            beforeImageView.isHidden = false
            currentImageView.isHidden = false
            afterImageView.isHidden = false
        }
        
        handleFirstImageView(currentImageView, imageUrl, curIndex)
        
        //more than one
        if imageUrl.count > 1 {
            if self.appd.currentIndex > 0 {
                handleFirstImageView(beforeImageView, imageUrl, beforeIndex)
            }
            else if (self.appd.currentIndex == 0) && (shuffleMode == .on || repeatMode == .all) {
                handleFirstImageView(beforeImageView, imageUrl, beforeIndex)
            }
            
            handleFirstImageView(afterImageView, imageUrl, afterIndex)
        }
        pageControl.numberOfPages = imageUrl.count
        pageControl.currentPage = currentIndex
        layoutSubviews()
        
    }
    
    
    fileprivate func handleFirstImageView(_ imageView:UIImageView,_ imageUrl:[String], _ curIndex:NSInteger) {
        
        delegate?.callBackFirstDisplayView(imageView, imageUrl, curIndex)
    }
    
    fileprivate func setLabel(_ describedTitle:[String], _ curIndex:NSInteger) {
        
        if describedTitle.count == 0 {
            return
        }
        
        describedLabel.text = describedTitle[curIndex]
    }
    
    //MARK:- change display view
    fileprivate func scrollToImageView(_ scrollDirect:direction) {
        if images.count == 0  {
            return
        }
        
        let shuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
        let repeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
       
        switch scrollDirect {
        case .none:
            
            break
        //right direct
        case .right:
            //change ImageView
            // beforeImageView.image = currentImageView.image
            ///MARK:- This condition is used to move the image to particular Index Path
           
             if  self.appd.itemSelected == true{
                 print("$$$ carasoul right 0")
                 
                 self.appd.itemSelected = false
                 Audio.shared.itemSelected = false
               
                 if scrollTotheIndexNo > 0 {
                     beforeImageView.isHidden = false
                     if defaultimgIndex.contains(scrollTotheIndexNo - 1) {
                         beforeImageView.image = UIImage(named: "default-aod-img")
                     }
                     else {
                         beforeImageView.image = images[scrollTotheIndexNo - 1]
                     }
                 }
        
                 if defaultimgIndex.contains(scrollTotheIndexNo) {
                     currentImageView.image = UIImage(named: "default-aod-img")
                 }
                 else {
                     currentImageView.image = images[scrollTotheIndexNo]
                 }
                 
                 if scrollTotheIndexNo >= images.count-1 {
                     //Show next image if repeat all or shuffle is on
                     if shuffleMode == .on || repeatMode == .all {
                         afterImageView.isHidden = false
                     }
                     else {
                         afterImageView.isHidden = true
                     }
                 }
                 
                 if scrollTotheIndexNo + 1 > images.count - 1 {
                     if defaultimgIndex.contains(0) {
                         afterImageView.image = UIImage(named: "default-aod-img")
                     }
                     else {
                         afterImageView.image = images[0]
                     }
                 }
                 else {
                     if defaultimgIndex.contains(scrollTotheIndexNo + 1) {
                         afterImageView.image = UIImage(named: "default-aod-img")
                     }
                     else {
                         afterImageView.image = images[scrollTotheIndexNo + 1]
                     }
                 }
                
                 currentIndex = scrollTotheIndexNo
                 
             }
             else{
                 print("$$$ carasoul right 1")
                 
                 beforeImageView.isHidden = false
                 beforeImageView.image = currentImageView.image
                 
                 if defaultimgIndex.contains(scrollTotheIndexNo) {
                     currentImageView.image = UIImage(named: "default-aod-img")
                 }
                 else {
                     currentImageView.image = images[scrollTotheIndexNo]
                 }
                 
                 // if (!self.codeExecuted){
                 // self.codeExecuted = true
                 // }
                 
                 if scrollTotheIndexNo + 1 > images.count - 1 {
                     if defaultimgIndex.contains(0) {
                         afterImageView.image = UIImage(named: "default-aod-img")
                     }
                     else {
                         afterImageView.image = images[0]
                     }
                    
                 } else {
                     if defaultimgIndex.contains(scrollTotheIndexNo + 1) {
                         afterImageView.image = UIImage(named: "default-aod-img")
                     }
                     else {
                         afterImageView.image = images[scrollTotheIndexNo + 1]
                     }
                 }
                 
                 //Between audio
                 if  self.appd.currentIndex < images.count - 1 &&  self.appd.currentIndex > 0 {
                     afterImageView.isHidden = false
                     beforeImageView.isHidden = false
                 }
                 //Last audio
                 else if  self.appd.currentIndex == images.count - 1 {
                     if shuffleMode == .on || repeatMode == .all {
                         afterImageView.isHidden = false
                     }
                     else {
                         afterImageView.isHidden = true
                     }
                 }
                 
                 currentIndex = scrollTotheIndexNo
                 
                 //delegate?.moveToRight("right")
                 //objectOfPlayer.posterImageSwipeToRight()
             }
            
            break
        
        //left direct
        case .left:
            print("$$$ carasoul left 0")
            
            //change ImageView
            afterImageView.isHidden = false
            afterImageView.image = currentImageView.image
            
            if defaultimgIndex.contains(scrollTotheIndexNo) {
                currentImageView.image = UIImage(named: "default-aod-img")
            }
            else {
                currentImageView.image = images[scrollTotheIndexNo]
            }
            
            //if (!self.codeExecuted){
            //delegate?.moveToRight("left")
            //self.codeExecuted = true
            //}
            
            if scrollTotheIndexNo - 1 < 0 {
                if defaultimgIndex.contains(images.count - 1) {
                    beforeImageView.image = UIImage(named: "default-aod-img")
                }
                else {
                    beforeImageView.image = images[images.count - 1]
                }
            }
            else {
                if defaultimgIndex.contains(scrollTotheIndexNo - 1) {
                    beforeImageView.image = UIImage(named: "default-aod-img")
                }
                else {
                    beforeImageView.image = images[scrollTotheIndexNo - 1]
                }
            }
             //objectOfPlayer.posterImageSwipeToLeft()
            
            //Between audio
            if  self.appd.currentIndex < images.count - 1 &&  self.appd.currentIndex > 0 {
                afterImageView.isHidden = false
                beforeImageView.isHidden = false
            }
            //First audio
            else if  self.appd.currentIndex == 0 {
                if shuffleMode == .on || repeatMode == .all {
                    beforeImageView.isHidden = false
                }
                else {
                    beforeImageView.isHidden = true
                }
            }
            
            currentIndex = scrollTotheIndexNo
            
            break
        }
        
        //chage Label
        if describedString.count > currentIndex{
            describedLabel.text = describedString[currentIndex]
        }
        else {
            describedLabel.text = describedString[currentIndex - 1]
        }
        
        //
        
        switch carouselMode {
        case .full:
            break
        case .halfFull:
            UIView.animate(withDuration: 0.5, delay: 0.1, options: .curveEaseInOut, animations: {
                self.handleHalfFullImageViewFrame(false)
            }, completion: nil)
            
            break
        }
        
        scrollView.contentOffset = CGPoint.init(x: frame.size.width * 2, y: 0)
    }
    
    //MARK:- set auto scroll
    fileprivate func startAutoScroll() {
        
        timer = Timer()
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName ==  "Starrrt App" {
           timerInterval = 10
        }
        timer = Timer.scheduledTimer(timeInterval: timerInterval ?? 5, target: self, selector: #selector(autoScrollToNextImageView), userInfo: nil, repeats: true)
        
    }
    
    fileprivate func stopAutoScroll() {
        
        timer?.invalidate()
        timer = nil
    }
    
     @objc public func autoScrollToNextImageView() {
        switch carouselMode {
        case .full:
            break
        case .halfFull:
            handleHalfFullImageViewFrame(true)
            break
        }
        scrollView.setContentOffset(CGPoint.init(x: frame.size.width * 3, y: 0), animated: true)
        
    }
    
    @objc public func autoScrollToBeforeImageView() {
        
        switch carouselMode {
        case .full:
            break
        case .halfFull:
            handleHalfFullImageViewFrame(true)
            break
        }
        scrollView.setContentOffset(CGPoint.init(x: frame.size.width * 1, y: 0), animated: true)
        
    }
    
    
    //MARK:- UITapGestureRecognizer
    @objc fileprivate func didSelectImageView(_ sender: UITapGestureRecognizer) {
        delegate?.didSelectCarouselView(self, currentIndex)
    }
    
    
    //MARK:- UIScrollViewDelegate
    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
        
        if images.count == 0  {
            return
        }
        
        let width = scrollView.frame.width
        let currentPage = ((scrollView.contentOffset.x - width / 2) / width) - 1.5
        let scrollDirect = direction.init(rawValue: Int(currentPage))
        
        switch scrollDirect! {
        case .none:
            break
        default:
            handleIndex(scrollDirect!)
            scrollToImageView(scrollDirect!)

            break
        }
        
    }
    
    public func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        
        scrollView.isScrollEnabled = false
//        switch carouselMode {
//        case .full:
//            break
//        case .halfFull:
//            handleHalfFullImageViewFrame(false)
//            break
//        }
//        stopAutoScroll()
    }
    
    
    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        
        if scrollView.panGestureRecognizer.translation(in: scrollView.superview).x > 0.0 {
            print("handle dragging to the right")
        }
        else if scrollView.panGestureRecognizer.translation(in: scrollView.superview).x < 0.0{
            print("handle dragging to the left")
        }
        
        scrollView.isScrollEnabled = true
    }
    
    //MARK:- handle scroll imageview frame
        fileprivate func handleHalfFullImageViewFrame(_ isScroll:Bool) {
            
            switch isScroll {
            case true:
                beforeImageView.frame = CGRect.init(x: scrollView.frame.size.width + 30, y: 0, width: scrollView.frame.size.width - 40, height: scrollView.frame.size.height)
                afterImageView.frame = CGRect.init(x: scrollView.frame.size.width * 3 + 30, y: 0, width: scrollView.frame.size.width - 40, height: scrollView.frame.size.height)
                break
            default:
                beforeImageView.layer.cornerRadius = 4
                beforeImageView.clipsToBounds = true
                currentImageView.layer.cornerRadius = 4
                currentImageView.clipsToBounds = true
                afterImageView.layer.cornerRadius = 4
                afterImageView.clipsToBounds = true
                if UIDevice.current.userInterfaceIdiom == .pad{
                    beforeImageView.frame = CGRect.init(x: scrollView.frame.size.width + 235, y: 40, width: scrollView.frame.size.width - 175, height: scrollView.frame.size.height - 70)
                    currentImageView.frame = CGRect.init(x: scrollView.frame.size.width * 2 + 127, y: 16, width: scrollView.frame.size.width - 175, height: scrollView.frame.size.height)
                    afterImageView.frame = CGRect.init(x: scrollView.frame.size.width * 3 - 60, y: 40, width: scrollView.frame.size.width - 175, height: scrollView.frame.size.height - 70)
                }else{
                    beforeImageView.frame = CGRect.init(x: scrollView.frame.size.width + 225, y: 30, width: scrollView.frame.size.width - 175, height: scrollView.frame.size.height - 50)
                    currentImageView.frame = CGRect.init(x: scrollView.frame.size.width * 2 + 87, y: 8, width: scrollView.frame.size.width - 175, height: scrollView.frame.size.height - 10)
                    afterImageView.frame = CGRect.init(x: scrollView.frame.size.width * 3 - 50, y: 30, width: scrollView.frame.size.width - 175, height: scrollView.frame.size.height - 50)
                }
                
                break
            }
            
           
        }
    
    //MARK:- handle current index
    fileprivate func handleIndex(_ scrollDirect:direction) {
        
        switch scrollDirect {
        case .none:
            break
        case .right:
            currentIndex = currentIndex + 1
            if currentIndex == images.count {
                currentIndex = 0
            }
            break
        case .left:
            currentIndex = currentIndex - 1
            if currentIndex < 0 {
                currentIndex = images.count - 1
            }
            break
        }
        pageControl.currentPage = currentIndex
    }
    
    //MARK:- download all images
    fileprivate func downloadImages(_ url:String, _ index:Int) {
        
        delegate?.downloadImages(url, index)
    }
    
    //MARK:- public control method
    public func startScrollImageView() {
        
        startAutoScroll()
    }
    
    public func stopScrollImageView() {
        
        stopAutoScroll()
    }
    public func startScrolltoImageview(){
        
    }
    
    public func updateCarasoulImageView(paths: [String]) {
        let repeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
        let shuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
       
        if self.appd.currentQueue.count > 1 {
            if shuffleMode == .on {
                if self.appd.currentIndex == 0 {
                    self.beforeImageView.isHidden = false
                }
                else if self.appd.currentIndex == self.appd.currentQueue.count - 1 {
                    self.afterImageView.isHidden = false
                }
                
                handleFirstImageView(self.beforeImageView, paths, self.getShuffledIndex().prev)
                handleFirstImageView(self.afterImageView, paths, self.getShuffledIndex().next)
            }
            else {
                setImage(paths, self.appd.currentIndex)
            }
        }
    }
    
}

extension AudioCarouselDelegate {
    func didSelectCarouselView(_ view:AudioCarousel, _ index:Int) {
    }
    
    func callBackFirstDisplayView(_ imageView:UIImageView, _ url:[String], _ index:Int) {
    }
    func moveToRight(_ scrollType:String){
        
    }
}

extension AudioCarousel {
    func getShuffledIndex() -> (current: Int, prev: Int, next: Int) {
        if Audio.shared.nextShuffleSet.count > 1 {
            let shuffleIndex:Int = indexOfValue(in: Audio.shared.nextShuffleSet, value: self.appd.currentIndex) ?? 0
            let shuffleArrayLoop = loopAround(array: Audio.shared.nextShuffleSet, currentIndex: shuffleIndex)
            return (shuffleArrayLoop.current, shuffleArrayLoop.prev, shuffleArrayLoop.next)
        }
        
        return(0, 0, 0)
    }
}
