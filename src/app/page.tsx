import { Suspense } from "react";
import { redirect } from "next/navigation";
import { obterUsuarioAtual, rotaInicial } from "@/lib/dal";

// A raiz só decide para onde mandar o usuário.
export default function Inicio() {
  return (
    <Suspense fallback={<p className="p-4 text-zinc-500">Carregando…</p>}>
      <Redirecionar />
    </Suspense>
  );
}

async function Redirecionar(): Promise<never> {
  const usuario = await obterUsuarioAtual();
  redirect(usuario ? rotaInicial(usuario.papel) : "/login");
}
