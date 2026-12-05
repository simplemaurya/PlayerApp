//
//  DropDownCell.m
//  MenuTest
//
//  Created by Muvi on 17/02/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

#import "DropDownCell.h"

@implementation DropDownCell

-(id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    
    if(self)
    {
        [self initViews];
        [self initConstraints];
    }
    
    return self;
}

-(void)initViews
{
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];
    
    
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    
    
    self.lblTitle = [[UILabel alloc] init];
    self.lblTitle.textColor = [UIColor blackColor];
    
    [self.contentView addSubview:self.lblTitle];
}

-(void)initConstraints
{
    self.lblTitle.translatesAutoresizingMaskIntoConstraints = NO;
    
    id views = @{
                 @"lblTitle": self.lblTitle
                 };
    
    [self.contentView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-10-[lblTitle]|" options:0 metrics:nil views:views]];
    [self.contentView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[lblTitle]|" options:0 metrics:nil views:views]];
}

@end
