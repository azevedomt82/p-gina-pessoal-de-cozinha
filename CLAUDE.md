# Caderno de Receitas do João

Site estático (PWA) publicado no GitHub Pages a partir do ramo `main`, pasta raiz. Sem build.

- `receitas.js` — todas as receitas (`window.RECEITAS`). O formato está explicado no topo do ficheiro.
- `index.html` — a app toda (lista, separadores por cozinha, «Já fiz», porções, temporizadores, modo cozinha).
- `estado.json` — listas `feitas` e `favoritas` (ids). O João muda-as na app em «Modo dono» (chave fine-grained do GitHub guardada só no telemóvel, que grava este ficheiro pela API). Não há campo `feita` nas receitas.
- Contas (Supabase, projeto `akyosnbxtmfmknaidaxs`): login por código/link no email; cada utilizador tem ♥ favoritos e notas privadas; pode enviar receitas (`#enviar`), que o João vê em `#admin` (painel: Resumo, Pessoas, Receitas recebidas; funções admin_* em 04-painel.sql) com botão de WhatsApp (wa.me) e «Copiar para o Claude». O SQL está em `supabase/` (03 = avisos no WhatsApp do João via CallMeBot, com a chave em `privado.config`). As «Favoritas do João» continuam em `estado.json`.
- `sw.js` — funcionamento offline (rede primeiro, cache como reserva). Mudar `CACHE` só se for preciso forçar limpeza.

## Regras para receitas
- Português europeu, registo informal.
- Medidas em gramas, ml ou colheres; nada de medidas americanas; números inteiros, sem frações.
- Cada receita tem `cozinha` (Italiana, Grega, Portuguesa…). Para marcar como feita ou favorita, editar `estado.json` (ou deixar o João fazê-lo na app).
- Nos passos, `{n}` mostra o ingrediente n já com a quantidade ajustada às porções.
- As receitas-fonte em Markdown estão no projeto Culinária do claude.ai (`receitas/*.md`).

## Atualizar
Editar `receitas.js`, verificar com `node --check receitas.js` e fazer commit para `main`. O Pages publica sozinho.
