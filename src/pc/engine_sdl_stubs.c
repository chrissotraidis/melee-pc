/* SPDX-License-Identifier: GPL-3.0-or-later */
/* The embedded engine builds SDL for iOS without video, controllers or a
 * renderer: the host app owns the window and input, and SDL's UIKit classes
 * would otherwise collide with the host's own SDL. That SDL still references
 * three UIKit and software-renderer internals. Nothing reaches them here,
 * because the engine never initializes SDL video or creates a renderer. */
#include <SDL3/SDL.h>
#include <stdbool.h>

int SDL_GetUIKitDeviceFormFactor(void) {
    return 0; /* SDL_FORMFACTOR_UNKNOWN */
}

void SDL_UpdateLifecycleObserver(void) {}

bool SW_UpdateRendererSurface(SDL_Renderer* renderer, SDL_Surface* surface) {
    (void)renderer;
    (void)surface;
    return false;
}
