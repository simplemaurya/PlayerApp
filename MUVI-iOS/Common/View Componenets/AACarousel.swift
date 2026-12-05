//
//  AACarousel.swift
//  AACarousel
//
//  Created by Alan on 2017/6/11.
//  Copyright © 2017年 Alan. All rights reserved.
//

import UIKit

public protocol AACarouselDelegate {
    func didSelectCarouselView(_ view:AACarousel, _ index:Int)
    func callBackFirstDisplayView(_ imageView:UIImageView, _ url:[String], _ index:Int)
    func downloadImages(_ url:String, _ index:Int)
    func didSelectButtonOnBanner(_ view:AACarousel, _ index:Int)
    func bannerAction(index: Int, bannerType: VDType)
}

let needDownload = "http"

public class AACarousel: UIView,UIScrollViewDelegate {
    
    public var delegate:AACarouselDelegate?
    public var images = [UIImage]()
    public var scrollTotheIndexNo = 0
    public enum direction: Int {
        case left = -1, none, right
    }
    public enum pageControlPosition:Int {
        case top = 0, center = 1, bottom = 2, topLeft = 3, bottomLeft = 4, topRight = 5, bottomRight = 6
    }
    public enum displayModel:Int {
        case full = 0, halfFull = 1
    }
    
    var getCurrentIndex: ((Int) -> ())?
    
    //MARK:- private property
    private var buttomViewonBanner: UIView!
    private var buttonOnBanner : UIButton!
    private var buttonTitleString = [String]()
    private var scrollView:UIScrollView!
    private var describedLabel:UILabel!
    private var layerView:UIView!
    private var pageControl:UIPageControl!
    private var beforeImageView:UIImageView!
    private var currentImageView:UIImageView!
    private var afterImageView:UIImageView!
    public var currentIndex:NSInteger!
    private var describedString = [String]()
    private var timer:Timer?
    private var defaultImg:String?
    private var timerInterval:Double?
    private var indicatorPosition:pageControlPosition = pageControlPosition.bottom
    private var carouselMode:displayModel = displayModel.full
    
    // Banner Redirection
    var bannerDetails = [VDBannerDetailsModel]()
    var previousIndex = 0
    
    override public init(frame: CGRect) {
        super.init(frame: frame)
        
        initWithScrollView()
        initWithImageView()
        initWithLayerView()
        initWithLabel()
        initWithPageControl()
        initWithButtomViewonBanner()
       // initWithGestureRecognizer()
        setNeedsDisplay()
        
    }
    
    override public func layoutSubviews() {
        super.layoutSubviews()
        setButtomViewonBannerFrame()
        setScrollViewFrame()
        setImageViewFrame()
        setLayerViewFrame()
        setLabelFrame()
        setButtonFrame()
        setPageControlFrame()
        
        
    }
    
    //MARK:- Interface Builder(Xib,StoryBoard)
    override public func awakeFromNib() {
        super.awakeFromNib()
        initWithButtomViewonBanner()
        initWithScrollView()
        initWithImageView()
        initWithLayerView()
        initWithLabel()
        initWithButton()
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
    fileprivate func initWithButtomViewonBanner() {
           
           buttomViewonBanner = UIView()
           buttomViewonBanner.alpha = 1.0
           addSubview(buttomViewonBanner)
       }
       
    fileprivate func initWithLayerView() {
        
        layerView = UIView()
        layerView.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        layerView.alpha = 1.0
//        scrollView.addSubview(layerView)
    }
    
    
    fileprivate func initWithLabel() {
        
        
        describedLabel = UILabel()
        describedLabel.textAlignment = NSTextAlignment.left
        describedLabel.font = UIFont.lblNormal().withSize(14)
        describedLabel.numberOfLines = 2
        describedLabel.textColor = UIColor.bannerTextColor()
        layerView.addSubview(describedLabel)
        
       
    }
    // MARK: - set up button on banner
    fileprivate func initWithButton() {
        
        buttonOnBanner = UIButton()
        buttonOnBanner.titleLabel?.font = UIFont.lblNormal().withSize(15)
        buttonOnBanner.titleLabel?.textColor = UIColor.buttonTextColor()
        buttonOnBanner.backgroundColor = UIColor.buttonColor().withAlphaComponent(0.7)
        buttonOnBanner.addTarget(self, action: #selector(buttonTapped(sender:)) , for: .touchUpInside)
        
        addSubview(buttonOnBanner)
        //self.currentImageView.bringSubviewToFront(buttonOnBanner)
    }
    @objc func buttonTapped(sender: UIButton){
        print("button tapped")
        delegate?.didSelectButtonOnBanner(self, currentIndex)
    }

    fileprivate func initWithPageControl() {
        
        pageControl = UIPageControl()
        pageControl.hidesForSinglePage = true
        pageControl.currentPageIndicatorTintColor = UIColor.white
        pageControl.pageIndicatorTintColor = UIColor.gray
        if #available(iOS 14.0, *) {
            pageControl.backgroundStyle = .automatic
        } else {
            // Fallback on earlier versions
        }
        addSubview(pageControl)
    }
    
    fileprivate func initWithImageView() {
        
        beforeImageView = UIImageView()
        currentImageView = UIImageView()
        afterImageView = UIImageView()
        beforeImageView.contentMode = .scaleAspectFill
        currentImageView.contentMode = .scaleAspectFill
        afterImageView.contentMode = .scaleAspectFill
        beforeImageView.clipsToBounds = true
        currentImageView.clipsToBounds = true
        afterImageView.clipsToBounds = true
        scrollView.addSubview(beforeImageView)
        scrollView.addSubview(currentImageView)
        scrollView.addSubview(afterImageView)
        
        
        beforeImageView.isUserInteractionEnabled = true
        currentImageView.isUserInteractionEnabled = true
        afterImageView.isUserInteractionEnabled = true
        
        // Banner Redirection
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.bannerImgTapped))
        tapGesture.numberOfTapsRequired = 1
        currentImageView.addGestureRecognizer(tapGesture)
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
            images.append(UIImage(named: defaultImg ?? "") ?? UIImage())
        }
        
        //get all image
        for i in 0..<paths.count {
            if paths[i].contains(needDownload) {
                downloadImages(paths[i], i)
            } else {
                images[i] = UIImage(named: paths[i]) ?? UIImage()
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
    fileprivate func initWithButtonData(_ paths:[String],_ buttonTitle:[String]) {
        
        currentIndex = 0
        images.removeAll()
        images.reserveCapacity(paths.count)
        
        //default image
        for _ in 0..<paths.count {
            images.append(UIImage(named: defaultImg ?? "") ?? UIImage())
        }
        
        //get all image
        for i in 0..<paths.count {
            if paths[i].contains(needDownload) {
                downloadImages(paths[i], i)
            } else {
                images[i] = UIImage(named: paths[i]) ?? UIImage()
            }
        }
        
        //get all describeString
        var copyButtonTitle:[String] = buttonTitle
        if buttonTitle.count < paths.count {
            let count = paths.count - buttonTitle.count
            for _ in 0..<count {
                copyButtonTitle.append("")
            }
        }
        
        buttonTitleString = copyButtonTitle
    }
    
    //MARK:- frame method
    
    fileprivate func setButtonFrame() {
        
        if UIDevice.current.userInterfaceIdiom == .pad{
        buttonOnBanner.frame = CGRect(x: 0, y: 0, width: buttonOnBanner.intrinsicContentSize.width, height: 40)
        }
        else
        {
        buttonOnBanner.frame = CGRect(x: 0, y: 0, width: buttonOnBanner.intrinsicContentSize.width, height: 30)

        }
        
        buttonOnBanner.center = CGPoint(x: self.currentImageView.frame.size.width - 50, y: self.currentImageView.frame.size.height - 30)
        //        buttonOnBanner.sizeToFit()
        buttonOnBanner.layer.cornerRadius = 3.0
        buttonOnBanner.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 3.0, bottom: 5.0, right: 3.0)
        // self.currentImageView.addSubview(buttonOnBanner)
        
    }
    //MARK:- frame method
      
      fileprivate func setButtomViewonBannerFrame() {
          
          if UIDevice.current.userInterfaceIdiom == .pad{
          buttomViewonBanner.frame = CGRect(x: 0, y: 0, width:scrollView.frame.size.width , height: 2)
          }
          else
          {
          buttomViewonBanner.frame = CGRect(x: 0, y: 0, width: scrollView.frame.size.width, height: 2)

          }
          
//          buttonOnBanner.center = CGPoint(x: self.currentImageView.frame.size.width - 50, y: self.currentImageView.frame.size.height - 30)
//          //        buttonOnBanner.sizeToFit()
//          buttonOnBanner.layer.cornerRadius = 3.0
         // buttomViewonBanner.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 3.0, bottom: 5.0, right: 3.0)
          // self.currentImageView.addSubview(buttonOnBanner)
          
      }
    fileprivate func setScrollViewFrame() {
        
        scrollView.contentInset = UIEdgeInsets.zero
        scrollView.frame = CGRect.init(x: 0, y: 0, width: frame.size.width, height: frame.size.height)
        scrollView.contentSize = CGSize.init(width: frame.size.width * 5, height:0)
        scrollView.contentOffset = CGPoint.init(x: frame.size.width * 2, y: 0)
        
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
        
        describedLabel.frame = CGRect.init(x: scrollView.frame.size.width * 2 + 10 , y: layerView.frame.size.height - 80, width: scrollView.frame.size.width - 20, height: 70)
        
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
            pageControl.frame = CGRect(x: 0, y: scrollView.frame.size.height - 20, width: scrollView.frame.size.width, height: 20)
            break
        case .topRight:
            pageControl.frame = CGRect.init(x: Int(scrollView.frame.size.width) - 8 * images.count, y: 5, width: 0, height: 10)
            break
        case .bottomRight:
            pageControl.frame = CGRect.init(x: Int(scrollView.frame.size.width) - 8 * images.count, y: Int(scrollView.frame.size.height - 10), width: 0, height: 0)
            break
        default:
            pageControl.frame = CGRect(x: 0, y: scrollView.frame.size.height - 20, width: scrollView.frame.size.width, height: 20)
            pageControl.center = CGPoint.init(x: scrollView.frame.size.width / 2, y: scrollView.frame.size.height - 25)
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
    public func setCarouselOpaque(_ layer: Bool = false ,describedTitle:Bool, pageIndicator:Bool) {
        layerView.isHidden = layer
        describedLabel.isHidden = describedTitle
        pageControl.isHidden = pageIndicator
    }
    
    
    //MARK:- set data method
    public func setCarouselData(paths:[String],describedTitle:[String],isAutoScroll:Bool,timer:Double?,defaultImage:String?,buttonTitle:[String]) {
        
        if paths.count == 0 {
            return
        }
        timerInterval = timer
        defaultImg = defaultImage
        initWithButtonData(paths,buttonTitle)
        initWithData(paths,describedTitle)
        setImage(paths, currentIndex, "testing banner")
        setLabel(describedTitle, currentIndex)
        setButton(buttonTitle,currentIndex)
        setScrollEnabled(paths, isAutoScroll)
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
    }
    
    //MARK:- set first display view
    fileprivate func setImage(_ imageUrl:[String], _ curIndex:NSInteger, _ bannerText:String) {
        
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
        
        handleFirstImageView(currentImageView, imageUrl, curIndex)
        //more than one
        if imageUrl.count > 1 {
            handleFirstImageView(beforeImageView, imageUrl, beforeIndex)
            handleFirstImageView(afterImageView, imageUrl, afterIndex)
        }
        pageControl.numberOfPages = imageUrl.count
        pageControl.currentPage = currentIndex
        layoutSubviews()
    }
    
    fileprivate func handleFirstImageView(_ imageView:UIImageView,_ imageUrl:[String], _ curIndex:NSInteger) {
        self.setBannerElements(imageView, curIndex)
        delegate?.callBackFirstDisplayView(imageView, imageUrl, curIndex)
    }
    
    fileprivate func setLabel(_ describedTitle:[String], _ curIndex:NSInteger) {
        
        if describedTitle.count == 0 {
            return
        }
        if describedTitle[curIndex] == "" {
            layerView.isHidden = true
            describedLabel.isHidden = true
        }
        else{
            layerView.isHidden = false
            describedLabel.isHidden = false
        }
        describedLabel.text = describedTitle[curIndex]
    }
    
    fileprivate func setButton(_ buttonTitle:[String], _ curIndex:NSInteger) {
        
        if buttonTitle.count == 0 {
            buttonOnBanner.isHidden = true
            return
        }
        if buttonTitle[curIndex] == "" || buttonTitle[curIndex] == nil{
            buttonOnBanner.isHidden = true
        }else{
            buttonOnBanner.isHidden = false
            buttonOnBanner.setTitle(" "
                + buttonTitle[curIndex] + " ", for: .normal)
            //buttonOnBanner.sizeToFit()
            //buttonOnBanner.intrinsicContentSize.width
            if UIDevice.current.userInterfaceIdiom == .pad{
                   buttonOnBanner.frame = CGRect(x: 0, y: 0, width: buttonOnBanner.intrinsicContentSize.width, height: 40)
                   }
                   else
                   {
                   buttonOnBanner.frame = CGRect(x: 0, y: 0, width: buttonOnBanner.intrinsicContentSize.width, height: 30)

                   }
            buttonOnBanner.center = CGPoint(x: self.currentImageView.frame.size.width - 50, y: self.currentImageView.frame.size.height - 30)
            buttonOnBanner.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 3.0, bottom: 5.0, right: 3.0)
            buttonOnBanner.layer.cornerRadius = 3.0
            
        }
        
        
    }
    
    //MARK:- change display view
    fileprivate func scrollToImageView(_ scrollDirect:direction) {
        
        if images.count == 0  {
            return
        }
        
        switch scrollDirect {
        case .none:
            
            break
        //right direct
        case .right:
            //change ImageView
            beforeImageView.image = currentImageView.image
            self.setBannerElements(beforeImageView, self.previousIndex)
            
            currentImageView.image = images[currentIndex]
            self.setBannerElements(currentImageView, currentIndex)
            
            if currentIndex + 1 > images.count - 1 {
                afterImageView.image = images[0]
                self.setBannerElements(afterImageView, 0)
            } else {
                afterImageView.image = images[currentIndex + 1]
                self.setBannerElements(afterImageView, currentIndex + 1)
            }
            break
        //left direct
        case .left:
            //change ImageView
            afterImageView.image = currentImageView.image
            self.setBannerElements(afterImageView, previousIndex)
            
            currentImageView.image =  images[currentIndex]
            self.setBannerElements(currentImageView, currentIndex)
            
            if currentIndex - 1 < 0 {
                beforeImageView.image = images[images.count - 1]
                self.setBannerElements(beforeImageView, images.count - 1)
            }else {
                beforeImageView.image = images[currentIndex - 1]
                self.setBannerElements(beforeImageView, currentIndex - 1)
            }
            break
        }
         //chage Label
       if describedString[currentIndex] == ""{
           layerView.isHidden = true
           describedLabel.isHidden = true
       }else{
           layerView.isHidden = false
           describedLabel.isHidden = false
       }
        describedLabel.text = describedString[currentIndex]
        if buttonTitleString[currentIndex] == "" || buttonTitleString[currentIndex] == nil{
            buttonOnBanner.isHidden = true
        }else{
            buttonOnBanner.isHidden = false
            buttonOnBanner.setTitle(" " + buttonTitleString[currentIndex] + " ", for: .normal)
            if UIDevice.current.userInterfaceIdiom == .pad{
                   buttonOnBanner.frame = CGRect(x: 0, y: 0, width: buttonOnBanner.intrinsicContentSize.width, height: 40)
                   }
                   else
                   {
                   buttonOnBanner.frame = CGRect(x: 0, y: 0, width: buttonOnBanner.intrinsicContentSize.width, height: 30)

                   }
            buttonOnBanner.center = CGPoint(x: self.currentImageView.frame.size.width - 50, y: self.currentImageView.frame.size.height - 30)
            buttonOnBanner.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 3.0, bottom: 5.0, right: 3.0)
            buttonOnBanner.layer.cornerRadius = 3.0
            //buttonOnBanner.titleLabel?.adjustsFontSizeToFitWidth = true
        }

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
    
    @objc fileprivate func autoScrollToNextImageView() {
        
        switch carouselMode {
        case .full:
            break
        case .halfFull:
            handleHalfFullImageViewFrame(true)
            break
        }
        scrollView.setContentOffset(CGPoint.init(x: frame.size.width * 3, y: 0), animated: true)
        
    }
    
    @objc fileprivate func autoScrollToBeforeImageView() {
        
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
        let scrollDirect = direction.init(rawValue: Int(currentPage)) //direction.init(rawValue: Int(currentPage))
        
        switch scrollDirect ?? .none {
        case .none:
            break
        default:
            handleIndex(scrollDirect!)
            scrollToImageView(scrollDirect!)
            break
        }
        
    }
    
    public func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        
        switch carouselMode {
        case .full:
            break
        case .halfFull:
            handleHalfFullImageViewFrame(true)
            break
        }
        stopAutoScroll()
    }
    
    
    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        
        startAutoScroll()
        
    }
    
    //MARK:- handle scroll imageview frame
    fileprivate func handleHalfFullImageViewFrame(_ isScroll:Bool) {
        
        switch isScroll {
        case true:
            beforeImageView.frame = CGRect.init(x: scrollView.frame.size.width + 30, y: 0, width: scrollView.frame.size.width - 60, height: scrollView.frame.size.height)
            afterImageView.frame = CGRect.init(x: scrollView.frame.size.width * 3 + 30, y: 0, width: scrollView.frame.size.width - 60, height: scrollView.frame.size.height)
            break
        default:
            beforeImageView.frame = CGRect.init(x: scrollView.frame.size.width + 80, y: 20, width: scrollView.frame.size.width - 60, height: scrollView.frame.size.height - 60)
            currentImageView.frame = CGRect.init(x: scrollView.frame.size.width * 2 + 30, y: 0, width: scrollView.frame.size.width - 60, height: scrollView.frame.size.height)
            afterImageView.frame = CGRect.init(x: scrollView.frame.size.width * 3 - 20, y: 20, width: scrollView.frame.size.width - 60, height: scrollView.frame.size.height - 60)
            break
        }
        
        
    }
    
    //MARK:- handle current index
    fileprivate func handleIndex(_ scrollDirect:direction) {
        self.previousIndex = currentIndex
        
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
        self.getCurrentIndex?(currentIndex)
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
    
    
    
}

extension AACarouselDelegate {
    
    func didSelectCarouselView(_ view:AACarousel, _ index:Int) {
    }
    
    func callBackFirstDisplayView(_ imageView:UIImageView, _ url:[String], _ index:Int) {
    }
    func didSelectButtonOnBanner(_ view:AACarousel, _ index:Int) {
    }
}
