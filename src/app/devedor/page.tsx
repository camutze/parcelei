import { Suspense } from "react";
import { exigirDevedor } from "@/lib/dal";
import { Cabecalho } from "@/components/cabecalho";

export default function PainelDevedor() {
  return (
    <Suspense fallback={<p className="p-4 text-zinc-500">Carregando…</p>}>
      <Conteudo />
    </Suspense>
  );
}

async function Conteudo() {
  const devedor = await exigirDevedor();
  return (
    <>
      <Cabecalho titulo="Minha área" nome={devedor.nome} />
      <main className="flex-1 p-4">
        <p className="text-zinc-600 dark:text-zinc-400">
          Resumo da dívida e próxima parcela (RF24) entram aqui.
        </p>
      </main>
    </>
  );
}
