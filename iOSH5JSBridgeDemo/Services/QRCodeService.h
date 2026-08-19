//
//  QRCodeService.h
//  iOSH5JSBridgeDemo
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^QRCodeCompletionBlock)(NSInteger code, NSString *message, id _Nullable data);

@interface QRCodeService : NSObject

+ (instancetype)sharedService;

- (void)generateQRCodeWithParams:(NSDictionary *)params completion:(QRCodeCompletionBlock)completion;

@end

NS_ASSUME_NONNULL_END
