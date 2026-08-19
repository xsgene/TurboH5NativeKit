//
//  PermissionService.h
//  iOSH5JSBridgeDemo
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^PermissionCompletionBlock)(NSInteger code, NSString *message, id _Nullable data);

@interface PermissionService : NSObject

+ (instancetype)sharedService;

- (void)queryMicrophonePermissionWithParams:(NSDictionary *)params completion:(PermissionCompletionBlock)completion;
- (void)requestMicrophonePermissionWithParams:(NSDictionary *)params completion:(PermissionCompletionBlock)completion;

@end

NS_ASSUME_NONNULL_END
