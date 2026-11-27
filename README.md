# Technical Feasibility & Infrastructure Report: NVIDIA Omniverse USD Explorer

> **Infrastructure & Architecture Assessment:** Comprehensive evaluation of NVIDIA-Omniverse/kit-app-template deployment across NVIDIA RTX workstations and DGX data-center compute clusters (A100, H100, H200).

[![GitHub license](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Omniverse Kit](https://img.shields.io/badge/NVIDIA%20Omniverse-Kit%20App%20Template-76B900.svg)](https://github.com/NVIDIA-Omniverse/kit-app-template)
[![OpenUSD](https://img.shields.io/badge/Pixar-OpenUSD-FF6F00.svg)](https://openusd.org/)
[![Status](https://img.shields.io/badge/Feasibility-Validated%20on%20RTX%20%7C%20Incompatible%20on%20A100%2FH100%2FH200-red.svg)]()

---

## Executive Summary

Deploying the **NVIDIA Omniverse USD Explorer** template ([NVIDIA-Omniverse/kit-app-template](https://github.com/NVIDIA-Omniverse/kit-app-template)) requires hardware-accelerated ray tracing and graphics rendering pipelines available exclusively on **NVIDIA RTX-class GPUs**. While the application builds and runs natively on local RTX workstations (such as Windows or Linux systems equipped with GeForce RTX or RTX Professional GPUs), it is **architecturally incompatible with NVIDIA A100, H100, and H200 data-center compute accelerators**.

`
+---------------------------------------------------------------------------------------------------+
| KEY FINDING                                                                                       |
| Attempting to execute USD Explorer inside an A100, H100, or H200 DGX Kubernetes pod fails due to |
| hardware-level rendering omissions (lack of RT Cores, Vulkan graphics rasterization/ray-tracing   |
| pipelines, and NVENC video encoders) compounded by containerized network and bootstrap           |
| restrictions.                                                                                     |
+---------------------------------------------------------------------------------------------------+
`

![USD Explorer Runtime - RTX Loading](./assets/usd_explorer_rtx_loading.png)
*Figure 1: Omniverse USD Explorer initialization (My USD Explorer 0.1.0) compiling shaders and loading the RTX Renderer viewport.*

---

## 1. Root Cause Analysis: Why USD Explorer Fails on A100, H100, and H200

NVIDIA data-center compute accelerators (DGX A100, H100, H200) are engineered strictly for high-throughput tensor math, distributed LLM training, and CUDA compute workloads rather than real-time 3D graphics visualization.

| Technical Dimension | RTX-Class GPUs<br>*(GeForce RTX 30/40/50, L40S, RTX 6000 Ada)* | Compute GPUs<br>*(A100, H100, H200)* | Impact on USD Explorer (kit-app-template) |
| :--- | :--- | :--- | :--- |
| **Hardware RT Cores** | **Present**<br>*(Turing, Ampere RTX, Ada Lovelace, Blackwell)* | **Absent** | The Omniverse RTX Renderer relies on dedicated RT Cores for BVH traversal and ray intersection; RTX Renderer initialization is unsupported on A100 and H100/H200. |
| **Graphics & Vulkan Pipelines** | **Full Vulkan graphics stack**<br>VK_KHR_ray_tracing_pipeline, display engines, rasterizers | **Compute-focused only**<br>Display engines and rasterizers stripped at the silicon level | Omniverse Kit cannot initialize a Vulkan rendering context to draw the OpenUSD viewport. |
| **Hardware Video Encoders (NVENC)** | **Present** *(Dual NVENC with AV1/HEVC/H.264)* | **Absent** | Headless WebRTC streaming (--no-window via omni_default_streaming) requires NVENC to encode real-time H.264/HEVC/AV1 streams to browser clients. |
| **MIG (Multi-Instance GPU)** | **Not applicable**<br>Full graphics capabilities preserved | **Supported & standard**<br>*(e.g., 
vidia.com/mig-1g.18gb)* | When MIG partitioning is active on DGX nodes, the NVIDIA driver disables graphics APIs and display pipelines at the hardware level. |
| **Pod Bootstrap Environment** | **Direct OS, network, and driver access** | **Restricted Kubernetes pod environment** | Running ./repo.sh template new inside restricted pods triggers Packman wget failures when fetching python@3.12.15-nv1-manylinux_2_35-x86_64.tar.gz due to SSL or egress blocks. |

---

## 2. GPU Compatibility Matrix for Omniverse USD Explorer

| GPU Model | Microarchitecture | RT Cores | RTX Renderer | Deployment Role | Supported? |
| :--- | :--- | :---: | :---: | :--- | :---: |
| **NVIDIA A100 / A30 / A800** | Ampere (Compute) | No | Unsupported | DGX Training / Tensor Compute | ❌ **No** |
| **NVIDIA H100 / H200 / H800** | Hopper (Compute) | No | Unsupported | DGX Training / LLM Inference | ❌ **No** |
| **NVIDIA L40S / L4** | Ada Lovelace (Data Center) | **Yes** | **Supported** | Server / Headless WebRTC Cloud | ✅ **Yes (Server)** |
| **RTX 6000 Ada / PRO 6000** | Ada Lovelace / Blackwell | **Yes** | **Supported** | Enterprise Server / Workstation | ✅ **Yes (Server / WS)** |
| **GeForce RTX 3070 / 4080 / 4090** | Ampere / Ada Lovelace | **Yes** | **Supported** | Local Developer Workstation | ✅ **Yes (Local Dev)** |

---

## 3. Deployment Comparison: Local RTX Workstation vs. DGX Cluster

### A. Local Windows / Linux RTX Workstation (Validated Working Path)
- **Hardware Compatibility:** Consumer and workstation GPUs (GeForce RTX 3070, 3080, 4080, 4090, RTX 5000/6000 Ada) feature hardware RT Cores, full Vulkan graphics drivers (>= 551.78 on Windows or >= 550.54.15 on Linux), and NVENC video encoders.
- **Build & Execution Lifecycle:**
  1. Clone kit-app-template.
  2. Generate the USD Explorer application template and its mandatory omni_usd_explorer_setup extension:
     `ash
     # Windows
     .\repo.bat template new
     # Linux
     ./repo.sh template new
     `
  3. Compile and pull dependencies via Packman:
     `ash
     .\repo.bat build   # or ./repo.sh build
     `
  4. Launch the application:
     `ash
     .\repo.bat launch  # or ./repo.sh launch
     `
  5. The runtime compiles RTX shaders on initial startup (~5 to 8 minutes) and presents the interactive OpenUSD viewport and stage hierarchy.

### B. NVIDIA DGX Cluster (gpu-pod on A100 / H100 / H200)
- **Workload Mismatch:** DGX A100, H100, and H200 clusters are engineered for batch tensor math, distributed PyTorch training, and CUDA acceleration.
- **Containerization Constraints:** Even when Packman cache archives (~/.cache/packman) are pre-populated offline or packaged into a custom Docker image, the runtime process terminates when Omniverse Kit attempts to initialize the RTX Renderer on an A100 or H100/H200 device.

---

## 4. Recommended Infrastructure & Architecture Strategy

`
                          +-------------------------------------------------------+
                          |                  HYBRID ARCHITECTURE                  |
                          +-------------------------------------------------------+
                                                     |
             +---------------------------------------+---------------------------------------+
             |                                                                               |
             v                                                                               v
+--------------------------+                                                    +--------------------------+
|  RTX VISUALIZATION TIER  |                                                    |     DGX COMPUTE TIER     |
|   (Interactive & View)   |                                                    |   (Training & Backend)   |
+--------------------------+                                                    +--------------------------+
| - Local RTX Workstations |                                                    | - DGX A100 / H100 / H200 |
|   (GeForce RTX 30/40/50) |                                                    | - PyTorch LLM / VLM Model|
| - Dedicated Cloud Nodes  |                                                    |   Training & Fine-tuning |
|   (NVIDIA L40S, L4,      |                     REST / gRPC / WebRTC           | - Headless Microservices |
|    RTX 6000 Ada)         | <================================================> |   (Kit Service without   |
| - Omniverse USD Explorer |                                                    |    RTX rendering)        |
| - WebRTC Streaming Host  |                                                    | - TensorRT-LLM / vLLM    |
+--------------------------+                                                    +--------------------------+
`

### Strategy 1: Server-Side Cloud USD Explorer Hosting (Headless WebRTC Streaming)
1. **Target Infrastructure:** Provision nodes equipped with **NVIDIA L40S (48 GB)**, **NVIDIA L4 (24 GB)**, or **RTX 6000 Ada (48 GB)** running **Ubuntu 22.04 LTS**.
2. **Streaming Setup:** Enable the [omni_default_streaming] layer during template generation to generate {app_name}_streaming.kit.
3. **Container Packaging:**
   `ash
   ./repo.sh package --container
   `
4. **Execution:** Run headless streaming:
   `ash
   ./repo.sh launch -- --no-window
   `
5. **Client Connection:** Connect lightweight browser clients using web-viewer-sample across:
   - TCP signaling port: 49100
   - WebRTC media ports: 47998–48012

### Strategy 2: Hybrid Split-Pipeline Architecture (Maximizing Existing Assets)
- Run **USD Explorer**, scene aggregation, CAD-to-USD conversion, and interactive visual review on **local RTX workstations** or dedicated **L40S** cloud nodes.
- Reserve **DGX A100/H100/H200 pods** for heavy model training, LLM/VLM fine-tuning, agentic workflows, and headless data-processing microservices (**Kit Service** without RTX rendering) communicating via REST or gRPC.

---

## 5. Official References & Documentation Links

### Foundational Repositories & Guides
- [NVIDIA Omniverse Kit App Template Repository](https://github.com/NVIDIA-Omniverse/kit-app-template)
- [NVIDIA Omniverse Documentation Hub](https://docs.omniverse.nvidia.com/)
- [Omniverse Kit Programming Manual](https://docs.omniverse.nvidia.com/kit/docs/kit-manual/latest/index.html)
- [Pixar OpenUSD (Universal Scene Description) Official Portal](https://openusd.org/)
- [Alliance for OpenUSD (AOUSD)](https://aousd.org/)

### GPU Architecture & Ray Tracing Specifications
- [NVIDIA L40S GPU Architecture Whitepaper](https://www.nvidia.com/en-us/data-center/l40s/)
- [NVIDIA RTX 6000 Ada Generation Whitepaper](https://www.nvidia.com/en-us/design-visualization/rtx-6000/)
- [NVIDIA H100 Tensor Core GPU Architecture](https://www.nvidia.com/en-us/data-center/h100/)
- [Vulkan Ray Tracing Specification (VK_KHR_ray_tracing_pipeline)](https://registry.khronos.org/vulkan/specs/1.3-extensions/man/html/VK_KHR_ray_tracing_pipeline.html)
- [NVIDIA WebRTC Streaming Protocol & Port Configuration Guide](https://docs.omniverse.nvidia.com/streaming-client/latest/webrtc.html)

---

## Repository Structure

`
omniverse-usd-explorer-infra/
├── README.md                                    # Complete Technical Feasibility & Infrastructure Report
├── LICENSE                                      # MIT License
├── assets/
│   └── usd_explorer_rtx_loading.png             # Omniverse USD Explorer runtime initialization screenshot
└── docs/
    ├── root-cause-analysis.md                   # In-depth breakdown of RT Cores, Vulkan, and NVENC limits
    ├── gpu-compatibility-matrix.md              # Hardware compatibility tables across all GPU series
    └── deployment-and-streaming-guide.md        # Step-by-step setup for RTX local dev and L40S WebRTC streaming
`

---

## License

This project is licensed under the [MIT License](LICENSE).
