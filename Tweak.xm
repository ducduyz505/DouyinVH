#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSString * const kDYVNEnabledKey = @"DYVN_Enabled";
static NSString * const kDYVNSubModeKey = @"DYVN_SubTranslateEnabled";
static NSInteger const kDYVNHeaderTag = 889911;

static NSString * const kDYVNTikTokURL = @"https://www.tiktok.com/@qicute1st?_t=ZS-9CBUqlKdOV8";
static NSString * const kDYVNFacebookURL = @"https://www.facebook.com/share/1DmXbA9zfS/?mibextid=wwXIfr";

static BOOL dyvnIsEnabled(void) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return [ud objectForKey:kDYVNEnabledKey] ? [ud boolForKey:kDYVNEnabledKey] : YES;
}

static void dyvnSetEnabled(BOOL enabled) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:enabled forKey:kDYVNEnabledKey];
    [ud synchronize];
}

static BOOL dyvnSubTranslateEnabled(void) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return [ud objectForKey:kDYVNSubModeKey] ? [ud boolForKey:kDYVNSubModeKey] : YES;
}

static void dyvnSetSubTranslateEnabled(BOOL enabled) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:enabled forKey:kDYVNSubModeKey];
    [ud synchronize];
}

static BOOL dyvnIsAtLeastIOS(NSInteger major, NSInteger minor) {
    NSOperatingSystemVersion ver = { major, minor, 0 };
    return [[NSProcessInfo processInfo] isOperatingSystemAtLeastVersion:ver];
}

static NSDictionary<NSString *, NSString *> *dyvnExactDict(void) {
    static NSDictionary<NSString *, NSString *> *dict = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dict = @{
            @"首页": @"Trang chủ",
            @"朋友": @"Bạn bè",
            @"消息": @"Tin nhắn",
            @"我": @"Tôi",
            @"我的": @"Của tôi",
            @"关注": @"Đang follow",
            @"推荐": @"Đề xuất",
            @"同城": @"Gần đây",
            @"商城": @"Cửa hàng",
            @"直播": @"Trực tiếp",
            @"搜索": @"Tìm kiếm",
            @"发现": @"Khám phá",
            @"拍摄": @"Quay video",
            @"发布": @"Đăng",

            @"赞": @"Thích",
            @"点赞": @"Thích",
            @"喜欢": @"Thích",
            @"评论": @"Bình luận",
            @"分享": @"Chia sẻ",
            @"收藏": @"Lưu",
            @"已收藏": @"Đã lưu",
            @"转发": @"Chuyển tiếp",
            @"关注了": @"Đã follow",
            @"回关": @"Follow lại",
            @"互相关注": @"Follow chéo",
            @"私信": @"Nhắn tin",
            @"发消息": @"Gửi tin nhắn",
            @"编辑资料": @"Sửa hồ sơ",
            @"个人主页": @"Trang cá nhân",
            @"设置": @"Cài đặt",
            @"更多": @"Thêm",
            @"取消": @"Hủy",
            @"确定": @"Xác nhận",
            @"保存": @"Lưu lại",
            @"删除": @"Xóa",
            @"复制": @"Sao chép",
            @"举报": @"Báo cáo",
            @"搜索发现": @"Đang hot",
            @"大家都在搜": @"Xu hướng tìm kiếm",
            @"暂无更多": @"Hết nội dung",
            @"加载中...": @"Đang tải...",
            @"网络开小差了": @"Lỗi kết nối mạng"
        };
    });
    return dict;
}

static NSArray<NSArray<NSString *> *> *dyvnPhraseRules(void) {
    static NSArray<NSArray<NSString *> *> *rules = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        rules = @[
            @[@"搜索", @"Tìm kiếm"],
            @[@"评论", @"Bình luận"],
            @[@"收藏", @"Lưu"],
            @[@"分享", @"Chia sẻ"],
            @[@"关注", @"Follow"],
            @[@"粉丝", @"Follower"],
            @[@"获赞", @"Lượt thích"],
            @[@"作品", @"Video"],
            @[@"设置", @"Cài đặt"],
            @[@"消息", @"Tin nhắn"],
            @[@"直播", @"Trực tiếp"],
            @[@"商城", @"Cửa hàng"],
            @[@"删除", @"Xóa"],
            @[@"取消", @"Hủy"],
            @[@"确定", @"Xác nhận"]
        ];
    });
    return rules;
}

static NSString *dyvnTranslate(NSString *raw) {
    if (!dyvnIsEnabled() || ![raw isKindOfClass:[NSString class]] || raw.length == 0) {
        return raw;
    }

    NSDictionary<NSString *, NSString *> *exactMap = dyvnExactDict();
    if (exactMap[raw]) return exactMap[raw];

    NSString *trimmed = [raw stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmed.length > 0 && exactMap[trimmed]) {
        return exactMap[trimmed];
    }

    if (!dyvnSubTranslateEnabled()) {
        return raw;
    }

    if (raw.length <= 24) {
        NSMutableString *result = [raw mutableCopy];
        BOOL changed = NO;
        for (NSArray<NSString *> *pair in dyvnPhraseRules()) {
            NSString *cn = pair[0];
            NSString *vi = pair[1];
            if ([result containsString:cn]) {
                [result replaceOccurrencesOfString:cn
                                        withString:vi
                                           options:0
                                             range:NSMakeRange(0, result.length)];
                changed = YES;
            }
        }
        if (changed) {
            return [result copy];
        }
    }

    return raw;
}

static UIViewController *dyvnTopVC(void) {
    UIViewController *top = nil;
    if (dyvnIsAtLeastIOS(13, 0)) {
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (scene.activationState == UISceneActivationStateForegroundActive &&
                [scene isKindOfClass:[UIWindowScene class]]) {
                UIWindowScene *ws = (UIWindowScene *)scene;
                for (UIWindow *win in ws.windows) {
                    if (win.isKeyWindow) {
                        top = win.rootViewController;
                        break;
                    }
                }
            }
        }
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    if (!top) top = [UIApplication sharedApplication].keyWindow.rootViewController;
#pragma clang diagnostic pop
    while (top.presentedViewController) {
        top = top.presentedViewController;
    }
    return top;
}

static void dyvnOpenURL(NSString *urlStr) {
    NSURL *url = [NSURL URLWithString:urlStr];
    if (!url) return;
    if (dyvnIsAtLeastIOS(10, 0)) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    }
}

static void dyvnShowAuthorMenu(void) {
    UIViewController *host = dyvnTopVC();
    if (!host) return;

    BOOL mainOn = dyvnIsEnabled();
    BOOL subOn = dyvnSubTranslateEnabled();

    NSString *msg = [NSString stringWithFormat:
                     @"Dev by Đức Duy (QiCutee)\nViệt hóa chính: %@  |  Dịch cụm ngắn: %@",
                     mainOn ? @"Bật" : @"Tắt",
                     subOn ? @"Bật" : @"Tắt"];

    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Douyin VN • Menu Tác Giả"
                                                                  message:msg
                                                           preferredStyle:UIAlertControllerStyleActionSheet];

    [sheet addAction:[UIAlertAction actionWithTitle:mainOn ? @"Tắt Việt hóa" : @"Bật Việt hóa"
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        dyvnSetEnabled(!mainOn);
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:subOn ? @"Tắt dịch cụm ngắn" : @"Bật dịch cụm ngắn"
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        dyvnSetSubTranslateEnabled(!subOn);
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Mở TikTok (@qicute1st)"
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        dyvnOpenURL(kDYVNTikTokURL);
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Mở Facebook Tác Giả"
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        dyvnOpenURL(kDYVNFacebookURL);
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Đóng"
                                             style:UIAlertActionStyleCancel
                                           handler:nil]];

    if ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad) {
        sheet.popoverPresentationController.sourceView = host.view;
        sheet.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(host.view.bounds),
                                                                  CGRectGetMidY(host.view.bounds), 1, 1);
    }

    [host presentViewController:sheet animated:YES completion:nil];
}

@interface DYVNMenuTrigger : NSObject
+ (void)openMenuFromSettingsButton;
@end

@implementation DYVNMenuTrigger
+ (void)openMenuFromSettingsButton {
    dyvnShowAuthorMenu();
}
@end

static BOOL dyvnIsSettingsTableView(UITableView *tv) {
    UIResponder *r = tv;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) {
            NSString *cls = NSStringFromClass([r class]);
            if ([cls containsString:@"Setting"] ||
                [cls containsString:@"Profile"] ||
                [cls containsString:@"User"] ||
                [cls containsString:@"Mine"] ||
                [cls containsString:@"Me"]) {
                return YES;
            }
        }
        r = [r nextResponder];
    }
    return NO;
}

%hook UITableView
- (void)layoutSubviews {
    %orig;
    if (self.bounds.size.width < 120) return;
    if (!dyvnIsSettingsTableView(self)) return;
    if ([self viewWithTag:kDYVNHeaderTag]) return;

    UIView *wrap = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.bounds.size.width, 56)];
    wrap.tag = kDYVNHeaderTag;
    wrap.backgroundColor = [UIColor clearColor];

    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = CGRectMake(16, 8, self.bounds.size.width - 32, 40);
    btn.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    btn.backgroundColor = [UIColor colorWithWhite:1.0f alpha:0.12f];
    btn.layer.cornerRadius = 10.0f;
    if (dyvnIsAtLeastIOS(15, 0)) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
        btn.tintColor = [UIColor systemCyanColor];
#pragma clang diagnostic pop
    } else {
        btn.tintColor = [UIColor colorWithRed:0.20f green:0.80f blue:0.95f alpha:1.0f];
    }
    btn.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    [btn setTitle:@"Douyin VN • Menu Tác Giả (Đức Duy)" forState:UIControlStateNormal];
    [btn addTarget:[DYVNMenuTrigger class] action:@selector(openMenuFromSettingsButton) forControlEvents:UIControlEventTouchUpInside];

    [wrap addSubview:btn];
    self.tableHeaderView = wrap;
}
%end

%hook UILabel
- (void)setText:(NSString *)text {
    %orig(dyvnTranslate(text));
}

- (void)setAttributedText:(NSAttributedString *)attributedText {
    if (dyvnIsEnabled() && attributedText.length > 0) {
        NSString *translated = dyvnTranslate(attributedText.string);
        if (![translated isEqualToString:attributedText.string]) {
            NSMutableAttributedString *mut = [attributedText mutableCopy];
            [mut replaceCharactersInRange:NSMakeRange(0, mut.length) withString:translated];
            %orig(mut);
            return;
        }
    }
    %orig(attributedText);
}
%end

%hook UIButton
- (void)setTitle:(NSString *)title forState:(UIControlState)state {
    %orig(dyvnTranslate(title), state);
}
%end

%hook UITabBarItem
- (void)setTitle:(NSString *)title {
    %orig(dyvnTranslate(title));
}
%end

%hook UINavigationItem
- (void)setTitle:(NSString *)title {
    %orig(dyvnTranslate(title));
}
%end