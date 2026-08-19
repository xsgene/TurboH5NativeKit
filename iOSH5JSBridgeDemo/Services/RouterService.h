//
//  RouterService.h
//  iOSH5JSBridgeDemo
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^RouterCompletionBlock)(NSInteger code, NSString *message, id _Nullable data);

@interface RouterService : NSObject

+ (instancetype)sharedService;

- (void)openExternalLinkWithParams:(NSDictionary *)params completion:(RouterCompletionBlock)completion;

@end

NS_ASSUME_NONNULL_END
