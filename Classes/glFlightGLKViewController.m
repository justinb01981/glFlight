//
//  glFlightGLKViewController.m
//  gl_flight
//
//  Created by Justin Brady on 1/26/19.
//

#import "glFlightGLKViewController.h"
#import "gameInput.h"
#import "gameInterface.h"
#import "glFlight.h"
#import "gameGlobals.h"
#import "gameGraphics.h"
#import "world.h"
#import "PurchaseManager.h"
#include "textures.h"


// TODO: -- relocate to an extension
extern int model_my_ship;
static void fulfillShipPurchase(void) {

    [PurchaseManager.shared purchase: ^(UIViewController* vc) {
        // cool
        printf("purchase attempting: %d", PurchaseManager.shared.purchased);
    }];

}

#pragma mark: globals


#pragma mark: render


#pragma mark: glFlightGLKViewController
@implementation glFlightGLKViewController
{
    GLKView* glView;
}

-(UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    return UIInterfaceOrientationMaskLandscapeRight;
}

-(void) viewDidAppear:(BOOL)animated{
    
    glView = (GLKView*)self.view;
    
    if(!glView.context) glView.context = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES3];
    
    [EAGLContext setCurrentContext:glView.context];

    glView.drawableDepthFormat = GLKViewDrawableDepthFormat24;

    [self startAnimation];
    
    // init purchases
    [PurchaseManager.shared uponActivation:^{
        // activation successful
        printf("purchase successful: %d", PurchaseManager.shared.purchased);
        
        gameInterfaceActivateShip();
        
    }];
    glFlightOnPurchase = fulfillShipPurchase;
}

- (void)glkView: (GLKView*)glkView drawInRect: (CGRect)rect {
    [EAGLContext setCurrentContext:glView.context];
    
    if(self.initBlock != nil) {
        self.initBlock(self.view.frame.size);
        self.initBlock = nil;
        assert(!glGetError());
    }
    
    gameInput();
    
    glFlightFrameStage1();
    
    glFlightFrameStage2();
}

-(void) viewWillDisppear:(BOOL)animated {
    [self stopAnimation];
}

-(void) viewInitialized: (void (^)(CGSize)) execute
{
    self.initBlock = execute;
}

-(void)startAnimation
{
    extern void initGL(void);

    initGL();

    self.paused = NO;
    self.preferredFramesPerSecond = PLATFORM_TICK_RATE;
    
    ((GLKView*)self.view).delegate = self;
}

-(void)stopAnimation
{
    self.paused = YES;
}

// mark: -- touch delegate

int touchStateTouchCount = 0;

CGPoint touchPointInView(UITouch* t, UIView* v)
{
    // remap view touch to game touch relativce to gameInterface.c
    // todo: reuse modelview matri
    CGPoint p;
    
    float vw = [v bounds].size.width;
    float vh = [v bounds].size.height;

    p.y = ([t locationInView:v].x/vw) * (viewHeight);
    p.x = viewWidth - ([t locationInView:v].y/vh) * (viewWidth);

    return p;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event
{
    touchStateTouchCount += [touches count];
    
    for (UITouch* touch in touches)
    {
        // coords ignore device orientation.
        // 0,0 origin is at upper-left corner
        // if phone is held straight up/down

        
//        topleft, topright bottomright,, bottomleft:::
//        (x = 872.91428571428571, y = 12.894736842105262)
//        (x = 884.49523809523805, y = 404.03508771929819)
//        /Users/justin/workspace/glFlight/Classes/cocoaGameAudio.m:212 playSound withVolume andRate: 1.000000
//        (x = 75.276190476190507, y = 407.56578947368422)
//        (x = 51.390476190476228, y = 15.657894736842104)
        
        if(touch)
        {
            CGPoint pt = touchPointInView(touch, self.view);
            
            gameInterfaceTouchIDSet((int)(long)touch);
            gameInterfaceHandleTouchBegin(pt.x, pt.y);
        }
    }
    
    [super touchesBegan:touches withEvent:event];
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event
{
    for (UITouch* touch in touches)
    {
        if(touch)
        {
            CGPoint pt = touchPointInView(touch, self.view);
            gameInterfaceTouchIDSet((int)(long)touch);
            gameInterfaceHandleTouchMove(pt.x, pt.y);
        }
    }
    
    [super touchesMoved:touches withEvent:event];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event;
{
    touchStateTouchCount -= [touches count];
    
    for (UITouch* touch in touches)
    {
        if(touch)
        {
            CGPoint pt = touchPointInView(touch, self.view);
            gameInterfaceTouchIDSet((int) (long) touch);
            gameInterfaceHandleTouchEnd(pt.x, pt.y);
        }
    }
    
    if(touchStateTouchCount == 0)
    {
        gameInterfaceHandleAllTouchEnd(); // dead
    }
    
    [super touchesEnded:touches withEvent:event];
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event
{
    for (UITouch* touch in touches) {

        if(touch)
        {
            CGPoint pt = [touch locationInView: self.view];
            int x = pt.x;
            int y = pt.y;
            gameInterfaceTouchIDSet((int) (long) touch);
            gameInterfaceHandleTouchEnd(x, y);
        }
    }
}

-(BOOL)shouldAutorotate
{
    return true;
}

-(BOOL)prefersHomeIndicatorAutoHidden
{
    return true;
}

@end



