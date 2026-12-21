import type { MetadataRoute } from "next";

// Web App Manifest — makes BRW Global CRM installable (PWA).
// Served by Next at /manifest.webmanifest and linked automatically.
export default function manifest(): MetadataRoute.Manifest {
  return {
    id: "/",
    name: "BRW Global CRM",
    short_name: "BRW CRM",
    description:
      "CRM de WhatsApp da BRW Global: caixa de entrada, contatos, funis e disparos.",
    lang: "pt-BR",
    start_url: "/dashboard?source=pwa",
    scope: "/",
    display: "standalone",
    display_override: ["standalone", "minimal-ui"],
    orientation: "portrait",
    background_color: "#1b1464",
    theme_color: "#1b1464",
    categories: ["business", "productivity"],
    icons: [
      { src: "/icons/icon-192.png", sizes: "192x192", type: "image/png", purpose: "any" },
      { src: "/icons/icon-512.png", sizes: "512x512", type: "image/png", purpose: "any" },
      {
        src: "/icons/icon-maskable-512.png",
        sizes: "512x512",
        type: "image/png",
        purpose: "maskable",
      },
    ],
    shortcuts: [
      { name: "Caixa de entrada", url: "/inbox", icons: [{ src: "/icons/icon-192.png", sizes: "192x192" }] },
      { name: "Contatos", url: "/contacts", icons: [{ src: "/icons/icon-192.png", sizes: "192x192" }] },
    ],
  };
}
