# NVIDIA Omniverse Resources & Template Catalog

A curated directory of official NVIDIA Omniverse repositories, application templates, streaming clients, container tooling, and OpenUSD documentation relevant to deploying **USD Explorer**, **USD Composer**, and **Kit Services**.

> [!IMPORTANT]
> **Licensing Notice:** While the documentation, scripts, and infrastructure manifests in this repository are MIT-licensed, upstream Omniverse Kit application templates (such as `omni.usd_explorer.kit` and `omni.usd_composer.kit`) carry `LicenseRef-NvidiaProprietary` (`PRODUCT_TERMS_OMNIVERSE`). Use [`scripts/fetch-omniverse-resources.sh`](../scripts/fetch-omniverse-resources.sh) (Linux) or [`scripts/fetch-omniverse-resources.ps1`](../scripts/fetch-omniverse-resources.ps1) (Windows) to pull upstream NVIDIA resources locally into the git-ignored `upstream/` workspace.

---

## 1. Core Application & Extension Templates (`kit-app-template`)

All official Kit-based application templates live inside **[NVIDIA-Omniverse/kit-app-template](https://github.com/NVIDIA-Omniverse/kit-app-template)** (current `main` Kit version: `110.4.1`).

### Application Templates

| Template | Purpose & Capabilities | Setup Extension | Upstream Link |
| :--- | :--- | :--- | :--- |
| **USD Explorer** (`omni_usd_explorer`) | Large-scale OpenUSD facility/warehouse review, dual-mode UI (simple & advanced), CAD converter import, live collaboration, annotation/commenting tools. | `omni_usd_explorer_setup` (`extensions/usd_explorer.setup`) | [templates/apps/usd_explorer](https://github.com/NVIDIA-Omniverse/kit-app-template/tree/main/templates/apps/usd_explorer) |
| **USD Composer** (`omni_usd_composer`) | Full-featured authoring, assembling, lighting, and simulation of complex OpenUSD scenes and product configurators. | `omni_usd_composer_setup` (`extensions/usd_composer.setup`) | [templates/apps/usd_composer](https://github.com/NVIDIA-Omniverse/kit-app-template/tree/main/templates/apps/usd_composer) |
| **USD Viewer** (`omni_usd_viewer`) | Lightweight, viewport-centric OpenUSD application tailored for embedding and streaming in web applications. | `omni_usd_viewer_setup` + `omni_usd_viewer_messaging` | [templates/apps/usd_viewer](https://github.com/NVIDIA-Omniverse/kit-app-template/tree/main/templates/apps/usd_viewer) |
| **Kit Base Editor** (`kit_base_editor`) | Minimal graphical starting point for loading, manipulating, and rendering OpenUSD content. | *(None required)* | [templates/apps/kit_base_editor](https://github.com/NVIDIA-Omniverse/kit-app-template/tree/main/templates/apps/kit_base_editor) |
| **Kit Service** (`kit_service`) | Headless microservice template (no RTX rendering required) — suitable for DGX compute nodes (A100/H100/H200) via REST/gRPC. | `kit_service_setup` (`extensions/service.setup`) | [templates/apps/kit_service](https://github.com/NVIDIA-Omniverse/kit-app-template/tree/main/templates/apps/kit_service) |

### Streaming Application Layers

When running `./repo.sh template new` (or adding layers later via `./repo.sh template modify`), you can attach streaming layers located in [`templates/apps/streaming_configs`](https://github.com/NVIDIA-Omniverse/kit-app-template/tree/main/templates/apps/streaming_configs):

- **`omni_default_streaming`** (`default_stream.kit`) — Self-managed WebRTC streaming for local workstations, Docker, or Kubernetes (uses `omni.kit.livestream.app` / `omni.kit.livestream.webrtc`).
- **`nvcf_streaming`** (`nvcf_stream.kit`) — NVIDIA DGX Cloud / NVIDIA Cloud Functions (NVCF) streaming layer for Kit 108.x+ (adds `omni.services.livestream.session`, `/v1/streaming/ready` health checks, `omni.ujitso.client`, and `omni.cloud.open_stage`).

---

## 2. WebRTC Streaming & Front-End Clients

- **Create OV WebRTC Sample (Recommended / Active):** [OV Web SDK Web Sample Overview](https://docs.omniverse.nvidia.com/ov-web-sdk/latest/web-sample/overview.html)
  - Actively maintained replacement for `web-viewer-sample`; scaffolds a TypeScript or React streaming client with `npx` supporting Local, OKAS, and NVCF backends.
- **Web Viewer Sample (Legacy Reference):** [NVIDIA-Omniverse/web-viewer-sample](https://github.com/NVIDIA-Omniverse/web-viewer-sample)
  - Marked as reference-only; if used with Kit `107.3.1+`, check out the version-matched branch (`1.5.2`) rather than `main`.
- **Kit Application Streaming Configuration Guide:** [kit_app_streaming_config.md](https://github.com/NVIDIA-Omniverse/kit-app-template/blob/main/readme-assets/additional-docs/kit_app_streaming_config.md)
- **WebRTC Protocol & Port Reference:** [NVIDIA WebRTC Streaming Docs](https://docs.omniverse.nvidia.com/streaming-client/latest/webrtc.html)

---

## 3. Additional NVIDIA Omniverse & OpenUSD Repositories

| Repository | Description | URL |
| :--- | :--- | :--- |
| **USD Tutorials & Examples** | Official OpenUSD sample scenes, workflows, and tutorials for Omniverse. | https://github.com/NVIDIA-Omniverse/USD-Tutorials-And-Examples |
| **OpenUSD Code Samples** | Standalone Python/C++ OpenUSD API snippets and best practices. | https://github.com/NVIDIA-Omniverse/OpenUSD-Code-Samples |
| **Deep Dive Into Microservices** | Reference patterns for Omniverse Kit microservices and API integrations. | https://github.com/NVIDIA-Omniverse/deep-dive-into-microservices |
| **Isaac Sim Dockerfiles** | Reference NVIDIA container recipes for Omniverse-based simulation workloads. | https://github.com/NVIDIA-Omniverse/IsaacSim-dockerfiles |
| **Kit Extension Samples** | Sample extensions for UI (`kit-extension-sample-ui-window`), Asset Search (`kit-extension-sample-asset-search`), API Connect (`kit-extension-sample-apiconnect`), and C++ (`kit-extension-template-cpp`). | https://github.com/NVIDIA-Omniverse |
| **Pixar OpenUSD** | Upstream Universal Scene Description source repository and portal. | https://openusd.org/ |
| **Alliance for OpenUSD (AOUSD)** | OpenUSD standardization body and specifications. | https://aousd.org/ |

---

## 4. Official Documentation, Containers & Infrastructure Guides

### Kit SDK & Template Guides
- **NVIDIA Omniverse Documentation Hub:** https://docs.omniverse.nvidia.com/
- **Omniverse Release Notes & Kit Matrix:** https://docs.omniverse.nvidia.com/dev-overview/latest/omniverse-releases.html
- **Kit App Template Companion Tutorial:** https://docs.omniverse.nvidia.com/kit/docs/kit-app-template/latest/docs/intro.html
- **Omniverse Kit Programming Manual:** https://docs.omniverse.nvidia.com/kit/docs/kit-manual/latest/index.html
- **Usage & Troubleshooting (Packman & Cache Paths):** https://github.com/NVIDIA-Omniverse/kit-app-template/blob/main/readme-assets/additional-docs/usage_and_troubleshooting.md
- **Developer Bundle Extensions:** https://github.com/NVIDIA-Omniverse/kit-app-template/blob/main/readme-assets/additional-docs/developer_bundle_extensions.md

### Containerization, Cloud & NGC
- **DGXC & NVCF Deployment Guide:** https://github.com/NVIDIA-Omniverse/kit-app-template/blob/main/readme-assets/additional-docs/dgxc_nvcf_deployment.md
- **NVIDIA Omniverse DGXC Documentation:** https://docs.omniverse.nvidia.com/omniverse-dgxc/latest/
- **NVIDIA Container Toolkit Install Guide:** https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html
- **NVIDIA NGC Catalog (Omniverse Containers & Assets):** https://catalog.ngc.nvidia.com/

### GPU Architecture References
- **NVIDIA L40S Data Center GPU (Recommended Cloud RTX Tier):** https://www.nvidia.com/en-us/data-center/l40s/
- **NVIDIA RTX 6000 Ada Generation:** https://www.nvidia.com/en-us/design-visualization/rtx-6000/
- **NVIDIA H100 Tensor Core GPU (Compute Tier):** https://www.nvidia.com/en-us/data-center/h100/
- **Vulkan Ray Tracing Specification (`VK_KHR_ray_tracing_pipeline`):** https://registry.khronos.org/vulkan/specs/1.3-extensions/man/html/VK_KHR_ray_tracing_pipeline.html

### Training
- **NVIDIA DLI Course — Developing an Omniverse Kit-Based Application:** https://learn.nvidia.com/courses/course-detail?course_id=course-v1:DLI+S-OV-11+V1

---

## 5. Quick Local Bootstrap

Run the helper script from the repository root to fetch `kit-app-template` (and optionally the sample/streaming repos) into `upstream/` and verify your local GPU readiness:

```bash
# Linux (with GPU & driver preflight check)
./scripts/fetch-omniverse-resources.sh --all

# Windows PowerShell
.\scripts\fetch-omniverse-resources.ps1 -All
```
