#import "CustomProgressBar.h"

@interface CustomProgressBar ()


@end

@interface CustomProgressBar ()

@property (nonatomic, strong) UILabel *progressLabel;
@property (nonatomic, strong) CAShapeLayer *trackLayer;
@property (nonatomic, strong) CAShapeLayer *bufferLayer;
@property (nonatomic, strong) CAShapeLayer *progressLayer;
@property (nonatomic, strong) CAGradientLayer *gradientLayer;
@property (nonatomic, strong) CAShapeLayer *activityIndicatorLayer;

@end

@implementation CustomProgressBar

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupDefaults];
        [self setupLayers];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self setupDefaults];
        [self setupLayers];
    }
    return self;
}

- (void)setupDefaults {
    self.backgroundColor = [UIColor clearColor];

    _progress = 0.0;
    _bufferProgress = 0.0;
    _shape = CustomProgressBarShapeBar;
    _direction = CustomProgressBarDirectionHorizontal;
    _progressColor = [UIColor systemBlueColor];
    _trackColor = [UIColor lightGrayColor];
    _bufferProgressColor = [UIColor colorWithWhite:0.8 alpha:1.0];
    _barThickness = 10.0;
    _cornerRadius = 5.0;
    _borderWidth = 0.0;
    _borderColor = [UIColor blackColor];
    _showProgressText = NO;
    _textFont = [UIFont systemFontOfSize:12.0];
    _textColor = [UIColor blackColor];
    _numberOfSegments = 0;
    _animated = YES;
    _animationDuration = 0.25;

    _progressLabel = [[UILabel alloc] init];
    _progressLabel.textAlignment = NSTextAlignmentCenter;
    [self addSubview:_progressLabel];
}

- (void)setupLayers {
    _trackLayer = [CAShapeLayer layer];
    [self.layer addSublayer:_trackLayer];

    _bufferLayer = [CAShapeLayer layer];
    [self.layer addSublayer:_bufferLayer];

    _progressLayer = [CAShapeLayer layer];
    [self.layer addSublayer:_progressLayer];
    
    _gradientLayer = [CAGradientLayer layer];
    [self.layer addSublayer:_gradientLayer];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.progressLabel.frame = self.bounds;
    _trackLayer.frame = self.bounds;
    _bufferLayer.frame = self.bounds;
    _progressLayer.frame = self.bounds;
    _gradientLayer.frame = self.bounds;
    [self updatePaths];
}

- (void)setProgress:(CGFloat)progress {
    [self setProgress:progress animated:self.animated];
}

- (void)setProgress:(CGFloat)progress animated:(BOOL)animated {
    progress = fmax(0.0, fmin(1.0, progress));
    
    if (self.shape == CustomProgressBarShapeActivityIndicator) {
        if (progress > 0) {
            [self.activityIndicatorLayer removeAllAnimations];
            self.activityIndicatorLayer.hidden = YES;
        } else {
            self.activityIndicatorLayer.hidden = NO;
            [self setupActivityIndicatorAnimation];
        }
        _progress = progress;
        return;
    }

    if (animated) {
        if (self.shape == CustomProgressBarShapeBar || self.shape == CustomProgressBarShapeCylinder || self.shape == CustomProgressBarShapeCone) {
            NSString *keyPath = (self.direction == CustomProgressBarDirectionVertical) ? @"transform.scale.y" : @"transform.scale.x";
            if (self.shape == CustomProgressBarShapeCone) {
                keyPath = @"transform.scale";
            }
            CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:keyPath];
            animation.duration = self.animationDuration;
            animation.fromValue = [self.progressLayer.presentationLayer valueForKeyPath:keyPath];
            animation.toValue = @(progress);
            animation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
            if (self.direction == CustomProgressBarDirectionVertical) {
                self.progressLayer.transform = CATransform3DMakeScale(1, progress, 1);
            } else {
                self.progressLayer.transform = CATransform3DMakeScale(progress, 1, 1);
            }
            [self.progressLayer addAnimation:animation forKey:@"progressAnimation"];
        } else {
            CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"strokeEnd"];
            animation.duration = self.animationDuration;
            animation.fromValue = @(self.progressLayer.strokeEnd);
            animation.toValue = @(progress);
            animation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
            self.progressLayer.strokeEnd = progress;
            [self.progressLayer addAnimation:animation forKey:@"progressAnimation"];
        }
    } else {
        if (self.shape == CustomProgressBarShapeBar || self.shape == CustomProgressBarShapeCylinder || self.shape == CustomProgressBarShapeCone) {
            if (self.direction == CustomProgressBarDirectionVertical) {
                self.progressLayer.transform = CATransform3DMakeScale(1, progress, 1);
            } else {
                self.progressLayer.transform = CATransform3DMakeScale(progress, 1, 1);
            }
        } else {
            self.progressLayer.strokeEnd = progress;
        }
    }
    _progress = progress;
    [self updateProgressText];
}

- (void)setBufferProgress:(CGFloat)bufferProgress {
    _bufferProgress = fmax(0.0, fmin(1.0, bufferProgress));
    self.bufferLayer.strokeEnd = _bufferProgress;
}

- (void)updateProgressText {
    if (self.showProgressText) {
        self.progressLabel.hidden = NO;
        self.progressLabel.font = self.textFont;
        self.progressLabel.textColor = self.textColor;
        self.progressLabel.text = [NSString stringWithFormat:@"%.0f%%", self.progress * 100];
    } else {
        self.progressLabel.hidden = YES;
    }
}

- (void)updatePaths {
    self.trackLayer.hidden = NO;
    self.bufferLayer.hidden = NO;
    self.progressLayer.hidden = NO;
    self.gradientLayer.hidden = YES;
    if (self.activityIndicatorLayer) {
        self.activityIndicatorLayer.hidden = YES;
    }

    switch (self.shape) {
        case CustomProgressBarShapeBar:
            [self updateBarPaths];
            break;
        case CustomProgressBarShapeRing:
            [self updateRingPaths];
            break;
        case CustomProgressBarShapeCylinder:
            [self updateCylinderPaths];
            break;
        case CustomProgressBarShapeCone:
            [self updateConePaths];
            break;
        case CustomProgressBarShapeActivityIndicator:
            self.trackLayer.hidden = YES;
            self.bufferLayer.hidden = YES;
            self.progressLayer.hidden = YES;
            [self updateActivityIndicatorPath];
            break;
    }
}

- (void)updateBarPaths {
    UIBezierPath *path;
    if (self.direction == CustomProgressBarDirectionVertical) {
        path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake((self.bounds.size.width - self.barThickness) / 2, 0, self.barThickness, self.bounds.size.height) cornerRadius:self.cornerRadius];
        self.progressLayer.anchorPoint = CGPointMake(0.5, 0); // 改为顶部锚点
        self.progressLayer.position = CGPointMake(self.bounds.size.width / 2, 0); // 改为顶部位置
    } else {
        path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, (self.bounds.size.height - self.barThickness) / 2, self.bounds.size.width, self.barThickness) cornerRadius:self.cornerRadius];
        self.progressLayer.anchorPoint = CGPointMake(0, 0.5);
        self.progressLayer.position = CGPointMake(0, self.bounds.size.height / 2);
    }
    self.trackLayer.path = path.CGPath;
    self.trackLayer.fillColor = self.trackColor.CGColor;
    
    self.bufferLayer.path = path.CGPath;
    self.bufferLayer.fillColor = self.bufferProgressColor.CGColor;
    self.bufferLayer.strokeColor = [UIColor clearColor].CGColor;
    self.bufferLayer.strokeEnd = self.bufferProgress;

    self.progressLayer.path = path.CGPath;
    self.progressLayer.fillColor = self.progressColor.CGColor;
    self.progressLayer.strokeColor = [UIColor clearColor].CGColor;
    if (self.direction == CustomProgressBarDirectionVertical) {
        self.progressLayer.transform = CATransform3DMakeScale(1, self.progress, 1);
    } else {
        self.progressLayer.transform = CATransform3DMakeScale(self.progress, 1, 1);
    }
    
    if (self.gradientColors) {
        self.gradientLayer.hidden = NO;
        NSMutableArray *cgColors = [NSMutableArray array];
        for (UIColor *color in self.gradientColors) {
            [cgColors addObject:(id)color.CGColor];
        }
        self.gradientLayer.colors = cgColors;
        self.gradientLayer.mask = self.progressLayer;
        if (self.direction == CustomProgressBarDirectionHorizontal) {
            self.gradientLayer.startPoint = CGPointMake(0, 0.5);
            self.gradientLayer.endPoint = CGPointMake(1, 0.5);
        } else {
            self.gradientLayer.startPoint = CGPointMake(0.5, 0);
            self.gradientLayer.endPoint = CGPointMake(0.5, 1);
        }
    }
}

- (void)updateRingPaths {
    CGPoint center = CGPointMake(self.bounds.size.width / 2, self.bounds.size.height / 2);
    CGFloat radius = MIN(self.bounds.size.width, self.bounds.size.height) / 2 - self.barThickness / 2;
    UIBezierPath *path = [UIBezierPath bezierPathWithArcCenter:center radius:radius startAngle:-M_PI_2 endAngle:2 * M_PI - M_PI_2 clockwise:YES];
    
    self.trackLayer.path = path.CGPath;
    self.trackLayer.strokeColor = self.trackColor.CGColor;
    self.trackLayer.fillColor = [UIColor clearColor].CGColor;
    self.trackLayer.lineWidth = self.barThickness;

    self.bufferLayer.path = path.CGPath;
    self.bufferLayer.strokeColor = self.bufferProgressColor.CGColor;
    self.bufferLayer.fillColor = [UIColor clearColor].CGColor;
    self.bufferLayer.lineWidth = self.barThickness;
    self.bufferLayer.strokeEnd = self.bufferProgress;

    self.progressLayer.path = path.CGPath;
    self.progressLayer.strokeColor = self.progressColor.CGColor;
    self.progressLayer.fillColor = [UIColor clearColor].CGColor;
    self.progressLayer.lineWidth = self.barThickness;
    self.progressLayer.lineCap = kCALineCapRound;
    self.progressLayer.strokeEnd = self.progress;
    
    if (self.numberOfSegments > 0) {
        self.trackLayer.lineDashPattern = @[@(2*M_PI*radius/self.numberOfSegments - 5), @5];
    }
    
    if (self.gradientColors) {
        self.gradientLayer.hidden = NO;
        NSMutableArray *cgColors = [NSMutableArray array];
        for (UIColor *color in self.gradientColors) {
            [cgColors addObject:(id)color.CGColor];
        }
        self.gradientLayer.colors = cgColors;
        self.gradientLayer.mask = self.progressLayer;
    }
}

- (void)updateCylinderPaths {
    CGFloat width = self.bounds.size.width;
    CGFloat height = self.bounds.size.height;
    CGFloat ellipseHeight = 20;

    UIBezierPath *trackPath = [UIBezierPath bezierPath];
    [trackPath addArcWithCenter:CGPointMake(width / 2, height - ellipseHeight/2) radius:width / 2 startAngle:0 endAngle:M_PI clockwise:YES];
    [trackPath addLineToPoint:CGPointMake(0, ellipseHeight/2)];
    [trackPath addArcWithCenter:CGPointMake(width / 2, ellipseHeight/2) radius:width / 2 startAngle:M_PI endAngle:0 clockwise:YES];
    [trackPath closePath];
    self.trackLayer.path = trackPath.CGPath;
    self.trackLayer.fillColor = self.trackColor.CGColor;

    UIBezierPath *progressPath = [UIBezierPath bezierPath];
    [progressPath addArcWithCenter:CGPointMake(width / 2, height - ellipseHeight/2) radius:width / 2 startAngle:0 endAngle:M_PI clockwise:YES];
    [progressPath addLineToPoint:CGPointMake(0, ellipseHeight/2)];
    [progressPath addArcWithCenter:CGPointMake(width / 2, ellipseHeight/2) radius:width / 2 startAngle:M_PI endAngle:0 clockwise:YES];
    [progressPath closePath];
    
    self.progressLayer.path = progressPath.CGPath;
    self.progressLayer.fillColor = self.progressColor.CGColor;
    self.progressLayer.strokeColor = [UIColor clearColor].CGColor;
    self.progressLayer.anchorPoint = CGPointMake(0.5, 1);
    self.progressLayer.position = CGPointMake(width/2, height);
    self.progressLayer.transform = CATransform3DMakeScale(1, self.progress, 1);
}

- (void)updateConePaths {
    CGFloat width = self.bounds.size.width;
    CGFloat height = self.bounds.size.height;

    UIBezierPath *trackPath = [UIBezierPath bezierPath];
    [trackPath moveToPoint:CGPointMake(width / 2, 0)];
    [trackPath addLineToPoint:CGPointMake(width, height)];
    [trackPath addLineToPoint:CGPointMake(0, height)];
    [trackPath closePath];
    self.trackLayer.path = trackPath.CGPath;
    self.trackLayer.fillColor = self.trackColor.CGColor;

    UIBezierPath *progressPath = [UIBezierPath bezierPath];
    [progressPath moveToPoint:CGPointMake(width / 2, 0)];
    [progressPath addLineToPoint:CGPointMake(width, height)];
    [progressPath addLineToPoint:CGPointMake(0, height)];
    [progressPath closePath];
    
    self.progressLayer.path = progressPath.CGPath;
    self.progressLayer.fillColor = self.progressColor.CGColor;
    self.progressLayer.strokeColor = [UIColor clearColor].CGColor;
    self.progressLayer.anchorPoint = CGPointMake(0.5, 1);
    self.progressLayer.position = CGPointMake(width/2, height);
    self.progressLayer.transform = CATransform3DMakeScale(self.progress, self.progress, 1);
}

- (void)updateActivityIndicatorPath {
    if (!self.activityIndicatorLayer) {
        self.activityIndicatorLayer = [CAShapeLayer layer];
        self.activityIndicatorLayer.strokeColor = self.progressColor.CGColor;
        self.activityIndicatorLayer.fillColor = [UIColor clearColor].CGColor;
        self.activityIndicatorLayer.lineWidth = self.barThickness;
        [self.layer addSublayer:self.activityIndicatorLayer];
    }
    self.activityIndicatorLayer.hidden = NO;
    
    CGPoint center = CGPointMake(self.bounds.size.width / 2, self.bounds.size.height / 2);
    CGFloat radius = MIN(self.bounds.size.width, self.bounds.size.height) / 2 - self.barThickness / 2;
    self.activityIndicatorLayer.path = [UIBezierPath bezierPathWithArcCenter:center radius:radius startAngle:-M_PI_2 endAngle:M_PI_2 * 2 clockwise:YES].CGPath;
    
    [self setupActivityIndicatorAnimation];
}

- (void)setupActivityIndicatorAnimation {
    CABasicAnimation *rotationAnimation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    rotationAnimation.toValue = @(M_PI * 2.0);
    rotationAnimation.duration = 1.0;
    rotationAnimation.cumulative = YES;
    rotationAnimation.repeatCount = HUGE_VALF;
    [self.activityIndicatorLayer addAnimation:rotationAnimation forKey:@"rotationAnimation"];
}

@end
