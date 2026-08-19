//
//  AlipayService.m
//  iOSH5JSBridgeDemo
//

#import "AlipayService.h"

@implementation AlipayService

+ (instancetype)sharedService {
    static AlipayService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[AlipayService alloc] init];
    });
    return instance;
}

- (void)authLoginWithParams:(NSDictionary *)params completion:(AlipayCompletionBlock)completion {
    NSString *authInfo = params[@"authInfo"] ?: @"app_id=2021000000000000&biz_type=openservice";

    NSDictionary *data = @{
        @"authCode": [NSString stringWithFormat:@"alipay_auth_code_%ld", (long)[[NSDate date] timeIntervalSince1970]],
        @"resultCode": @"200",
        @"userId": @"2088102123456789",
        @"authInfo": authInfo
    };

    if (completion) {
        completion(200, @"支付宝授权登录成功", data);
    }
}

- (void)payWithParams:(NSDictionary *)params completion:(AlipayCompletionBlock)completion {
    NSString *orderString = params[@"orderString"] ?: @"app_id=2021000000000000&out_trade_no=12345678";

    NSDictionary *data = @{
        @"resultStatus": @"9000", // 9000 标识支付成功
        @"memo": @"支付成功",
        @"tradeNo": [NSString stringWithFormat:@"ali_trade_%ld", (long)[[NSDate date] timeIntervalSince1970]],
        @"orderString": orderString
    };

    if (completion) {
        completion(200, @"支付宝支付成功", data);
    }
}

@end
