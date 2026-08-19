//
//  MediaService.h
//  iOSH5JSBridgeDemo
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^MediaCompletionBlock)(NSInteger code, NSString *message, id _Nullable data);

@interface MediaService : NSObject

+ (instancetype)sharedService;

- (void)takePhotoWithViewController:(UIViewController *)viewController params:(NSDictionary *)params completion:(MediaCompletionBlock)completion;
- (void)pickMediaWithViewController:(UIViewController *)viewController params:(NSDictionary *)params completion:(MediaCompletionBlock)completion;
- (void)scanQRCodeWithViewController:(UIViewController *)viewController params:(NSDictionary *)params completion:(MediaCompletionBlock)completion;

@end

NS_ASSUME_NONNULL_END
