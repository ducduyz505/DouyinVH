#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSString * const kDYVNEnabledKey = @"DYVN_Enabled";
static NSString * const kDYVNSubModeKey = @"DYVN_SubTranslateEnabled";
static NSString * const kDYVNFloatingBtnKey = @"DYVN_FloatingTranslateBtnEnabled";

static NSInteger const kDYVNHeaderTag = 889911;
static NSInteger const kDYVNFloatingBtnTag = 889922;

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

static BOOL dyvnFloatingBtnEnabled(void) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return [ud objectForKey:kDYVNFloatingBtnKey] ? [ud boolForKey:kDYVNFloatingBtnKey] : YES;
}

static void dyvnSetFloatingBtnEnabled(BOOL enabled) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:enabled forKey:kDYVNFloatingBtnKey];
    [ud synchronize];
}

static BOOL dyvnIsAtLeastIOS(NSInteger major, NSInteger minor) {
    NSOperatingSystemVersion ver = { major, minor, 0 };
    return [[NSProcessInfo processInfo] isOperatingSystemAtLeastVersion:ver];
}

static BOOL dyvnContainsChinese(NSString *str) {
    if (![str isKindOfClass:[NSString class]] || str.length == 0) return NO;
    for (NSUInteger i = 0; i < str.length; i++) {
        unichar c = [str characterAtIndex:i];
        if ((c >= 0x4E00 && c <= 0x9FFF) ||
            (c >= 0x3400 && c <= 0x4DBF) ||
            (c >= 0xF900 && c <= 0xFAFF)) {
            return YES;
        }
    }
    return NO;
}

static NSDictionary<NSString *, NSString *> *dyvnExactDict(void) {
    static NSDictionary<NSString *, NSString *> *dict = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dict = @{
            // Tab & màn hình chính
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
            @"返回": @"Quay lại",
            @"全部功能": @"Tất cả tính năng",
            @"喜欢": @"Đã thích",
            @"编辑主页": @"Sửa trang cá nhân",

            // Tương tác & nút chung
            @"赞": @"Thích",
            @"点赞": @"Thích",
            @"评论": @"Bình luận",
            @"分享": @"Chia sẻ",
            @"收藏": @"Lưu",
            @"已收藏": @"Đã lưu",
            @"转发": @"Chuyển tiếp",
            @"转发到日常": @"Đăng lên nhật ký",
            @"合拍": @"Ghép video",
            @"不感兴趣": @"Không quan tâm",
            @"关注了": @"Đã follow",
            @"回关": @"Follow lại",
            @"互相关注": @"Follow chéo",
            @"私信": @"Nhắn tin",
            @"发消息": @"Gửi tin nhắn",
            @"编辑资料": @"Sửa hồ sơ",
            @"个人主页": @"Trang cá nhân",
            @"设置": @"Cài đặt",
            @"更多": @"Thêm",
            @"更多功能": @"Thêm tính năng",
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
            @"网络开小差了": @"Lỗi kết nối mạng",
            @"扫一扫": @"Quét mã",
            @"签到未完成": @"Chưa điểm danh",
            @"不开启": @"Tắt",
            @"仅清屏开启": @"Chỉ bật khi ẩn giao diện",

            // Menu phát & chia sẻ video
            @"倍速": @"Tốc độ phát",
            @"清屏播放": @"Ẩn giao diện xem",
            @"识别图片": @"Nhận diện ảnh",
            @"添加至稍后再看": @"Thêm vào xem sau",
            @"保存至相册": @"Lưu vào album",
            @"缓存视频": @"Tải video về máy",
            @"听抖音": @"Nghe Douyin",
            @"投屏": @"Chiếu màn hình",
            @"电脑/Pad打开": @"Mở trên PC/Pad",
            @"定时关闭": @"Hẹn giờ tắt",
            @"自动连播": @"Tự động phát tiếp",
            @"后台音频": @"Âm thanh chạy nền",
            @"后台小窗": @"Cửa sổ nhỏ chạy nền",
            @"后台音频设置": @"Cài đặt âm thanh nền",
            @"后台小窗设置": @"Cài đặt cửa sổ nhỏ nền",

            // Trang cá nhân & menu trượt
            @"我的资产": @"Tài sản của tôi",
            @"我的订单": @"Đơn hàng của tôi",
            @"我的钱包": @"Ví của tôi",
            @"观看历史": @"Lịch sử xem",
            @"我的评论": @"Bình luận của tôi",
            @"离线缓存": @"Tải ngoại tuyến",
            @"稍后再看": @"Xem sau",
            @"抖音创作者中心": @"Trung tâm nhà sáng tạo",
            @"我的客服": @"CSKH của tôi",
            @"我的二维码": @"Mã QR của tôi",
            @"未成年人保护": @"Chế độ trẻ vị thành niên",
            @"清理缓存": @"Dọn bộ nhớ đệm",
            @"切换账号": @"Đổi tài khoản",
            @"退出登录": @"Đăng xuất",

            // Nhóm tiện ích / kinh doanh / giải trí
            @"工具服务": @"Tiện ích & dịch vụ",
            @"小程序": @"Mini app",
            @"我的预约": @"Lịch hẹn của tôi",
            @"直播缓存": @"Lưu trực tiếp",
            @"创作与经营": @"Sáng tạo & kinh doanh",
            @"小店随心推": @"Quảng bá gian hàng",
            @"安全中心": @"Trung tâm an toàn",
            @"抖音小店": @"Gian hàng Douyin",
            @"上热门": @"Đẩy xu hướng",
            @"成为主播": @"Trở thành streamer",
            @"获取线索": @"Thu thập khách hàng",
            @"生活娱乐": @"Đời sống & giải trí",
            @"K歌": @"Karaoke",
            @"短剧": @"Phim ngắn",
            @"抖音公益": @"Hoạt động thiện nguyện",
            @"活动中心": @"Trung tâm sự kiện",
            @"免流量": @"Miễn phí data",
            @"社区共建": @"Xây dựng cộng đồng",
            @"视频彩铃": @"Nhạc chờ video",

            // Mục Cài đặt
            @"账号": @"Tài khoản",
            @"通用": @"Chung",
            @"关于": @"Giới thiệu",
            @"豆包助手": @"Trợ lý Doubao",
            @"账号与安全": @"Tài khoản & bảo mật",
            @"隐私设置": @"Cài đặt quyền riêng tư",
            @"支付设置": @"Cài đặt thanh toán",
            @"授权管理": @"Quản lý cấp quyền",
            @"通用设置": @"Cài đặt chung",
            @"通知设置": @"Cài đặt thông báo",
            @"聊天与通话": @"Trò chuyện & gọi điện",
            @"聊天与通话设置": @"Cài đặt trò chuyện & gọi điện",
            @"播放设置": @"Cài đặt phát video",
            @"背景设置": @"Cài đặt hình nền",
            @"长辈模式": @"Chế độ chữ lớn",
            @"字体大小": @"Cỡ chữ",
            @"极速性能模式": @"Chế độ hiệu năng cao",
            @"系统权限": @"Quyền hệ thống",
            @"关于抖音": @"Về Douyin",
            @"了解与管理广告推送": @"Quản lý quảng cáo đề xuất",
            @"反馈与帮助": @"Phản hồi & trợ giúp",
            @"抖音规则中心": @"Trung tâm quy tắc",
            @"资质证照": @"Giấy phép & chứng nhận",
            @"用户协议": @"Thỏa thuận người dùng",
            @"隐私政策及简明版": @"Chính sách quyền riêng tư",
            @"应用权限": @"Quyền ứng dụng",
            @"个人信息收集清单": @"Danh mục thu thập dữ liệu",
            @"第三方信息共享清单": @"Chia sẻ dữ liệu bên thứ 3",
            @"个人信息管理": @"Quản lý thông tin cá nhân",
            @"开源软件声明": @"Thông báo phần mềm mã nguồn mở"
        };
    });
    return dict;
}

static NSArray<NSArray<NSString *> *> *dyvnPhraseRules(void) {
    static NSArray<NSArray<NSString *> *> *rules = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        rules = @[
            @[@"聊天与通话设置", @"Cài đặt trò chuyện & gọi điện"],
            @[@"后台音频设置", @"Cài đặt âm thanh nền"],
            @[@"后台小窗设置", @"Cài đặt cửa sổ nhỏ nền"],
            @[@"了解与管理广告推送", @"Quản lý quảng cáo đề xuất"],
            @[@"个人信息收集清单", @"Danh mục thu thập dữ liệu"],
            @[@"第三方信息共享清单", @"Chia sẻ dữ liệu bên thứ 3"],
            @[@"隐私政策及简明版", @"Chính sách quyền riêng tư"],
            @[@"抖音创作者中心", @"Trung tâm nhà sáng tạo"],
            @[@"抖音规则中心", @"Trung tâm quy tắc"],
            @[@"未成年人保护", @"Chế độ trẻ vị thành niên"],
            @[@"添加至稍后再看", @"Thêm vào xem sau"],
            @[@"转发到日常", @"Đăng lên nhật ký"],
            @[@"不感兴趣", @"Không quan tâm"],
            @[@"保存至相册", @"Lưu vào album"],
            @[@"切换账号", @"Đổi tài khoản"],
            @[@"退出登录", @"Đăng xuất"],
            @[@"清理缓存", @"Dọn bộ nhớ đệm"],
            @[@"观看历史", @"Lịch sử xem"],
            @[@"离线缓存", @"Tải ngoại tuyến"],
            @[@"稍后再看", @"Xem sau"],
            @[@"清屏播放", @"Ẩn giao diện xem"],
            @[@"识别图片", @"Nhận diện ảnh"],
            @[@"缓存视频", @"Tải video về máy"],
            @[@"定时关闭", @"Hẹn giờ tắt"],
            @[@"自动连播", @"Tự động phát tiếp"],
            @[@"后台音频", @"Âm thanh chạy nền"],
            @[@"后台小窗", @"Cửa sổ nhỏ chạy nền"],
            @[@"长辈模式", @"Chế độ chữ lớn"],
            @[@"字体大小", @"Cỡ chữ"],
            @[@"极速性能模式", @"Chế độ hiệu năng cao"],
            @[@"系统权限", @"Quyền hệ thống"],
            @[@"反馈与帮助", @"Phản hồi & trợ giúp"],
            @[@"账号与安全", @"Tài khoản & bảo mật"],
            @[@"授权管理", @"Quản lý cấp quyền"],
            @[@"更多功能", @"Thêm tính năng"],
            @[@"全部功能", @"Tất cả tính năng"],
            @[@"豆包助手", @"Trợ lý Doubao"],
            @[@"听抖音", @"Nghe Douyin"],
            @[@"投屏", @"Chiếu màn hình"],
            @[@"倍速", @"Tốc độ phát"],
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

    NSRange vnRange = [raw rangeOfCharacterFromSet:[NSCharacterSet characterSetWithCharactersInString:@"àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđĐ"]];
    if (raw.length <= 28 && vnRange.location == NSNotFound) {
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

static NSString *dyvnCleanTranslateText(NSString *text) {
    if (![text isKindOfClass:[NSString class]] || text.length == 0) return @"";

    NSDictionary<NSString *, NSString *> *exactMap = dyvnExactDict();
    if (exactMap[text]) return exactMap[text];

    NSDictionary<NSString *, NSString *> *commonExpressions = @{
        @"今天": @"Hôm nay",
        @"明天": @"Ngày mai",
        @"昨天": @"Hôm qua",
        @"现在": @"Hiện tại",
        @"一起": @"Cùng nhau",
        @"什么": @"Cái gì",
        @"为什么": @"Tại sao",
        @"怎么": @"Làm sao",
        @"没有": @"Không có",
        @"可以": @"Có thể",
        @"知道": @"Biết",
        @"喜欢": @"Thích",
        @"感谢": @"Cảm ơn",
        @"谢谢": @"Cảm ơn",
        @"不错": @"Khá ổn",
        @"厉害": @"Giỏi thật",
        @"太棒了": @"Tuyệt vời",
        @"笑死": @"Cười xỉu",
        @"绷不住了": @"Nhịn cười không nổi",
        @"家人们": @"Mọi người",
        @"宝子们": @"Các bạn"
    };

    NSMutableString *out = [text mutableCopy];
    BOOL anyTranslated = NO;

    for (NSString *k in commonExpressions) {
        if ([out containsString:k]) {
            [out replaceOccurrencesOfString:k
                                   withString:commonExpressions[k]
                                      options:0
                                        range:NSMakeRange(0, out.length)];
            anyTranslated = YES;
        }
    }

    for (NSArray<NSString *> *pair in dyvnPhraseRules()) {
        NSString *cn = pair[0];
        NSString *vi = pair[1];
        if ([out containsString:cn]) {
            [out replaceOccurrencesOfString:cn
                                   withString:vi
                                      options:0
                                        range:NSMakeRange(0, out.length)];
            anyTranslated = YES;
        }
    }

    if (!anyTranslated) {
        return text;
    }

    return [out copy];
}

static UIWindow *dyvnKeyWindow(void) {
    if (dyvnIsAtLeastIOS(13, 0)) {
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (scene.activationState == UISceneActivationStateForegroundActive &&
                [scene isKindOfClass:[UIWindowScene class]]) {
                UIWindowScene *ws = (UIWindowScene *)scene;
                for (UIWindow *win in ws.windows) {
                    if (win.isKeyWindow) return win;
                }
                if (ws.windows.count > 0) return ws.windows.firstObject;
            }
        }
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return [UIApplication sharedApplication].keyWindow;
#pragma clang diagnostic pop
}

static UIViewController *dyvnTopVC(void) {
    UIViewController *top = dyvnKeyWindow().rootViewController;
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

static void dyvnCollectChineseStrings(UIView *view, NSMutableArray<NSString *> *bucket, NSMutableSet<NSString *> *seen) {
    if (!view || view.hidden || view.alpha <= 0.01f) return;

    NSString *candidate = nil;
    if ([view isKindOfClass:[UILabel class]]) {
        UILabel *lbl = (UILabel *)view;
        candidate = lbl.text.length > 0 ? lbl.text : lbl.attributedText.string;
    } else if ([view isKindOfClass:[UITextView class]]) {
        UITextView *tv = (UITextView *)view;
        candidate = tv.text.length > 0 ? tv.text : tv.attributedText.string;
    } else if ([view isKindOfClass:[UIButton class]]) {
        candidate = [(UIButton *)view titleForState:UIControlStateNormal];
    }

    if (candidate.length >= 2 && dyvnContainsChinese(candidate)) {
        NSString *clean = [candidate stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (clean.length >= 2 && ![seen containsObject:clean]) {
            [seen addObject:clean];
            [bucket addObject:clean];
        }
    }

    for (UIView *sub in view.subviews) {
        dyvnCollectChineseStrings(sub, bucket, seen);
    }
}

static void dyvnShowResultModal(NSString *title, NSString *bodyText) {
    UIViewController *host = dyvnTopVC();
    if (!host) return;

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:bodyText
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Sao chép"
                                              style:UIAlertActionStyleDefault
                                            handler:^(__unused UIAlertAction *a) {
        [UIPasteboard generalPasteboard].string = bodyText ?: @"";
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Đóng"
                                              style:UIAlertActionStyleCancel
                                            handler:nil]];
    [host presentViewController:alert animated:YES completion:nil];
}

static void dyvnTranslateCurrentVideoTitle(void) {
    UIWindow *win = dyvnKeyWindow();
    if (!win) return;

    NSMutableArray<NSString *> *found = [NSMutableArray array];
    NSMutableSet<NSString *> *seen = [NSMutableSet set];
    dyvnCollectChineseStrings(win, found, seen);

    [found sortUsingComparator:^NSComparisonResult(NSString *a, NSString *b) {
        return [@(b.length) compare:@(a.length)];
    }];

    if (found.count == 0) {
        dyvnShowResultModal(@"Dịch tiêu đề video", @"Không thấy nội dung chữ tiếng Trung trên khung hiện tại.");
        return;
    }

    NSUInteger limit = MIN((NSUInteger)3, found.count);
    NSMutableString *out = [NSMutableString string];
    for (NSUInteger i = 0; i < limit; i++) {
        NSString *src = found[i];
        [out appendFormat:@"• Gốc: %@\n  Nghĩa: %@\n\n", src, dyvnCleanTranslateText(src)];
    }
    dyvnShowResultModal(@"Tiêu đề & chữ trên video", out);
}

static void dyvnTranslateVisibleComments(void) {
    UIWindow *win = dyvnKeyWindow();
    if (!win) return;

    NSMutableArray<NSString *> *found = [NSMutableArray array];
    NSMutableSet<NSString *> *seen = [NSMutableSet set];
    dyvnCollectChineseStrings(win, found, seen);

    if (found.count == 0) {
        dyvnShowResultModal(@"Dịch bình luận", @"Chưa bắt được bình luận tiếng Trung nào đang hiển thị.");
        return;
    }

    NSUInteger limit = MIN((NSUInteger)6, found.count);
    NSMutableString *out = [NSMutableString string];
    for (NSUInteger i = 0; i < limit; i++) {
        NSString *src = found[i];
        [out appendFormat:@"%lu) %@\n   -> %@\n\n", (unsigned long)(i + 1), src, dyvnCleanTranslateText(src)];
    }
    dyvnShowResultModal(@"Bình luận đang hiển thị", out);
}

static void dyvnShowQuickTranslateMenu(void) {
    UIViewController *host = dyvnTopVC();
    if (!host) return;

    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Douyin VN • Dịch nhanh"
                                                                  message:@"Chọn mục cần dịch"
                                                           preferredStyle:UIAlertControllerStyleActionSheet];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Dịch tiêu đề video"
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        dyvnTranslateCurrentVideoTitle();
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Dịch bình luận (cmt)"
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        dyvnTranslateVisibleComments();
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Ẩn nút dịch nổi"
                                             style:UIAlertActionStyleDestructive
                                           handler:^(__unused UIAlertAction *a) {
        dyvnSetFloatingBtnEnabled(NO);
        [[dyvnKeyWindow() viewWithTag:kDYVNFloatingBtnTag] removeFromSuperview];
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

static void dyvnEnsureFloatingTranslateButton(UIWindow *win) {
    if (!win || !dyvnFloatingBtnEnabled()) return;
    if ([win viewWithTag:kDYVNFloatingBtnTag]) {
        [win bringSubviewToFront:[win viewWithTag:kDYVNFloatingBtnTag]];
        return;
    }

    CGFloat w = win.bounds.size.width;
    CGFloat h = win.bounds.size.height;
    if (w < 200 || h < 300) return;

    UIButton *pill = [UIButton buttonWithType:UIButtonTypeSystem];
    pill.tag = kDYVNFloatingBtnTag;
    pill.frame = CGRectMake(w - 94, h - 220, 82, 32);
    pill.backgroundColor = [UIColor colorWithWhite:0.08f alpha:0.78f];
    pill.layer.cornerRadius = 16.0f;
    pill.layer.borderWidth = 0.8f;
    pill.layer.borderColor = [UIColor colorWithWhite:1.0f alpha:0.22f].CGColor;
    pill.tintColor = [UIColor whiteColor];
    pill.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    [pill setTitle:@"Dịch VD/Cmt" forState:UIControlStateNormal];

    SEL act = NSSelectorFromString(@"dyvnOpenQuickMenu");
    Class helperCls = objc_getClass("DYVNQuickMenuHelper");
    if (helperCls && [helperCls respondsToSelector:act]) {
        [pill addTarget:helperCls action:act forControlEvents:UIControlEventTouchUpInside];
    }

    [win addSubview:pill];
}

static void dyvnShowAuthorMenu(void) {
    UIViewController *host = dyvnTopVC();
    if (!host) return;

    BOOL mainOn = dyvnIsEnabled();
    BOOL subOn = dyvnSubTranslateEnabled();
    BOOL floatOn = dyvnFloatingBtnEnabled();

    NSString *msg = [NSString stringWithFormat:
                     @"Dev by Đức Duy (QiCutee)\nViệt hóa: %@ | Cụm ngắn: %@ | Nút dịch VD/Cmt: %@",
                     mainOn ? @"Bật" : @"Tắt",
                     subOn ? @"Bật" : @"Tắt",
                     floatOn ? @"Bật" : @"Tắt"];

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

    [sheet addAction:[UIAlertAction actionWithTitle:floatOn ? @"Tắt nút dịch VD/Cmt" : @"Bật nút dịch VD/Cmt"
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        BOOL next = !floatOn;
        dyvnSetFloatingBtnEnabled(next);
        if (next) {
            dyvnEnsureFloatingTranslateButton(dyvnKeyWindow());
        } else {
            [[dyvnKeyWindow() viewWithTag:kDYVNFloatingBtnTag] removeFromSuperview];
        }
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

@interface DYVNQuickMenuHelper : NSObject
+ (void)dyvnOpenQuickMenu;
+ (void)openMenuFromSettingsButton;
@end

@implementation DYVNQuickMenuHelper
+ (void)dyvnOpenQuickMenu {
    dyvnShowQuickTranslateMenu();
}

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

%hook UIWindow
- (void)layoutSubviews {
    %orig;
    if (self.tag != kDYVNFloatingBtnTag) {
        dyvnEnsureFloatingTranslateButton(self);
    }
}
%end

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
    [btn addTarget:[DYVNQuickMenuHelper class] action:@selector(openMenuFromSettingsButton) forControlEvents:UIControlEventTouchUpInside];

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