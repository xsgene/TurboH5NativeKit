//
//  PermissionService.m
//  iOSH5JSBridgeDemo
//

#import "PermissionService.h"
#import <AVFoundation/AVFoundation.h>

@implementation PermissionService

+ (instancetype)sharedService {
    static PermissionService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[PermissionService alloc] init];
    });
    return instance;
}

- (void)queryMicrophonePermissionWithParams:(NSDictionary *)params completion:(PermissionCompletionBlock)completion {
    AVAudioSessionRecordPermission permission = [[AVAudioSession sharedInstance] recordPermission];
    NSString *statusString = @"unknown";
    BOOL granted = NO;

    switch (permission) {
        case AVAudioSessionRecordPermissionGranted:
            statusString = @"granted";
            granted = YES;
            break;
        case AVAudioSessionRecordPermissionDenied:
            statusString = @"denied";
            granted = NO;
            break;
        case AVAudioSessionRecordPermissionUndetermined:
            statusString = @"undetermined";
            granted = NO;
            break;
        default:
            break;
    }

    NSDictionary *data = @{
        @"permission": @"microphone",
        @"status": statusString,
        @"granted": @(granted)
    };

    if (completion) {
        completion(200, @"查询麦克风权限成功", data);
    }
}

- (void)requestMicrophonePermissionWithParams:(NSDictionary *)params completion:(PermissionCompletionBlock)completion {
    AVAudioSessionRecordPermission permission = [[AVAudioSession sharedInstance] recordPermission];

    if (permission == AVAudioSessionRecordPermissionGranted) {
        if (completion) {
            completion(200, @"麦克风权限已授权", @{@"granted": @YES, @"status": @"granted"});
        }
        return;
    }

    [[AVAudioSession sharedInstance] requestRecordPermission:^(BOOL granted) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSString *statusString = granted ? @"granted" : @"denied";
            if (completion) {
                completion(200, granted ? @"申请麦克风权限成功" : @"麦克风权限被拒绝", @{@"granted": @(granted), @"status": statusString});
            }
        });
    }];
}

@end
