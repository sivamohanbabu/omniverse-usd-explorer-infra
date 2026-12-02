# Root Cause Analysis: Hardware & Architectural Omissions on A100, H100, and H200

This document details why NVIDIA Omniverse USD Explorer (kit-app-template) cannot run on data-center AI compute GPUs (A100, H100, H200).

---

## 1. Silicon-Level Architectural Differences

NVIDIA data-center compute accelerators are tailored for dense matrix multiplication, tensor calculations, and AI training workloads. Unlike RTX graphics processors, compute architectures intentionally omit real-time display and graphics rendering hardware:

1. **Hardware Ray Tracing Cores (RT Cores):**
   - **RTX GPUs:** Feature hardware Ray Tracing (RT) Cores that accelerate bounding volume hierarchy (BVH) traversals and ray-primitive intersection tests.
   - **Compute GPUs (A100 / H100 / H200):** Have zero physical RT Cores. The Omniverse RTX Renderer requires dedicated hardware RT Cores to initialize its real-time path tracing and rasterization pipelines.

2. **Display and Vulkan Ray Tracing Engines:**
   - Omniverse Kit relies on modern Vulkan extensions (VK_KHR_ray_tracing_pipeline, VK_KHR_acceleration_structure).
   - The drivers for A100/H100/H200 do not support these graphics pipelines, causing the graphics context initialization to fail immediately upon startup.

3. **Hardware NVENC Video Encoders:**
   - Headless WebRTC streaming (--no-window mode via omni_default_streaming) depends on NVENC hardware encoders to compress 60 FPS viewport video streams into H.264/HEVC/AV1.
   - Compute-only GPUs lack NVENC hardware blocks, preventing remote browser streaming.

---

## 2. Pod Environment and Egress Restrictions

Inside Kubernetes compute pods (`gpu-pod`):
- **Packman Bootstrap Blockers:** Running `./repo.sh template new` or `./repo.sh build` initiates automatic downloads of dependencies such as Python distributions, Omniverse Kit SDK binaries, and extensions. Firewalls, corporate proxies, or restricted egress in compute pods intercept or reject these requests with SSL or connection timeout errors.
- **MIG (Multi-Instance GPU) Constraints:** When multi-instance GPU partitioning is enabled (e.g., `nvidia.com/mig-1g.18gb`), the NVIDIA GPU driver disables graphics and rendering APIs at the device driver level.
