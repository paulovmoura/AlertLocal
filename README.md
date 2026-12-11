<div align="center">
  <img src="docs/banner.svg" alt="AlertaLocal — Cidadania em movimento" width="100%" />
  <br /><br />
  <a href="https://alert-local.vercel.app/"><strong>Explore a aplicação</strong></a> ·
  <a href="docs/SETUP.md">Guia de instalação</a> ·
  <a href="PLANEJAMENTO.md">Planejamento acadêmico</a>
  <br /><br />
  <img alt="Versão 1.1.1" src="https://img.shields.io/badge/release-1.1.1-21483c?style=flat-square" />
  <img alt="Licença MIT" src="https://img.shields.io/badge/license-MIT-247357?style=flat-square" />
  <img alt="JavaScript" src="https://img.shields.io/badge/JavaScript-ES%20Modules-f7df1e?style=flat-square&logo=javascript&logoColor=black" />
  <img alt="Supabase" src="https://img.shields.io/badge/Supabase-PostgreSQL-3ecf8e?style=flat-square&logo=supabase&logoColor=white" />
  <a href="https://github.com/paulovmoura/AlertLocal/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/paulovmoura/AlertLocal/actions/workflows/ci.yml/badge.svg" /></a>
</div>

## Uma cidade melhor começa com participação

**AlertaLocal** é uma plataforma colaborativa para documentar e acompanhar ocorrências urbanas. Uma rua alagada, uma lâmpada apagada ou um problema na calçada podem ser registrados com descrição, localização e evidências multimídia, permitindo que outras pessoas acompanhem as mudanças.

O projeto foi desenvolvido para fins acadêmicos. A consulta é aberta, a participação exige uma conta e a publicação depende de moderação interna. Não é um canal oficial de atendimento ou emergência.

[**Acessar o AlertaLocal**](https://alert-local.vercel.app/)

## O que você pode fazer

| Explore | Participe | Acompanhe |
| :--- | :--- | :--- |
| Mapa interativo com categorias e agrupamento de marcadores | Crie ocorrências com foto, vídeo ou áudio | Consulte histórico visual e alterações de status |
| Busca, filtros e lista de resultados | Marque o local manualmente ou por GPS | Confirme observações e envie novas evidências |
| Consulta pública sem cadastro | Crie e gerencie sua conta | Receba notificações e acompanhe seus registros |

O painel administrativo reúne indicadores, análise de ocorrências e contribuições, gerenciamento de categorias e denúncias. Os registros e contribuições entram em análise antes da publicação.

### Pensado para diferentes telas

- **Desktop:** mapa e resultados lado a lado, marcadores coloridos por categoria, seleção sincronizada e filtros.
- **Mobile:** navegação inferior, controles de mapa com alvos de toque maiores, filtros compactos expansíveis e resumo do registro sobre o mapa.
- **Acessibilidade:** controles de teclado, rótulos de ações, contraste, descrições de mídia e alternativa em lista.

## Como funciona

```mermaid
flowchart LR
    A[Cidadão registra] --> B[Análise da moderação]
    B -->|Aprovado| C[Mapa público]
    B -->|Ajustes| D[Autor revisa]
    D --> B
    C --> E[Comunidade acompanha]
    E --> F[Atualizações e histórico]
    F --> G[Resolução ou arquivamento]
```

Confirmações da comunidade são observações, não garantias de veracidade ou de segurança.

## Tecnologia

| Camada | Implementação |
| --- | --- |
| Frontend | HTML5, CSS e JavaScript ES Modules, sem dependências npm de execução |
| Backend | Supabase Auth, PostgREST e funções RPC |
| Banco de dados | PostgreSQL com Row Level Security (RLS) |
| Evidências | Supabase Storage privado com URLs assinadas |
| Mapa | OpenStreetMap e projeção Web Mercator |
| Hospedagem | Vercel, build estático em `dist/` |
| Testes | Node Test Runner, Python Playwright e Chromium |

A aplicação pode ser executada sem uma conta Supabase usando o modo demonstração. Os serviços hospedados possuem limites e termos de seus planos gratuitos; o mapa utiliza tiles públicos OSM para tráfego leve, com atribuição.

## Comece em minutos

**Pré-requisito:** Node.js 22+.

```bash
git clone https://github.com/paulovmoura/AlertLocal.git
cd AlertLocal
npm run dev
```

Abra [http://127.0.0.1:5173](http://127.0.0.1:5173). Sem `.env`, você terá dados fictícios e três contas demonstrativas para explorar os perfis de cidadão e administrador. Não é necessário instalar dependências npm.

### Conectar o Supabase

Em um projeto Supabase novo, execute `supabase/001_schema.sql` no SQL Editor **uma única vez**. Copie `.env.example` para `.env`:

```dotenv
SUPABASE_URL=https://SEU-PROJETO.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_SUA_CHAVE_PUBLICA
```

```bash
npm run check:supabase
npm run dev
```

Em um banco existente já configurado, não reaplique a migração inicial. Nunca utilize `service_role`, chaves secretas ou a senha do banco no frontend. O `.env` é ignorado pelo Git.

Para configurar e-mail, criar um administrador e publicar na Vercel, siga o [guia de instalação completo](docs/SETUP.md).

## Qualidade e testes

```bash
npm test                 # Regras, permissões, contrato HTTP e mapa
npm run build            # Build de produção
npm run check:supabase   # Consultas públicas reais, somente leitura
```

Teste do navegador (requer Python 3.10+):

```bash
python -m pip install playwright
python -m playwright install chromium
python tests/e2e.py
```

Quando a navegação de rede estiver bloqueada, `python tests/e2e.py --offline` carrega os mesmos códigos e estilos em Chromium com o armazenamento e tiles simulados. O pipeline GitHub Actions verifica testes, build e fluxo de demonstração. Nenhum desses testes cria ocorrências no banco de produção.

A validação autenticada contra o Supabase real, o envio de e-mails e a cartografia em rede precisam ser conferidos no ambiente publicado. Consulte a [matriz de aceitação](docs/SETUP.md#aceitação-com-supabase-real).

## Estrutura

```text
AlertLocal/
├── src/              # Telas, dados, mapa, mídia e estilos
├── public/           # Identidade visual
├── supabase/         # Banco, permissões e scripts administrativos
├── scripts/          # Desenvolvimento, build e verificação de conexão
├── tests/            # Testes automatizados e navegador
├── docs/             # Guia de configuração e identidade visual
├── .github/          # Integração contínua
└── vercel.json       # Configuração de deploy
```

## Privacidade e segurança

O acesso administrativo é controlado no banco. Registros pendentes, contribuições ainda não aprovadas e mídias são protegidos por políticas de acesso. Nomes de exibição e registros aprovados podem ser públicos. Evite compartilhar dados pessoais ou evidências de terceiros sem autorização.

O mapa utiliza dados © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). O código original é distribuído sob a [licença MIT](LICENSE). Consulte os [limites e cuidados operacionais](docs/SETUP.md) antes de disponibilizar a aplicação a um público amplo.

---

<div align="center"><strong>AlertaLocal</strong> · Projeto acadêmico · Construindo uma comunidade mais participativa.</div>

---

## Vídeo Pitch

Conheça o **AlertaLocal — Cidadania em movimento**, sua proposta, funcionalidades e impacto na comunidade.

[![Assistir ao vídeo](https://img.shields.io/badge/Assistir-Vídeo%20Pitch-167D57?style=for-the-badge&logo=youtube&logoColor=white)](https://github.com/paulovmoura/AlertLocal/blob/main/docs/videos/AlertaLocal-Pitch.mp4)

