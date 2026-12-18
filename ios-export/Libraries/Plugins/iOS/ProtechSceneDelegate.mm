#import <UIKit/UIKit.h>
#import "UnityAppController.h"

// Unity 2021.3.45f2 normally calls these during didFinishLaunching, before
// UIKit connects the app's window scene. Keep Unity's initialization intact.
@interface UnityAppController (ProtechUnityStartup)
- (void)initUnityWithApplication:(UIApplication *)application;
- (UIWindowScene *)pickStartupWindowScene:(NSSet<UIScene *> *)scenes;
@end

@interface ProtechAppController : UnityAppController
- (void)connectWindowScene:(UIWindowScene *)scene;
@end

@implementation ProtechAppController
{
    __weak UIWindowScene *_connectingScene;
}

- (void)initUnityWithApplication:(UIApplication *)application
{
    if (_connectingScene != nil)
        [super initUnityWithApplication:application];
}

- (UIWindowScene *)pickStartupWindowScene:(NSSet<UIScene *> *)scenes
{
    // connectedScenes may not yet include the scene passed to willConnect.
    return _connectingScene ?: [super pickStartupWindowScene:scenes];
}

- (void)connectWindowScene:(UIWindowScene *)scene
{
    if (self.window != nil)
    {
        // A discarded scene can reconnect while the same engine is resident.
        self.window.windowScene = scene;
        [self.window makeKeyAndVisible];
        return;
    }
    _connectingScene = scene;
    [self initUnityWithApplication:UIApplication.sharedApplication];
    _connectingScene = nil;
}
@end

IMPL_APP_CONTROLLER_SUBCLASS(ProtechAppController)

@interface ProtechSceneDelegate : UIResponder <UIWindowSceneDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation ProtechSceneDelegate
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session
      options:(UISceneConnectionOptions *)connectionOptions
{
    if (![scene isKindOfClass:UIWindowScene.class]) return;
    ProtechAppController *controller = (ProtechAppController *)GetAppController();
    [controller connectWindowScene:(UIWindowScene *)scene];
    self.window = controller.window;
}

- (void)sceneWillEnterForeground:(UIScene *)scene
{
    if (self.window.windowScene == scene)
        [GetAppController() applicationWillEnterForeground:UIApplication.sharedApplication];
}

- (void)sceneDidBecomeActive:(UIScene *)scene
{
    if (self.window.windowScene == scene)
        [GetAppController() applicationDidBecomeActive:UIApplication.sharedApplication];
}

- (void)sceneWillResignActive:(UIScene *)scene
{
    if (self.window.windowScene == scene)
        [GetAppController() applicationWillResignActive:UIApplication.sharedApplication];
}

- (void)sceneDidEnterBackground:(UIScene *)scene
{
    if (self.window.windowScene == scene)
        [GetAppController() applicationDidEnterBackground:UIApplication.sharedApplication];
}

- (void)sceneDidDisconnect:(UIScene *)scene
{
    if (self.window.windowScene == scene)
        self.window.windowScene = nil;
    self.window = nil;
}
@end
