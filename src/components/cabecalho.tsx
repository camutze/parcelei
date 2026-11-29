import { sair } from "@/app/login/actions";

export function Cabecalho({ titulo, nome }: { titulo: string; nome: string }) {
  return (
    <header className="flex items-center justify-between gap-4 border-b border-zinc-200 px-4 py-3 dark:border-zinc-800">
      <div className="min-w-0">
        <p className="text-xs font-semibold uppercase tracking-wide text-emerald-700">{titulo}</p>
        <p className="truncate font-medium">{nome}</p>
      </div>
      <form action={sair}>
        <button
          type="submit"
          className="h-10 rounded-lg border border-zinc-300 px-4 text-sm font-medium hover:bg-zinc-100 dark:border-zinc-700 dark:hover:bg-zinc-800"
        >
          Sair
        </button>
      </form>
    </header>
  );
}
