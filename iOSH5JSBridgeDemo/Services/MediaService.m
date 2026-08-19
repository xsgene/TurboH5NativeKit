//
//  MediaService.m
//  iOSH5JSBridgeDemo
//

#import "MediaService.h"
#import <AVFoundation/AVFoundation.h>
#import <Photos/Photos.h>
#import <MobileCoreServices/MobileCoreServices.h>

@interface MediaService () <UIImagePickerControllerDelegate, UINavigationControllerDelegate, AVCaptureMetadataOutputObjectsDelegate>

@property (nonatomic, copy, nullable) MediaCompletionBlock currentCompletion;
@property (nonatomic, strong, nullable) UIViewController *scanVC;
@property (nonatomic, strong, nullable) AVCaptureSession *captureSession;

@end

@implementation MediaService

+ (instancetype)sharedService {
    static MediaService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[MediaService alloc] init];
    });
    return instance;
}

#pragma mark - 相机拍照

- (void)takePhotoWithViewController:(UIViewController *)viewController params:(NSDictionary *)params completion:(MediaCompletionBlock)completion {
    if (![UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
        if (completion) {
            completion(400, @"当前设备不支持相机", nil);
        }
        return;
    }

    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if (status == AVAuthorizationStatusDenied || status == AVAuthorizationStatusRestricted) {
        if (completion) {
            completion(403, @"相机权限已被拒绝", nil);
        }
        return;
    }

    self.currentCompletion = completion;

    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = UIImagePickerControllerSourceTypeCamera;
    picker.mediaTypes = @[(NSString *)kUTTypeImage];
    picker.delegate = self;
    picker.modalPresentationStyle = UIModalPresentationFullScreen;

    [viewController presentViewController:picker animated:YES completion:nil];
}

#pragma mark - 选取相册图片和视频

- (void)pickMediaWithViewController:(UIViewController *)viewController params:(NSDictionary *)params completion:(MediaCompletionBlock)completion {
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status == PHAuthorizationStatusDenied || status == PHAuthorizationStatusRestricted) {
        if (completion) {
            completion(403, @"相册权限已被拒绝", nil);
        }
        return;
    }

    self.currentCompletion = completion;

    NSString *mediaTypeParam = params[@"mediaType"] ?: @"all"; // image, video, all
    NSMutableArray *mediaTypes = [NSMutableArray array];

    if ([mediaTypeParam isEqualToString:@"image"]) {
        [mediaTypes addObject:(NSString *)kUTTypeImage];
    } else if ([mediaTypeParam isEqualToString:@"video"]) {
        [mediaTypes addObject:(NSString *)kUTTypeMovie];
    } else {
        [mediaTypes addObject:(NSString *)kUTTypeImage];
        [mediaTypes addObject:(NSString *)kUTTypeMovie];
    }

    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    picker.mediaTypes = mediaTypes;
    picker.delegate = self;

    [viewController presentViewController:picker animated:YES completion:nil];
}

#pragma mark - UIImagePickerControllerDelegate

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerPHImagePropertyKey,id> *)info {
    [picker dismissViewControllerAnimated:YES completion:nil];

    NSString *mediaType = info[UIImagePickerControllerMediaType];

    if (UTTypeConformsTo((__bridge CFStringRef)mediaType, kUTTypeImage)) {
        UIImage *image = info[UIImagePickerControllerOriginalImage];
        NSData *imageData = UIImageJPEGRepresentation(image, 0.8);
        NSString *base64String = [imageData base64EncodedStringWithOptions:0];

        NSDictionary *data = @{
            @"mediaType": @"image",
            @"base64": [NSString stringWithFormat:@"data:image/jpeg;base64,%@", base64String],
            @"width": @(image.size.width),
            @"height": @(image.size.height)
        };

        if (self.currentCompletion) {
            self.currentCompletion(200, @"获取图片成功", data);
            self.currentCompletion = nil;
        }
    } else if (UTTypeConformsTo((__bridge CFStringRef)mediaType, kUTTypeMovie)) {
        NSURL *videoURL = info[UIImagePickerControllerMediaURL];

        NSDictionary *data = @{
            @"mediaType": @"video",
            @"videoPath": videoURL.path ?: @"",
            @"videoUrl": videoURL.absoluteString ?: @""
        };

        if (self.currentCompletion) {
            self.currentCompletion(200, @"获取视频成功", data);
            self.currentCompletion = nil;
        }
    }
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
    if (self.currentCompletion) {
        self.currentCompletion(401, @"用户取消选择", nil);
        self.currentCompletion = nil;
    }
}

#pragma mark - 相机扫码

- (void)scanQRCodeWithViewController:(UIViewController *)viewController params:(NSDictionary *)params completion:(MediaCompletionBlock)completion {
    if (![UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
        if (completion) {
            completion(400, @"设备不支持相机扫码", nil);
        }
        return;
    }

    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if (status == AVAuthorizationStatusDenied || status == AVAuthorizationStatusRestricted) {
        if (completion) {
            completion(403, @"相机权限已被拒绝", nil);
        }
        return;
    }

    self.currentCompletion = completion;

    AVCaptureDevice *device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
    NSError *error = nil;
    AVCaptureDeviceInput *input = [AVCaptureDeviceInput deviceInputWithDevice:device error:&error];
    if (error || !input) {
        if (completion) {
            completion(500, @"相机初始化失败", nil);
        }
        return;
    }

    AVCaptureMetadataOutput *output = [[AVCaptureMetadataOutput alloc] init];
    self.captureSession = [[AVCaptureSession alloc] init];
    if ([self.captureSession canAddInput:input]) {
        [self.captureSession addInput:input];
    }
    if ([self.captureSession canAddOutput:output]) {
        [self.captureSession addOutput:output];
    }

    [output setMetadataObjectsDelegate:self queue:dispatch_get_main_queue()];
    [output setMetadataObjectTypes:@[AVMetadataObjectTypeQRCode, AVMetadataObjectTypeEAN13Code, AVMetadataObjectTypeEAN8Code, AVMetadataObjectTypeCode128Code]];

    UIViewController *scanVC = [[UIViewController alloc] init];
    scanVC.title = @"扫一扫";
    scanVC.view.backgroundColor = [UIColor blackColor];

    AVCaptureVideoPreviewLayer *previewLayer = [AVCaptureVideoPreviewLayer layerWithSession:self.captureSession];
    previewLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
    previewLayer.frame = scanVC.view.bounds;
    [scanVC.view.layer addSublayer:previewLayer];

    UIButton *cancelBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    [cancelBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    cancelBtn.frame = CGRectMake(20, 40, 60, 40);
    [cancelBtn addTarget:self action:@selector(cancelScan) forControlEvents:UIControlEventTouchUpInside];
    [scanVC.view addSubview:cancelBtn];

    self.scanVC = scanVC;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:scanVC];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;

    [viewController presentViewController:nav animated:YES completion:^{
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [self.captureSession startRunning];
        });
    }];
}

- (void)cancelScan {
    if (self.captureSession && self.captureSession.isRunning) {
        [self.captureSession stopRunning];
    }
    if (self.scanVC) {
        [self.scanVC dismissViewControllerAnimated:YES completion:nil];
        self.scanVC = nil;
    }
    if (self.currentCompletion) {
        self.currentCompletion(401, @"取消扫码", nil);
        self.currentCompletion = nil;
    }
}

#pragma mark - AVCaptureMetadataOutputObjectsDelegate

- (void)captureOutput:(AVCaptureOutput *)output didOutputMetadataObjects:(NSArray<__kindof AVMetadataObject *> *)metadataObjects fromConnection:(AVCaptureConnection *)connection {
    if (metadataObjects.count > 0) {
        AVMetadataMachineReadableCodeObject *metadataObj = metadataObjects.firstObject;
        NSString *stringValue = metadataObj.stringValue;

        [self.captureSession stopRunning];
        [self.scanVC dismissViewControllerAnimated:YES completion:nil];
        self.scanVC = nil;

        if (self.currentCompletion) {
            self.currentCompletion(200, @"扫码成功", @{@"result": stringValue ?: @"", @"type": metadataObj.type});
            self.currentCompletion = nil;
        }
    }
}

@end
