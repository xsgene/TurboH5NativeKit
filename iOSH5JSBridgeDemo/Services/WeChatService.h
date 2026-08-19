//
//  WeChatService.h
//  iOSH5JSBridgeDemo
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^ServiceCompletionBlock)(NSInteger code, NSString *message, id _Nullable data);

@interface WeChatService : NSObject

+ (instancetype)sharedService;

- (void)authLoginWithParams:(NSDictionary *)params completion:(ServiceCompletionBlock)completion;
- (void)shareWithParams:(NSDictionary *)params completion:(ServiceCompletionBlock)completion;
- (void)payWithParams:(NSDictionary *)params completion:(ServiceCompletionBlock)completion;

@end

NS_ASSUME_NONNULL_END
