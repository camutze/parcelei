"use server";

import { AuthError } from "next-auth";
import { signIn, signOut } from "@/auth";

export type EstadoLogin = { erro: string | null };

// Aceita só caminhos internos ("/credor/clientes"), nunca URLs externas
// ("https://golpe.com") nem "//golpe.com", que o navegador trata como externa.
function destinoSeguro(valor: FormDataEntryValue | null): string {
  if (typeof valor !== "string") return "/";
  if (!valor.startsWith("/") || valor.startsWith("//") || valor.startsWith("/\\")) return "/";
  return valor;
}

export async function entrarComCredenciais(
  _estadoAnterior: EstadoLogin,
  formData: FormData,
): Promise<EstadoLogin> {
  try {
    await signIn("credentials", {
      email: formData.get("email"),
      senha: formData.get("senha"),
      redirectTo: destinoSeguro(formData.get("callbackUrl")),
    });
    return { erro: null };
  } catch (erro) {
    // Em caso de sucesso, signIn LANÇA um redirect do Next. Só tratamos os
    // erros do Auth.js; qualquer outra coisa (inclusive o redirect) é relançada.
    if (erro instanceof AuthError) {
      return { erro: "E-mail ou senha inválidos." };
    }
    throw erro;
  }
}

export async function entrarComGoogle(formData: FormData) {
  await signIn("google", { redirectTo: destinoSeguro(formData.get("callbackUrl")) });
}

export async function sair() {
  await signOut({ redirectTo: "/login" });
}
