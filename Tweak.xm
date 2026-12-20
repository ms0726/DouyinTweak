#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface AWEFeedRootViewController : UIViewController
@end

static NSString *const kSuite = @"com.example.douyintweak";
static NSString *const kDiagPath = @"/var/mobile/Documents/DouyinTweak_views.txt";
static NSString *const kLoadPath = @"/var/mobile/Documents/DouyinTweak_loaded.txt";

static NSUserDefaults *DTDefaults(void) {
    static NSUserDefaults *d;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        d = [[NSUserDefaults alloc] initWithSuiteName:kSuite];
    });
    return d;
}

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

static void DTWriteDiag(NSString *text, NSString *path) {
    [text writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
}

// 递归扫描整个 window 的视图树，收集右侧区域类名 + 尝试隐藏
static void DTScanView(UIView *v, NSInteger depth, NSMutableSet *diag) {
    if (!v || depth > 30) return;
    CGFloat sw = [UIScreen mainScreen].bounds.size.width;
    for (UIView *sub in v.subviews) {
        NSString *cn = NSStringFromClass([sub class]);
        CGRect r = [sub convertRect:sub.bounds toView:nil];
        BOOL inRightZone = (r.origin.x > sw - 190 && r.size.width < 130 && r.size.height < 200);
        if (inRightZone) {
            [diag addObject:cn];
            BOOL target = NO;
            if (DTOn(kHideRightAvatar) && ([cn containsString:@"Avatar"] || [cn containsString:@"User"])) target = YES;
            if (DTOn(kHideRightLike) && ([cn containsString:@"Like"] || [cn containsString:@"Digg"])) target = YES;
            if (DTOn(kHideRightFavorite) && ([cn containsString:@"Favorite"] || [cn containsString:@"Collect"])) target = YES;
            if (target && !sub.hidden) sub.hidden = YES;
        }
        DTScanView(sub, depth + 1, diag);
    }
}

%hook AWEFeedRootViewController
- (void)viewDidLayoutSubviews {
    %orig;
    if (DTOn(kTopBarOn)) {
        UINavigationBar *bar = self.navigationController.navigationBar;
        if (bar) bar.alpha = DTFloat(kTopBarAlpha, 60) / 100.0;
    }
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            UIWindow *win = [UIApplication sharedApplication].windows.firstObject;
            NSMutableSet *diag = [NSMutableSet set];
            DTScanView(win, 0, diag);
            NSString *txt = [[diag allObjects] sortedArrayUsingSelector:@selector(compare:)].description;
            DTWriteDiag(txt, kDiagPath);
        });
    });
}
%end

%ctor {
    DTSetDefault(kHideRightLike,     @YES);
    DTSetDefault(kHideRightFavorite, @YES);
    DTSetDefault(kHideRightAvatar,   @YES);
    DTSetDefault(kTopBarOn,          @YES);
    DTSetDefault(kTopBarAlpha,       @60);
    DTWriteDiag(@"DouyinTweak loaded v4", kLoadPath);
    NSLog(@"[DouyinTweak] loaded v4");
}
