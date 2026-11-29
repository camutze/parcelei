import "server-only";
import { cache } from "react";
import { redirect } from "next/navigation";
import { auth } from "@/auth";
import { prisma } from "@/lib/prisma";
import type { Papel } from "@/generated/prisma/enums";

// -----------------------------------------------------------------------------
// DATA ACCESS LAYER (DAL)
//
// ÚNICO lugar que transforma "cookie de sessão" em "quem é o usuário".
// Toda página, Server Action e Route Handler protegidos passam por aqui.
//
// Por que não confiar só no JWT? O token vale por 7 dias. Se o Credor
// inativar um devedor hoje, o token antigo ainda diria "DEVEDOR, ativo".
// Por isso a DAL confere o banco a cada request: ativo, papel e devedorId.
// `cache()` do React garante uma única consulta por request, mesmo que vários
// componentes chamem a função.
// -----------------------------------------------------------------------------

export type UsuarioAtual = {
  id: string;
  nome: string;
  email: string;
  papel: Papel;
  devedorId: string | null;
};

export type DevedorAtual = UsuarioAtual & { papel: "DEVEDOR"; devedorId: string };

export const obterUsuarioAtual = cache(async (): Promise<UsuarioAtual | null> => {
  const sessao = await auth();
  const id = sessao?.user?.id;
  if (!id) return null;

  const usuario = await prisma.usuario.findUnique({
    where: { id },
    select: {
      id: true,
      nome: true,
      email: true,
      papel: true,
      ativo: true,
      perfilDevedor: { select: { id: true, ativo: true } },
    },
  });

  if (!usuario?.ativo) return null;
  if (usuario.papel === "DEVEDOR" && !usuario.perfilDevedor?.ativo) return null;

  return {
    id: usuario.id,
    nome: usuario.nome,
    email: usuario.email,
    papel: usuario.papel,
    devedorId: usuario.perfilDevedor?.id ?? null,
  };
});

export async function exigirUsuario(): Promise<UsuarioAtual> {
  const usuario = await obterUsuarioAtual();
  if (!usuario) redirect("/login");
  return usuario;
}

export async function exigirCredor(): Promise<UsuarioAtual & { papel: "CREDOR" }> {
  const usuario = await exigirUsuario();
  if (usuario.papel !== "CREDOR") redirect("/");
  return { ...usuario, papel: "CREDOR" };
}

// Regra de Ouro nº 2: toda query do painel do cliente deve usar o
// `devedorId` devolvido AQUI, nunca um id vindo da URL ou do formulário.
export async function exigirDevedor(): Promise<DevedorAtual> {
  const usuario = await exigirUsuario();
  if (usuario.papel !== "DEVEDOR" || !usuario.devedorId) redirect("/");
  return { ...usuario, papel: "DEVEDOR", devedorId: usuario.devedorId };
}

export function rotaInicial(papel: Papel): "/credor" | "/devedor" {
  return papel === "CREDOR" ? "/credor" : "/devedor";
}
