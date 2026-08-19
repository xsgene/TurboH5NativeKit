//
//  RouterService.m
//  iOSH5JSBridgeDemo
//

#import "RouterService.h"
#import <UIKit/UIKit.h>

@implementation RouterService

+ (instancetype)sharedService {
    static RouterService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[RouterService alloc] init];
    });
    return instance;
}

- (void)openExternalLinkWithParams:(NSDictionary *)params completion:(RouterCompletionBlock)completion {
    NSString *urlString = params[@"url"];
    if (!urlString || urlString.length == 0) {
        if (completion) {
            completion(400, @"链接地址不能为空", nil);
        }
        return;
    }

    NSURL *url = [NSURL URLWithString:urlString];
    if (!url) {
        if (completion) {
            completion(400, @"无效的链接地址", nil);
        }
        return;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        if ([[UIApplication sharedApplication] canOpenURL:url]) {
            [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:^(BOOL success) {
                if (completion) {
                    if (success) {
                        completion(200, @"成功打开外部链接", @{@"url": urlString});
                    } else {
                        completion(500, @"打开外部链接失败", nil);
                    }
                }
            }];
        } else {
            if (completion) {
                completion(400, @"系统无法打开该链接", nil);
            }
        }
    });
}

@end
