# Guia de configuração e operação

[Voltar ao README](../README.md)

## Desenvolvimento

Requer Node.js 22 ou superior. Execute `npm run dev` na raiz, mantenha o terminal aberto e acesse `http://127.0.0.1:5173`. Não há dependências npm externas. Para outra porta no Git Bash, use `PORT=5174 npm run dev`.

Sem as duas variáveis Supabase, a aplicação usa demonstração local (localStorage e IndexedDB). Mariana cria registros, Rafael confirma e colabora, e Moderação analisa as ocorrências. A demonstração é fictícia, não oferece segurança multiusuário e não sincroniza dados. Para resetar apenas a demonstração, limpe os dados do site no navegador.

## Supabase: primeira configuração

1. Crie um projeto isolado no Supabase. Em **SQL Editor → New query**, execute o conteúdo de `supabase/001_schema.sql` uma única vez. A migração cria as tabelas, funções RPC, índices, RLS, categorias, bucket privado `evidence` e políticas Storage. Não execute sobre um banco já configurado.
2. Em **Authentication → Providers → Email**, habilite e-mail/senha, defina mínimo de 8 caracteres e mantenha confirmação por e-mail, se possível. Verifique limites e disponibilidade de envio; para público maior, configure SMTP apropriado.
3. Em **Authentication → URL Configuration**, defina Site URL para o endereço Vercel final e inclua nas Redirect URLs `http://127.0.0.1:5173/`, `http://localhost:5173/` e `https://alert-local.vercel.app/`. Os links de autenticação usam fragmentos; mantenha os templates compatíveis com esse fluxo.
4. Copie `.env.example` para `.env` (`cp .env.example .env` no Git Bash). Preencha `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY` com Project URL e chave pública. Nunca use `service_role`, `sb_secret_...`, senha do banco ou token pessoal no frontend.
5. Rode `npm run check:supabase`, que verifica categorias, indicadores, ocorrências e relacionamentos com consultas somente leitura. Depois execute `npm run dev`.
6. Crie e confirme uma conta para o administrador. Abra `supabase/002_admin.sql`, substitua `admin@exemplo.com` pelo e-mail correto e execute no SQL Editor. Saia e entre novamente. A função administrativa é atribuída exclusivamente por uma operação confiável no banco, não pelo cadastro.
7. Verifique as políticas e objetos com `supabase/004_verify.sql`. O seed opcional `supabase/003_demo_seed.sql` deve ser reservado a uma base de testes isolada, com administrador já criado. Não insira exemplos fictícios no ambiente público real.

## Deploy Vercel

Importe o repositório no painel Vercel. Framework **Other**, raiz com `package.json`, Node.js 22+, build `npm run build`, saída `dist`. O `vercel.json` configura o build e os cabeçalhos. Adicione as variáveis públicas Supabase em **Settings → Environment Variables**, inclusive para Production. Alterar variáveis exige novo deploy, pois são incorporadas ao build. Ajuste URLs de autenticação no Supabase. A SPA usa rotas hash (`/#/explorar`).

Para atualizações, faça commit e push na branch `main`. A integração Vercel/GitHub gera novo deploy se estiver habilitada.

## Regras e estados

| Estado | Acesso / comportamento |
| --- | --- |
| Pendente, correção solicitada | Autor e administração; edição pelo autor dentro dos estados permitidos |
| Publicada, em acompanhamento, não confirmada | Consulta pública e interações permitidas |
| Resolvida, arquivada | Consulta histórica; novas confirmações e contribuições bloqueadas |
| Rejeitada, oculta | Fora da consulta pública |

Uma confirmação por cidadão diferente do autor; novas contribuições aguardam moderação. Alterações de status geram histórico e notificações. A administração também pode tratar denúncias e categorias.

## Limites e cuidados operacionais

- Até cinco arquivos por ocorrência ou atualização: JPG/PNG/WebP até 5 MB, MP4/WebM até 25 MB (2 minutos), áudio até 10 MB (3 minutos). A duração é verificada no navegador. O bucket e funções validam os metadados de tipo, tamanho, caminhos e propriedade.
- Não há antivírus, inspeção binária, remoção automática de EXIF, transcodificação ou verificação de duração no servidor. Antes de uma abertura pública ampla, planeje moderação, proteção de dados, limites antiabuso e auditoria.
- O armazenamento é privado; links de mídia assinados duram 5 minutos. Links emitidos antes de uma alteração de visibilidade podem continuar válidos até expirar. Não exponha dados pessoais em mídias.
- Para identificar objetos órfãos, use `supabase/005_orphan_audit.sql` e revise antes de excluir pelo Dashboard Storage. Não apague diretamente `storage.objects`.
- Mapas: tiles públicos OSM para tráfego acadêmico leve, sem download em massa ou prefetch. A aplicação mantém atribuição visível e oferece lista quando a cartografia falha. Em escala maior, escolha provedor compatível e ajuste `MAP_TILE_URL`, `MAP_ATTRIBUTION` e links de atribuição em `src/map.js`. GPS é solicitado apenas por iniciativa do usuário.
- A consulta cartográfica mostra até 200 ocorrências da pesquisa; a lista permite paginar além desse limite.
- Supabase e Vercel oferecem planos gratuitos sujeitos a franquias e termos. Confira [Supabase pricing](https://supabase.com/pricing), [Vercel Hobby](https://vercel.com/docs/plans/hobby) e [política dos tiles OSM](https://operations.osmfoundation.org/policies/tiles/).

## Aceitação com Supabase real

Execute em projeto de homologação ou com registros claramente autorizados. Não utilize o banco de produção para testes destrutivos.

| Cenário | Resultado esperado |
| --- | --- |
| Visitante abre página inicial, mapa e lista | Consulta sem conta, apenas ocorrências públicas |
| Visitante inicia registro | Opções de login/cadastro, retorno ao registro após login |
| Cadastro, confirmação de e-mail, recuperação de senha | Links retornam ao domínio autorizado |
| Cidadão registra ocorrência com foto, vídeo e áudio | Pré-visualização; registro pendente; mídias privadas |
| Visitante tenta abrir ocorrência pendente | Acesso negado |
| Administrador aprova a ocorrência | Registro aparece no mapa público |
| Segundo cidadão confirma duas vezes | Uma única confirmação |
| Segundo cidadão acompanha e contribui com nova evidência | Contribuição pendente, visível ao autor e à moderação |
| Administração aprova contribuição e altera status | Histórico e notificações atualizados |
| Cidadão denuncia conteúdo | Denúncia disponível para análise |
| Administrador resolve o registro | Histórico permanece; novas contribuições bloqueadas |
| Cidadão tenta acessar administração | UI restringe; RLS/RPC também rejeitam |
| Desktop e celular com GPS e mapa conectado | Filtros, zoom, marcadores, seleção e navegação utilizáveis |

## Testes reproduzíveis

`npm test` testa regras de negócio, projeção/agrupamento de mapas, redirecionamento seguro e contratos do adaptador Supabase (HTTP simulado). `npm run build` gera os arquivos de publicação. `npm run check:supabase` depende do projeto configurado e apenas faz consultas públicas.

O teste Chromium usa o modo demonstrativo com recursos estáticos locais. O parâmetro `--offline` carrega código e CSS em um documento sem navegação externa, simulando localStorage, IndexedDB, UUID quando indisponível e falha dos tiles. Ele verifica a interface e o fluxo de demonstração, não a integração autenticada real. As capturas ficam em `tests/screenshots/` e não são versionadas. CI executa os testes sem credenciais.

## Referências de interface

- [Apple Human Interface Guidelines — Maps](https://developer.apple.com/design/human-interface-guidelines/maps): controles familiares e seleção adequada a diferentes tamanhos de tela.
- [Material Design — Bottom sheets](https://m1.material.io/components/bottom-sheets.html): conteúdo complementar e controles compactos em mobile.
- [Map UI patterns — MadeGoodDesigns](https://madegooddesigns.com/inspiration/ui/map-ui): integração mapa/lista, agrupamento e filtros.

A identidade visual, a implementação e o banner do AlertaLocal são originais; as referências orientaram os padrões de interação.
