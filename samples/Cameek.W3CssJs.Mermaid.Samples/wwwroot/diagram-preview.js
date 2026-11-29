import mermaid from '../Cameek.W3CssJs.Mermaid/js/mermaid.esm.min.mjs';

mermaid.initialize({
    startOnLoad: false,
    securityLevel: 'strict',
    suppressErrorRendering: true,
    theme: 'base',
    themeVariables: {
        fontFamily: 'system-ui, sans-serif',
        primaryColor: '#f5e8f1',
        primaryTextColor: '#302532',
        primaryBorderColor: '#926688',
        lineColor: '#62576c',
        actorBkg: '#f5e8f1',
        actorBorder: '#926688',
        signalColor: '#493d50'
    }
});

let nextId = 0;

// Blazor owns the element and its source attribute. Mermaid owns the SVG inside it.
class MermaidPreview extends HTMLElement {
    static observedAttributes = ['data-source'];

    connectedCallback() {
        this.draw();
    }

    attributeChangedCallback(name, previous, current) {
        if (this.isConnected && previous !== current) {
            this.draw();
        }
    }

    async draw() {
        const source = this.getAttribute('data-source');
        if (!source) return;

        const id = ++nextId;
        this.latestId = id;
        this.setAttribute('aria-busy', 'true');
        try {
            const { svg } = await mermaid.render(`diagram-${id}`, source);
            if (this.isConnected && this.latestId === id) {
                this.innerHTML = svg;
            }
        } catch (error) {
            if (this.isConnected && this.latestId === id) {
                this.textContent = `Unable to render diagram: ${error.message}`;
            }
        } finally {
            if (this.latestId === id) this.removeAttribute('aria-busy');
        }
    }
}

customElements.define('mermaid-preview', MermaidPreview);
