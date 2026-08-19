//
//  ViewController.m
//  iOSH5JSBridgeDemo
//

#import "ViewController.h"
#import "JSBridgeManager.h"

@interface ViewController () <WKNavigationDelegate>

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.title = @"H5与Native Bridge Demo";
    self.view.backgroundColor = [UIColor whiteColor];

    [self setupWebView];
    [self loadH5Page];
}

- (void)setupWebView {
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    WKUserContentController *userContentController = [[WKUserContentController alloc] init];
    config.userContentController = userContentController;

    self.webView = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:config];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.webView.navigationDelegate = self;
    [self.view addSubview:self.webView];

    // 配置 JSBridgeManager
    JSBridgeManager *bridgeManager = [JSBridgeManager sharedManager];
    bridgeManager.webView = self.webView;
    bridgeManager.viewController = self;
    [bridgeManager registerHandlerForScriptController:userContentController];
}

- (void)loadH5Page {
    NSString *filePath = [[NSBundle mainBundle] pathForResource:@"index" ofType:@"html"];
    if (filePath) {
        NSURL *fileURL = [NSURL fileURLWithPath:filePath];
        [self.webView loadFileURL:fileURL allowingReadAccessToURL:[fileURL URLByDeletingLastPathComponent]];
    } else {
        NSLog(@"[ViewController] index.html 文件未在 Bundle 中找到");
    }
}

- (void)dealloc {
    [[JSBridgeManager sharedManager] removeHandlerFromScriptController:self.webView.configuration.userContentController];
}

@end
