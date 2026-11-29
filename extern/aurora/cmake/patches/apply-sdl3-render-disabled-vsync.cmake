# SDL defines SDL_CalculateSimulatedVSyncInterval only when the renderer is
# built, but SDL_CreateRendererWithProperties calls it unconditionally. An
# embedded engine build turns SDL video off (the host app owns the window, and
# SDL's UIKit classes would collide with the host's own SDL), which also turns
# the renderer off, so the call has nothing to resolve to. Give it an empty
# definition in that configuration; nothing creates a renderer there.
if (NOT DEFINED SDL_SOURCE_DIR)
  message(FATAL_ERROR "SDL_SOURCE_DIR is required")
endif ()

set(_render "${SDL_SOURCE_DIR}/src/render/SDL_render.c")
if (NOT EXISTS "${_render}")
  message(FATAL_ERROR "SDL render source is missing: ${_render}")
endif ()

file(READ "${_render}" _source)

string(FIND "${_source}" "apply-sdl3-render-disabled-vsync" _already_patched)
if (NOT _already_patched EQUAL -1)
  message(STATUS "SDL3 render-disabled vsync patch already applied")
  return()
endif ()

set(_old "#ifndef SDL_RENDER_DISABLED
")
string(FIND "${_source}" "${_old}" _patch_site)
if (_patch_site EQUAL -1)
  message(FATAL_ERROR "Failed to apply SDL3 render-disabled vsync patch: renderer guard not found")
endif ()

set(_stub "#ifdef SDL_RENDER_DISABLED // apply-sdl3-render-disabled-vsync.cmake
static void SDL_CalculateSimulatedVSyncInterval(SDL_Renderer *renderer, SDL_Window *window)
{
    (void)renderer;
    (void)window;
}
#endif
")
string(SUBSTRING "${_source}" 0 ${_patch_site} _before)
string(SUBSTRING "${_source}" ${_patch_site} -1 _after)
file(WRITE "${_render}" "${_before}${_stub}${_after}")
message(STATUS "Applied SDL3 render-disabled vsync patch")
