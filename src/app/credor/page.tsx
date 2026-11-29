import { Suspense } from "react";
import { exigirCredor } from "@/lib/dal";
import { Cabecalho } from "@/components/cabecalho";

export default function PainelCredor() {
  return (
    <Suspense fallback={<p className="p-4 text-zinc-500">Carregando…</p>}>
      <Conteudo />
    </Suspense>
  );
}

async function Conteudo() {
  const credor = await exigirCredor();
  return (
    <>
      <Cabecalho titulo="Painel do Credor" nome={credor.nome} />
      <main className="flex-1 p-4">
        <p className="text-zinc-600 dark:text-zinc-400">
          Dashboard financeiro (RF18) e gestão de clientes (RF02–RF06) entram aqui.
        </p>
      </main>
    </>
  );
}
