// NyxQuantum - diagnóstico seguro para iOS
// Este aplicativo NÃO explora o kernel nem concede root/TFP0.
// Ele verifica somente recursos acessíveis a um aplicativo iOS normal.

#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <Vision/Vision.h>
#import <Metal/Metal.h>
#import <sys/sysctl.h>
#import <sys/utsname.h>
#import <unistd.h>
#import <stdlib.h>

@interface QuantumViewController : UIViewController
@property (nonatomic, strong) UITextView *logTextView;
@property (nonatomic, strong) UIProgressView *progressBar;
@property (nonatomic, strong) UIButton *diagnosticButton;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) CAGradientLayer *gradientLayer;
@end

@implementation QuantumViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.blackColor;
    [self setupUI];
    [self log:@"NyxQuantum v4 — diagnóstico do dispositivo" color:UIColor.cyanColor];
    [self log:@"Nenhuma exploração de kernel é executada." color:UIColor.lightGrayColor];
    [self log:@"Root/TFP0 não são concedidos por permissões do Xcode." color:UIColor.orangeColor];
    [self log:@"" color:UIColor.whiteColor];
    [self showDeviceInformation];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.gradientLayer.frame = self.view.bounds;
}

- (void)setupUI {
    self.gradientLayer = [CAGradientLayer layer];
    self.gradientLayer.colors = @[
        (id)[UIColor colorWithRed:0 green:0.20 blue:0.10 alpha:1].CGColor,
        (id)[UIColor colorWithRed:0 green:0.04 blue:0.02 alpha:1].CGColor
    ];
    self.gradientLayer.startPoint = CGPointMake(0.5, 0);
    self.gradientLayer.endPoint = CGPointMake(0.5, 1);
    [self.view.layer insertSublayer:self.gradientLayer atIndex:0];

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"⚛ NYXQUANTUM ⚛";
    title.textColor = [UIColor colorWithRed:0 green:1 blue:0.5 alpha:1];
    title.font = [UIFont boldSystemFontOfSize:25];
    title.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:title];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.text = @"Diagnóstico pronto";
    self.statusLabel.textColor = UIColor.greenColor;
    self.statusLabel.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightMedium];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 2;
    [self.view addSubview:self.statusLabel];

    self.progressBar = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    self.progressBar.translatesAutoresizingMaskIntoConstraints = NO;
    self.progressBar.progressTintColor = [UIColor colorWithRed:0 green:1 blue:0.5 alpha:1];
    self.progressBar.trackTintColor = UIColor.darkGrayColor;
    [self.view addSubview:self.progressBar];

    self.diagnosticButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.diagnosticButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.diagnosticButton setTitle:@"EXECUTAR DIAGNÓSTICO" forState:UIControlStateNormal];
    [self.diagnosticButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.diagnosticButton.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    self.diagnosticButton.backgroundColor = [UIColor colorWithRed:0.12 green:0.48 blue:0.27 alpha:1];
    self.diagnosticButton.layer.cornerRadius = 14;
    self.diagnosticButton.layer.borderWidth = 1;
    self.diagnosticButton.layer.borderColor = [UIColor colorWithRed:0 green:1 blue:0.5 alpha:1].CGColor;
    [self.diagnosticButton addTarget:self action:@selector(runDiagnostics) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.diagnosticButton];

    self.logTextView = [[UITextView alloc] init];
    self.logTextView.translatesAutoresizingMaskIntoConstraints = NO;
    self.logTextView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.72];
    self.logTextView.textColor = [UIColor colorWithRed:0 green:1 blue:0.5 alpha:1];
    self.logTextView.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];
    self.logTextView.editable = NO;
    self.logTextView.selectable = YES;
    self.logTextView.layer.cornerRadius = 12;
    self.logTextView.layer.borderWidth = 1;
    self.logTextView.layer.borderColor = [UIColor colorWithRed:0 green:0.8 blue:0.4 alpha:0.6].CGColor;
    [self.view addSubview:self.logTextView];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [title.topAnchor constraintEqualToAnchor:safe.topAnchor constant:18],
        [title.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:12],
        [title.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-12],
        [title.heightAnchor constraintEqualToConstant:42],
        [self.statusLabel.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:8],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
        [self.statusLabel.heightAnchor constraintGreaterThanOrEqualToConstant:28],
        [self.progressBar.topAnchor constraintEqualToAnchor:self.statusLabel.bottomAnchor constant:12],
        [self.progressBar.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:20],
        [self.progressBar.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-20],
        [self.diagnosticButton.topAnchor constraintEqualToAnchor:self.progressBar.bottomAnchor constant:18],
        [self.diagnosticButton.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:24],
        [self.diagnosticButton.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-24],
        [self.diagnosticButton.heightAnchor constraintEqualToConstant:52],
        [self.logTextView.topAnchor constraintEqualToAnchor:self.diagnosticButton.bottomAnchor constant:16],
        [self.logTextView.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
        [self.logTextView.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
        [self.logTextView.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-12]
    ]];
}

- (void)log:(NSString *)message color:(UIColor *)color {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self log:message color:color];
        });
        return;
    }
    if (!self.logTextView) return;
    NSString *time = [NSDateFormatter localizedStringFromDate:[NSDate date]
                                                     dateStyle:NSDateFormatterNoStyle
                                                     timeStyle:NSDateFormatterMediumStyle];
    NSString *line = [NSString stringWithFormat:@"[%@] %@\\n", time, message];
    NSDictionary *attributes = @{
        NSForegroundColorAttributeName: color ?: UIColor.whiteColor,
        NSFontAttributeName: [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular]
    };
    NSAttributedString *entry = [[NSAttributedString alloc] initWithString:line attributes:attributes];
    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithAttributedString:self.logTextView.attributedText ?: [[NSAttributedString alloc] initWithString:@""]];
    [text appendAttributedString:entry];
    self.logTextView.attributedText = text;
    if (text.length > 0) [self.logTextView scrollRangeToVisible:NSMakeRange(text.length - 1, 1)];
}

- (NSString *)sysctlString:(const char *)name {
    size_t size = 0;
    if (sysctlbyname(name, NULL, &size, NULL, 0) != 0 || size == 0) return @"indisponível";
    char *buffer = calloc(1, size);
    if (!buffer) return @"sem memória";
    NSString *value = @"indisponível";
    if (sysctlbyname(name, buffer, &size, NULL, 0) == 0) {
        value = [NSString stringWithUTF8String:buffer] ?: @"desconhecido";
    }
    free(buffer);
    return value;
}

- (void)showDeviceInformation {
    [self log:[NSString stringWithFormat:@"Modelo: %@", [self sysctlString:"hw.machine"]] color:UIColor.whiteColor];
    [self log:[NSString stringWithFormat:@"Build: %@", [self sysctlString:"kern.osversion"]] color:UIColor.whiteColor];
    [self log:[NSString stringWithFormat:@"iOS: %@", UIDevice.currentDevice.systemVersion] color:UIColor.whiteColor];
    [self log:[NSString stringWithFormat:@"UID efetivo do processo: %d", geteuid()] color:UIColor.whiteColor];
    [self log:@"O UID do processo não comprova acesso ao kernel." color:UIColor.orangeColor];
}

- (void)runExtendedChecks {
    struct utsname systemInfo;
    if (uname(&systemInfo) == 0) {
        [self log:[NSString stringWithFormat:@"Kernel (uname): %s", systemInfo.release] color:UIColor.whiteColor];
        [self log:[NSString stringWithFormat:@"Sistema (uname): %s", systemInfo.sysname] color:UIColor.whiteColor];
    } else {
        [self log:@"Kernel (uname): leitura indisponível." color:UIColor.orangeColor];
    }

    [self log:[NSString stringWithFormat:@"Versão do kernel: %@", [self sysctlString:"kern.version"]] color:UIColor.whiteColor];
    [self log:[NSString stringWithFormat:@"UID/GID: %u/%u; EUID/EGID: %u/%u", getuid(), getgid(), geteuid(), getegid()] color:UIColor.whiteColor];
    [self log:[NSString stringWithFormat:@"PID do aplicativo: %d", getpid()] color:UIColor.whiteColor];

    NSString *home = NSHomeDirectory();
    NSString *temporary = NSTemporaryDirectory();
    BOOL homeWritable = (home.length > 0 && access(home.fileSystemRepresentation, W_OK) == 0);
    BOOL tempWritable = (temporary.length > 0 && access(temporary.fileSystemRepresentation, W_OK) == 0);
    [self log:[NSString stringWithFormat:@"Contêiner do app: %@", home] color:UIColor.whiteColor];
    [self log:[NSString stringWithFormat:@"Sandbox: diretório do app %@; temporário %@.", homeWritable ? @"gravável" : @"não gravável", tempWritable ? @"gravável" : @"não gravável"] color:(homeWritable && tempWritable ? UIColor.greenColor : UIColor.orangeColor)];

    BOOL outsideWritable = (access("/private/var/mobile/Library/Preferences", W_OK) == 0);
    [self log:[NSString stringWithFormat:@"Escrita em Preferences fora do contêiner: %@.", outsideWritable ? @"permitida pelo teste de acesso" : @"negada/não disponível"] color:(outsideWritable ? UIColor.orangeColor : UIColor.greenColor)];
    [self log:@"Teste sem criação ou modificação de arquivos externos." color:UIColor.lightGrayColor];

    NSArray<NSString *> *markers = @[@"/var/jb", @"/Applications/Sileo.app", @"/Applications/Cydia.app", @"/Library/MobileSubstrate", @"/usr/bin/ssh", @"/private/var/lib/apt"];
    NSMutableArray<NSString *> *found = [NSMutableArray array];
    NSFileManager *fm = NSFileManager.defaultManager;
    for (NSString *path in markers) {
        if ([fm fileExistsAtPath:path]) [found addObject:path];
    }
    if (found.count > 0) {
        [self log:[NSString stringWithFormat:@"Indicadores visíveis: %@", [found componentsJoinedByString:@", "]] color:UIColor.orangeColor];
    } else {
        [self log:@"Nenhum indicador comum ficou visível ao aplicativo." color:UIColor.whiteColor];
    }
    [self log:@"Ausência de indicadores não prova ausência de jailbreak; o sandbox pode ocultá-los." color:UIColor.orangeColor];
    [self log:@"TFP0, entitlements privilegiados e acesso ao kernel não são inferidos por estes testes." color:UIColor.orangeColor];
}

- (void)runDiagnostics {
    self.diagnosticButton.enabled = NO;
    [self.diagnosticButton setTitle:@"DIAGNÓSTICO EM EXECUÇÃO..." forState:UIControlStateNormal];
    self.statusLabel.text = @"Verificando recursos locais...";
    self.progressBar.progress = 0;

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        [self log:@"Iniciando verificações não destrutivas." color:UIColor.cyanColor];
        [self runExtendedChecks];

        NSString *machine = [self sysctlString:"hw.machine"];
        NSString *build = [self sysctlString:"kern.osversion"];
        [self log:[NSString stringWithFormat:@"Identificação: %@ / %@", machine, build] color:UIColor.whiteColor];
        dispatch_async(dispatch_get_main_queue(), ^{ self.progressBar.progress = 0.25f; });

        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        if (device) {
            id<MTLCommandQueue> queue = [device newCommandQueue];
            id<MTLBuffer> buffer = [device newBufferWithLength:4096 options:MTLResourceStorageModeShared];
            BOOL metalOK = (queue != nil && buffer != nil);
            [self log:(metalOK ? @"Metal: dispositivo, fila e buffer disponíveis." : @"Metal: recurso parcialmente indisponível.")
                color:(metalOK ? UIColor.greenColor : UIColor.orangeColor)];
        } else {
            [self log:@"Metal: dispositivo não disponível." color:UIColor.orangeColor];
        }
        dispatch_async(dispatch_get_main_queue(), ^{ self.progressBar.progress = 0.50f; });

        UIImage *sample = [UIImage systemImageNamed:@"viewfinder"];
        if (sample.CGImage) {
            VNDetectRectanglesRequest *request = [[VNDetectRectanglesRequest alloc] init];
            request.maximumObservations = 10;
            VNImageRequestHandler *handler = [[VNImageRequestHandler alloc] initWithCGImage:sample.CGImage options:@{}];
            NSError *error = nil;
            if ([handler performRequests:@[request] error:&error]) {
                [self log:[NSString stringWithFormat:@"Vision: análise concluída; retângulos: %lu.", (unsigned long)request.results.count] color:UIColor.greenColor];
            } else {
                [self log:[NSString stringWithFormat:@"Vision: %@", error.localizedDescription ?: @"falha sem detalhes"] color:UIColor.orangeColor];
            }
        } else {
            [self log:@"Vision: imagem de teste indisponível." color:UIColor.orangeColor];
        }
        dispatch_async(dispatch_get_main_queue(), ^{ self.progressBar.progress = 0.75f; });

        uid_t effectiveUID = geteuid();
        [self log:[NSString stringWithFormat:@"UID efetivo: %u (%@).", effectiveUID, effectiveUID == 0 ? @"root no processo" : @"usuário de aplicativo comum"] color:(effectiveUID == 0 ? UIColor.greenColor : UIColor.orangeColor)];
        [self log:@"TFP0/kernel read-write: não testados; APIs públicas não concedem esses privilégios." color:UIColor.orangeColor];
        [self log:@"Sileo/bootstrap: não instalados nem verificados por este diagnóstico." color:UIColor.orangeColor];
        [self log:@"Resultado: diagnóstico concluído; nenhum jailbreak foi executado." color:UIColor.cyanColor];

        dispatch_async(dispatch_get_main_queue(), ^{
            self.progressBar.progress = 1.0f;
            self.statusLabel.text = @"Diagnóstico concluído — root não obtido";
            [self.diagnosticButton setTitle:@"EXECUTAR NOVAMENTE" forState:UIControlStateNormal];
            self.diagnosticButton.enabled = YES;
        });
    });
}

@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [[QuantumViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
