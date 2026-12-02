# Deployment and Streaming Guide: Local Workstation & Cloud Setup

Step-by-step setup instructions for fetching, building, and streaming NVIDIA Omniverse USD Explorer and USD Composer.

---

## 0. Fetch Official Omniverse Resources

Use the repository bootstrap scripts to clone `NVIDIA-Omniverse/kit-app-template` (and optional sample/streaming repositories) into `./upstream/` and run a local GPU preflight check:

```bash
# Linux
./scripts/fetch-omniverse-resources.sh --all

# Windows PowerShell
.\scripts\fetch-omniverse-resources.ps1 -All
```

See [Omniverse Resources & Template Catalog](./omniverse-resources.md) for the full list of upstream templates, SDK guides, and sample repositories.

---

## 1. Local Workstation Setup (Windows / Linux)

### Prerequisites
- GPU: GeForce RTX 3070+ or RTX Professional with latest drivers (`>= 551.78` on Windows, `>= 550.54.15` on Linux).
- Git and Git LFS installed (plus `build-essential` on Linux, or Visual Studio 2019/2022 C++ workload on Windows).

### Build and Launch Steps
1. Clone the template repository (or use the bootstrap script above into `upstream/kit-app-template`):
   ```bash
   git clone https://github.com/NVIDIA-Omniverse/kit-app-template.git
   cd kit-app-template
   ```

2. Generate the USD Explorer (or USD Composer) application:
   ```bash
   # Windows
   .\repo.bat template new
   # Linux
   ./repo.sh template new
   ```
   Select **USD Explorer** (`omni_usd_explorer`) or **USD Composer** (`omni_usd_composer`) when prompted.

3. Build and package:
   ```bash
   # Windows
   .\repo.bat build
   # Linux
   ./repo.sh build
   ```

4. Launch the application:
   ```bash
   # Windows
   .\repo.bat launch
   # Linux
   ./repo.sh launch
   ```
   *Note: First-time launch compiles RTX shaders (typically takes 5 to 8 minutes).*

---

## 2. Server-Side Cloud Setup with Headless WebRTC Streaming

For deploying USD Explorer in cloud environments (on nodes equipped with **NVIDIA L40S, L4, or RTX 6000 Ada**):

1. Generate the application with the streaming configuration:
   Enable the `omni_default_streaming` extension layer during template creation (or `nvcf_streaming` for NVIDIA DGX Cloud / NVCF deployments). You can also add layers to an existing app with `./repo.sh template modify`.

2. Package the container (Linux only, requires Docker + NVIDIA Container Toolkit):
   ```bash
   # Kit 108.x+ / 110.x
   ./repo.sh package_container --image-tag omniverse-usd-explorer:latest

   # Legacy Kit 106.x
   ./repo.sh package --container
   ```

3. Run in headless streaming mode:
   ```bash
   # Desktop streaming mode
   ./repo.sh launch -- --no-window

   # Or via the reference Docker Compose / Kubernetes manifests in ../infra/
   docker compose -f ../infra/docker-compose.streaming.yml up -d
   ```

4. Networking & Firewall Configuration:
   - **TCP Signaling Port:** `49100` (default WebSocket signaling)
   - **WebRTC UDP Media Ports:** `47998–48012` (audio/video RTP streams)

5. Connect clients via modern Chromium-based browsers using either:
   - **Create OV WebRTC Sample (Recommended):** [OV Web SDK Web Sample Overview](https://docs.omniverse.nvidia.com/ov-web-sdk/latest/web-sample/overview.html)
   - **Web Viewer Sample (Legacy Reference):** [NVIDIA-Omniverse/web-viewer-sample](https://github.com/NVIDIA-Omniverse/web-viewer-sample) (use branch `1.5.2` for Kit `107.3.1+`)
