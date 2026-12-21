import { cn } from "@/lib/utils";

// Símbolo BRW (quatro gotas). Arquivo oficial do Manual de Marca: os
// degradês fazem parte do desenho, então nunca recolorir via CSS.
export function BrandMark({ className }: { className?: string }) {
  return (
    // eslint-disable-next-line @next/next/no-img-element
    <img
      src="/brand/brw-simbolo.png"
      alt=""
      aria-hidden="true"
      width={240}
      height={278}
      className={cn("shrink-0 object-contain", className)}
    />
  );
}
