//
//  JSBridgeManager.h
//  iOSH5JSBridgeDemo
//

#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^JSBridgeCallback)(NSInteger code, NSString *message, id _Nullable data);

@interface JSBridgeManager : NSObject <WKScriptMessageHandler>

@property (nonatomic, weak) WKWebView *webView;
@property (nonatomic, weak) UIViewController *viewController;

+ (instancetype)sharedManager;

- (void)registerHandlerForScriptController:(WKUserContentController *)contentController;
- (void)removeHandlerFromScriptController:(WKUserContentController *)contentController;

- (void)sendCallback:(NSString *)callbackId code:(NSInteger)code message:(NSString *)message data:(id _Nullable)data;

@end

NS_ASSUME_NONNULL_END
