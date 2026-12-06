import type { Metadata } from "next";
import localFont from "next/font/local";
import "./globals.css";

// Inter is bundled (SIL OFL) so the editor and its exports need no network.
const font = localFont({
  src: [
    { path: "../../public/fonts/Inter-Regular.otf", weight: "400" },
    { path: "../../public/fonts/Inter-Medium.otf", weight: "500" },
    { path: "../../public/fonts/Inter-SemiBold.otf", weight: "600" },
  ],
});

export const metadata: Metadata = {
  title: "Origami marketing stills",
  description: "Design and export App Store + Google Play screenshots.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className={font.className}>{children}</body>
    </html>
  );
}
