# Lifebound (nome provisório): design do jogo

Resumo da conversa por voz de 23/12/2026. As ideias são iniciais: nas palavras do autor, nada está 100% decidido.
O que veio do autor e o que foi sugestão do Claude está separado, para ficar fácil mudar.

## A ideia

Um jogo de celular que mostra o progresso da sua vida acontecendo em tempo real.

É difícil perceber que você está evoluindo quando nada "clica". O jogo é essa ajuda visual: você vê a caminhada que fez e tudo por que passou. O que você faz na vida real fortalece um personagem de RPG medieval, que luta sozinho na tela.

- **Gênero:** tracker de progresso + RPG idle. Ninguém joga ativamente, só registra e assiste.
- **Plataforma:** celular, com publicação na App Store e no Google Play como objetivo final.
- **Visual:** pixel art medieval, na linha de Dark Souls, mas talvez não tão sombrio.

## Como funciona

1. **Criar o avatar.** O personagem é customizável.
2. **Responder um questionário.** Com o que trabalha, se vai à academia, o que come etc. As respostas montam o perfil.
3. **Registrar o dia.** Parte manual, parte automática, para a pessoa não ter que anotar tudo.
4. **Ganhar recompensas.** Experiência, níveis, moedas e pontos de atributo.
5. **Assistir às lutas.** O personagem enfrenta monstros ligados ao que foi registrado.
6. **Enfrentar o boss da semana.** O resultado depende de como foi a semana.

### Santuário (hub)

Pedido do autor em 24/12/2026: um hub principal, a área segura do jogo, com o clima do Firelink Shrine de Dark Souls 1. A arte é própria.

- O personagem fica no centro, com um cenário de fundo. A câmera é afastada e ele aparece sem o elmo, sentado, alternando pequenas atividades: descasca batata, come, atiça a fogueira e afia a espada.
- O cenário muda conforme o nível: Santuário em Ruínas (1), Clareira (4), Taverna (8) e Salão do Castelo (13). Os lugares e níveis são sugestão do Claude. Mais para frente, a pessoa escolhe o cenário nas configurações.
- O fundo segue a hora do celular, no santuário e na luta (pedido do autor em 24/12/2026): sol nascendo de manhã, sol forte ao meio-dia, sol se pondo no fim da tarde e lua à noite. Na taverna e no castelo, isso aparece pelas janelas. Horários iguais o ano todo: amanhecer às 5h, dia às 8h, entardecer às 16h e noite às 18h. O autor pediu o sol se pondo por volta das 18h; os outros são sugestão do Claude.
- Uma barra no alto mostra o nome que a pessoa deu ao personagem e o nível.
- Uma aba de atributos permite pôr os pontos livres no atributo que a pessoa quiser.
- O botão "Lutar" abre a lista de atividades na metade de baixo da tela, com rolagem. Ao tocar em uma, o monstro dela aparece na metade de cima e a luta acontece ali.
- Música e efeitos sonoros fazem parte do jogo. Há um botão para desligar o som.
- Os outros botões entram aos poucos.

### Atividades, atributos e monstros

| Na vida real | Atributo | XP | Por dia | Monstro |
|---|---|---:|---:|---|
| Academia | Força | 40 | 1 | Brutamontes, um monstro musculoso |
| Trabalhar | Estamina | 30 | 2 | Golem de Papelada |
| Ler um livro | Inteligência | 30 | 1 | Lesma Maga, de óculos |
| Correr ou caminhar | Estamina | 40 | 1 | Sofá Faminto |
| Comer bem | Força | 20 | 1 | Hambúrguer Maldito |
| Dormir bem | Inteligência | 20 | 1 | Insônia |

O autor pediu academia, trabalho e leitura, o monstro musculoso e a "lesma wizard" de óculos. O resto da tabela é sugestão do Claude.

### Boss semanal

- Aparece no fim da semana, e vencer depende do nível e do equipamento acumulados.
- Faltar ao trabalho, faltar à academia ou comer mal faz ganhar menos experiência, ou talvez perder.
- Quem perde tenta de novo na semana seguinte.
- Também haveria milestones e eventos.

### Moedas e builds

- Moedas são trocadas pelos equipamentos que a pessoa quiser.
- A profissão não pode prender a build. Exemplo: um pedreiro ganha muita força pelo trabalho, mas quer jogar de mago e precisa de inteligência.
- *Sugestão do Claude:* a vida real dá pontos genéricos, a pessoa escolhe onde aplicar, e o atributo natural da atividade recebe um bônus pequeno.

### Anti-trapaça

- Soft lock: limite de registros por período. Três academias no mesmo dia não contam.
- O limite varia por categoria, porque ter dois empregos no mesmo dia é perfeitamente possível.

### Registro sem chatice

Ficar registrando tudo é o maior risco de abandono.

- *Sugestão do Claude:* registro em um toque.
- Mais para frente, integrações: agenda e Outlook (uma reunião muito longa poderia dar bônus), Spotify e apps de academia.

## Primeira versão

Escopo sugerido pelo Claude:

- [ ] Criação de personagem com poucas opções de visual e uma classe inicial
- [ ] Questionário curto que já sugere as atividades da pessoa
- [ ] Registro manual em um toque, com 5 ou 6 tipos de atividade, cada um ligado a um atributo
- [ ] Experiência, níveis e limite anti-trapaça
- [ ] Idle simples: um cenário, o personagem e 3 ou 4 monstros temáticos
- [ ] Boss semanal simples, comparando os atributos e mostrando a luta
- [ ] Tudo salvo no próprio celular, sem servidor e sem login

### Protótipo (24/12/2026)

Hub, atributos e luta, com as seis atividades da tabela. Valores provisórios, escolhidos pelo Claude:

- Os limites por dia valem pelo dia do calendário.
- Cada registro dá 1 ponto no atributo da atividade, o bônus natural dela. Subir de nível custa 50 XP vezes o nível atual e dá 3 pontos livres.
- Os três atributos começam em 5. Força é o dano, inteligência é a chance de golpe crítico (10% mais 2% por ponto, até 60%) e estamina é a vida.
- Pontos confirmados não voltam.
- O herói sempre vence a luta de um registro. Perder fica reservado ao boss da semana.
- Um botão de teste pula para o dia seguinte. Deve sair antes de o jogo ir para outras pessoas.

**Fica para depois:** integrações, loja de equipamentos, builds flexíveis, milestones e eventos.

## Decisões

| Tema | Situação |
|---|---|
| Nome | Lifebound, provisório |
| Tecnologia | Flutter + Flame, escolhida por voz em 23/12/2026 |
| Custo | Ferramentas e assets gratuitos ou open source; uso do Claude dentro do limite mensal |
| Dados | Locais na primeira versão (sugestão do Claude) |
| Publicação | Repositório público e página no GitHub Pages, instalada pela tela de início do iPhone. Decidido em 24/12/2026 |
| App Store | Fica para depois. Primeiro, fazer a ideia funcionar |

## Em aberto

- Nome definitivo. Lifebound é provisório; falta checar se já existe app ou marca com esse nome.
- Orientação da tela. O autor disse "landscape vertical"; entendemos como celular em pé (retrato), mas falta confirmar.
- Os atributos das atividades são sugestão; falta o autor confirmar.
- Semana ruim tira experiência ou só dá menos?
- Spotify: a política deles proíbe jogos (ver `pesquisa.md`). Sugestão do Claude: tirar do plano.
- Backup: com tudo só no celular, perder o aparelho apaga o progresso. Sugestão do Claude: exportar e importar um arquivo já na primeira versão.
- Mais para frente, como gerar a versão de iPhone: compilar para iOS exige macOS, e o computador do projeto é Windows. Um serviço de build na nuvem pode resolver.
