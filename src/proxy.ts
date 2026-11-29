import { NextResponse } from "next/server";
import { auth } from "@/auth";

// Checagem OTIMISTA: lê só o JWT do cookie, sem ir ao banco. Serve para
// redirecionar rápido quem está na área errada. NÃO é a barreira de
// segurança: essa fica na DAL (src/lib/dal.ts) e nas queries filtradas.
export default auth((req) => {
  const { pathname, search } = req.nextUrl;
  const papel = req.auth?.user?.papel;

  const areaExigida = pathname.startsWith("/credor")
    ? "CREDOR"
    : pathname.startsWith("/devedor")
      ? "DEVEDOR"
      : null;

  if (pathname === "/login" && papel) {
    return NextResponse.redirect(new URL(papel === "CREDOR" ? "/credor" : "/devedor", req.url));
  }

  if (areaExigida && !papel) {
    const login = new URL("/login", req.url);
    login.searchParams.set("callbackUrl", pathname + search);
    return NextResponse.redirect(login);
  }

  if (areaExigida && papel !== areaExigida) {
    return NextResponse.redirect(new URL(papel === "CREDOR" ? "/credor" : "/devedor", req.url));
  }

  return NextResponse.next();
});

export const config = {
  matcher: ["/credor/:path*", "/devedor/:path*", "/login"],
};
