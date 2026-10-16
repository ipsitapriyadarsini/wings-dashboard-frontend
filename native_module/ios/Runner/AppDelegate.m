#import "AppDelegate.h"
#import "FlutterPluginRegistrant/GeneratedPluginRegistrant.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
  // Plugins are registered in SceneDelegate, once the Flutter window exists.
  return [super application:application didFinishLaunchingWithOptions:launchOptions];
}

@end

// iOS 27+ requires the UIScene lifecycle. The scene loads Main.storyboard and
// hands its window to FlutterAppDelegate so plugin registration can find the
// root FlutterViewController.
@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>
@property(strong, nonatomic) UIWindow *window;
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene
    willConnectToSession:(UISceneSession *)session
                 options:(UISceneConnectionOptions *)connectionOptions {
  AppDelegate *appDelegate = (AppDelegate *)UIApplication.sharedApplication.delegate;
  appDelegate.window = self.window;
  [GeneratedPluginRegistrant registerWithRegistry:appDelegate];
}

@end
