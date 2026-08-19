//
//  FileService.m
//  iOSH5JSBridgeDemo
//

#import "FileService.h"
#import <Photos/Photos.h>

@implementation FileService

+ (instancetype)sharedService {
    static FileService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[FileService alloc] init];
    });
    return instance;
}

- (void)downloadFileWithParams:(NSDictionary *)params completion:(FileCompletionBlock)completion {
    NSString *urlString = params[@"url"];
    if (!urlString || urlString.length == 0) {
        if (completion) {
            completion(400, @"下载URL不能为空", nil);
        }
        return;
    }

    NSURL *url = [NSURL URLWithString:urlString];
    if (!url) {
        if (completion) {
            completion(400, @"无效的下载URL", nil);
        }
        return;
    }

    NSURLSessionDownloadTask *downloadTask = [[NSURLSession sharedSession] downloadTaskWithURL:url completionHandler:^(NSURL * _Nullable location, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                if (completion) {
                    completion(500, [NSString stringWithFormat:@"下载失败: %@", error.localizedDescription], nil);
                }
                return;
            }

            NSString *fileName = params[@"fileName"];
            if (!fileName || fileName.length == 0) {
                fileName = response.suggestedFilename ?: [url lastPathComponent];
            }
            if (!fileName || fileName.length == 0) {
                fileName = [NSString stringWithFormat:@"file_%ld", (long)[[NSDate date] timeIntervalSince1970]];
            }

            NSString *documentsPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
            NSString *destinationPath = [documentsPath stringByAppendingPathComponent:fileName];
            NSURL *destinationURL = [NSURL fileURLWithPath:destinationPath];

            NSFileManager *fileManager = [NSFileManager defaultManager];
            if ([fileManager fileExistsAtPath:destinationPath]) {
                [fileManager removeItemAtPath:destinationPath error:nil];
            }

            NSError *moveError = nil;
            BOOL success = [fileManager moveItemAtURL:location toURL:destinationURL error:&moveError];
            if (success) {
                if (completion) {
                    completion(200, @"文件下载成功", @{
                        @"filePath": destinationPath,
                        @"fileName": fileName,
                        @"fileSize": @([fileManager attributesOfItemAtPath:destinationPath error:nil].fileSize)
                    });
                }
            } else {
                if (completion) {
                    completion(500, [NSString stringWithFormat:@"保存文件失败: %@", moveError.localizedDescription], nil);
                }
            }
        });
    }];

    [downloadTask resume];
}

- (void)saveNetworkImageToAlbumWithParams:(NSDictionary *)params completion:(FileCompletionBlock)completion {
    NSString *imageUrlString = params[@"url"];
    if (!imageUrlString || imageUrlString.length == 0) {
        if (completion) {
            completion(400, @"图片URL不能为空", nil);
        }
        return;
    }

    NSURL *url = [NSURL URLWithString:imageUrlString];
    if (!url) {
        if (completion) {
            completion(400, @"无效的图片URL", nil);
        }
        return;
    }

    NSURLSessionDataTask *dataTask = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error || !data) {
                if (completion) {
                    completion(500, [NSString stringWithFormat:@"图片下载失败: %@", error ? error.localizedDescription : @"无数据"], nil);
                }
                return;
            }

            UIImage *image = [UIImage imageWithData:data];
            if (!image) {
                if (completion) {
                    completion(500, @"下载的数据不是有效的图片", nil);
                }
                return;
            }

            [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (status == PHAuthorizationStatusAuthorized || status == PHAuthorizationStatusLimited) {
                        [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
                            [PHAssetChangeRequest creationRequestForAssetFromImage:image];
                        } completionHandler:^(BOOL success, NSError * _Nullable saveError) {
                            dispatch_async(dispatch_get_main_queue(), ^{
                                if (success) {
                                    if (completion) {
                                        completion(200, @"网络图片成功保存到系统相册", @{@"url": imageUrlString});
                                    }
                                } else {
                                    if (completion) {
                                        completion(500, [NSString stringWithFormat:@"保存相册失败: %@", saveError.localizedDescription], nil);
                                    }
                                }
                            });
                        }];
                    } else {
                        if (completion) {
                            completion(403, @"没有访问相册的权限", nil);
                        }
                    }
                });
            }];
        });
    }];

    [dataTask resume];
}

@end
