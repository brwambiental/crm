import { cn } from "@/lib/utils";

// Logotipo BRW GLOBAL, versão reduzida (sem descritor). Mínimo digital do
// Manual de Marca: 120px de largura, ou seja, use h-6 ou mais.
//   tone="auto"     → colorida no modo claro, negativa no modo escuro
//   tone="negative" → sempre negativa (fundos Marinho)
const SIZE = { width: 800, height: 156 };

export function BrandWordmark({
  className,
  tone = "auto",
  title = "BRW GLOBAL",
}: {
  className?: string;
  tone?: "auto" | "negative";
  title?: string;
}) {
  const base = cn("h-7 w-auto shrink-0", className);
  return (
    <>
      {tone === "auto" && (
        // eslint-disable-next-line @next/next/no-img-element
        <img
          src="/brand/brw-global-reduzida-cor.png"
          alt={title}
          {...SIZE}
          className={cn(base, "dark:hidden")}
        />
      )}
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img
        src="/brand/brw-global-reduzida-negativo.png"
        alt={title}
        {...SIZE}
        className={cn(base, tone === "auto" && "hidden dark:block")}
      />
    </>
  );
}

/** Faixa BRW: degradês Água e Folha lado a lado, no topo da tela. */
export function BrandStripe({ className }: { className?: string }) {
  return (
    <div aria-hidden="true" className={cn("flex h-1 w-full", className)}>
      <span className="flex-1 bg-linear-to-r from-[#3abff0] to-[#195da9]" />
      <span className="flex-1 bg-linear-to-r from-[#4dad33] to-[#069539]" />
    </div>
  );
}
