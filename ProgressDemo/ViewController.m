#import "ViewController.h"
#import "ControlCenterSlider.h"
#import "CustomProgressBar.h"

@interface ViewController ()

@property (nonatomic, strong) ControlCenterSlider *brightnessSlider;
@property (nonatomic, strong) ControlCenterSlider *volumeSlider;
@property (nonatomic, strong) ControlCenterSlider *textSizeSlider;

@property (nonatomic, strong) CustomProgressBar *rainbowProgressBar;
@property (nonatomic, strong) CustomProgressBar *rainbowCircularProgressBar;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) CGFloat currentProgress;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor darkGrayColor];

    CGFloat sliderWidth = 80;
    CGFloat sliderHeight = 250;
    CGFloat spacing = 20;
    CGFloat totalWidth = sliderWidth * 3 + spacing * 2;
    CGFloat startX = (self.view.bounds.size.width - totalWidth) / 2;

    // Brightness Slider
    UIImage *brightnessImage = [UIImage systemImageNamed:@"sun.max.fill"];
    self.brightnessSlider = [[ControlCenterSlider alloc] initWithFrame:CGRectMake(startX, 150, sliderWidth, sliderHeight) icon:brightnessImage];
    [self.view addSubview:self.brightnessSlider];

    // Volume Slider
    UIImage *volumeImage = [UIImage systemImageNamed:@"speaker.wave.3.fill"];
    self.volumeSlider = [[ControlCenterSlider alloc] initWithFrame:CGRectMake(startX + sliderWidth + spacing, 150, sliderWidth, sliderHeight) icon:volumeImage];
    [self.view addSubview:self.volumeSlider];

    // Text Size Slider
    UIImage *textImage = [UIImage systemImageNamed:@"textformat.size"];
    self.textSizeSlider = [[ControlCenterSlider alloc] initWithFrame:CGRectMake(startX + (sliderWidth + spacing) * 2, 150, sliderWidth, sliderHeight) icon:textImage];
    [self.view addSubview:self.textSizeSlider];
    
    // Rainbow Progress Bar
    self.rainbowProgressBar = [[CustomProgressBar alloc] initWithFrame:CGRectMake(50, 500, 300, 20)];
    self.rainbowProgressBar.gradientColors = @[
        [UIColor redColor],
        [UIColor orangeColor],
        [UIColor yellowColor],
        [UIColor greenColor],
        [UIColor blueColor],
        [UIColor purpleColor]
    ];
    [self.view addSubview:self.rainbowProgressBar];
    
    // Rainbow Circular Progress Bar
    self.rainbowCircularProgressBar = [[CustomProgressBar alloc] initWithFrame:CGRectMake(150, 550, 100, 100)];
    self.rainbowCircularProgressBar.shape = CustomProgressBarShapeRing;
    self.rainbowCircularProgressBar.barThickness = 10;
    self.rainbowCircularProgressBar.gradientColors = @[
        [UIColor redColor],
        [UIColor orangeColor],
        [UIColor yellowColor],
        [UIColor greenColor],
        [UIColor blueColor],
        [UIColor purpleColor]
    ];
    [self.view addSubview:self.rainbowCircularProgressBar];
    
    self.currentProgress = 0.0;
    self.timer = [NSTimer scheduledTimerWithTimeInterval:0.5 target:self selector:@selector(updateRainbowProgress) userInfo:nil repeats:YES];
}



- (void)updateRainbowProgress {
    self.currentProgress += 0.01;
    if (self.currentProgress > 1.0) {
        self.currentProgress = 0.0;
    }
    self.rainbowProgressBar.progress = self.currentProgress;
    self.rainbowCircularProgressBar.progress = self.currentProgress;
}

- (void)dealloc {
    [self.timer invalidate];
    self.timer = nil;
}

@end
