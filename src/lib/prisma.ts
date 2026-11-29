import "server-only";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "@/generated/prisma/client";

// Singleton: em `next dev` o hot reload reexecuta os módulos a cada edição.
// Sem guardar a instância em globalThis, cada reload abriria um novo pool de
// conexões até esgotar o limite do Postgres.
const globalParaPrisma = globalThis as unknown as { prisma?: PrismaClient };

function criarPrisma() {
  // Driver adapter (pg): o mesmo código roda com Hyperdrive na Cloudflare.
  const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
  return new PrismaClient({ adapter });
}

export const prisma = globalParaPrisma.prisma ?? criarPrisma();

if (process.env.NODE_ENV !== "production") {
  globalParaPrisma.prisma = prisma;
}
