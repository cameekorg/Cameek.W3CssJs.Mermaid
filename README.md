
# Cameek.W3CssJs.Mermaid

![NuGet](https://img.shields.io/nuget/v/Cameek.W3CssJs.Mermaid?label=NuGet&logo=nuget)  
![.NET](https://img.shields.io/badge/.NET-10.0-blue?logo=dotnet)

**Cameek.W3CssJs.Mermaid** is a Razor Class Library (RCL) that contains static assets (JavaScript) for [MermaidJS](https://mermaid-js.github.io/mermaid/).  
It is intended to be referenced from other Blazor or Razor ASP.NET Core projects to enable easy rendering of diagrams and flowcharts from simple text definitions.

This library supports both Blazor WebAssembly and Blazor Server applications.

The package now bundles **Mermaid 11.17.2**. It retains the existing browser and ESM URLs and includes
their complete local module dependencies. No CDN access is needed at runtime.

The additional `mermaid.core.mjs` file is upstream's unbundled entrypoint for
bundler users. It requires Mermaid's upstream npm dependencies and is not a
standalone browser script. Use the two `PathsMermaid` entrypoints below for
packaged offline browser rendering.

## Run the samples

Open [Cameek.W3CssJs.Mermaid.slnx](Cameek.W3CssJs.Mermaid.slnx) with the .NET 10 SDK.
The [.NET 10 library](Cameek.W3CssJs.Mermaid/) provides the package assets. Both hosts use the
[same Razor sample pages](samples/Cameek.W3CssJs.Mermaid.Samples/Pages/). Render a release flowchart, a request sequence, and a ticket state diagram.

| Host | Project directory | Local address |
| --- | --- | --- |
| Interactive Blazor Server | [WebServer](samples/Cameek.W3CssJs.Mermaid.Samples.WebServer/) | `http://localhost:5092` |
| Standalone WebAssembly PWA | [WebAssembly](samples/Cameek.W3CssJs.Mermaid.Samples.WebAssembly/) | `http://localhost:5093` |

In either host directory run `dotnet run --configuration Release`, or `dotnet watch`
for Hot Reload. Run67’s **Run** and **Run & Watch** favorites run the same commands.
[Run67 project actions](.run67/README.md)

To try the PWA offline, publish from the repository root:

```sh
dotnet publish samples/Cameek.W3CssJs.Mermaid.Samples.WebAssembly -c Release -o artifacts/wasm
```

Serve `artifacts/wasm/wwwroot/` on localhost or HTTPS with an `index.html` fallback.
Visit once online, wait for service worker activation, then disconnect and reload a
sample page. The [WebAssembly Dockerfile](samples/Cameek.W3CssJs.Mermaid.Samples.WebAssembly/Dockerfile)
includes this routing setup. Build either host’s Dockerfile with the repository root as its context.

To pack the library with its .NET 10 SDK, run `bash .scripts/pack-library.sh`
from the repository root. Packages are written to `artifacts/nuget/`.

## Private container images

| Sample host | GHCR image |
| --- | --- |
| WebServer | `ghcr.io/cameekorg/cameek-w3cssjs-mermaid-webserver-test` |
| WebAssembly PWA | `ghcr.io/cameekorg/cameek-w3cssjs-mermaid-webassembly-test` |

Run **Publish private Mermaid test images** from `main` in GitHub Actions for an image-only release.
Pushing a `vMAJOR.MINOR.PATCH` tag matching the wrapper version triggers both the image and NuGet workflows.
The image workflow tests each host on Linux x64, then publishes x64 and Arm64 images tagged with the
wrapper version and `sha-<full Git commit>`. For the newest stable Git tag, `:latest` points to the same image as the version tag. Both hosts listen on port `8080`.
Sign in to GHCR with package read access to pull them. [Image workflow](.github/workflows/publish-test-images.yml)

### Refreshing the bundled files

Contributors need Python 3 for the download helpers:

```bash
bash .scripts/download-mermaid.sh
```

On Windows, run `.scripts/download-mermaid.ps1` or `.scripts/download-mermaid.bat`.
All three launchers use the same pinned version in `download-mermaid.py`. The
helper downloads the official npm archive, verifies its SHA-512 integrity, and
copies the browser dependency closure and packaged MIT license without rewriting
JavaScript. Old hashed chunks are removed after the new distribution is verified.

---

## ✨ Features

- Includes **MermaidJS** (`mermaid.min.js`) for direct browser usage
- Includes **MermaidJS ESM** module (`mermaid.esm.min.mjs`) for modern environments
- Files are accessible under `_content/Cameek.W3CssJs.Mermaid/`
- No external CDN dependency required after deployment
- Ideal for offline use or self-contained Blazor apps

---

## 📦 Installation

Install from NuGet:

```bash
dotnet add package Cameek.W3CssJs.Mermaid --version 11.18.3
```

Or add directly to your `.csproj`:

```xml
<PackageReference Include="Cameek.W3CssJs.Mermaid" Version="11.18.3" />
```

---

## 🛠 Usage

In your `index.html` (Blazor WebAssembly) or `_Host.cshtml` (Blazor Server), include:

### ✅ Browser (Standard)

```html
<script src="_content/Cameek.W3CssJs.Mermaid/js/mermaid.min.js"></script>

<script>
  mermaid.initialize({ startOnLoad: true });
</script>
```

### ✅ ESM (Optional Advanced Setup)

If you are working in an ESM-compatible setup:

```html
<script type="module">
  import mermaid from './_content/Cameek.W3CssJs.Mermaid/js/mermaid.esm.min.mjs';
  mermaid.initialize({ startOnLoad: true });
</script>
```

---

## 🎯 Example

```html
<div class="mermaid">
graph TD
    A[Start] --> B{Is it working?}
    B -- Yes --> C[Great!]
    B -- No --> D[Check Logs]
</div>
```

Mermaid will automatically render the diagram from the text inside the `<div class="mermaid">`.

---

## 📄 License

This package redistributes official MermaidJS assets under their original [MIT license](https://github.com/mermaid-js/mermaid/blob/develop/LICENSE).  
See the included `LICENSE-mermaid.txt` inside the NuGet package.

---

## 👤 Author

Created and maintained by [CameekOrg](https://github.com/cameekorg).  
This project is intended for internal use across Cameek-based Blazor solutions.

---

## 📬 Related Projects

- [Cameek.W3CssJs.Bootstrap](https://www.nuget.org/packages/Cameek.W3CssJs.Bootstrap) – Bootstrap 5 packaged for Blazor apps
- [Cameek.W3CssJs.PrismJs](https://www.nuget.org/packages/Cameek.W3CssJs.PrismJs) – PrismJS syntax highlighting for Blazor
- [MermaidJS](https://mermaid-js.github.io/mermaid/) – Generation of diagrams and flowcharts from text
