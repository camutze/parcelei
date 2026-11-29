"use client";

import { useActionState } from "react";
import { useSearchParams } from "next/navigation";
import { entrarComCredenciais, entrarComGoogle, type EstadoLogin } from "./actions";

const MENSAGENS_ERRO: Record<string, string> = {
  "sem-convite": "Esta conta Google não tem acesso. Peça um convite ao credor.",
  "google-nao-verificado": "O e-mail desta conta Google não está verificado.",
  "conta-em-uso": "Esta conta Google já está ligada a outro usuário.",
  AccessDenied: "Acesso negado.",
};

const estadoInicial: EstadoLogin = { erro: null };

export function FormularioLogin({ googleHabilitado }: { googleHabilitado: boolean }) {
  const params = useSearchParams();
  const callbackUrl = params.get("callbackUrl") ?? "/";
  const erroUrl = params.get("erro") ?? params.get("error");

  const [estado, acao, enviando] = useActionState(entrarComCredenciais, estadoInicial);
  const mensagem = estado.erro ?? (erroUrl ? (MENSAGENS_ERRO[erroUrl] ?? "Não foi possível entrar.") : null);

  return (
    <div className="flex flex-col gap-6">
      {mensagem && (
        <p role="alert" className="rounded-lg bg-red-50 px-4 py-3 text-sm text-red-700 dark:bg-red-950 dark:text-red-300">
          {mensagem}
        </p>
      )}

      <form action={acao} className="flex flex-col gap-4">
        <input type="hidden" name="callbackUrl" value={callbackUrl} />
        <label className="flex flex-col gap-1 text-sm font-medium">
          E-mail
          <input
            name="email"
            type="email"
            autoComplete="email"
            required
            className="h-12 rounded-lg border border-zinc-300 bg-white px-3 text-base dark:border-zinc-700 dark:bg-zinc-900"
          />
        </label>
        <label className="flex flex-col gap-1 text-sm font-medium">
          Senha
          <input
            name="senha"
            type="password"
            autoComplete="current-password"
            required
            className="h-12 rounded-lg border border-zinc-300 bg-white px-3 text-base dark:border-zinc-700 dark:bg-zinc-900"
          />
        </label>
        <button
          type="submit"
          disabled={enviando}
          className="h-12 rounded-lg bg-emerald-700 font-semibold text-white transition-colors hover:bg-emerald-800 disabled:opacity-60"
        >
          {enviando ? "Entrando…" : "Entrar"}
        </button>
      </form>

      {googleHabilitado && (
        <form action={entrarComGoogle}>
          <input type="hidden" name="callbackUrl" value={callbackUrl} />
          <button
            type="submit"
            className="h-12 w-full rounded-lg border border-zinc-300 font-semibold transition-colors hover:bg-zinc-100 dark:border-zinc-700 dark:hover:bg-zinc-800"
          >
            Entrar com Google
          </button>
        </form>
      )}
    </div>
  );
}
