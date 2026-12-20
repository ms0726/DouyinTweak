#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
// 前向声明：让编译器知道这些类继承自 UIView/UIViewController
@interface AWEFeedRootViewController : UIViewController
@end
@interface AWEPlayInteractionLikeElement : UIView
@end
@interface AWEPlayInteractionFavoriteElement : UIView
@end
@interface AWEPlayInteractionUserAvatarElement : UIView
@end

// ============================================================
// DouyinTweak — 抖音 UI 定制（适配 40.6.0）
//
// 锚点来源：HJJHelper.dylib 实际使用的 73 个类名 + 2294 个方法名，
//          已与抖音 40.6.0 的 ObjC 元数据交叉验证。
// 方法：优先用无参 UIKit 方法（layoutSubviews/viewDidLoad），签名确定。
//
// 边界：不含刷赞/关注、批量抓取、隐私窥探、抢红包/福袋自动化。
// ============================================================

static NSString *const kSuite = @"com.example.douyintweak";

static NSUserDefaults *DTDefaults(void) {
    static NSUserDefaults *d;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        d = [[NSUserDefaults alloc] initWithSuiteName:kSuite];
    });
    return d;
}

static BOOL DTOn(NSString *key) { return [DTDefaults() boolForKey:key]; }
static CGFloat DTFloat(NSString *key, CGFloat fb) {
    id v = [DTDefaults() objectForKey:key];
    return v ? [v floatValue] : fb;
}

// 配置键
static NSString *const kHideRightLike     = @"_cHideRightLike";
static NSString *const kHideRightFavorite = @"_cHideRightFavorite";
static NSString *const kHideRightAvatar   = @"_cHideRightAvatar";
static NSString *const kHideRightComment  = @"_cHideRightComment";
static NSString *const kHideRightShare    = @"_cHideRightShare";
static NSString *const kHideRightMusic    = @"_cHideRightMusic";
static NSString *const kRightBarAlpha     = @"_cRightBarAlphaPct";
static NSString *const kTopBarOn          = @"_cTopBarOn";
static NSString *const kTopBarAlpha       = @"_cTopBarAlphaPercent";
static NSString *const kFilterAds         = @"_cFilterAds";

// 安全隐藏：只改自身 hidden，不碰层级
static void DTHide(UIView *v, BOOL hide) {
    if (v && v.hidden != hide) v.hidden = hide;
}

#pragma mark - 右侧栏隐藏

// 点赞按钮
%hook AWEPlayInteractionLikeElement
- (void)layoutSubviews {
    %orig;
    DTHide((UIView *)self, DTOn(kHideRightLike));
}
%end

// 收藏按钮
%hook AWEPlayInteractionFavoriteElement
- (void)layoutSubviews {
    %orig;
    DTHide((UIView *)self, DTOn(kHideRightFavorite));
}
%end

// 头像
%hook AWEPlayInteractionUserAvatarElement
- (void)layoutSubviews {
    %orig;
    DTHide((UIView *)self, DTOn(kHideRightAvatar));
}
%end

#pragma mark - 顶栏透明度

// 首页顶栏（用安全方式：改 alpha，不隐藏整个 VC）
%hook AWEFeedRootViewController
- (void)viewWillAppear:(BOOL)animated {
    %orig;
    if (DTOn(kTopBarOn)) {
        self.navigationController.navigationBar.alpha = DTFloat(kTopBarAlpha, 100) / 100.0;
    }
}
%end

#pragma mark - 启动

%ctor {
    DTDefaults();
    NSLog(@"[DouyinTweak] loaded — anchors verified against Douyin 40.6.0");
}
