import NextAuth from "next-auth";
import type { Provider } from "next-auth/providers";
import Credentials from "next-auth/providers/credentials";
import Google from "next-auth/providers/google";
import { z } from "zod";
import { prisma } from "@/lib/prisma";
import { gastarTempoDeVerificacao, verificarSenha } from "@/lib/senha";

// -----------------------------------------------------------------------------
// Estratégia (ver docs/decisoes.md #5):
//   * Sessão JWT num cookie criptografado. O provider Credentials exige JWT.
//   * Sem adapter de banco: nós mesmos ligamos a conta Google ao Usuario.
//   * O sistema funciona só por convite: Google só entra se já existir Usuario
//     ativo com o mesmo e-mail (criado pelo Credor ou pelo onboarding).
//   * O JWT carrega papel/devedorId só para checagens otimistas (Proxy).
//     A fonte da verdade é o banco, consultado pela DAL (src/lib/dal.ts).
// -----------------------------------------------------------------------------

const credenciaisSchema = z.object({
  email: z.string().trim().toLowerCase().pipe(z.email()),
  senha: z.string().min(1).max(200),
});

export const googleHabilitado = Boolean(
  process.env.AUTH_GOOGLE_ID && process.env.AUTH_GOOGLE_SECRET,
);

const providers: Provider[] = [
  Credentials({
    credentials: { email: {}, senha: {} },
    async authorize(entrada) {
      const resultado = credenciaisSchema.safeParse(entrada);
      if (!resultado.success) return null;
      const { email, senha } = resultado.data;

      const usuario = await prisma.usuario.findUnique({ where: { email } });

      if (!usuario?.senhaHash || !usuario.ativo) {
        await gastarTempoDeVerificacao(senha);
        return null; // mesma resposta para todos os casos: não revela o motivo
      }

      if (!(await verificarSenha(senha, usuario.senhaHash))) return null;

      return { id: usuario.id, name: usuario.nome, email: usuario.email };
    },
  }),
];

if (googleHabilitado) {
  // AUTH_GOOGLE_ID e AUTH_GOOGLE_SECRET são lidos automaticamente do ambiente.
  // Escopo mínimo (openid, email, profile). A permissão do Calendar será pedida
  // à parte, só para o Credor, na Sprint 5.
  providers.push(Google({ authorization: { params: { prompt: "select_account" } } }));
}

export const { handlers, auth, signIn, signOut } = NextAuth({
  providers,
  session: { strategy: "jwt", maxAge: 7 * 24 * 60 * 60 }, // 7 dias
  pages: { signIn: "/login", error: "/login" },

  callbacks: {
    async signIn({ account, profile }) {
      if (account?.provider !== "google") return true;

      const email = profile?.email?.trim().toLowerCase();
      if (!email || profile?.email_verified !== true) return "/login?erro=google-nao-verificado";

      const usuario = await prisma.usuario.findUnique({ where: { email } });
      if (!usuario?.ativo) return "/login?erro=sem-convite";

      const conta = await prisma.contaOAuth.findUnique({
        where: {
          provedor_provedorContaId: {
            provedor: "google",
            provedorContaId: account.providerAccountId,
          },
        },
      });

      // Uma conta Google já ligada a OUTRO usuário nunca é reaproveitada.
      if (conta && conta.usuarioId !== usuario.id) return "/login?erro=conta-em-uso";

      if (!conta) {
        await prisma.contaOAuth.create({
          data: {
            usuarioId: usuario.id,
            provedor: "google",
            provedorContaId: account.providerAccountId,
            email,
          },
        });
      }
      return true;
    },

    // Roda no login (com `user` preenchido) e a cada leitura da sessão (sem `user`).
    async jwt({ token, user }) {
      if (user?.email) {
        const usuario = await prisma.usuario.update({
          where: { email: user.email.toLowerCase() },
          data: { ultimoLoginEm: new Date() },
          select: { id: true, papel: true, perfilDevedor: { select: { id: true } } },
        });
        token.sub = usuario.id;
        token.papel = usuario.papel;
        token.devedorId = usuario.perfilDevedor?.id ?? null;
      }
      return token;
    },

    session({ session, token }) {
      if (token.sub && token.papel) {
        session.user.id = token.sub;
        session.user.papel = token.papel;
        session.user.devedorId = token.devedorId ?? null;
      }
      return session;
    },
  },
});
