import { Suspense } from "react";
import type { Metadata } from "next";
import { googleHabilitado } from "@/auth";
import { FormularioLogin } from "./formulario-login";

export const metadata: Metadata = { title: "Entrar · Parcelei" };

export default function PaginaLogin() {
  return (
    <main className="mx-auto flex w-full max-w-sm flex-1 flex-col justify-center gap-8 px-4 py-12">
      <header className="flex flex-col gap-1">
        <h1 className="text-3xl font-bold tracking-tight">Parcelei</h1>
        <p className="text-zinc-600 dark:text-zinc-400">Entre para acompanhar suas operações.</p>
      </header>
      {/* useSearchParams é dado de request: com Cache Components, fica atrás de Suspense */}
      <Suspense fallback={<div className="h-64" />}>
        <FormularioLogin googleHabilitado={googleHabilitado} />
      </Suspense>
    </main>
  );
}
