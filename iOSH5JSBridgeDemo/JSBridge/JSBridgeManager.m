//
//  JSBridgeManager.m
//  iOSH5JSBridgeDemo
//

#import "JSBridgeManager.h"
#import "WeChatService.h"
#import "AlipayService.h"
#import "MediaService.h"
#import "PermissionService.h"
#import "FileService.h"
#import "QRCodeService.h"
#import "RouterService.h"

static NSString * const kJSBridgeMessageName = @"JSBridge";

@implementation JSBridgeManager

+ (instancetype)sharedManager {
    static JSBridgeManager *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[JSBridgeManager alloc] init];
    });
    return instance;
}

- (void)registerHandlerForScriptController:(WKUserContentController *)contentController {
    [contentController removeScriptMessageHandlerForName:kJSBridgeMessageName];
    [contentController addScriptMessageHandler:self name:kJSBridgeMessageName];
}

- (void)removeHandlerFromScriptController:(WKUserContentController *)contentController {
    [contentController removeScriptMessageHandlerForName:kJSBridgeMessageName];
}

#pragma mark - WKScriptMessageHandler

- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message {
    if (![message.name isEqualToString:kJSBridgeMessageName]) {
        return;
    }

    NSDictionary *body = message.body;
    if (![body isKindOfClass:[NSDictionary class]]) {
        return;
    }

    NSString *action = body[@"action"];
    NSDictionary *params = body[@"params"] ?: @{};
    NSString *callbackId = body[@"callbackId"];

    if (!action || action.length == 0) {
        if (callbackId) {
            [self sendCallback:callbackId code:400 message:@"Action不能为空" data:nil];
        }
        return;
    }

    [self dispatchAction:action params:params callbackId:callbackId];
}

#pragma mark - Action Dispatcher

- (void)dispatchAction:(NSString *)action params:(NSDictionary *)params callbackId:(NSString *)callbackId {
    __weak typeof(self) weakSelf = self;

    // 微信相关功能
    if ([action isEqualToString:@"wechatAuthLogin"]) {
        [[WeChatService sharedService] authLoginWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    } else if ([action isEqualToString:@"wechatShare"]) {
        [[WeChatService sharedService] shareWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    } else if ([action isEqualToString:@"wechatPay"]) {
        [[WeChatService sharedService] payWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    }
    // 支付宝相关功能
    else if ([action isEqualToString:@"alipayAuthLogin"]) {
        [[AlipayService sharedService] authLoginWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    } else if ([action isEqualToString:@"alipayPay"]) {
        [[AlipayService sharedService] payWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    }
    // 媒体相关功能
    else if ([action isEqualToString:@"takePhoto"]) {
        [[MediaService sharedService] takePhotoWithViewController:self.viewController params:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    } else if ([action isEqualToString:@"pickMedia"]) {
        [[MediaService sharedService] pickMediaWithViewController:self.viewController params:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    } else if ([action isEqualToString:@"scanQRCode"]) {
        [[MediaService sharedService] scanQRCodeWithViewController:self.viewController params:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    }
    // 麦克风权限
    else if ([action isEqualToString:@"queryMicrophonePermission"]) {
        [[PermissionService sharedService] queryMicrophonePermissionWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    } else if ([action isEqualToString:@"requestMicrophonePermission"]) {
        [[PermissionService sharedService] requestMicrophonePermissionWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    }
    // 文件与相册
    else if ([action isEqualToString:@"downloadFile"]) {
        [[FileService sharedService] downloadFileWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    } else if ([action isEqualToString:@"saveNetworkImage"]) {
        [[FileService sharedService] saveNetworkImageToAlbumWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    } else if ([action isEqualToString:@"generateQRCode"]) {
        [[QRCodeService sharedService] generateQRCodeWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    }
    // 路由/外部链接
    else if ([action isEqualToString:@"openExternalLink"]) {
        [[RouterService sharedService] openExternalLinkWithParams:params completion:^(NSInteger code, NSString *msg, id data) {
            [weakSelf sendCallback:callbackId code:code message:msg data:data];
        }];
    } else {
        [self sendCallback:callbackId code:404 message:[NSString stringWithFormat:@"未知的Action: %@", action] data:nil];
    }
}

#pragma mark - Send Callback to JavaScript

- (void)sendCallback:(NSString *)callbackId code:(NSInteger)code message:(NSString *)message data:(id)data {
    if (!callbackId || callbackId.length == 0 || !self.webView) {
        return;
    }

    NSMutableDictionary *response = [NSMutableDictionary dictionary];
    response[@"code"] = @(code);
    response[@"message"] = message ?: @"";
    if (data) {
        response[@"data"] = data;
    }

    NSError *error = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:response options:0 error:&error];
    if (error || !jsonData) {
        return;
    }

    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    NSString *jsScript = [NSString stringWithFormat:@"window.JSBridge && window.JSBridge.handleCallback('%@', %@);", callbackId, jsonString];

    dispatch_async(dispatch_get_main_queue(), ^{
        [self.webView evaluateJavaScript:jsScript completionHandler:nil];
    });
}

@end
