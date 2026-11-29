/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Embedded engine API for a host application that owns the window, the main
 * thread, input and lifecycle (MeleePad). Built into the melee_engine library
 * with MELEE_EMBEDDED. Every call is safe from any thread unless noted. */
#ifndef MELEE_PC_ENGINE_H
#define MELEE_PC_ENGINE_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct MeleeEngineConfig {
    const char* disc_path;     /* the player's GALE01 revision 2 image */
    const char* user_dir;      /* settings and memory cards */
    const char* cache_dir;     /* pipeline and archive caches */
    const char* resources_dir; /* initial_pipeline_cache.db */
    void* metal_layer;         /* CAMetalLayer* owned by the host */
    uint32_t width;            /* layer size in points */
    uint32_t height;
    uint32_t pixel_width;      /* drawable size in pixels */
    uint32_t pixel_height;
    float scale;
    bool memory_card;          /* false plays without saves */
    void (*log)(const char* line);
} MeleeEngineConfig;

typedef struct MeleeEnginePad {
    uint16_t buttons;          /* GameCube PAD_BUTTON_* / PAD_TRIGGER_* bits */
    int8_t stick_x, stick_y;   /* -127..127, positive Y is up */
    int8_t substick_x, substick_y;
    uint8_t trigger_l, trigger_r;
    bool connected;
} MeleeEnginePad;

/* Boots the game and runs it on the calling thread until melee_engine_stop().
 * Returns 0 after a requested stop and nonzero if the game could not start.
 * Call it again, on the same thread, to boot the game again. */
int melee_engine_run(const MeleeEngineConfig* config);
void melee_engine_stop(void);
bool melee_engine_running(void);

void melee_engine_set_surface_size(uint32_t width, uint32_t height, uint32_t pixel_width,
    uint32_t pixel_height, float scale);
void melee_engine_set_backgrounded(bool backgrounded);
/* Holds the game on its current frame, still presenting. */
void melee_engine_set_paused(bool paused);
void melee_engine_set_pad(int port, const MeleeEnginePad* pad);
/* 0 renders at the layer's resolution; 1..n renders at multiples of the
 * GameCube framebuffer. */
void melee_engine_set_render_scale(float scale);
/* 0 original 4:3, 1 16:9, 2 the layer's aspect. */
void melee_engine_set_aspect_mode(int mode);
void melee_engine_set_unlock_all(bool enabled);

double melee_engine_fps(void);
uint32_t melee_engine_frame_count(void);
uint32_t melee_engine_pending_pipelines(void);
/* Melee's routing word: current mode in the high byte, scene id in the low. */
uint32_t melee_engine_game_state(void);
/* Framebuffer size the game renders at, for diagnostics. */
void melee_engine_framebuffer_size(uint32_t* width, uint32_t* height);

#ifdef __cplusplus
}
#endif

#endif
