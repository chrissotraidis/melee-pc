// SPDX-License-Identifier: GPL-3.0-or-later
// Boots the embedded engine (src/pc/engine.h) several times in one process,
// the way a host app does, to test restart without relaunching.
//
//   clang -fobjc-arc -Isrc tools/engine_host_test.m -framework Foundation \
//       -framework QuartzCore -framework Metal -o build/engine_host_test
//   MELEE_SLP_PLAY=replay.slp MELEE_SLP_DIR=out MELEE_BOOT_SCENE=vs MELEE_UCF=1 \
//       build/engine_host_test libmelee_engine.dylib disc.iso user-dir 2
//
// Each run must end on its own (a replay ends its match, MELEE_EXIT_AFTER_FRAMES
// bounds anything else). Exits nonzero if any run fails to start.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

#include "pc/engine.h"

typedef int (*RunFunction)(const MeleeEngineConfig*);
typedef uint32_t (*FrameCountFunction)(void);

int main(int argc, char** argv) {
    @autoreleasepool {
        if (argc < 5) {
            fprintf(stderr, "usage: %s LIBRARY DISC USER_DIR RUNS\n", argv[0]);
            return 2;
        }
        void* library = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
        if (library == NULL) {
            fprintf(stderr, "dlopen: %s\n", dlerror());
            return 2;
        }
        RunFunction run = (RunFunction)dlsym(library, "melee_engine_run");
        FrameCountFunction frames = (FrameCountFunction)dlsym(library, "melee_engine_frame_count");
        if (run == NULL || frames == NULL) {
            fprintf(stderr, "missing engine entry points\n");
            return 2;
        }
        CAMetalLayer* layer = [CAMetalLayer layer];
        layer.device = MTLCreateSystemDefaultDevice();
        layer.pixelFormat = MTLPixelFormatBGRA8Unorm;
        layer.frame = CGRectMake(0, 0, 640, 480);
        layer.drawableSize = CGSizeMake(640, 480);

        NSString* disc = @(argv[2]);
        NSString* user = @(argv[3]);
        const int runs = atoi(argv[4]);
        NSThread* engine = [[NSThread alloc] initWithBlock:^{
            int failures = 0;
            for (int i = 0; i < runs; i++) {
                if (i > 0) {
                    sleep(1); // distinct replay file names, which use seconds
                }
                MeleeEngineConfig config = {
                    .disc_path = disc.fileSystemRepresentation,
                    .user_dir = user.fileSystemRepresentation,
                    .cache_dir = user.fileSystemRepresentation,
                    .resources_dir = user.fileSystemRepresentation,
                    .metal_layer = (__bridge void*)layer,
                    .width = 640,
                    .height = 480,
                    .pixel_width = 640,
                    .pixel_height = 480,
                    .scale = 1.0f,
                    .memory_card = false,
                };
                const int rc = run(&config);
                printf("engine_host_test: run %d returned %d after %u retraces\n", i, rc, frames());
                fflush(stdout);
                if (rc != 0) {
                    failures++;
                }
            }
            // _exit: a host app never runs the engine's static destructors.
            _exit(failures == 0 ? 0 : 1);
        }];
        engine.stackSize = 16 << 20;
        [engine start];
        [[NSRunLoop mainRunLoop] run];
    }
    return 0;
}
