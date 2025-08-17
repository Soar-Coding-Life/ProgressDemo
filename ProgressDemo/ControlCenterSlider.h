#import <UIKit/UIKit.h>
#import "CustomProgressBar.h"

NS_ASSUME_NONNULL_BEGIN

@interface ControlCenterSlider : UIView

@property (nonatomic, strong, readonly) CustomProgressBar *progressBar;
@property (nonatomic, strong, readonly) UIImageView *iconView;
@property (nonatomic, strong) UIPanGestureRecognizer *panGesture;

- (instancetype)initWithFrame:(CGRect)frame icon:(UIImage *)icon;

@end

NS_ASSUME_NONNULL_END
