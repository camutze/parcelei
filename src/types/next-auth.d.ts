// "Module augmentation": acrescenta nossos campos aos tipos do Auth.js,
// para que session.user.papel seja tipado em vez de `any`.
import type { DefaultSession } from "next-auth";
import type { Papel } from "@/generated/prisma/enums";

declare module "next-auth" {
  interface Session {
    user: {
      id: string;
      papel: Papel;
      devedorId: string | null;
    } & DefaultSession["user"];
  }
}

// `next-auth/jwt` só reexporta; a interface original mora em @auth/core/jwt.
declare module "@auth/core/jwt" {
  interface JWT {
    papel?: Papel;
    devedorId?: string | null;
  }
}
