#import "ControlCenterSlider.h"

@implementation ControlCenterSlider

- (instancetype)initWithFrame:(CGRect)frame icon:(UIImage *)icon {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor colorWithWhite:0.2 alpha:0.8];
        self.layer.cornerRadius = 20;
        self.layer.masksToBounds = YES;

        _progressBar = [[CustomProgressBar alloc] initWithFrame:self.bounds];
        _progressBar.direction = CustomProgressBarDirectionVertical;
        _progressBar.progress = 0.0;
        _progressBar.barThickness = frame.size.width;
        _progressBar.cornerRadius = 20;
        _progressBar.progressColor = [UIColor whiteColor];
        _progressBar.trackColor = [UIColor colorWithWhite:1.0 alpha:0.3];
        _progressBar.userInteractionEnabled = NO;
        _progressBar.transform = CGAffineTransformMakeRotation(M_PI);
        [self addSubview:_progressBar];

        _iconView = [[UIImageView alloc] initWithImage:icon];
        _iconView.tintColor = [UIColor colorWithWhite:0.5 alpha:0.8];
        [self addSubview:_iconView];
        [self setupGestureRecognizers];
    }
    return self;
}


- (void)setupGestureRecognizers {
    _panGesture = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [_panGesture setMinimumNumberOfTouches:1];
    [_panGesture setMaximumNumberOfTouches:1];
    [self addGestureRecognizer:_panGesture];
}

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    CGPoint translation = [gesture translationInView:self];
    
    CGFloat progressChange = 0.0;
    if (self.progressBar.direction == CustomProgressBarDirectionVertical) {
        // 垂直方向：向上滑动增加进度，向下滑动减少进度
        progressChange = -translation.y / self.bounds.size.height;
    } else {
        // 水平方向：向右滑动增加进度，向左滑动减少进度
        progressChange = translation.x / self.bounds.size.width;
    }
    
    CGFloat newProgress = self.progressBar.progress + progressChange;
    [self.progressBar setProgress:fmax(0.0, fmin(1.0, newProgress)) animated:YES];
    NSLog(@"newProgress = %.2f%%",newProgress*100);
    
    [gesture setTranslation:CGPointZero inView:self];
}


- (void)layoutSubviews {
    [super layoutSubviews];
    
    CGFloat iconHeight = 80;
    self.iconView.frame = CGRectMake(0, self.bounds.size.height - iconHeight - 10, self.bounds.size.width, iconHeight);
    self.iconView.contentMode = UIViewContentModeCenter;
    
    self.progressBar.frame = CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height);
    self.progressBar.userInteractionEnabled = NO;
}

@end
