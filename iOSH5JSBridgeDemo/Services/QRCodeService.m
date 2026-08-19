//
//  QRCodeService.m
//  iOSH5JSBridgeDemo
//

#import "QRCodeService.h"
#import <CoreImage/CoreImage.h>
#import <Photos/Photos.h>

@implementation QRCodeService

+ (instancetype)sharedService {
    static QRCodeService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[QRCodeService alloc] init];
    });
    return instance;
}

- (void)generateQRCodeWithParams:(NSDictionary *)params completion:(QRCodeCompletionBlock)completion {
    NSString *content = params[@"content"];
    if (!content || content.length == 0) {
        if (completion) {
            completion(400, @"二维码内容不能为空", nil);
        }
        return;
    }

    BOOL saveToAlbum = [params[@"saveToAlbum"] boolValue];
    CGFloat width = [params[@"size"] floatValue] > 0 ? [params[@"size"] floatValue] : 300.0;

    // 生成二维码 CIImage
    NSData *stringData = [content dataUsingEncoding:NSUTF8StringEncoding];
    CIFilter *qrFilter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    [qrFilter setValue:stringData forKey:@"inputMessage"];
    [qrFilter setValue:@"M" forKey:@"inputCorrectionLevel"];

    CIImage *ciImage = qrFilter.outputImage;
    if (!ciImage) {
        if (completion) {
            completion(500, @"二维码生成失败", nil);
        }
        return;
    }

    // 放大以清晰显示
    CGRect extent = CGRectIntegral(ciImage.extent);
    CGFloat scale = MIN(width/CGRectGetWidth(extent), width/CGRectGetHeight(extent));

    size_t imgWidth = CGRectGetWidth(extent) * scale;
    size_t imgHeight = CGRectGetHeight(extent) * scale;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
    CGContextRef bitmapRef = CGBitmapContextCreate(nil, imgWidth, imgHeight, 8, 0, cs, (CGBitmapInfo)kCGImageAlphaNone);
    CIContext *context = [CIContext contextWithOptions:nil];
    CGImageRef bitmapImage = [context createCGImage:ciImage fromRect:extent];
    CGContextSetInterpolationQuality(bitmapRef, kCGInterpolationNone);
    CGContextScaleCTM(bitmapRef, scale, scale);
    CGContextDrawImage(bitmapRef, extent, bitmapImage);

    CGImageRef scaledImage = CGBitmapContextCreateImage(bitmapRef);
    CGContextRelease(bitmapRef);
    CGColorSpaceRelease(cs);
    CGImageRelease(bitmapImage);

    UIImage *qrCodeImage = [UIImage imageWithCGImage:scaledImage];
    CGImageRelease(scaledImage);

    NSData *imageData = UIImagePNGRepresentation(qrCodeImage);
    NSString *base64String = [imageData base64EncodedStringWithOptions:0];
    NSString *dataURL = [NSString stringWithFormat:@"data:image/png;base64,%@", base64String];

    if (saveToAlbum) {
        [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (status == PHAuthorizationStatusAuthorized || status == PHAuthorizationStatusLimited) {
                    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
                        [PHAssetChangeRequest creationRequestForAssetFromImage:qrCodeImage];
                    } completionHandler:^(BOOL success, NSError * _Nullable error) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            if (success) {
                                if (completion) {
                                    completion(200, @"二维码生成并成功保存到相册", @{
                                        @"base64Image": dataURL,
                                        @"savedToAlbum": @YES
                                    });
                                }
                            } else {
                                if (completion) {
                                    completion(500, [NSString stringWithFormat:@"保存相册失败: %@", error.localizedDescription], @{
                                        @"base64Image": dataURL,
                                        @"savedToAlbum": @NO
                                    });
                                }
                            }
                        });
                    }];
                } else {
                    if (completion) {
                        completion(403, @"没有相册保存权限", @{
                            @"base64Image": dataURL,
                            @"savedToAlbum": @NO
                        });
                    }
                }
            });
        }];
    } else {
        if (completion) {
            completion(200, @"二维码生成成功", @{
                @"base64Image": dataURL,
                @"savedToAlbum": @NO
            });
        }
    }
}

@end
