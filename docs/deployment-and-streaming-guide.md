# Deployment and Streaming Guide: Local Workstation & Cloud Setup

Step-by-step setup instructions for developing and streaming NVIDIA Omniverse USD Explorer.

---

## 1. Local Workstation Setup (Windows / Linux)

### Prerequisites
- GPU: GeForce RTX 3070+ or RTX Professional with latest drivers.
- Git and Git LFS installed.

### Build and Launch Steps
1. Clone the template repository:
   `ash
   git clone https://github.com/NVIDIA-Omniverse/kit-app-template.git
   cd kit-app-template
   `

2. Generate the USD Explorer application:
   `ash
   # Windows
   .\repo.bat template new
   # Linux
   ./repo.sh template new
   `
   Select **USD Explorer** when prompted.

3. Build and package:
   `ash
   # Windows
   .\repo.bat build
   # Linux
   ./repo.sh build
   `

4. Launch the application:
   `ash
   # Windows
   .\repo.bat launch
   # Linux
   ./repo.sh launch
   `
   *Note: First-time launch compiles RTX shaders (typically takes 5 to 8 minutes).*

---

## 2. Server-Side Cloud Setup with Headless WebRTC Streaming

For deploying USD Explorer in cloud environments (on nodes equipped with **NVIDIA L40S, L4, or RTX 6000 Ada**):

1. Generate the application with the streaming configuration:
   Enable the [omni_default_streaming] extension layer during template creation.

2. Package the container:
   `ash
   ./repo.sh package --container
   `

3. Run in headless streaming mode:
   `ash
   ./repo.sh launch -- --no-window
   `

4. Networking & Firewall Configuration:
   - **TCP Signaling Port:** 49100 (default WebSocket signaling)
   - **WebRTC UDP Media Ports:** 47998–48012 (audio/video RTP streams)

5. Connect clients via modern browsers using the web-viewer-sample frontend.
