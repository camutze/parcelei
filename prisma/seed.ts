// Popula o banco com o primeiro CREDOR (e, opcionalmente, um devedor de demo).
// Rodar com: npx prisma db seed
// Idempotente: pode rodar várias vezes sem duplicar (upsert por e-mail).
import "dotenv/config";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "../src/generated/prisma/client";
import { gerarHashSenha } from "../src/lib/senha";

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: process.env.DATABASE_URL }),
});

function exigirEnv(nome: string): string {
  const valor = process.env[nome]?.trim();
  if (!valor) throw new Error(`Defina ${nome} no .env antes de rodar o seed.`);
  return valor;
}

async function main() {
  const email = exigirEnv("SEED_CREDOR_EMAIL").toLowerCase();
  const senha = exigirEnv("SEED_CREDOR_SENHA");
  if (senha.length < 8) throw new Error("SEED_CREDOR_SENHA precisa de ao menos 8 caracteres.");

  const credor = await prisma.usuario.upsert({
    where: { email },
    update: {},
    create: {
      nome: exigirEnv("SEED_CREDOR_NOME"),
      email,
      papel: "CREDOR",
      senhaHash: await gerarHashSenha(senha),
    },
  });
  console.log(`CREDOR pronto: ${credor.email}`);

  // Devedor de demonstração (opcional, apenas para desenvolvimento)
  const emailDevedor = process.env.SEED_DEVEDOR_EMAIL?.trim().toLowerCase();
  const senhaDevedor = process.env.SEED_DEVEDOR_SENHA?.trim();
  if (emailDevedor && senhaDevedor) {
    const usuario = await prisma.usuario.upsert({
      where: { email: emailDevedor },
      update: {},
      create: {
        nome: "Devedor Demonstração",
        email: emailDevedor,
        papel: "DEVEDOR",
        senhaHash: await gerarHashSenha(senhaDevedor),
        perfilDevedor: {
          create: {
            credorId: credor.id,
            nomeCompleto: "Devedor Demonstração",
            email: emailDevedor,
          },
        },
      },
    });
    console.log(`DEVEDOR de demo pronto: ${usuario.email}`);
  }
}

main()
  .catch((erro) => {
    console.error(erro);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
