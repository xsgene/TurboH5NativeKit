//
//  AlipayService.h
//  iOSH5JSBridgeDemo
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^AlipayCompletionBlock)(NSInteger code, NSString *message, id _Nullable data);

@interface AlipayService : NSObject

+ (instancetype)sharedService;

- (void)authLoginWithParams:(NSDictionary *)params completion:(AlipayCompletionBlock)completion;
- (void)payWithParams:(NSDictionary *)params completion:(AlipayCompletionBlock)completion;

@end

NS_ASSUME_NONNULL_END
