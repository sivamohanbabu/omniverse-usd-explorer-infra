# GPU Compatibility Matrix for NVIDIA Omniverse USD Explorer

Summary of supported GPU models and deployment roles for running Omniverse Kit and USD Explorer applications.

---

## Compatibility Breakdown

| GPU Model | Microarchitecture | RT Cores | Vulkan Graphics | NVENC Video Encoder | Supported Status | Recommended Role |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **NVIDIA A100 / A800 / A30** | Ampere (Compute) | ❌ No | ❌ No | ❌ No | ❌ **Unsupported** | Deep learning training, batch CUDA jobs |
| **NVIDIA H100 / H200 / H800** | Hopper (Compute) | ❌ No | ❌ No | ❌ No | ❌ **Unsupported** | LLM training, high-throughput inference |
| **NVIDIA L40S** | Ada Lovelace (Data Center) | ✅ Yes | ✅ Yes | ✅ Yes (Dual) | ✅ **Supported** | Cloud rendering, headless WebRTC streaming |
| **NVIDIA L4** | Ada Lovelace (Data Center) | ✅ Yes | ✅ Yes | ✅ Yes | ✅ **Supported** | Compact cloud rendering and streaming |
| **RTX 6000 Ada / PRO 6000** | Ada Lovelace / Blackwell | ✅ Yes | ✅ Yes | ✅ Yes (Dual) | ✅ **Supported** | Enterprise visual workstations and servers |
| **GeForce RTX 4070 / 4080 / 4090** | Ada Lovelace | ✅ Yes | ✅ Yes | ✅ Yes (Dual) | ✅ **Supported** | Local workstation development and testing |
| **GeForce RTX 3070 / 3080 / 3090** | Ampere (RTX) | ✅ Yes | ✅ Yes | ✅ Yes | ✅ **Supported** | Local workstation development and testing |

---

## Key Hardware Invariants
- **Minimum VRAM:** 8 GB minimum; 16 GB+ recommended for complex OpenUSD scenes with high-resolution textures.
- **Driver Requirements:**
  - Windows: NVIDIA Display Driver >= 551.78
  - Linux: NVIDIA Display Driver >= 550.54.15
