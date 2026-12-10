# AlertaLocal 1.0.2

Corrige a ambiguidade PGRST201 do PostgREST na página inicial, listagens, detalhes e consultas relacionadas. Os vínculos de autor e categoria passam a utilizar as chaves estrangeiras explícitas do schema existente. Nenhuma alteração de banco é necessária para instalações feitas com 001_schema.sql original. Não execute novamente esse SQL.

A página inicial preserva seu conteúdo quando uma consulta falha, diferencia dados indisponíveis de lista vazia e exibe mensagens de integração em português. O login não depende do carregamento de categorias.

## Atualização
Extraia o ZIP de atualização diretamente na pasta existente que contém package.json, permitindo a substituição. Preserve .env e .git. Execute `npm test`, `npm run check:supabase` e `npm run build`. O check agora valida as consultas públicas reais, inclusive as relações de detalhe e histórico. Depois execute `git add src scripts/check-supabase.mjs tests/data.test.mjs package.json package-lock.json ATUALIZACAO_1.0.2.md`, `git commit -m "Fix Supabase relationships and dashboard loading"` e `git push origin main`. Aguarde o deployment do commit no painel Vercel e recarregue a página com Ctrl+F5.

## Validação
Testes automatizados locais incluem regressão das relações explícitas e tratamento de PGRST201. A conexão ao projeto remoto não pôde ser verificada neste ambiente (falha DNS na tentativa original). O teste de leitura deve ser executado no computador do desenvolvedor. Testes autenticados e teste de interface no deployment continuam necessários.
