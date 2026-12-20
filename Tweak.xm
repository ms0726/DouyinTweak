#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface AWEFeedRootViewController : UIViewController
@end
@interface AWEPlayInteractionLikeElement : UIView
@end
@interface AWEPlayInteractionFavoriteElement : UIView
@end
@interface AWEPlayInteractionUserAvatarElement : UIView
@end

static NSString *const kSuite = @"com.example.douyintweak";

static NSUserDefaults *DTDefaults(void) {
    static NSUserDefaults *d;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        d = [[NSUserDefaults alloc] initWithSuiteName:kSuite];
    });
    return d;
}

// 默认开启：装入即生效；偏好 plist 显式写 NO 才关闭
static BOOL DTOn(NSString *key) {
    id v = [DTDefaults() objectForKey:key];
    return v ? [v boolValue] : YES;
}
static CGFloat DTFloat(NSString *key, CGFloat fb) {
    id v = [DTDefaults() objectForKey:key];
    return v ? [v floatValue] : fb;
}
static void DTSetDefault(NSString *key, id value) {
    if (![DTDefaults() objectForKey:key]) [DTDefaults() setObject:value forKey:key];
}

static NSString *const kHideRightLike     = @"_cHideRightLike";
static NSString *const kHideRightFavorite = @"_cHideRightFavorite";
static NSString *const kHideRightAvatar   = @"_cHideRightAvatar";
static NSString *const kTopBarOn          = @"_cTopBarOn";
static NSString *const kTopBarAlpha       = @"_cTopBarAlphaPercent";

static void DTHide(UIView *v, BOOL hide) {
    if (v && v.hidden != hide) v.hidden = hide;
}

%hook AWEPlayInteractionLikeElement
- (void)layoutSubviews { %orig; DTHide((UIView *)self, DTOn(kHideRightLike)); }
%end

%hook AWEPlayInteractionFavoriteElement
- (void)layoutSubviews { %orig; DTHide((UIView *)self, DTOn(kHideRightFavorite)); }
%end

%hook AWEPlayInteractionUserAvatarElement
- (void)layoutSubviews { %orig; DTHide((UIView *)self, DTOn(kHideRightAvatar)); }
%end

%hook AWEFeedRootViewController
- (void)viewWillAppear:(BOOL)animated {
    %orig;
    if (DTOn(kTopBarOn)) {
        UINavigationBar *bar = self.navigationController.navigationBar;
        if (bar) bar.alpha = DTFloat(kTopBarAlpha, 60) / 100.0;
    }
}
%end

%ctor {
    DTSetDefault(kHideRightLike,     @YES);
    DTSetDefault(kHideRightFavorite, @YES);
    DTSetDefault(kHideRightAvatar,   @YES);
    DTSetDefault(kTopBarOn,          @YES);
    DTSetDefault(kTopBarAlpha,       @60);
    NSLog(@"[DouyinTweak] loaded");
}
