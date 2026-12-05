//
//  ActionBarNavController.m
//  MenuTest
//
//  Created by Muvi on 17/02/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

#import "ActionBarNavController.h"
#import "DropDownCell.h"
#import "CellViewTableViewCell.h"
#import <sys/utsname.h>

@interface ActionBarNavController ()

@end

@implementation ActionBarNavController


- (NSString*) deviceName
{
    struct utsname systemInfo;
    uname(&systemInfo);

    NSString* code = [NSString stringWithCString:systemInfo.machine
                                        encoding:NSUTF8StringEncoding];

    static NSDictionary* deviceNamesByCode = nil;

    if (!deviceNamesByCode) {

        deviceNamesByCode = @{@"i386"      : @"Simulator",
                              @"x86_64"    : @"Simulator",
                              @"iPod1,1"   : @"iPod Touch",        // (Original)
                              @"iPod2,1"   : @"iPod Touch",        // (Second Generation)
                              @"iPod3,1"   : @"iPod Touch",        // (Third Generation)
                              @"iPod4,1"   : @"iPod Touch",        // (Fourth Generation)
                              @"iPod7,1"   : @"iPod Touch",        // (6th Generation)
                              @"iPhone1,1" : @"iPhone",            // (Original)
                              @"iPhone1,2" : @"iPhone",            // (3G)
                              @"iPhone2,1" : @"iPhone",            // (3GS)
                              @"iPad1,1"   : @"iPad",              // (Original)
                              @"iPad2,1"   : @"iPad 2",            //
                              @"iPad3,1"   : @"iPad",              // (3rd Generation)
                              @"iPhone3,1" : @"iPhone 4",          // (GSM)
                              @"iPhone3,3" : @"iPhone 4",          // (CDMA/Verizon/Sprint)
                              @"iPhone4,1" : @"iPhone 4S",         //
                              @"iPhone5,1" : @"iPhone 5",          // (model A1428, AT&T/Canada)
                              @"iPhone5,2" : @"iPhone 5",          // (model A1429, everything else)
                              @"iPad3,4"   : @"iPad",              // (4th Generation)
                              @"iPad2,5"   : @"iPad Mini",         // (Original)
                              @"iPhone5,3" : @"iPhone 5c",         // (model A1456, A1532 | GSM)
                              @"iPhone5,4" : @"iPhone 5c",         // (model A1507, A1516, A1526 (China), A1529 | Global)
                              @"iPhone6,1" : @"iPhone 5s",         // (model A1433, A1533 | GSM)
                              @"iPhone6,2" : @"iPhone 5s",         // (model A1457, A1518, A1528 (China), A1530 | Global)
                              @"iPhone7,1" : @"iPhone 6 Plus",     //
                              @"iPhone7,2" : @"iPhone 6",          //
                              @"iPhone8,1" : @"iPhone 6S",         //
                              @"iPhone8,2" : @"iPhone 6S Plus",    //
                              @"iPhone8,4" : @"iPhone SE",         //
                              @"iPhone9,1" : @"iPhone 7",          //
                              @"iPhone9,3" : @"iPhone 7",          //
                              @"iPhone9,2" : @"iPhone 7 Plus",     //
                              @"iPhone9,4" : @"iPhone 7 Plus",     //
                              @"iPhone10,1": @"iPhone 8",          // CDMA
                              @"iPhone10,4": @"iPhone 8",          // GSM
                              @"iPhone10,2": @"iPhone 8 Plus",     // CDMA
                              @"iPhone10,5": @"iPhone 8 Plus",     // GSM
                              @"iPhone10,3": @"iPhone X",          // CDMA
                              @"iPhone10,6": @"iPhone X",          // GSM
                              @"iPhone11,2": @"iPhone XS",         //
                              @"iPhone11,4": @"iPhone XS Max",     //
                              @"iPhone11,6": @"iPhone XS Max",     // China
                              @"iPhone11,8": @"iPhone XR",         //
                              @"iPhone12,1": @"iPhone 11",         //
                              @"iPhone12,3": @"iPhone 11 Pro",     //
                              @"iPhone12,5": @"iPhone 11 Pro Max", //

                              @"iPad4,1"   : @"iPad Air",          // 5th Generation iPad (iPad Air) - Wifi
                              @"iPad4,2"   : @"iPad Air",          // 5th Generation iPad (iPad Air) - Cellular
                              @"iPad4,4"   : @"iPad Mini",         // (2nd Generation iPad Mini - Wifi)
                              @"iPad4,5"   : @"iPad Mini",         // (2nd Generation iPad Mini - Cellular)
                              @"iPad4,7"   : @"iPad Mini",         // (3rd Generation iPad Mini - Wifi (model A1599))
                              @"iPad6,7"   : @"iPad Pro (12.9\")", // iPad Pro 12.9 inches - (model A1584)
                              @"iPad6,8"   : @"iPad Pro (12.9\")", // iPad Pro 12.9 inches - (model A1652)
                              @"iPad6,3"   : @"iPad Pro (9.7\")",  // iPad Pro 9.7 inches - (model A1673)
                              @"iPad6,4"   : @"iPad Pro (9.7\")"   // iPad Pro 9.7 inches - (models A1674 and A1675)
                              };
    }

    NSString* deviceName = [deviceNamesByCode objectForKey:code];

    if (!deviceName) {
        // Not found on database. At least guess main device type from string contents:

        if ([code rangeOfString:@"iPod"].location != NSNotFound) {
            deviceName = @"iPod Touch";
        }
        else if([code rangeOfString:@"iPad"].location != NSNotFound) {
            deviceName = @"iPad";
        }
        else if([code rangeOfString:@"iPhone"].location != NSNotFound){
            deviceName = @"iPhone";
        }
        else {
            deviceName = @"Unknown";
        }
    }

    return deviceName;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self initViews];
    [self initConstraints];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}



#pragma mark - Setup Methods -

-(void)initViews
{
    //self.view.clipsToBounds = YES;
    
    // hide default navigation bar
    // [self setNavigationBarHidden:YES animated:NO];
    
    self.navigationBar.translucent = NO;
    
    // using our own custom looking action bar
    self.actionBar = [[ActionBar alloc] init];
    [self.actionBar.btnMenu addTarget:self action:@selector(toggleMenu) forControlEvents:UIControlEventTouchUpInside];
    
    // setting up drop down list using a UITableView
    self.tableView = [[UITableView alloc] init];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.alpha = 0;
    self.tableView.backgroundColor = [UIColor colorWithWhite:1.0 alpha:1.0];
    self.tableView.rowHeight = 50;
    self.tableView.scrollEnabled = NO;
    
    
    [self.view addSubview:self.actionBar];
    [self.view addSubview:self.tableView];
    self.actionBar.hidden = true;
}

-(void)initConstraints
{
    self.actionBar.translatesAutoresizingMaskIntoConstraints = NO;
    self.tableView.translatesAutoresizingMaskIntoConstraints = NO;
    
    id views = @{
                 @"actionBar": self.actionBar,
                 @"tableView": self.tableView
                 };
    
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[actionBar]|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:[tableView(200)]|" options:0 metrics:nil views:views]];
    
    
    if (self.arrMenuItems.count == 0)
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(64)][tableView(0)]" options:0 metrics:nil views:views]];
    }
    else if (self.arrMenuItems.count == 1)
    {

        NSLog(@"ssssss :::: %@", [self deviceName]);
        if ([[self deviceName] isEqualToString:@"iPhone X"] || [[self deviceName] isEqualToString:@"iPhone XS Max"] || [[self deviceName] isEqualToString:@"iPhone XR"] || [[self deviceName] isEqualToString:@"iPhone 11"] || [[self deviceName] isEqualToString:@"iPhone 11 Pro"] || [[self deviceName] isEqualToString:@"iPhone 11 Pro Max"] ) {
             [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(64)]-24-[tableView(50)]" options:0 metrics:nil views:views]];
        } else {
             [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(64)][tableView(50)]" options:0 metrics:nil views:views]];
        }
       
    }
    else if (self.arrMenuItems.count == 2)
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(60)][tableView(100)]" options:0 metrics:nil views:views]];
    }
    else if (self.arrMenuItems.count == 3)
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(60)][tableView(150)]" options:0 metrics:nil views:views]];
    }
    else if (self.arrMenuItems.count == 4)
    {
         
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(60)][tableView(200)]" options:0 metrics:nil views:views]];
    }
    else if (self.arrMenuItems.count == 5)
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(60)][tableView(250)]" options:0 metrics:nil views:views]];
    }
    else if (self.arrMenuItems.count == 6)
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(64)][tableView(300)]" options:0 metrics:nil views:views]];
    }
    else if (self.arrMenuItems.count == 7)
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(64)][tableView(350)]" options:0 metrics:nil views:views]];
    }
    else if (self.arrMenuItems.count == 8)
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(64)][tableView(400)]" options:0 metrics:nil views:views]];
    }
    else if (self.arrMenuItems.count == 9)
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(64)][tableView(450)]" options:0 metrics:nil views:views]];
    }
    else if (self.arrMenuItems.count == 10)
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(64)][tableView(500)]" options:0 metrics:nil views:views]];
    }
    else
    {
        [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[actionBar(64)][tableView(200)]" options:0 metrics:nil views:views]];
    }
    
    
    
    
    
    
}

#pragma mark - Other Methods -

-(void)setNavTitle:(NSString *)navTitle
{
    self.actionBar.lblTitle.text = navTitle;
    
    [self.view layoutIfNeeded];
}

-(void)setMenuList:(NSArray *)menuItems
{
    self.arrMenuItems = menuItems;
    self.tableView = nil;
    [self initViews];
    [self initConstraints];
    [self.tableView reloadData];
}

#pragma mark - Drop Down Button Methods -

-(void)toggleMenu
{
    if(self.dropDownVisible)
    {
        self.dropDownVisible = NO;
        
        [self hideDropDownMenu];
    }
    else
    {
        self.dropDownVisible = YES;
        
        [self showDropDownMenu];
    }
}

-(void)showDropDownMenu
{
    self.dropDownVisible = YES;
    
    [UIView animateWithDuration:0.15 animations:^{
        self.tableView.alpha = 1.0;
    }];
}

-(void)hideDropDownMenu
{
    self.dropDownVisible = NO;
    
    [UIView animateWithDuration:0.15 animations:^{
        self.tableView.alpha = 0.0;
    }];
}

#pragma mark - TableView Methods -

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.arrMenuItems.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellID = @"Cell";
    
    CellViewTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellID];
    
    if(cell == nil)
    {
        NSArray *nib = [[NSBundle mainBundle] loadNibNamed:@"CellView" owner:self options:nil];
        cell = [nib objectAtIndex:0];
    }
    
    cell.Label.text = self.arrMenuItems[indexPath.row];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    
    
    //    NSString *savedValue = [[NSUserDefaults standardUserDefaults]
    //                            stringForKey:@"preferenceName"];
    printf("cellcount");
    printf("%@", self.arrMenuItems[indexPath.row]);
    
    // NSString *profile = [[NSUserDefaults standardUserDefaults]
    //  stringForKey:@"profile"];
    
    NSString *profile = @"Profile";
    NSString *reg = @"register";//@"My Playlist";
    NSString *login = @"Login";
    //NSString *logout = @"Logout";
    NSString *fev = [[NSUserDefaults standardUserDefaults]
                     stringForKey:@"my_favourite"];
    NSString *clearQ = [[NSUserDefaults standardUserDefaults]
                        stringForKey:@"clear_queue"];
    NSString *myPlayList = [[NSUserDefaults standardUserDefaults]
                            stringForKey:@"my_playlist"];
    NSString *language_popup_language = [[NSUserDefaults standardUserDefaults]
                                         stringForKey:@"language_popup_language"];
    NSString *notify = [[NSUserDefaults standardUserDefaults]
                        stringForKey:@"notification_title"];
    NSString *purchase = [[NSUserDefaults standardUserDefaults]
                          stringForKey:@"purchase_history"];
    NSString *plans = [[NSUserDefaults standardUserDefaults]
                       stringForKey:@"my_plan"];
    
    //btn_register
    NSLog(@"Your name is %@", self.arrMenuItems);
    
    
//    if (self.arrMenuItems[indexPath.row] == profile){
//        cell.icon.image = [UIImage imageNamed:@"logout"];
//
//    }
    
    if (self.arrMenuItems[indexPath.row] == reg){
        cell.icon.image = [UIImage imageNamed:@"register"];
        
    }
    
//    if (self.arrMenuItems[indexPath.row] == login){
//        cell.icon.image = [UIImage imageNamed:@"logout"];
//
//    }
//
//    if (self.arrMenuItems[indexPath.row] == profile){
//        cell.icon.image = [UIImage imageNamed:@"logout"];
//
//    }
    
    if (self.arrMenuItems[indexPath.row] == fev){
        cell.icon.image = [UIImage imageNamed:@"like"];
        
    }
    
    if (self.arrMenuItems[indexPath.row] == clearQ){
        cell.icon.image = [UIImage imageNamed:@"clearq"];
        
    }
    
    if (self.arrMenuItems[indexPath.row] == language_popup_language){
        cell.icon.image = [UIImage imageNamed:@"language"];
    }
    if (self.arrMenuItems[indexPath.row] == purchase){
        cell.icon.image = [UIImage imageNamed:@"Purchase-history"];
        
        //added by dipya for tags
        //        cell.accessibilityLabel = @"purchase_history";
        cell.Label.isAccessibilityElement = true;
        cell.accessibilityIdentifier = @"purchase";
        cell.Label.accessibilityIdentifier = @"purchase";
    }
    if ([self.arrMenuItems[indexPath.row]  isEqual: plans]){
        cell.icon.image = [UIImage imageNamed:@"Purchase-history"];
        
        //added by dipya for tags
        //        cell.accessibilityLabel = @"purchase_history";
        cell.Label.isAccessibilityElement = true;
        cell.accessibilityIdentifier = @"purchase_history_plan";
        cell.Label.accessibilityIdentifier = @"purchase_history_plan";
        
    }
    
    //    if (self.arrMenuItems[indexPath.row] == myPlayList){
    //        cell.icon.image = [UIImage imageNamed:@"playList"];
    //
    //    }
    if (self.arrMenuItems[indexPath.row] == myPlayList){
        cell.icon.image = [UIImage imageNamed:@"playList"];
        
    }
    
    if (notify != nil && [self.arrMenuItems[indexPath.row] containsString:notify]){
        cell.icon.image = [UIImage imageNamed:@"noti"];
        
        //added by dipya for tags
        cell.Label.isAccessibilityElement = true;
        cell.accessibilityIdentifier = @"notify";
        cell.Label.accessibilityIdentifier = @"notification";
    }
    
    return cell;
    
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Remove seperator inset
    if ([cell respondsToSelector:@selector(setSeparatorInset:)]) {
        [cell setSeparatorInset:UIEdgeInsetsZero];
    }
    
    // Prevent the cell from inheriting the Table View's margin settings
    if ([cell respondsToSelector:@selector(setPreservesSuperviewLayoutMargins:)]) {
        [cell setPreservesSuperviewLayoutMargins:NO];
    }
    
    // Explictly set your cell's layout margins
    if ([cell respondsToSelector:@selector(setLayoutMargins:)]) {
        [cell setLayoutMargins:UIEdgeInsetsZero];
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if([self.actionBarDelegate respondsToSelector:@selector(actionBarDropDownChosenItem:)])
    {
        [self.actionBarDelegate actionBarDropDownChosenItem:self.arrMenuItems[indexPath.row]];
    }
}



@end
