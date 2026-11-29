#pragma once

#include <memory>
#include <webgpu/webgpu_cpp.h>

struct SDL_Window;

namespace aurora::webgpu::utils {

std::shared_ptr<wgpu::ChainedStruct> SetupWindowAndGetSurfaceDescriptor(SDL_Window* window);
std::shared_ptr<wgpu::ChainedStruct> SurfaceDescriptorForMetalLayer(void* layer);

} // namespace aurora::webgpu::utils
