//
//  FileService.h
//  iOSH5JSBridgeDemo
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^FileCompletionBlock)(NSInteger code, NSString *message, id _Nullable data);

@interface FileService : NSObject

+ (instancetype)sharedService;

- (void)downloadFileWithParams:(NSDictionary *)params completion:(FileCompletionBlock)completion;
- (void)saveNetworkImageToAlbumWithParams:(NSDictionary *)params completion:(FileCompletionBlock)completion;

@end

NS_ASSUME_NONNULL_END
