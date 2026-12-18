//
//  Tweak.xm
//  douyin-recover-id-mock
//
//  功能：抖音「找回账号」流程中的“身份验证”环节本地模拟插件。
//  当用户在找回账号页面填入「抖音号」和「身份证号」并点击验证按钮后，
//  插件拦截原验证逻辑，直接弹出一个本地伪造的“身份验证成功”界面：
//      - 顶部显示：身份验证成功
//      - 中部显示：手机号前三位 186
//      - 右侧显示：获取验证码 按钮（仅展示，不发送、不接收验证码）
//

#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

// ============================================================
// 工具函数：从某个控件向上遍历，收集页面上所有 UITextField
// ============================================================
static NSArray<UITextField *> *collectTextFieldsFromView(UIView *view)
{
    NSMutableArray<UITextField *> *fields = [NSMutableArray array];
    UIView *v = view;
    while (v) {
        for (UIView *sub in [v subviews]) {
            if ([sub isKindOfClass:[UITextField class]]) {
                [fields addObject:sub];
            }
        }
        v = [v superview];
    }
    return [fields copy];
}

// 判断某个 textField 是不是“身份证号”输入框（按 placeholder 模糊匹配）
static BOOL isIdCardField(UITextField *tf)
{
    NSString *ph = tf.placeholder ?: @"";
    return [ph containsString:@"身份证"] || [ph containsString:@"证件"];
}

// 判断某个 textField 是不是“抖音号”输入框
static BOOL isDouyinIdField(UITextField *tf)
{
    NSString *ph = tf.placeholder ?: @"";
    return [ph containsString:@"抖音"] || [ph containsString:@"账号"] || [ph containsString:@"号"];
}

// ============================================================
// 弹“获取验证码”的模拟提示（仅 UI，不发请求）
// ============================================================
static void showMockCodeAlert(void)
{
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *keyWindow = nil;
        for (UIWindow *w in [[UIApplication sharedApplication] windows]) {
            if (w.isKeyWindow) { keyWindow = w; break; }
        }
        if (!keyWindow) keyWindow = [[UIApplication sharedApplication] keyWindow];
        if (!keyWindow) return;

        UIAlertController *alert = [UIAlertController
            alertControllerWithTitle:@"获取验证码"
                               message:@"186 手机号验证码（模拟界面，未真正发送）"
                            preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction
            actionWithTitle:@"好" style:UIAlertActionStyleDefault handler:nil]];

        UIViewController *vc = keyWindow.rootViewController;
        if (vc) {
            [vc presentViewController:alert animated:YES completion:nil];
        }
    });
}

// ============================================================
// 核心：弹出伪造的“身份验证成功”界面
// ============================================================
static void showVerifySuccessOverlay(void)
{
    dispatch_async(dispatch_get_main_queue(), ^{

        UIWindow *keyWindow = nil;
        for (UIWindow *w in [[UIApplication sharedApplication] windows]) {
            if (w.isKeyWindow) { keyWindow = w; break; }
        }
        if (!keyWindow) {
            keyWindow = [[UIApplication sharedApplication] keyWindow];
        }
        if (!keyWindow) return;

        CGRect screenBounds = keyWindow.bounds;

        // ---- 全屏半透明遮罩 ----
        UIView *mask = [[UIView alloc] initWithFrame:screenBounds];
        mask.backgroundColor = [UIColor colorWithWhite:0 alpha:0.45];
        mask.tag = 991001;

        // ---- 白色卡片容器 ----
        CGFloat cardW = 300.0;
        CGFloat cardH = 260.0;
        CGFloat cardX = (CGRectGetWidth(screenBounds) - cardW) / 2.0;
        CGFloat cardY = (CGRectGetHeight(screenBounds) - cardH) / 2.0;

        UIView *card = [[UIView alloc] initWithFrame:CGRectMake(cardX, cardY, cardW, cardH)];
        card.backgroundColor = [UIColor whiteColor];
        card.layer.cornerRadius = 16.0;
        card.layer.masksToBounds = YES;

        // ---- 顶部：身份验证成功 ----
        UILabel *successLabel = [[UILabel alloc] initWithFrame:CGRectMake(cardX + 24, cardY + 34, cardW - 48, 32)];
        successLabel.text = @"身份验证成功";
        successLabel.font = [UIFont boldSystemFontOfSize:22];
        successLabel.textAlignment = NSTextAlignmentCenter;
        successLabel.textColor = [UIColor colorWithRed:0.10 green:0.60 blue:0.25 alpha:1.0];

        // ---- 分隔线 ----
        UIView *divider = [[UIView alloc] initWithFrame:CGRectMake(cardX + 24, cardY + 84, cardW - 48, 0.5)];
        divider.backgroundColor = [UIColor colorWithWhite:0.9 alpha:1.0];

        // ---- 中部左：手机号（前三位 186） ----
        UILabel *phoneTitle = [[UILabel alloc] initWithFrame:CGRectMake(cardX + 28, cardY + 104, 140, 26)];
        phoneTitle.text = @"手机号";
        phoneTitle.font = [UIFont systemFontOfSize:14];
        phoneTitle.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];

        UILabel *phonePrefix = [[UILabel alloc] initWithFrame:CGRectMake(cardX + 28, cardY + 130, 150, 40)];
        phonePrefix.text = @"186";
        phonePrefix.font = [UIFont boldSystemFontOfSize:34];
        phonePrefix.textColor = [UIColor blackColor];

        // ---- 右侧：获取验证码按钮（Block 回调，避免实例方法问题） ----
        UIButton *getCodeBtn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
        getCodeBtn.frame = CGRectMake(cardX + cardW - 130, cardY + 118, 102, 46);
        getCodeBtn.backgroundColor = [UIColor colorWithRed:0.95 green:0.25 blue:0.25 alpha:1.0];
        getCodeBtn.layer.cornerRadius = 8.0;
        getCodeBtn.layer.masksToBounds = YES;
        [getCodeBtn setTitle:@"获取验证码" forState:UIControlStateNormal];
        [getCodeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [getCodeBtn.titleLabel setFont:[UIFont boldSystemFontOfSize:15]];
        [getCodeBtn addTarget:self
                        action:@selector(mockGetCodeTapped)
              forControlEvents:UIControlEventTouchUpInside];

        // ---- 底部小提示 ----
        UILabel *tip = [[UILabel alloc] initWithFrame:CGRectMake(cardX + 24, cardY + cardH - 46, cardW - 48, 24)];
        tip.text = @"（本地模拟验证，未发送短信）";
        tip.font = [UIFont systemFontOfSize:11];
        tip.textAlignment = NSTextAlignmentCenter;
        tip.textColor = [UIColor colorWithWhite:0.6 alpha:1.0];

        [card addSubview:successLabel];
        [card addSubview:divider];
        [card addSubview:phoneTitle];
        [card addSubview:phonePrefix];
        [card addSubview:getCodeBtn];
        [card addSubview:tip];

        [mask addSubview:card];
        [keyWindow addSubview:mask];

        // 弹入动画
        card.transform = CGAffineTransformMakeScale(0.9, 0.9);
        card.alpha = 0.0f;
        [UIView animateWithDuration:0.22
                              delay:0.0
                            options:UIViewAnimationOptionCurveEaseOut
                         animations:^{
                             card.transform = CGAffineTransformMakeScale(1.0, 1.0);
                             card.alpha = 1.0f;
                         } completion:nil];
    });
}

// ============================================================
// 获取验证码按钮的动作：在 UIButton 的分类里实现，安全且无 hook 依赖
// ============================================================
@interface UIButton (MockCodeAction)
@end

@implementation UIButton (MockCodeAction)
- (void)mockGetCodeTapped
{
    NSLog(@"[douyin-recover-mock] 用户点击了 获取验证码（仅模拟，不发送短信）");
    showMockCodeAlert();
}
@end

// ============================================================
// 主 Hook：拦截 UIControl（UIButton 是 UIControl 的子类）
// 当点击的按钮标题是“验证 / 下一步 / 身份验证 / 确定”时，
// 检查当前页面是否已填入“抖音号”和“身份证号”，
// 两者都填了就拦截原动作，弹出模拟成功界面。
// ============================================================
%hook UIControl
- (void)sendAction:(SEL)action to:(id)target forEvent:(UIEvent *)event
{
    // 只关心按钮类控件
    if (![self isKindOfClass:[UIButton class]]) {
        return %orig;
    }

    NSString *title = [self currentTitle];
    if (!title) {
        return %orig;
    }

    // 匹配验证类按钮
    BOOL isVerifyBtn = [title isEqualToString:@"验证"]
                    || [title isEqualToString:@"下一步"]
                    || [title isEqualToString:@"身份验证"]
                    || [title isEqualToString:@"确定"]
                    || [title containsString:@"验证"];
    if (!isVerifyBtn) {
        return %orig;
    }

    // 收集页面上所有输入框
    NSArray<UITextField *> *fields = collectTextFieldsFromView(self);

    UITextField *douyinField = nil;
    UITextField *idCardField = nil;

    for (UITextField *tf in fields) {
        NSString *text = tf.text ?: @"";
        if (text.length == 0) continue; // 空框跳过
        if (isIdCardField(tf)) {
            idCardField = tf;
        } else if (isDouyinIdField(tf)) {
            douyinField = tf;
        }
    }

    // 抖音号 + 身份证号 都填了 → 拦截，弹模拟成功界面
    if (douyinField && idCardField) {
        [douyinField endEditing:YES];
        [idCardField endEditing:YES];

        NSLog(@"[douyin-recover-mock] 拦截到身份验证点击，抖音号已填、身份证号已填 → 弹出模拟成功界面");
        showVerifySuccessOverlay();
        return; // 不执行原验证逻辑
    }

    return %orig;
}
%end

// ============================================================
// 辅助 Hook：在身份证输入框结束时记录日志，方便调试
// ============================================================
%hook UITextField
- (void)textFieldDidEndEditing:(UITextField *)tf
{
    NSLog(@"[douyin-recover-mock] 输入框结束编辑：placeholder=%@ text=%@", self.placeholder, self.text);
    return %orig;
}
%end
