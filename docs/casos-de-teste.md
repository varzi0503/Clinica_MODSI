# Matriz de casos de teste — Clínica MODSI

Testes funcionais manuais, feitos no browser a partir do roteiro do README (secção 9). Cada linha liga o passo ao caso de uso (UC) e ao requisito (RF/RNF) que verifica, com a numeração do relatório.

**Como executar**

1. Base de dados sem dados de demonstração: `php artisan migrate:fresh --seed --seeder=ContasBaseSeeder`.
2. Seguir as partes por ordem: cada parte cria os dados de que a seguinte precisa. Os pormenores de cada passo (contas, vagas, atalhos pela base de dados) estão no README, secção 9.
3. Preencher **Resultado obtido** só quando for diferente do esperado; nos outros casos basta `OK`.
4. Cada `NOK` passa a uma issue com a etiqueta `bug`, com o ID do caso no título (ex.: `bug: E7 — …`).

**Registo da execução**

| Campo | Valor |
|---|---|
| Data | |
| Quem testou | |
| Ambiente | Windows, Laravel Herd, PHP 8.4, MySQL 8.0, Chrome |
| Versão (commit do `main`) | |

**Resumo**

| Total de casos | OK | NOK | Não executados |
|---|---|---|---|
| 87 | | | |

## Parte A — Administrador: contas e perfis

Pré-condição: Entrar com `admin@example.com`.

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| A1 | UC22 · RF02 | Menu **Utilizadores** | Lista com as duas contas do seeder | | |
| A2 | UC22, UC25 · RF02 | Criar uma conta nova: nome, `rececao2@example.com`, perfil rececionista, `password` duas vezes | A conta aparece na lista. Os únicos perfis que se podem escolher são administrador e rececionista | | |
| A3 | UC25 · RF02 | Mudar o perfil de `rececao2@example.com` para administrador e voltar a rececionista | O perfil muda na lista | | |
| A4 | UC22 · RF01, RF02 | Desativar `rececao2@example.com`. Na outra janela, tentar entrar com essa conta | "A conta está desativada. Contacte a receção." | | |
| A5 | UC22 · RF02 | Reativar a conta e voltar a tentar entrar | Entra | | |
| A6 | UC22, UC25 · RF02 | Tentar desativar a própria conta (`admin@example.com`) ou mudar-lhe o perfil | Recusado: o admin não se desativa nem muda o seu próprio perfil | | |
| A7 | RNF02 | Escrever no endereço `http://clinica.test/rececao/pedidos` | Erro 403: o admin não tem acesso à área da receção (D26) | | |

## Parte B — Receção: especialidades e profissionais

Pré-condição: Entrar com `test@example.com`.

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| B1 | UC24 · RF02 | **Gestão → Especialidades** → criar "Cardiologia" e "Enfermagem geral" | Aparecem na lista | | |
| B2 | UC24 · RF02 | Tentar criar "Cardiologia" outra vez | Erro de validação: nome repetido | | |
| B3 | UC24 · RF02 | Editar "Enfermagem geral" (mudar o nome ou a descrição) | Alteração gravada | | |
| B4 | UC23 · RF02 | **Gestão → Profissionais** → criar: nome "Dra. Marta Silva", `medica@example.com`, `password`, tipo médico, cédula `12345`, especialidade Cardiologia | Aparece na lista. Foi criada a conta e a ficha ao mesmo tempo | | |
| B5 | UC23 · RF02 | Tentar criar outro **médico** com a cédula `12345` | "Já existe um profissional deste tipo com este nº de cédula." | | |
| B6 | UC23 · RF02 | Criar um **enfermeiro** com a mesma cédula `12345` e a especialidade Enfermagem geral | Aceite: médicos e enfermeiros numeram à parte (D22) | | |
| B7 | UC23 · RF02 | Tentar criar um profissional sem escolher especialidade | "Escolha pelo menos uma especialidade." | | |
| B8 | UC24 · RF02 | Tentar apagar a especialidade "Cardiologia" | Recusado: está atribuída a um profissional | | |

## Parte C — Profissional: horário semanal

Pré-condição: Entrar com `medica@example.com`.

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| C1 | UC12 · RF03 | Menu **O meu horário** → adicionar um período para **cada dia útil**, das 09:00 às 18:00 | "Período adicionado." para cada um. Incluir o dia de hoje e o de amanhã, que são precisos nas partes seguintes | | |
| C2 | UC12 · RF03 | Adicionar um período com uma hora que não seja certa nem meia (ex.: 09:15) | "As horas têm de ser certas ou meias (ex.: 09:00 ou 09:30)." | | |
| C3 | UC12 · RF03 | Adicionar um período das 10:00 às 12:00 num dia que já tem 09:00–18:00 | "Este período sobrepõe-se a outro já definido nesse dia." | | |
| C4 | UC12 · RF03 | Adicionar um período ao sábado e removê-lo | "Período removido." | | |

## Parte D — Visitante: páginas públicas e registo

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| D1 | UC02, UC03 | Menus **Especialidades** e **Profissionais** | Mostram o que foi criado na parte B | | |
| D2 | UC05 · RF03 | Menu **Disponibilidade** → escolher Cardiologia | Vagas de 30 minutos da Dra. Marta nos próximos 14 dias, só em horas futuras. Não aparece nenhum dado de pacientes | | |
| D3 | UC04 · RF01 | **Criar conta**: nome "Ana Costa", `ana@example.com`, nº de utente `111111111`, `password` | "Conta criada. Bem-vindo(a)!" e sessão iniciada como paciente | | |
| D4 | UC04 · RF01 | Terminar a sessão e criar outra conta: "Bruno Dias", `bruno@example.com`, nº de utente `222222222` | Conta criada | | |
| D5 | UC04 · RF01 | Tentar criar uma conta com o nº de utente `111111111` | "Já existe uma conta com este nº de utente." | | |
| D6 | UC04 · RF01 | Tentar criar uma conta com um nº de utente com menos de 9 dígitos, ou com palavras-passe diferentes | Erros de validação junto aos campos | | |
| D7 | RNF07 | Seletor de idioma no menu → English | A interface passa a inglês. Voltar a Português | | |

## Parte E — Paciente pede, receção confirma ou rejeita

Pré-condição: Janela 1: `ana@example.com`. Janela 2: `test@example.com` (receção).

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| E1 | UC06/UC07 · RF04 | Ana: **Pedir consulta** → Cardiologia → escolher uma vaga **daqui a pelo menos dois dias** (chamemos-lhe vaga X) → motivo → **Enviar pedido** | Pedido criado. Em **As minhas consultas** aparece com o estado *pedida* | | |
| E2 | UC06/UC07 · RF04 | Ana: pedir outra consulta, noutra vaga (vaga Y), também a mais de dois dias | Segundo pedido *pedida* | | |
| E3 | UC05 · RF03, RNF04 | Página pública **Disponibilidade** | As vagas X e Y já não aparecem como livres | | |
| E4 | UC16 · RF05 | Receção: menu **Pedidos** | Os dois pedidos da Ana | | |
| E5 | UC16 · RF05 | Receção: **confirmar** o pedido da vaga X | Sai da lista de pedidos, sem recarregar a página (AJAX) | | |
| E6 | UC16 · RF05 | Receção: **rejeitar** o pedido da vaga Y sem escrever motivo | Erro: o motivo é obrigatório | | |
| E7 | UC16 · RF05 | Receção: rejeitar o pedido da vaga Y com motivo | Sai da lista. A vaga Y volta a aparecer livre na Disponibilidade | | |
| E8 | RF07 | Ana: menu **Notificações** | Dois avisos por ler (confirmação e rejeição); o número no menu desaparece depois de os ver | | |
| E9 | RF07 | Abrir `storage/logs/laravel.log` e procurar `ana@example.com` | Os dois emails estão escritos no log | | |

## Parte F — Lista de espera e cancelamento

Pré-condição: Janela 1: alterna entre `ana@example.com` e `bruno@example.com`. Janela 2: receção.

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| F1 | UC06/UC07 · RF04 | Bruno: **Pedir consulta** → Cardiologia → a vaga X (ocupada pela Ana) aparece **a tracejado** → escolhê-la | Aviso de que a vaga está ocupada e de que o pedido fica em lista de espera | | |
| F2 | UC06/UC07 · RF04 | Bruno: enviar o pedido | Em **As minhas consultas** aparece com o estado *em espera* | | |
| F3 | UC08 · RF05 | Ana: **As minhas consultas** → cancelar a consulta da vaga X (está a mais de 24 horas) | Consulta *cancelada* | | |
| F4 | RF04, RF07 | Bruno: **As minhas consultas** e **Notificações** | O pedido passou sozinho de *em espera* a *pedida* (D32) e há um aviso disso | | |
| F5 | UC16 · RF05 | Receção: **Pedidos** → confirmar o pedido do Bruno | Confirmado | | |
| F6 | UC17 · RF04, RF07 | Receção: **Marcar consulta** → pesquisar "Ana" (a lista filtra enquanto se escreve) → Cardiologia → uma vaga **nas próximas 24 horas** (hoje mais tarde ou amanhã cedo) → marcar | A consulta nasce logo *confirmada* (D24). A Ana recebe uma notificação | | |
| F7 | UC08 · RF05 | Ana: tentar cancelar essa consulta | Recusado: faltam menos de 24 horas; a mensagem manda contactar a receção (D34) | | |

## Parte G — Receção: marcar, reagendar, cancelar, agenda

Pré-condição: Entrar com `test@example.com`.

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| G1 | UC18/UC19 | Menu **Consultas** | As consultas futuras, com filtro por profissional e por data | | |
| G2 | UC18/UC19 · RF05, RF07 | **Reagendar** a consulta do Bruno (vaga X) para outra vaga livre | A consulta antiga fica *cancelada* e nasce uma nova *confirmada* na vaga nova (D31). O Bruno e a médica recebem um aviso | | |
| G3 | UC17 · RF04 | **Marcar consulta** para a Ana → escolher uma vaga **a tracejado** (já ocupada) | "Paciente colocado na lista de espera para …": a receção também pode pôr um paciente em lista de espera | | |
| G4 | UC18/UC19 · RF05 | **Cancelar** uma consulta sem motivo | Erro: motivo obrigatório | | |
| G5 | UC18/UC19 · RF05, RF07 | Cancelar a mesma consulta com motivo | *Cancelada*. O paciente recebe um aviso | | |
| G6 | UC21 · RF06 | Menu **Agenda geral** | As consultas de todos os profissionais, por dia | | |

## Parte H — Receção: fichas de pacientes e associação de conta

Pré-condição: Entrar com `test@example.com`.

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| H1 | UC20 | **Gestão → Pacientes** → criar ficha: "Carla Reis", nº de utente `333333333` | Ficha de balcão criada, sem conta | | |
| H2 | UC20 | Tentar criar outra ficha com o nº `333333333` | "Já existe uma ficha com este nº de utente." | | |
| H3 | UC20 | Pesquisar "Carla" na lista de pacientes | A lista mostra só a ficha da Carla | | |
| H4 | UC04 · RNF03 | Na outra janela, sem sessão: **Criar conta** com `carla@example.com` e o nº de utente `333333333` | A conta é criada **sem ficha**, com o aviso para se dirigir à receção (D35) | | |
| H5 | UC06/UC07 · RNF03 | Carla: tentar **Pedir consulta** | É encaminhada para a receção: a conta ainda não tem ficha | | |
| H6 | UC20 | Receção: editar a ficha da Carla → associar a conta com o email `carla@example.com` | Conta associada | | |
| H7 | UC06/UC07 · RF04 | Carla: **Pedir consulta** | Já consegue pedir | | |
| H8 | UC17 · RF07 | Receção: **Marcar consulta** para um paciente só com ficha de balcão (criar outra ficha, com email de contacto) | Consulta marcada. O aviso segue só por email, para o email de contacto (ver o log) | | |

## Parte I — Profissional: agenda, registo, observações, documentos

Pré-condição: Entrar com `medica@example.com`.

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| I1 | UC11 · RF06 | Menu **Agenda** | As consultas confirmadas da própria médica | | |
| I2 | UC13 · RF06 | Procurar os botões de registo numa consulta que **ainda não começou** | Não aparecem: só há registo depois da hora de início | | |
| I3 | UC13 · RF06 | Numa consulta que já começou: registar como **realizada** | Estado *realizada* | | |
| I4 | UC13 · RF06 | Noutra consulta que já começou: registar como **falta** | Estado *faltou* | | |
| I5 | UC14 · RF05, RF07 | Numa consulta confirmada futura: **cancelar** sem motivo, depois com motivo | Sem motivo é recusado; com motivo fica *cancelada* e o paciente recebe um aviso | | |
| I6 | RF08 | Abrir o detalhe de uma consulta confirmada ou realizada → escrever uma **observação** | Fica registada, com data. Não se edita nem apaga | | |
| I7 | RF08 | No mesmo detalhe: **carregar um documento** PDF | "Documento carregado." | | |
| I8 | RF08 | Carregar um ficheiro `.txt` ou `.exe` | Recusado: só PDF, JPG e PNG | | |
| I9 | RF08 | Carregar um PDF com mais de 5 MB | Recusado | | |
| I10 | UC15 · RF06 | A partir de uma consulta, abrir o **histórico do paciente** | As consultas desse paciente com esta profissional | | |
| I11 | UC12 · RF03 | Menu **O meu horário** → tentar remover um período que tem consultas futuras | "Não é possível remover: há N consultas futuras neste período." | | |

## Parte J — Paciente: histórico, documentos e dados pessoais

Pré-condição: Entrar com o paciente da consulta usada em I6 e I7.

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| J1 | UC09 · RF06 | **As minhas consultas** | Próximas e passadas, com o estado de cada uma | | |
| J2 | RF08 · RNF03 | Abrir o detalhe da consulta de I7 | Vê o documento da médica, "carregado por Dra. Marta Silva", e consegue descarregá-lo. **Não vê** as observações (D37) | | |
| J3 | RF08 | Carregar um documento (JPG ou PNG) | "Documento carregado." | | |
| J4 | RF08 · RNF03 | Tentar remover o documento da médica | Não é possível: só quem carregou pode remover | | |
| J5 | RF08 | Remover o seu próprio documento | "Documento removido." | | |
| J6 | UC10 | Clicar no próprio nome no menu (**Dados Pessoais**) → mudar o telefone | Gravado | | |
| J7 | UC10 | Mudar a palavra-passe com a palavra-passe atual errada | Recusado | | |
| J8 | UC10 | Mudar a palavra-passe corretamente, sair e entrar com a nova | Entra | | |

## Parte K — Estatísticas

Pré-condição: Entrar com `test@example.com` → **Gestão → Estatísticas**.

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| K1 | UC26 | Ver os totais por estado | Batem certo com o que foi feito: pelo menos uma realizada, uma falta, uma rejeitada e várias canceladas | | |
| K2 | UC26 | Ver os quadros por profissional e por especialidade, e os gráficos | Os números da Dra. Marta e de Cardiologia correspondem às consultas criadas | | |

## Parte L — Segurança e controlo de acesso

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| L1 | RF01 | Sem sessão, abrir `http://clinica.test/paciente/consultas` | Redireciona para **Entrar** | | |
| L2 | RNF02 | Como paciente, abrir `http://clinica.test/rececao/pedidos` e `http://clinica.test/admin/utilizadores` | Erro 403 | | |
| L3 | RNF03 | Como Ana, abrir o detalhe de uma consulta do Bruno (trocar o número no endereço `/paciente/consultas/N`) | Erro 403: a posse dos dados é verificada no servidor | | |
| L4 | RNF03 | Como Ana, abrir o endereço de um documento de uma consulta do Bruno (`/documentos/N`) | Erro 403 | | |
| L5 | RNF03 | Como receção, abrir `/documentos/N` | Erro 403: a receção não vê documentos (D37) | | |
| L6 | RF01 | Errar a palavra-passe de `bruno@example.com` cinco vezes seguidas | "Conta bloqueada por tentativas falhadas. Tente novamente às HH:MM." (15 minutos) | | |
| L7 | UC22 · RF02 | Como admin: desativar e reativar a conta do Bruno | A reativação limpa o bloqueio: o Bruno volta a entrar | | |
| L8 | RNF02 | Com o Bruno com sessão iniciada numa janela, desativar a conta dele como admin na outra. No Bruno, abrir qualquer página protegida | É expulso da sessão | | |

## Parte M — Funcionamento sem JavaScript

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| M1 | UC16 (sem JavaScript) | Com o JavaScript desligado (F12 → Ctrl+Shift+P → «Disable JavaScript»), como receção confirmar um pedido em **Pedidos**; depois voltar a ligar o JavaScript | A página recarrega e mostra a mensagem de sucesso | | |

## Parte N — Lista de espera expirada

| ID | UC / Requisito | Passo | Resultado esperado | Resultado obtido | OK/NOK |
|---|---|---|---|---|---|
| N1 | RF04 (lista de espera, D33) | Criar um pedido em lista de espera (como em F1–F2), recuar a data 30 dias (`UPDATE consultas SET inicio = inicio - INTERVAL 30 DAY WHERE id = N;`) e correr `php artisan consultas:expirar-espera` | O pedido passa a *cancelada* com o motivo "vaga expirada" (D33) | | |

## Problemas encontrados

| ID do caso | Issue | Descrição | Corrigido? |
|---|---|---|---|
| | | | |
