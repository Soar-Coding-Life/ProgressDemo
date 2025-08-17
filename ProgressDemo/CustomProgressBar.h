#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, CustomProgressBarShape) {
    CustomProgressBarShapeBar,
    CustomProgressBarShapeRing,
    CustomProgressBarShapeCylinder,
    CustomProgressBarShapeCone,
    CustomProgressBarShapeActivityIndicator
};

typedef NS_ENUM(NSInteger, CustomProgressBarDirection) {
    CustomProgressBarDirectionHorizontal,
    CustomProgressBarDirectionVertical
};

@interface CustomProgressBar : UIView

// Progress value from 0.0 to 1.0
@property (nonatomic, assign) CGFloat progress;
@property (nonatomic, assign) CGFloat bufferProgress;

// Shape of the progress bar
@property (nonatomic, assign) CustomProgressBarShape shape;

// Direction for bar shape
@property (nonatomic, assign) CustomProgressBarDirection direction;

// Colors
@property (nonatomic, strong) UIColor *progressColor;
@property (nonatomic, strong) UIColor *trackColor;
@property (nonatomic, strong) UIColor *bufferProgressColor;
@property (nonatomic, strong) NSArray<UIColor *> *gradientColors;

// Bar Style
@property (nonatomic, assign) CGFloat barThickness;
@property (nonatomic, assign) CGFloat cornerRadius;

// Border
@property (nonatomic, assign) CGFloat borderWidth;
@property (nonatomic, strong) UIColor *borderColor;

// Text Label
@property (nonatomic, assign) BOOL showProgressText;
@property (nonatomic, strong) UIFont *textFont;
@property (nonatomic, strong) UIColor *textColor;

// Segments
@property (nonatomic, assign) NSInteger numberOfSegments;

// Animation
@property (nonatomic, assign) BOOL animated;
@property (nonatomic, assign) NSTimeInterval animationDuration;

- (void)setProgress:(CGFloat)progress animated:(BOOL)animated;

@end

NS_ASSUME_NONNULL_END
