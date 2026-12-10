# AlertaLocal

## Planejamento do projeto --- Sistema Web de Registro e Monitoramento de Ocorrências Urbanas

**Versão:** 1.0\
**Tipo de projeto:** Acadêmico\
**Plataforma:** Sistema web responsivo\
**Complexidade prevista:** Intermediária\
**Área:** Multimídia, participação cidadã e monitoramento urbano

------------------------------------------------------------------------

## 1. Visão geral

O **AlertaLocal** será um sistema web colaborativo que permite aos
cidadãos registrar, consultar e acompanhar ocorrências urbanas por meio
de diferentes recursos multimídia.

A plataforma terá como objetivo centralizar informações sobre problemas
encontrados nas cidades, facilitando sua documentação e visualização. Os
registros poderão incluir fotografias, vídeos, áudios, descrições
textuais e localização geográfica.

Exemplos de ocorrências:

-   Alagamentos e pontos de acúmulo de água;
-   Buracos e danos na pavimentação;
-   Árvores caídas ou galhos oferecendo risco;
-   Vias bloqueadas ou com circulação prejudicada;
-   Falhas na iluminação pública;
-   Descarte irregular de lixo;
-   Problemas em praças, calçadas e espaços públicos;
-   Semáforos ou placas danificadas.

O projeto será desenvolvido como uma solução acadêmica independente. Não
dependerá de integração com prefeituras, órgãos públicos ou sistemas
oficiais de emergência.

## 2. Problema que o sistema pretende resolver

Informações sobre problemas urbanos costumam circular de maneira
dispersa, por exemplo, em conversas, grupos de mensagens e publicações
em redes sociais. Isso pode dificultar a localização dos registros, a
consulta ao histórico e o acompanhamento da situação.

Além disso, descrever um problema somente por texto pode não ser
suficiente para compreender sua dimensão. Uma fotografia, um vídeo ou um
relato em áudio pode oferecer contexto importante.

O AlertaLocal propõe reunir esses registros em um único ambiente,
organizando-os por categoria, localização, data e situação.

## 3. Objetivos

### 3.1 Objetivo geral

Desenvolver um sistema web que permita registrar, visualizar e
acompanhar ocorrências urbanas por meio de conteúdos multimídia e
informações geográficas.

### 3.2 Objetivos específicos

-   Permitir que usuários cadastrem ocorrências urbanas;
-   Possibilitar o envio de fotografias, vídeos e áudios;
-   Registrar a localização das ocorrências em um mapa;
-   Disponibilizar uma consulta pública das ocorrências;
-   Permitir confirmações e atualizações por outros usuários;
-   Manter um histórico de alterações de cada ocorrência;
-   Disponibilizar ferramentas administrativas de moderação;
-   Apresentar indicadores e estatísticas sobre os registros.

## 4. Público-alvo e perfis de acesso

### 4.1 Cidadão

Pessoa que utiliza a plataforma para registrar problemas e consultar
ocorrências.

Principais permissões:

-   Criar conta e autenticar-se;
-   Registrar ocorrências;
-   Anexar arquivos multimídia;
-   Consultar ocorrências no mapa e em listas;
-   Confirmar que uma situação também foi observada;
-   Informar atualizações;
-   Comentar em ocorrências;
-   Acompanhar seus próprios registros.

### 4.2 Administrador

Responsável pela organização e moderação da plataforma.

Principais permissões:

-   Consultar todas as ocorrências;
-   Analisar registros e conteúdos enviados;
-   Aprovar, rejeitar, ocultar ou arquivar registros, conforme as regras
    do sistema;
-   Alterar o status de uma ocorrência;
-   Moderar comentários;
-   Gerenciar categorias;
-   Consultar indicadores e relatórios.

**Observação:** a validação realizada pelo administrador será uma
verificação interna da plataforma. Ela não representará confirmação
oficial de um órgão público.

## 5. Escopo funcional

O sistema será organizado em módulos.

### Módulo 1 --- Autenticação e usuários

-   Cadastro com nome, e-mail e senha;
-   Login e logout;
-   Recuperação de senha;
-   Perfil do usuário;
-   Controle de permissões por tipo de conta.

### Módulo 2 --- Registro de ocorrências

O formulário de registro deverá conter:

-   Título;
-   Descrição;
-   Categoria;
-   Endereço ou referência do local;
-   Posição geográfica no mapa;
-   Data e horário do registro;
-   Arquivos multimídia opcionais.

O usuário poderá anexar fotografias, vídeos e gravações de áudio. O
sistema deverá apresentar pré-visualização dos arquivos compatíveis
antes do envio.

Categorias iniciais sugeridas:

  Categoria          Exemplos
  ------------------ ----------------------------------------
  Alagamento         Rua alagada, ponto de acúmulo de água
  Infraestrutura     Buracos, calçadas danificadas
  Iluminação         Poste apagado, iluminação defeituosa
  Meio ambiente      Lixo irregular, árvore caída
  Trânsito           Via bloqueada, sinalização danificada
  Espaços públicos   Praça danificada, equipamento quebrado
  Outros             Ocorrências não contempladas

### Módulo 3 --- Mapa e consulta de ocorrências

O mapa será uma das principais interfaces do sistema.

Funcionalidades:

-   Exibir marcadores para as ocorrências;
-   Diferenciar categorias visualmente;
-   Abrir um resumo ao selecionar um marcador;
-   Permitir navegação e aproximação do mapa;
-   Filtrar por categoria, status e período;
-   Permitir alternar entre visualização em mapa e lista;
-   Exibir a data da última atualização.

A consulta também deverá funcionar em formato de lista, para usuários
que prefiram não utilizar o mapa.

### Módulo 4 --- Detalhes da ocorrência

Cada ocorrência terá uma página própria com:

-   Título e descrição;
-   Categoria;
-   Localização;
-   Data de criação;
-   Autor do registro, conforme as regras de privacidade;
-   Galeria de fotografias;
-   Reprodução de vídeos e áudios;
-   Status atual;
-   Confirmações de outros usuários;
-   Comentários e atualizações;
-   Histórico cronológico de alterações.

### Módulo 5 --- Confirmações e atualizações colaborativas

Usuários autenticados poderão interagir com ocorrências de outras
pessoas.

Funcionalidades:

-   Confirmar que também observaram o problema;
-   Informar que a situação mudou;
-   Enviar novas evidências;
-   Comentar com informações relevantes;
-   Sinalizar conteúdo inadequado.

Uma confirmação não deverá ser interpretada automaticamente como prova
de que a ocorrência é verdadeira. O sistema deverá apresentar a
quantidade de confirmações e a data das interações, sem prometer
precisão absoluta.

### Módulo 6 --- Histórico visual

O histórico visual será um dos recursos de destaque do projeto.

Ele permitirá reunir registros multimídia relacionados à mesma
ocorrência ao longo do tempo.

Exemplo:

1.  Registro inicial de um buraco na via;
2.  Nova fotografia mostrando a evolução do problema;
3.  Atualização informando o início de um reparo;
4.  Fotografia posterior mostrando a situação após o reparo;
5.  Encerramento da ocorrência.

Os registros serão apresentados em ordem cronológica, com data, autor e
descrição da atualização.

### Módulo 7 --- Painel administrativo

O painel deverá oferecer:

-   Resumo da quantidade de ocorrências;
-   Registros aguardando análise;
-   Ocorrências por categoria;
-   Ocorrências por status;
-   Lista de registros recentes;
-   Ferramentas de moderação;
-   Alteração de status;
-   Consulta ao histórico;
-   Gráficos e indicadores.

### Módulo 8 --- Notificações

Na primeira versão, as notificações poderão ser internas ao sistema.

Exemplos:

-   Uma ocorrência acompanhada recebeu atualização;
-   Um usuário comentou em uma ocorrência;
-   O status de um registro foi alterado;
-   Uma ocorrência enviada pelo usuário foi analisada.

Notificações push poderão ser consideradas como evolução futura.

## 6. Fluxos principais de uso

### 6.1 Fluxo de criação de ocorrência

1.  O cidadão acessa sua conta;
2.  Seleciona a opção de registrar ocorrência;
3.  Preenche título, descrição e categoria;
4.  Informa a localização pelo mapa ou pelo dispositivo;
5.  Anexa fotografias, vídeos ou áudios, se desejar;
6.  Confere os dados;
7.  Envia o registro;
8.  O sistema salva a ocorrência com status inicial de análise.

### 6.2 Fluxo de consulta

1.  O usuário abre o mapa ou a lista de ocorrências;
2.  Aplica filtros, se necessário;
3.  Seleciona uma ocorrência;
4.  Consulta descrição, localização e mídias;
5.  Visualiza o status e o histórico;
6.  Pode confirmar a observação ou enviar uma atualização, se estiver
    autenticado.

### 6.3 Fluxo de moderação

1.  O administrador acessa o painel;
2.  Consulta registros pendentes;
3.  Analisa as informações e os arquivos;
4.  Aprova a publicação, rejeita ou solicita correção, conforme a regra
    adotada;
5.  Registra a decisão;
6.  O sistema atualiza o status e o histórico.

## 7. Regras de negócio

As regras abaixo orientam o comportamento esperado do sistema.

1.  Apenas usuários autenticados poderão criar ocorrências.
2.  Cada ocorrência deverá possuir título, descrição, categoria e
    localização.
3.  O envio de mídia será opcional, mas incentivado.
4.  O sistema deverá validar formatos e tamanho dos arquivos.
5.  Uma ocorrência deverá possuir um status válido.
6.  Um usuário não poderá confirmar repetidamente a mesma ocorrência.
7.  O autor poderá editar informações dentro das condições definidas
    pelo projeto.
8.  Alterações importantes de status deverão ser registradas no
    histórico.
9.  Conteúdos inadequados poderão ser sinalizados e analisados pela
    administração.
10. Uma ocorrência encerrada deverá continuar disponível para consulta
    histórica, salvo decisão de moderação ou solicitação legítima de
    remoção.
11. A localização poderá ser informada manualmente caso o usuário não
    autorize o acesso à localização do dispositivo.
12. O sistema não deverá apresentar registros comunitários como alertas
    oficiais ou garantias de segurança.

### 7.1 Sugestão de status

  Status                Significado
  --------------------- -----------------------------------------------
  Pendente de análise   Registro recebido e aguardando moderação
  Publicada             Ocorrência disponível para consulta
  Em acompanhamento     Há atualizações ou acompanhamento do caso
  Resolvida             Há informação de que o problema foi resolvido
  Não confirmada        Não foi possível validar as informações
  Arquivada             Registro encerrado para novas interações

Os status devem ser simples e compreensíveis. A equipe poderá ajustar os
nomes durante a implementação.

## 8. Requisitos não funcionais

-   Interface responsiva para computadores e celulares;
-   Navegação simples e acessível;
-   Carregamento otimizado de imagens e vídeos;
-   Validação de arquivos enviados;
-   Controle de acesso às funcionalidades administrativas;
-   Proteção dos dados dos usuários;
-   Tratamento de erros de conexão e envio;
-   Paginação ou carregamento progressivo de listas;
-   Armazenamento seguro das mídias;
-   Registro de data e horário das ações relevantes.

## 9. Recursos multimídia

A multimídia deve participar diretamente da finalidade do sistema.

  Recurso        Utilização
  -------------- ----------------------------------------------------------
  Fotografias    Documentar visualmente problemas urbanos
  Vídeos         Mostrar contexto, extensão ou evolução de uma ocorrência
  Áudios         Permitir relatos e explicações faladas
  Mapas          Mostrar onde os problemas estão acontecendo
  Gráficos       Apresentar estatísticas e distribuição das ocorrências
  Notificações   Comunicar atualizações relevantes

### Cuidados técnicos

-   Definir limites de tamanho e duração para arquivos;
-   Aceitar apenas formatos permitidos;
-   Exibir pré-visualização quando possível;
-   Evitar reprodução automática de áudio e vídeo;
-   Utilizar carregamento otimizado;
-   Permitir textos alternativos e descrições;
-   Informar o progresso de uploads;
-   Tratar falhas de envio sem perder os dados já preenchidos.

## 10. Tecnologias sugeridas

A proposta considera tecnologias adequadas para um sistema web
intermediário.

  -----------------------------------------------------------------------
  Camada                  Tecnologia              Finalidade
  ----------------------- ----------------------- -----------------------
  Front-end               React                   Construção das
                                                  interfaces

  Linguagem               TypeScript              Tipagem e organização
                                                  do código

  Estilização             Tailwind CSS            Desenvolvimento visual
                                                  responsivo

  Banco de dados          PostgreSQL              Armazenamento dos dados

  Backend e autenticação  Supabase                Serviços de backend e
                                                  controle de acesso

  Arquivos                Supabase Storage        Armazenamento de fotos,
                                                  vídeos e áudios

  Mapas                   Leaflet                 Mapa interativo

  Dados geográficos       OpenStreetMap           Base cartográfica

  Gráficos                Recharts                Indicadores
                                                  administrativos
  -----------------------------------------------------------------------

As tecnologias são sugestões. A escolha final poderá considerar as
exigências da disciplina e a familiaridade da equipe.

## 11. Modelo inicial de dados

Entidades sugeridas:

### users

-   id
-   name
-   email
-   role
-   created_at

### occurrences

-   id
-   user_id
-   title
-   description
-   category_id
-   latitude
-   longitude
-   address
-   status
-   created_at
-   updated_at

### occurrence_media

-   id
-   occurrence_id
-   user_id
-   file_url
-   media_type
-   description
-   created_at

### categories

-   id
-   name
-   description

### confirmations

-   id
-   occurrence_id
-   user_id
-   created_at

### comments

-   id
-   occurrence_id
-   user_id
-   content
-   created_at

### status_history

-   id
-   occurrence_id
-   changed_by
-   previous_status
-   new_status
-   description
-   created_at

### notifications

-   id
-   user_id
-   occurrence_id
-   message
-   read_at
-   created_at

**Nota:** o modelo é inicial. Campos, relacionamentos, índices e
políticas de segurança deverão ser detalhados durante a modelagem do
banco.

## 12. Escopo recomendado para a primeira versão (MVP)

Para manter o projeto viável, a primeira versão deverá priorizar o fluxo
principal.

### Funcionalidades essenciais

-   [ ] Cadastro, login e logout;
-   [ ] Perfis de cidadão e administrador;
-   [ ] Cadastro de ocorrências;
-   [ ] Upload de fotografias;
-   [ ] Upload de vídeos e áudios;
-   [ ] Seleção de localização no mapa;
-   [ ] Listagem e filtros;
-   [ ] Visualização dos detalhes;
-   [ ] Confirmação de ocorrências;
-   [ ] Comentários ou atualizações;
-   [ ] Histórico de status;
-   [ ] Painel administrativo básico;
-   [ ] Gráficos simples.

### Funcionalidades que podem ficar para depois

-   [ ] Notificações push;
-   [ ] Transcrição automática de áudio;
-   [ ] Identificação automática de imagens;
-   [ ] Detecção inteligente de ocorrências duplicadas;
-   [ ] Análise de sentimento dos relatos;
-   [ ] Integração com órgãos públicos;
-   [ ] Aplicativo mobile nativo;
-   [ ] Integração com serviços externos de emergência.

A primeira versão não precisa de inteligência artificial. O fluxo de
registro, consulta, interação e moderação já oferece conteúdo suficiente
para um projeto acadêmico intermediário.

## 13. Etapas de desenvolvimento

### Etapa 1 --- Planejamento e prototipação

-   Definir identidade visual;
-   Desenhar as telas principais;
-   Definir fluxos de usuário;
-   Revisar regras de negócio;
-   Modelar o banco de dados.

### Etapa 2 --- Estrutura e autenticação

-   Criar o projeto;
-   Configurar banco de dados;
-   Implementar cadastro e login;
-   Criar controle de permissões;
-   Construir estrutura de navegação.

### Etapa 3 --- Registro e armazenamento multimídia

-   Criar formulário de ocorrência;
-   Implementar upload de arquivos;
-   Configurar armazenamento;
-   Implementar seleção de localização;
-   Validar dados e arquivos.

### Etapa 4 --- Mapa e consulta

-   Integrar o mapa;
-   Exibir marcadores;
-   Criar listagem;
-   Implementar filtros;
-   Criar página de detalhes.

### Etapa 5 --- Interação e histórico

-   Implementar confirmações;
-   Implementar comentários e atualizações;
-   Criar histórico de status;
-   Organizar histórico visual.

### Etapa 6 --- Administração

-   Criar painel administrativo;
-   Implementar moderação;
-   Implementar alteração de status;
-   Criar gráficos e indicadores.

### Etapa 7 --- Testes e apresentação

-   Testar cadastro e autenticação;
-   Testar uploads;
-   Testar permissões;
-   Testar mapa e filtros;
-   Testar diferentes tamanhos de tela;
-   Preparar dados demonstrativos;
-   Documentar o funcionamento.

## 14. Telas previstas

1.  Página inicial / apresentação;
2.  Login;
3.  Cadastro;
4.  Mapa de ocorrências;
5.  Listagem de ocorrências;
6.  Formulário de nova ocorrência;
7.  Detalhes da ocorrência;
8.  Perfil do usuário;
9.  Minhas ocorrências;
10. Notificações;
11. Painel administrativo;
12. Gerenciamento de ocorrências;
13. Relatórios e estatísticas.

As telas poderão ser agrupadas para evitar excesso de páginas e manter
uma navegação simples.

## 15. Segurança, privacidade e confiabilidade

Como o sistema permite publicar informações sobre locais e situações
reais, alguns cuidados são necessários.

-   Solicitar localização somente quando necessária;
-   Permitir seleção manual do local;
-   Não exibir dados pessoais desnecessários;
-   Proteger rotas e operações administrativas;
-   Configurar políticas de acesso no banco e no armazenamento;
-   Validar arquivos no cliente e no servidor;
-   Oferecer mecanismo de denúncia de conteúdo;
-   Evitar expor rostos, placas ou informações pessoais sem necessidade;
-   Informar que os registros são colaborativos e podem conter erros;
-   Exibir data da última atualização para evitar que informações
    antigas pareçam atuais.

O projeto deverá considerar a LGPD e boas práticas de segurança desde o
início.

## 16. Como demonstrar o sistema na apresentação

Uma demonstração prática poderá seguir este roteiro:

1.  Entrar como cidadão;
2.  Criar uma ocorrência fictícia de alagamento;
3.  Adicionar uma fotografia e um vídeo;
4.  Marcar a localização no mapa;
5.  Publicar o registro;
6.  Entrar com outro usuário;
7.  Consultar a ocorrência e confirmá-la;
8.  Adicionar uma atualização;
9.  Entrar como administrador;
10. Analisar o registro e alterar seu status;
11. Exibir o histórico visual e os gráficos.

É recomendável utilizar dados fictícios ou situações autorizadas para a
demonstração, sem divulgar informações pessoais ou criar alertas reais
indevidos.

## 17. Resultado esperado

Ao final, espera-se entregar uma aplicação web responsiva na qual
cidadãos possam documentar ocorrências urbanas com recursos multimídia,
consultar problemas em um mapa, colaborar com atualizações e acompanhar
o histórico dos registros.

A administração deverá contar com ferramentas para moderar conteúdos,
organizar ocorrências e visualizar dados consolidados.

O principal valor do AlertaLocal será reunir informações textuais,
visuais, sonoras e geográficas em um ambiente organizado, facilitando a
compreensão e o acompanhamento de problemas urbanos.

------------------------------------------------------------------------

## 18. Resumo da proposta

  -----------------------------------------------------------------------
  Item                                Definição
  ----------------------------------- -----------------------------------
  Nome                                AlertaLocal

  Tipo                                Sistema web colaborativo

  Tema                                Registro e monitoramento de
                                      ocorrências urbanas

  Problema                            Informações sobre problemas urbanos
                                      dispersas e difíceis de acompanhar

  Solução                             Plataforma de registros multimídia
                                      com mapa e histórico

  Usuários                            Cidadãos e administradores

  Mídias                              Fotografias, vídeos, áudios, mapas
                                      e gráficos

  Complexidade                        Intermediária

  Público-alvo                        Comunidades e instituições

  Diferencial funcional               Histórico visual e acompanhamento
                                      colaborativo

  Dependência externa                 Nenhuma integração com órgãos
                                      públicos obrigatória
  -----------------------------------------------------------------------

**Definição curta:** AlertaLocal é um sistema web colaborativo que
permite registrar, visualizar e acompanhar ocorrências urbanas por meio
de fotografias, vídeos, áudios e localização geográfica.
