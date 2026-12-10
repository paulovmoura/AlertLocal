# AlertaLocal

**Sistema web colaborativo de registro e monitoramento de ocorrências urbanas** — versão 1.0.1 acadêmica.

Aplicação responsiva, em português, com consulta pública, cadastro de ocorrências georreferenciadas, fotografias/vídeos/áudios, colaboração, histórico visual, moderação e indicadores. Não é serviço oficial de emergência. Os registros demonstrativos são fictícios.

## Início rápido — versão 1.0.1

Esta entrega corrige o servidor de desenvolvimento para usar caminhos compatíveis com Windows e Linux. O ZIP de entrega contém `.env` com a URL e a chave **pública** do projeto Supabase informadas pelo responsável. O Git ignora esse arquivo. Em um clone novo, copie `.env.example` para `.env` e configure as duas variáveis.

Antes do primeiro acesso com o Supabase real, execute `supabase/001_schema.sql` no SQL Editor do projeto **novo** (apenas uma vez). Em seguida, no Git Bash, execute:

```bash
npm run check:supabase
npm run dev
```

Abra http://127.0.0.1:5173 e mantenha o terminal aberto. O teste `check:supabase` consulta apenas a tabela pública de categorias; não modifica dados nem comprova os fluxos autenticados. Para voltar ao modo demo, remova ou renomeie o `.env` local e reinicie o servidor.

Para enviar ao repositório vazio informado, use a raiz do projeto extraído:

```bash
git init
git add .
git status --short
git commit -m "Initial commit - AlertaLocal v1.0.1"
git branch -M main
git remote add origin https://github.com/paulovmoura/AlertLocal.git
git push -u origin main
```

Se `origin` já existir, use `git remote set-url origin https://github.com/paulovmoura/AlertLocal.git` no lugar de `git remote add origin`. Confira que `.env` não aparece entre os arquivos preparados para commit. Configure as variáveis no painel Vercel separadamente, conforme a seção 4.

## 1. Tecnologia e custos

| Camada | Solução |
|---|---|
| Frontend | JavaScript ES Modules, HTML5 e CSS responsivo, sem dependências npm |
| Banco | PostgreSQL no Supabase |
| Autenticação | Supabase Auth (e-mail/senha) por API HTTP |
| Backend | Supabase REST/PostgREST + funções PostgreSQL (RPC) |
| Mídia | Supabase Storage privado + URLs assinadas por 5 minutos |
| Mapa | OpenStreetMap; implementação Web Mercator no navegador, sem chave de mapas |
| Gráficos | Barras em CSS, com valores textuais acessíveis |
| Deploy | Vercel (projeto estático, `dist/`) |
| Demonstração | localStorage para registros e IndexedDB para arquivos no navegador |

Não há APIs pagas, cartão de crédito obrigatório no código ou backend separado. Os planos gratuitos dos serviços hospedados possuem limites e termos próprios; confira a franquia do projeto no Supabase e a elegibilidade do plano Hobby da Vercel para seu uso acadêmico não comercial. O mapa utiliza os tiles públicos do OSM para tráfego acadêmico leve; não faz download em massa, cache forçado ou prefetch. A disponibilidade dos tiles não é garantida. Para uso público de maior escala, escolha um provedor adequado com atribuição e termos compatíveis. A URL dos tiles pode ser configurada; ao trocar de provedor, adapte também os links de atribuição em `src/map.js`.

Links oficiais: https://supabase.com/pricing • https://supabase.com/docs/guides/storage/uploads/file-limits • https://operations.osmfoundation.org/policies/tiles/ • https://vercel.com/docs/plans/hobby

**Decisão de implementação:** o planejamento sugeria React, TypeScript, Leaflet e Recharts, mas essas bibliotecas não são requisitos obrigatórios. Optou-se por módulos JavaScript nativos, mapa próprio e gráficos CSS: instalação sem dependências, build rápido, maior facilidade de avaliação acadêmica e compatibilidade com o ambiente de desenvolvimento sem acesso ao npm. O modelo e os fluxos do documento original foram preservados. Veja `PLANEJAMENTO.md`.

## 2. Executar agora (sem Supabase)

1. Instale o Node.js 22 LTS ou superior: https://nodejs.org/.
2. Extraia o ZIP e abra a pasta `AlertaLocal` no VS Code.
3. No terminal, estando dentro da pasta do projeto:

```powershell
npm run dev
```

4. Abra **http://127.0.0.1:5173**. Nenhum `npm install` é necessário (não há dependências externas).
5. Clique em **Entrar** e escolha uma das três contas demonstrativas. Não digite credenciais reais no modo demo.

| Conta demo | Uso |
|---|---|
| Mariana | Cidadão: criar ocorrência e acompanhar seus registros |
| Rafael | Cidadão: confirmar, acompanhar e colaborar |
| Moderação | Administrador: publicar, solicitar correção, ocultar, alterar status, aprovar contribuições, analisar denúncias e categorias |

As mudanças persistem nesse navegador. Trocar de conta na demonstração permite simular todos os perfis. Para reiniciar a demonstração, limpe os dados do site em seu navegador (isso apaga registros e mídias locais). O modo demo não oferece segurança multiusuário real e não é um substituto da autenticação do Supabase. Sem internet, os marcadores e coordenadas permanecem operacionais, mas o mapa-base do OSM poderá não carregar.

## 3. Conectar ao Supabase (uma vez)

**Use um projeto Supabase novo e isolado, de preferência para a disciplina.** Não execute a migração sobre um banco em uso sem revisar conflitos. A migração é transacional e deve ser executada uma vez.

1. Crie o projeto no Supabase e abra o Dashboard.
2. Em **SQL Editor → New query**, cole todo o conteúdo de `supabase/001_schema.sql` e clique em **Run**. O script cria tipos, tabelas, índices, categorias iniciais, funções, RLS, gatilhos, bucket privado `evidence` e políticas do Storage.
3. Em **Authentication → Providers → Email**, confirme que o provedor de e-mail está habilitado. Mantenha a confirmação por e-mail, se possível. Defina o mínimo de senha de 8 caracteres e verifique a disponibilidade/envio de e-mails (o provedor padrão tem limites; para público real, configure SMTP adequado).
4. Em **Authentication → URL Configuration**, defina Site URL como a URL final Vercel (ou `http://localhost:5173` enquanto desenvolve). Adicione `http://localhost:5173/`, `http://127.0.0.1:5173/` e a URL final com barra ao fim às Redirect URLs permitidas. O aplicativo usa links de confirmação e recuperação com fragmentos de autenticação; mantenha os templates padrão do Supabase Auth para o fluxo por link.
5. Em **Project Settings / Connect / API Keys**, copie a **Project URL** e a chave pública **Publishable** (`sb_publishable_...`) ou a chave legada **anon**. **Nunca use `service_role`, `sb_secret_...`, senha do banco, token de acesso pessoal ou senha de administrador no frontend.**
6. Copie `.env.example` para `.env`. No Windows:

```powershell
Copy-Item .env.example .env
```

Preencha:

```dotenv
SUPABASE_URL=https://SEU-PROJETO.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_SUA_CHAVE_PUBLICA
```

7. Reinicie `npm run dev` e abra a aplicação. A faixa "Modo demonstração" deve desaparecer. O banco real começa sem ocorrências; as categorias iniciais já existem.
8. Crie uma conta normal para o administrador pela interface e confirme seu e-mail (ou crie e confirme a conta no Dashboard Authentication). **Não** permita que o usuário escolha a função de administrador no cadastro. Abra `supabase/002_admin.sql`, substitua `admin@exemplo.com` pelo e-mail correto e execute no SQL Editor. Saia e entre novamente para atualizar as permissões no frontend.
9. Crie duas contas de cidadãos para testar. Se quiser registros fictícios no banco conectado, execute opcionalmente `supabase/003_demo_seed.sql` depois de criar o administrador. Não rode o seed em um banco de uso público real.
10. Execute `supabase/004_verify.sql` no SQL Editor para inspecionar a configuração. Faça também o teste de aceitação da seção 6 com usuários reais. A presença das políticas não equivale a uma auditoria de segurança completa.

## 4. Publicar na Vercel

1. Crie um repositório GitHub privado ou público e envie a pasta do projeto (não envie o `.env`).
2. No painel Vercel: **Add New → Project**, importe o repositório. Selecione a raiz que contém `package.json` e `vercel.json`.
3. Em **Environment Variables** configure:
   - `SUPABASE_URL`: URL do seu projeto.
   - `SUPABASE_PUBLISHABLE_KEY`: chave pública publishable (ou anon legada).
4. Framework preset: **Other**. O `vercel.json` já define o build `npm run build`, a pasta `dist` e cabeçalhos de segurança. Se a interface exigir versão de Node, selecione 22.x ou superior.
5. Clique em **Deploy**. A aplicação usa navegação hash (`/#/explorar`) para evitar erros de recarregamento de rotas estáticas.
6. Copie o domínio Vercel e atualize as URLs autorizadas no Supabase Auth, conforme seção 3. Redeploy se alterar as variáveis de ambiente: elas são incorporadas ao build do frontend.

Se publicar sem as variáveis, o aplicativo entra em modo de demonstração. Se só uma variável for configurada, o build falha intencionalmente para evitar configuração incorreta.

## 5. Módulos e regras

| Módulo | Funcionalidades implementadas |
|---|---|
| Autenticação | Cadastro com e-mail/senha, confirmação via Supabase, login/logout, recuperação, renovação de sessão, perfil e função controlada no banco |
| Registro | Título, descrição, categoria, endereço, coordenadas por mapa/GPS/manuais, até 5 arquivos, pré-visualização, descrição de mídia e gravação de áudio opcional |
| Consulta | Mapa, lista, busca, filtros por categoria/status/período e paginação. Mapa exibe até 200 resultados da consulta; lista permite consultar as demais páginas |
| Detalhes | Autor por nome de exibição, localização, datas, mídias sob demanda, status, confirmações e histórico |
| Colaboração | Confirmação única por cidadão diferente do autor, comentários, atualizações com mídia, acompanhamento e denúncias |
| Histórico visual | Linha do tempo cronológica de alterações de status, comentários e evidências aprovadas; edições antes da publicação preservam mídias existentes |
| Administração | Indicadores, gráficos por categoria/status, fila de ocorrências, contribuições pendentes, denúncias, categorias e revisão das mídias |
| Notificações | Internas; autor e seguidores recebem mudanças de status e contribuições aprovadas. Leitura individual de conteúdo e marcação em lote |

### Status e publicação

- `pending`: pendente de análise; visível ao autor e à administração.
- `needs_changes`: correção solicitada; o autor pode editar e reenviar.
- `published`: publicada, disponível publicamente.
- `tracking`: em acompanhamento, disponível publicamente.
- `resolved`: resolvida, disponível em consulta histórica.
- `unconfirmed`: não confirmada; disponível publicamente, com o rótulo explícito, somente após decisão administrativa.
- `archived`: arquivada; disponível em consulta histórica, sem novas contribuições.
- `rejected`: rejeitada; não aparece na consulta pública.
- `hidden`: oculta; não aparece na consulta pública.

Comentários e atualizações novas ficam pendentes até a aprovação. Confirmações são observações comunitárias, não prova oficial. Ocorrências resolvidas e arquivadas não aceitam novas confirmações, comentários ou atualizações. O acompanhamento e a denúncia ainda podem ser usados nas ocorrências acessíveis.

### Mídias e privacidade

- JPG, PNG, WebP: até 5 MB por imagem.
- MP4, WebM: até 25 MB por vídeo; duração sugerida/máxima na interface de 2 minutos.
- MP3, M4A, OGG, WAV, WebM áudio e AAC: até 10 MB; duração máxima na interface de 3 minutos.
- Cinco anexos por registro ou atualização. O bucket restringe MIME e tamanho global; a função de vínculo valida os metadados de tamanho e tipo por mídia, além da propriedade do caminho. Limite de 200 objetos por usuário no bucket, sujeito a concorrência de envios.
- O navegador valida duração via metadados. **Não há inspeção binária/antivírus, transcodificação, remoção automática de EXIF, detecção de conteúdo sensível ou verificação de duração no servidor nesta versão.** Use somente arquivos confiáveis na apresentação. O campo de descrição permite texto alternativo/contexto. Áudio e vídeo não reproduzem automaticamente.
- As mídias ficam em bucket privado. A autorização é conferida antes de assinar uma URL. URLs emitidas anteriormente podem continuar funcionando por até 5 minutos após ocultação, como consequência normal de URLs assinadas.
- Nenhuma tabela pública contém e-mail ou senha. Os nomes de exibição de participantes visíveis são públicos; prefira apelido. Nenhum usuário pode atribuir a si próprio a função administrativa. As operações protegidas são validadas no banco, não apenas no menu.
- Em caso de erro de envio, a tela preserva os campos preenchidos e tenta remover arquivos ainda não vinculados. Se uma conexão cair após um upload ou a pessoa abandonar o formulário durante o envio, pode sobrar um objeto órfão. O administrador pode listar os órfãos com `supabase/005_orphan_audit.sql`, revisar e remover via Dashboard Storage (não apagar diretamente as linhas de `storage.objects`).
- Para um serviço em produção real, adicione política de privacidade institucional, procedimento de solicitação de remoção/LGPD, limites antiabuso adicionais, inspeção de conteúdo, rotinas de backup, observabilidade e auditoria de segurança. A aplicação é uma base acadêmica e não tem integração oficial com órgãos públicos.

## 6. Testes e demonstração na faculdade

```powershell
npm test
npm run build
```

Testes Node automatizados: validação dos campos, formatos/tamanhos, projeção geográfica, configuração de chaves, visibilidade, confirmação única, fluxo demo, moderação, notificações, categorias, perfil e contrato HTTP do adaptador Supabase com respostas simuladas. Sete testes foram executados com sucesso na preparação desta entrega. O build estático também foi executado com sucesso.

**Aceitação manual necessária com Supabase real:** não foi executada contra um projeto Supabase nem validada a migração em uma instância PostgreSQL real; a migração e os fluxos reais ainda precisam ser executados no projeto Supabase. O navegador Chromium do ambiente de geração bloqueou o carregamento da página de teste por política; por isso não foi possível confirmar visualmente o layout e o fluxo completo no navegador. O script `tests/e2e.py` permite reproduzir o teste demonstrativo em um ambiente com Python, Playwright e Chromium instalados. Mapas externos são bloqueados intencionalmente nesse teste para evitar dependência de rede.

| Ordem | Cenário | Resultado esperado |
|---|---|---|
| 1 | Visitante consulta mapa e lista | Somente ocorrências publicamente visíveis |
| 2 | Cidadão cria ocorrência fictícia e anexa foto, vídeo e áudio | Pré-visualização; registro pendente, mídias privadas |
| 3 | Visitante tenta abrir a URL do registro pendente | Acesso negado |
| 4 | Administrador analisa e publica | Registro e evidências passam a ser consultáveis |
| 5 | Segundo cidadão confirma duas vezes | Apenas uma confirmação persistida |
| 6 | Segundo cidadão acompanha, comenta e adiciona nova evidência | Contribuição pendente, privada até aprovação |
| 7 | Administrador aprova a atualização e altera o status | Novo evento no histórico, notificação ao autor e seguidores |
| 8 | Cidadão sinaliza conteúdo | Denúncia disponível para moderação |
| 9 | Administrador resolve a ocorrência | Consulta histórica permanece e novas interações são bloqueadas |
| 10 | Cidadão tenta abrir `/#/admin` e chamar RPC de moderação | UI bloqueia, banco também rejeita |
| 11 | Recuperação de senha e confirmação de e-mail | Links retornam ao domínio autorizado e atualizam a conta |
| 12 | Teste em celular e desktop | Navegação e formulários utilizáveis; mapa e mídia funcionais |

## 7. Organização do projeto

```
AlertaLocal/
  index.html                  entrada da SPA
  src/
    app.js                    telas, navegação e ações
    data.js                   adaptadores Supabase e demo
    model.js                  validação e estados do domínio
    map.js                    mapa interativo / projeção Web Mercator
    media.js                  anexos e gravação de áudio
    icons.js                  ícones SVG originais
    styles.css                interface responsiva
    config.js                 configuração demo; substituída no build
  public/logo.svg             identidade visual
  scripts/                    desenvolvimento e build estático
  supabase/                   scripts SQL e auditoria
  tests/                      testes de regras, API simulada e navegador
  vercel.json                 publicação na Vercel
  .env.example                modelo das variáveis públicas
  PLANEJAMENTO.md              documento acadêmico original
```

Licença MIT para o código original. Dados e cartografia OpenStreetMap seguem suas licenças próprias. Os serviços hospedados possuem termos específicos.
