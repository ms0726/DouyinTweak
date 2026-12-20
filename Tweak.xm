#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface AWEFeedRootViewController : UIViewController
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

// 诊断：把右侧区域 view 类名写盘，便于定位真实类名（仅首次布局）
static void DTDumpRightViews(NSArray<NSString *> *names) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *p = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/DouyinTweak_views.txt"];
        [names writeToFile:p atomically:YES encoding:NSUTF8StringEncoding error:nil];
    });
}

// 递归隐藏右侧栏：按类名关键词 + 屏幕右侧位置定位真实 view，不依赖具体方法签名
static void DTHideRightBarInView(UIView *v, NSInteger depth, NSMutableSet *diag) {
    if (!v || depth > 14) return;
    CGFloat sw = [UIScreen mainScreen].bounds.size.width;
    for (UIView *sub in v.subviews) {
        NSString *cn = NSStringFromClass([sub class]);
        CGRect r = [sub convertRect:sub.bounds toView:nil];
        BOOL inRightZone = (r.origin.x > sw - 180 && r.size.width < 120);
        if (inRightZone) [diag addObject:cn];

        if (inRightZone) {
            BOOL target = NO;
            // 头像
            if (DTOn(kHideRightAvatar) && ([cn containsString:@"Avatar"] || [cn containsString:@"User"])) target = YES;
            // 点赞（抖音内部叫 Digg）
            if (DTOn(kHideRightLike) && ([cn containsString:@"Like"] || [cn containsString:@"Digg"])) target = YES;
            // 收藏
            if (DTOn(kHideRightFavorite) && ([cn containsString:@"Favorite"] || [cn containsString:@"Collect"])) target = YES;
            if (target && !sub.hidden) sub.hidden = YES;
        }
        DTHideRightBarInView(sub, depth + 1, diag);
    }
}

%hook AWEFeedRootViewController
- (void)viewDidLayoutSubviews {
    %orig;
    if (DTOn(kTopBarOn)) {
        UINavigationBar *bar = self.navigationController.navigationBar;
        if (bar) bar.alpha = DTFloat(kTopBarAlpha, 60) / 100.0;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        NSMutableSet *diag = [NSMutableSet set];
        DTHideRightBarInView(self.view, 0, diag);
        DTDumpRightViews([diag allObjects]);
    });
}
%end

%ctor {
    DTSetDefault(kHideRightLike,     @YES);
    DTSetDefault(kHideRightFavorite, @YES);
    DTSetDefault(kHideRightAvatar,   @YES);
    DTSetDefault(kTopBarOn,          @YES);
    DTSetDefault(kTopBarAlpha,       @60);
    NSLog(@"[DouyinTweak] loaded v3");
}
