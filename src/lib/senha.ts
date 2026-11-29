import { compare, hash } from "bcryptjs";

// Custo 12 = 2^12 rodadas: ~200-300ms por verificação. Lento de propósito,
// para que um vazamento do banco não permita testar bilhões de senhas.
const CUSTO_BCRYPT = 12;

export function gerarHashSenha(senha: string): Promise<string> {
  return hash(senha, CUSTO_BCRYPT);
}

export function verificarSenha(senha: string, senhaHash: string): Promise<boolean> {
  return compare(senha, senhaHash);
}

// Quando o e-mail não existe, ainda assim rodamos um bcrypt contra um hash
// fictício. Sem isso, "e-mail inexistente" responderia em 1ms e "senha
// errada" em 250ms, e um atacante descobriria quais e-mails têm conta
// (ataque de enumeração por tempo de resposta).
let hashFicticio: Promise<string> | undefined;

export async function gastarTempoDeVerificacao(senha: string): Promise<void> {
  hashFicticio ??= hash("senha-ficticia-para-equalizar-tempo", CUSTO_BCRYPT);
  await compare(senha, await hashFicticio);
}
