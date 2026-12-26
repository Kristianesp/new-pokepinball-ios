/*
 * iOS services for the shared platform code (ios_port/include/nx_ios.h), and
 * iOS's NxHttp_Get (switch_port/include/nx_http.h) by NSURLSession. Built
 * with ARC for iOS 14 and later; SDL runs the game on the main thread, so
 * UIKit is used from there. Public API only.
 */
#define GLES_SILENCE_DEPRECATION /* (the renderer is OpenGL ES: nx_gfx_gl.c) */

#import <Foundation/Foundation.h>
#import <OpenGLES/ES3/gl.h>
#import <UIKit/UIKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#include <SDL.h>
#include <SDL_syswm.h>
#include <stdio.h>
#include <string.h>

#include "nx_http.h"
#include "nx_ios.h"
#include "nx_platform.h"

/* The game's window, nil before there is one. */
static UIWindow *GameWindow(void)
{
    SDL_Window *window = NxPlatform_SdlWindow();
    SDL_SysWMinfo info;

    SDL_VERSION(&info.version);
    if (window == NULL || !SDL_GetWindowWMInfo(window, &info) || info.subsystem != SDL_SYSWM_UIKIT)
        return nil;
    return info.info.uikit.window;
}

/* ── Data, language, screen ──────────────────────────────────────────── */

/* The packs (downloaded, or made from the player's ROM) can be had again:
 * they stay out of iCloud's backup. */
static void KeepPacksOutOfBackup(void)
{
    @autoreleasepool
    {
        NSFileManager *files = NSFileManager.defaultManager;
        NSURL *folder = [files URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask].firstObject;

        if (folder == nil)
            return;
        for (NSURL *file in [files contentsOfDirectoryAtURL:folder includingPropertiesForKeys:nil options:0 error:nil])
            if ([file.lastPathComponent containsString:@".pack"])
                [file setResourceValue:@YES forKey:NSURLIsExcludedFromBackupKey error:nil];
    }
}

const char *NxIos_DataDir(void)
{
    static char dir[512];

    if (dir[0] != 0)
        return dir;
    @autoreleasepool
    {
        NSString *documents =
            NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;

        snprintf(dir, sizeof(dir), "%s", documents != nil ? documents.fileSystemRepresentation : ".");
        KeepPacksOutOfBackup();
        /* (Again as the app is left: what has come since.) */
        [NSNotificationCenter.defaultCenter addObserverForName:UIApplicationDidEnterBackgroundNotification
                                                        object:nil
                                                         queue:nil
                                                    usingBlock:^(NSNotification *note) {
                                                        (void)note;
                                                        KeepPacksOutOfBackup();
                                                    }];
    }
    return dir;
}

void NxIos_Language(char *out, size_t size)
{
    @autoreleasepool
    {
        NSString *first = NSLocale.preferredLanguages.firstObject;

        snprintf(out, size, "%s", first != nil ? first.UTF8String : "");
    }
}

float NxIos_PixelsPerInch(void)
{
    float dpi = 0;

    /* (Not the diagonal's, ddpi: SDL's UIKit driver says sqrt(2) times the
     * density there.) */
    if (SDL_GetDisplayDPI(0, NULL, &dpi, NULL) == 0 && dpi > 20)
        return dpi;
    return 163 * (float)UIScreen.mainScreen.scale;
}

unsigned NxIos_ScreenFramebuffer(void *sdlWindow)
{
    SDL_SysWMinfo info;

    SDL_VERSION(&info.version);
    if (sdlWindow == NULL || !SDL_GetWindowWMInfo(sdlWindow, &info) || info.subsystem != SDL_SYSWM_UIKIT)
        return 0;
    return info.info.uikit.framebuffer;
}

void NxIos_FinishGraphics(void)
{
    glFinish();
}

void NxIos_SafeArea(float *top, float *side)
{
    /* Kept, and worked out again when the window turns or changes size: this
     * is asked every frame. */
    static CGSize size;
    static UIEdgeInsets insets;
    static float sTop, sSide;

    @autoreleasepool
    {
        UIWindow *window = GameWindow();

        if (window != nil)
        {
            CGSize now = window.bounds.size;
            UIEdgeInsets safe = window.safeAreaInsets;

            if (!CGSizeEqualToSize(now, size) || !UIEdgeInsetsEqualToEdgeInsets(safe, insets))
            {
                size = now, insets = safe;
                sTop = now.height > 0 ? (float)(safe.top / now.height) : 0;
                sSide = now.width > 0 ? (float)(MAX(safe.left, safe.right) / now.width) : 0;
            }
        }
    }
    *top = sTop;
    *side = sSide;
}

/* ── Haptics ─────────────────────────────────────────────────────────── */

void NxIos_Knock(int level)
{
    /* (Of the strongest: as Android's vibrators, nx_rumble.c's kLevels.) */
    static const CGFloat kStrength[] = {0, 0.4, 0.67, 1};
    static UIImpactFeedbackGenerator *generator;

    if (level < 1)
        return;
    @autoreleasepool
    {
        if (generator == nil)
            generator = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
        [generator impactOccurredWithIntensity:kStrength[level > 3 ? 3 : level]];
        [generator prepare]; /* (ready for the next, while the motor runs) */
    }
}

/* ── The player's file ───────────────────────────────────────────────── */

enum
{
    PICK_NOTHING = -1,
    PICK_WAITING = 0,
    PICK_CHOSEN = 1,
};

static struct
{
    int state;
    char path[1024], name[256];
} sPick = {.state = PICK_NOTHING};

static UIDocumentPickerViewController *sPicker; /* the one an answer is waited from */

/* (The picker is over: nothing came.) */
static void PickOver(void)
{
    sPicker = nil;
    sPick.state = PICK_NOTHING;
}

@interface NxPickDelegate : NSObject <UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate>
@end

@implementation NxPickDelegate

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls
{
    NSURL *url = urls.firstObject;

    if (controller != sPicker) /* no longer wanted: its copy goes */
    {
        if (url != nil)
            [NSFileManager.defaultManager removeItemAtURL:url error:nil];
        return;
    }
    PickOver();
    if (url == nil)
        return;
    snprintf(sPick.path, sizeof(sPick.path), "%s", url.fileSystemRepresentation);
    snprintf(sPick.name, sizeof(sPick.name), "%s", url.lastPathComponent.UTF8String);
    sPick.state = PICK_CHOSEN;
}

- (void)documentPickerWasCancelled:(UIDocumentPickerViewController *)controller
{
    if (controller == sPicker)
        PickOver();
}

/* Swiped away. */
- (void)presentationControllerDidDismiss:(UIPresentationController *)presentationController
{
    if (presentationController.presentedViewController == sPicker)
        PickOver();
}

@end

bool NxIos_PickFile(void)
{
    static NxPickDelegate *delegate; /* (the picker does not keep it) */

    @autoreleasepool
    {
        UIViewController *root = GameWindow().rootViewController;
        UIDocumentPickerViewController *picker;

        if (root == nil)
            return false;
        if (delegate == nil)
            delegate = [[NxPickDelegate alloc] init];
        /* A copy, in tmp/: a .gba has no type of its own, so any file. */
        picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[ UTTypeItem ] asCopy:YES];
        picker.delegate = delegate;
        picker.allowsMultipleSelection = NO;
        picker.presentationController.delegate = delegate;
        sPicker = picker;
        sPick.state = PICK_WAITING;
        if (root.presentedViewController == nil)
            [root presentViewController:picker animated:YES completion:nil];
        else /* (the one before, not yet gone) */
            [root dismissViewControllerAnimated:NO
                                     completion:^{
                                         if (picker == sPicker)
                                             [root presentViewController:picker animated:YES completion:nil];
                                     }];
    }
    return true;
}

int NxIos_Picked(char *path, size_t pathSize, char *name, size_t nameSize)
{
    int state = sPick.state;

    if (state == PICK_CHOSEN)
    {
        snprintf(path, pathSize, "%s", sPick.path);
        snprintf(name, nameSize, "%s", sPick.name);
        sPick.state = PICK_NOTHING; /* said once */
    }
    return state;
}

bool NxIos_IsPicked(const char *path)
{
    return path[0] != 0 && strcmp(path, sPick.path) == 0;
}

void NxIos_PickCancel(void)
{
    UIDocumentPickerViewController *picker = sPicker;

    PickOver();
    @autoreleasepool
    {
        [picker.presentingViewController dismissViewControllerAnimated:NO completion:nil];
    }
}

/* ── HTTPS ───────────────────────────────────────────────────────────── */

#define HTTP_CONNECT_MS 20000 /* for the server's answer */
#define HTTP_IDLE_SECONDS 30  /* without data: the connection is lost */
#define HTTP_REDIRECTS 8
/* Waiting for the sink (it writes to disk): past this the task is suspended,
 * until half of it is taken. */
#define HTTP_MOST (4u * 1024 * 1024)

static bool SchemeAllowed(NSString *scheme, bool test)
{
    scheme = scheme.lowercaseString;
    return [scheme isEqualToString:@"https"] || (test && [scheme isEqualToString:@"http"]);
}

/* One transfer: NSURLSession's delegate, on its serial queue, keeps what comes
 * for the thread in NxHttp_Get, which alone calls the sink. */
@interface NxTransfer : NSObject <NSURLSessionDataDelegate>
@property(nonatomic, readonly) dispatch_semaphore_t news; /* something came */
- (instancetype)initWithRange:(NSString *)range test:(bool)test;
- (NSHTTPURLResponse *)response; /* nil until it comes */
- (NSData *)take;                /* the oldest data waiting, nil: none */
- (BOOL)ended;                   /* nothing more comes */
- (NSError *)error;              /* why it ended, nil: all came */
- (BOOL)refused;                 /* a redirection not followed */
@end

@implementation NxTransfer
{
    NSString *_range;
    bool _test;
    int _redirects;
    NSHTTPURLResponse *_response;
    NSMutableArray<NSData *> *_data;
    NSUInteger _waiting;
    NSURLSessionTask *_held; /* suspended */
    NSError *_error;
    BOOL _ended, _refused;
}

- (instancetype)initWithRange:(NSString *)range test:(bool)test
{
    self = [super init];
    if (self != nil)
    {
        _range = [range copy];
        _test = test;
        _data = [NSMutableArray array];
        _news = dispatch_semaphore_create(0);
    }
    return self;
}

- (NSHTTPURLResponse *)response
{
    @synchronized(self)
    {
        return _response;
    }
}

- (NSData *)take
{
    @synchronized(self)
    {
        NSData *data = _data.firstObject;

        if (data == nil)
            return nil;
        [_data removeObjectAtIndex:0];
        _waiting -= data.length;
        if (_held != nil && _waiting <= HTTP_MOST / 2)
        {
            [_held resume];
            _held = nil;
        }
        return data;
    }
}

- (BOOL)ended
{
    @synchronized(self)
    {
        return _ended;
    }
}

- (NSError *)error
{
    @synchronized(self)
    {
        return _error;
    }
}

- (BOOL)refused
{
    @synchronized(self)
    {
        return _refused;
    }
}

- (void)URLSession:(NSURLSession *)session
                          task:(NSURLSessionTask *)task
    willPerformHTTPRedirection:(NSHTTPURLResponse *)response
                    newRequest:(NSURLRequest *)request
             completionHandler:(void (^)(NSURLRequest *))completionHandler
{
    NSMutableURLRequest *next;

    (void)session, (void)response;
    if (++_redirects > HTTP_REDIRECTS || !SchemeAllowed(request.URL.scheme, _test))
    {
        @synchronized(self)
        {
            _refused = YES;
        }
        completionHandler(nil);
        [task cancel];
        return;
    }
    next = [request mutableCopy];
    if (_range != nil)
        [next setValue:_range forHTTPHeaderField:@"Range"];
    completionHandler(next);
}

- (void)URLSession:(NSURLSession *)session
              dataTask:(NSURLSessionDataTask *)dataTask
    didReceiveResponse:(NSURLResponse *)response
     completionHandler:(void (^)(NSURLSessionResponseDisposition))completionHandler
{
    (void)session, (void)dataTask;
    @synchronized(self)
    {
        if ([response isKindOfClass:NSHTTPURLResponse.class])
            _response = (NSHTTPURLResponse *)response;
    }
    dispatch_semaphore_signal(_news);
    completionHandler(NSURLSessionResponseAllow);
}

- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)dataTask didReceiveData:(NSData *)data
{
    (void)session;
    @synchronized(self)
    {
        [_data addObject:data];
        _waiting += data.length;
        if (_waiting > HTTP_MOST && _held == nil)
        {
            _held = dataTask;
            [dataTask suspend];
        }
    }
    dispatch_semaphore_signal(_news);
}

- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error
{
    (void)session, (void)task;
    @synchronized(self)
    {
        _error = error;
        _ended = YES;
    }
    dispatch_semaphore_signal(_news);
}

@end

/* The answer for the sink, as libcurl's (nx_http.c): 206, where it goes on
 * from and the whole file's size. */
static bool Tell(const NxHttpSink *sink, NSHTTPURLResponse *response)
{
    int status = (int)response.statusCode;
    long long from = 0, last = 0, size = response.expectedContentLength;
    NSString *range = [response valueForHTTPHeaderField:@"Content-Range"];
    long long first, total;

    if (range != nil && sscanf(range.UTF8String, "bytes %lld-%lld/%lld", &first, &last, &total) == 3)
        from = first, size = total;
    return sink->head(sink->context, status, status == 206 ? from : 0, size);
}

/* The request's, to its end. */
static int Transfer(NSURL *address, NSString *range, bool test, const NxHttpSink *sink)
{
    NxTransfer *transfer = [[NxTransfer alloc] initWithRange:range test:test];
    NSURLSessionConfiguration *config = NSURLSessionConfiguration.ephemeralSessionConfiguration;
    NSOperationQueue *queue = [[NSOperationQueue alloc] init];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:address];
    NSURLSession *session;
    Uint32 deadline = SDL_GetTicks() + HTTP_CONNECT_MS;
    bool told = false, stopped = false, late = false;
    NSError *error;

    /* Nothing kept, nothing sent but the request; the system's TLS as it is. */
    config.requestCachePolicy = NSURLRequestReloadIgnoringLocalCacheData;
    config.URLCache = nil;
    config.HTTPCookieStorage = nil;
    config.HTTPShouldSetCookies = NO;
    config.URLCredentialStorage = nil;
    config.timeoutIntervalForRequest = HTTP_IDLE_SECONDS;
    config.HTTPAdditionalHeaders = @{@"User-Agent" : @"models-download/1", @"Accept-Encoding" : @"identity"};
    queue.maxConcurrentOperationCount = 1;
    if (range != nil)
        [request setValue:range forHTTPHeaderField:@"Range"];
    session = [NSURLSession sessionWithConfiguration:config delegate:transfer delegateQueue:queue];
    [[session dataTaskWithRequest:request] resume];

    for (;;)
    {
        dispatch_semaphore_wait(transfer.news, dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC));
        @autoreleasepool
        {
            BOOL ended = transfer.ended; /* (read first: what came before it is all there) */
            NSHTTPURLResponse *response = transfer.response;
            NSData *data;

            if (!sink->going(sink->context))
                stopped = true;
            else if (response != nil && !told)
                told = true, stopped = !Tell(sink, response);
            while (!stopped && told && (data = [transfer take]) != nil)
                stopped = !sink->data(sink->context, data.bytes, data.length) || !sink->going(sink->context);
            late = !told && !ended && SDL_TICKS_PASSED(SDL_GetTicks(), deadline);
            if (stopped || ended || late)
                break;
        }
    }
    error = transfer.error;
    [session invalidateAndCancel]; /* (the session keeps its delegate until then) */
    if (stopped)
        return NX_HTTP_STOPPED;
    if (late || transfer.refused)
    {
        NxLog_Write(NX_LOG_INFO, "download: %s", late ? "no answer" : "a redirection that is not followed");
        return NX_HTTP_CONNECTION;
    }
    if (error != nil || !told)
    {
        NxLog_Write(NX_LOG_INFO, "download: %s (%ld)",
                    error != nil ? error.localizedDescription.UTF8String : "no answer", (long)error.code);
        if ([error.domain isEqualToString:NSURLErrorDomain]
            && (error.code == NSURLErrorServerCertificateHasBadDate
                || error.code == NSURLErrorServerCertificateNotYetValid)
            && NxHttp_BlameClock(-1, true))
        {
            NxLog_Write(NX_LOG_INFO, "download: this device's date or time is wrong");
            return NX_HTTP_DATE;
        }
        return NX_HTTP_CONNECTION;
    }
    return NX_HTTP_DONE;
}

int NxHttp_Get(const char *url, int64_t from, bool test, const NxHttpSink *sink)
{
    @autoreleasepool /* (a thread of SDL's has none) */
    {
        NSString *text = [NSString stringWithUTF8String:url];
        NSURL *address = text != nil ? [NSURL URLWithString:text] : nil;

        if (address == nil || !SchemeAllowed(address.scheme, test))
        {
            NxLog_Write(NX_LOG_INFO, "download: not an https address");
            return NX_HTTP_CONNECTION;
        }
        return Transfer(address,
                        from > 0 ? [NSString stringWithFormat:@"bytes=%lld-", (long long)from] : nil, test, sink);
    }
}
