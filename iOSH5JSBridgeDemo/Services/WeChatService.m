//
//  WeChatService.m
//  iOSH5JSBridgeDemo
//

#import "WeChatService.h"

@implementation WeChatService

+ (instancetype)sharedService {
    static WeChatService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[WeChatService alloc] init];
    });
    return instance;
}

- (void)authLoginWithParams:(NSDictionary *)params completion:(ServiceCompletionBlock)completion {
    // 模拟微信授权登录调用
    NSString *scope = params[@"scope"] ?: @"snsapi_userinfo";
    NSString *state = params[@"state"] ?: @"wechat_sdk_demo";

    // 返回模拟授权 Code 及用户信息
    NSDictionary *data = @{
        @"authCode": [NSString stringWithFormat:@"wx_auth_code_%ld", (long)[[NSDate date] timeIntervalSince1970]],
        @"openid": @"wx_openid_mock_123456",
        @"nickname": @"微信测试用户",
        @"avatarUrl": @"https://thirdwx.qlogo.cn/mmopen/vi_32/POG",
        @"scope": scope,
        @"state": state
    };

    if (completion) {
        completion(200, @"微信授权登录成功", data);
    }
}

- (void)shareWithParams:(NSDictionary *)params completion:(ServiceCompletionBlock)completion {
    NSString *type = params[@"type"] ?: @"text"; // text, image, web
    NSString *title = params[@"title"] ?: @"分享标题";
    NSString *description = params[@"description"] ?: @"分享描述信息";
    NSString *url = params[@"url"] ?: @"https://www.apple.com";
    NSInteger scene = [params[@"scene"] integerValue]; // 0: 聊天, 1: 朋友圈

    NSDictionary *data = @{
        @"shareType": type,
        @"title": title,
        @"description": description,
        @"targetUrl": url,
        @"scene": scene == 1 ? @"朋友圈" : @"好友"
    };

    if (completion) {
        completion(200, @"微信分享成功", data);
    }
}

- (void)payWithParams:(NSDictionary *)params completion:(ServiceCompletionBlock)completion {
    NSString *partnerId = params[@"partnerId"] ?: @"1900000109";
    NSString *prepayId = params[@"prepayId"] ?: @"wx201411101639507cbfb08ced0045663177";
    NSString *nonceStr = params[@"nonceStr"] ?: @"5K8264ILTKCH16CQ2502SI8ZNMTM67VS";

    NSDictionary *data = @{
        @"partnerId": partnerId,
        @"prepayId": prepayId,
        @"nonceStr": nonceStr,
        @"transactionId": [NSString stringWithFormat:@"wx_trans_%ld", (long)[[NSDate date] timeIntervalSince1970]],
        @"payStatus": @"SUCCESS"
    };

    if (completion) {
        completion(200, @"微信支付成功", data);
    }
}

@end
