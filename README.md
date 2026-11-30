## A versão atual é a que foi feita no dia 27/11/2026. Ainda com a estrutura que o CLAUDE fez. Não consegui consertar e "desmigrar" tudo que ele fez em código para nós, cenas e sprites a tempo.

# Fanbattle — Defenda o seu personagem favorito

> Documento vivo. Versão **0.14** — 29/11/2026. Prazo: 00h de hoje. Tempo disponível: 4h.
> Engine: Godot 4.7.

---

## 1. Visão

Jogo de luta 2D pixel art estilo *platform battle* (combate de Street Fighter + arenas estilo Smash). O jogador escolhe um personagem da cultura pop e luta para decidir quem é o mais forte. Cada lutador tem falas de "fã" que aparecem durante a luta defendendo o personagem.

**Modos:** Arcade (contra a máquina) e PVP local.

## 2. Escopo

### Personagens da versão mínima (sprites prontos)

| Personagem | Arena |
|---|---|
| Goku | Torneio de Artes Marciais |
| Superman | Fortaleza da Solidão |
| Saitama | Supermercado |
| Kratos | Monte Olimpo |

### Personagens futuros (se sobrar tempo / pós-jam)

- **Jogos:** Dante, Sonic, Doom Slayer, Kirby, Bayonetta
- **Mitologia:** Asura, Sun Wukong
- **Anime:** Rimuru Tempest, Satoru Gojo, Itachi Uchiha, Sailor Moon
- **HQ:** Batman, Thanos, Mulher-Maravilha, Flash, Feiticeira Escarlate, Hulk, Thor, Darkseid, Spawn
- **Cinema:** Darth Vader, Pennywise, Máscara
- **Desenhos:** Ben 10
- **Monstro:** Godzilla

### Telas

Início · Seleção de personagem · Seleção de mapa (só PVP) · Ready-fight · KO · Win · Lose · Pause · Opções (acessível pelo Início e pelo Pause)

### HUD

Apenas: barra de vida, round atual, rounds vencidos por cada um, barra de especial e **tempo do round** (mostra `∞` quando o tempo é infinito; ver seção 11b).

## 3. Regras de combate

- Partida: **1, 3 ou 5 rounds** (configurável em Opções; vitórias para fechar = `n_rounds/2 + 1`: 1, 2 ou 3). Padrão: 3. Round termina em KO ou quando o tempo acaba (seção 11b).
- **Olhar automático:** o lutador sempre olha para o oponente.
- **Defender = segurar a direção oposta ao oponente** (sem botão de defesa). Só no chão: se o lutador está segurando "para trás" e leva um golpe, toca `defend` e o dano cai 90% (não anula).
- **Barra de especial** dividida em 2 (valor 0–100; nível 1 em 50, nível 2 em 100):
  - Enche aos poucos ao bater e **mais** ao apanhar.
  - **Nível 1 (custa 50): Repulsão.** Habilidade de fuga **igual para todos**: onda em área que empurra o inimigo para longe e para cima (knockback + knockup), **sem causar dano**. Serve para abrir espaço quando o jogador está apanhando e preso, sem tempo de reagir (seção 9b).
  - **Nível 2 (custa 100):** especial do personagem (projétil, feixe ou buff; seção 9c).
- **Ataques e combos:** ver seção 9b (5 ataques, 5 tipos, até 3 animações por botão básico, combos com knockback/knockup).
- Animações por personagem: `idle, run, jump, fall, hurt, defend, dash, win, death` + animações de ataque (`attack_1`, `attack_2`, `heavy`, `special_1`, `special_2` e variantes de combo; só o 1º slot de cada botão é obrigatório). Plano B se faltar sprite: `attack_2` reusa `attack` com outro dano/alcance; `special_1` (repulsão) reusa a pose de aura/carga do personagem.

### Valores iniciais (ajustáveis no `.tres`)

| Item | Valor |
|---|---|
| Dano leve | 5 |
| Dano forte | 12 |
| Dano da repulsão | 0 |
| Dano do especial | 25 |
| Ganho de especial ao bater | ~5 |
| Ganho de especial ao apanhar | ~8 |

## 4. Modo Arcade

- Enfrenta todos os personagens disponíveis 1x1, em **ordem aleatória**.
- Cada luta acontece na arena do oponente.
- Ao vencer todos: **"[Personagem] é o personagem mais forte da Cultura POP!!!!"** e volta ao início.
- Derrota: tela de lose (tentar de novo / menu).

## 5. Fluxo de telas

```
inicio → [Arcade | PVP | Opções]
Arcade: selecao_personagem → luta (1x1) → ... → resultado
PVP:    selecao_personagem (P1 e P2) → selecao_mapa → luta → resultado
```

- Ready-fight e KO são texto animado (`Anuncio`), sem tela própria.
- `resultado` serve para win, lose e campeão.
- `Pause`: `CanvasLayer` com `process_mode = When Paused`; tem o botão **Opções** (mesma cena `opcoes.tscn` do Início, com os itens de regra travados).

## 6. Project Settings

- **Display > Window:** viewport 640×360, stretch `canvas_items`, aspect `keep`.
- **Rendering > Textures:** Default Texture Filter = `Nearest`.
- **Layer Names > 2D Physics:** 1 Mundo · 2 Corpo · 3 HurtboxP1 · 4 HurtboxP2 · 5 HitboxP1 · 6 HitboxP2 · 7 Projetil · 8 Plataforma
- **Autoloads:** `Jogo` (jogo.gd), `Audio` (audio.gd) e `Opcoes` (opcoes.gd; ver seção 11b)
- **Input Map (16 ações):** `p1_esquerda, p1_direita, p1_pulo, p1_baixo, p1_dash, p1_ataque1, p1_ataque2, p1_forte` e o mesmo com `p2_`. Os especiais **não** têm ação própria: são acordes (`ataque1 + forte` e `ataque2 + forte`), detectados no `ControleJogador` (seção 9b). As teclas de cada ação vêm do **mapeamento ativo** (Padrão, TKL ou Personalizado; seção 11b): ao abrir o jogo e ao trocar de mapeamento, o `Opcoes` limpa os eventos (`InputMap.action_erase_events`) e adiciona as teclas (`InputEventKey` com `physical_keycode`).
  - **Teclas padrão da jam (teclado com numpad):** ver "Mapeamento de teclado" na seção 11b. Resumo: P1 `WASD` + `Shift esq` e `J K L`; P2 setas + `Num 0 1 2 3`. Em ambos, o **Heavy fica no meio** (ataque1 · heavy · ataque2), então os dois acordes são de teclas vizinhas.
  - Usar `physical_keycode` (independe de ABNT2/US). Teclados baratos têm *ghosting*: testar acordes + direção no teclado real. Configurar gamepad no InputMap (custa pouco; um controle por jogador).

## 7. Estrutura de pastas

```
res://
├─ autoload/        jogo.gd, audio.gd, opcoes.gd
├─ dados/
│  ├─ scripts/      dados_personagem.gd, dados_arena.gd
│  ├─ personagens/  goku.tres, saitama.tres, superman.tres, kratos.tres
│  └─ arenas/       torneio.tres, fortaleza.tres, mercado.tres, olimpo.tres
├─ cenas/
│  ├─ lutador/      lutador.tscn, lutador.gd, goku.tscn, saitama.tscn...
│  ├─ controle/     controle_jogador.gd, controle_ia.gd
│  ├─ arenas/       arena_torneio.tscn...
│  ├─ luta/         luta.tscn, luta.gd, projetil.tscn
│  ├─ ui/           hud.tscn, balao_fala.tscn, anuncio.tscn, carta.tscn
│  └─ telas/        inicio, selecao_personagem, selecao_mapa, resultado, pause, opcoes
└─ assets/          sprites/<personagem>/, audio/sfx/, audio/musica/
```

## 8. Lutador (cena base)

```
Lutador (CharacterBody2D)        [lutador.gd]
├─ ColisaoCorpo (CollisionShape2D)
├─ Visual (Node2D)               ← espelhar com scale.x = ±1
│  ├─ Sprite (AnimatedSprite2D)
│  ├─ Hurtbox (Area2D)
│  │  └─ Forma (CollisionShape2D)
│  ├─ Hitbox (Area2D)            ← monitoring desligado
│  │  └─ FormaAtaque (CollisionShape2D)  ← redimensionada por código a partir do DadosAtaque
│  └─ PontoProjetil (Marker2D)
├─ PontoFala (Marker2D)          ← fora do Visual (balão não espelha)
├─ TimerCooldown (Timer)
└─ SomGolpe (AudioStreamPlayer2D)
```

- Personagens = **cenas herdadas** de `lutador.tscn` (`goku.tscn`, etc.). No inspetor de cada uma: `SpriteFrames` do Sprite, tamanho/posição de `ColisaoCorpo`, `Hurtbox` e `FormaAtaque` do Hitbox (posição/tamanho vêm de cada `DadosAtaque`).
- **Máquina de estados:** `enum` + `match` em `lutador.gd`: `IDLE, RUN, JUMP, FALL, ATACANDO, DEFEND, DASH, HURT, WIN, DEATH`. Um único estado `ATACANDO` guarda o `DadosAtaque` atual (no lugar de um estado por ataque).
- Frames em que o golpe machuca ficam no Resource e são checados no sinal `frame_changed` do Sprite.
### Orientação, defesa e descida

- **Olhar automático:** o lado só é atualizado quando o lutador está **no chão** e em `IDLE`, `RUN` ou `DEFEND`. Nunca no meio de ataque, dash ou pulo. Ao pousar, reorienta.
- **Defesa:** só no chão. Segurando a direção oposta ao oponente + levando um golpe → estado `DEFEND` (animação `defend`, dano −90%). Encostado na parede, segurar para trás continua defendendo.
- **Descer da plataforma:** tecla `baixo` sobre uma plataforma desliga por ~0,25s o bit da camada Plataforma na máscara do lutador.

- Controle separado do corpo: `ControleJogador` (lê `p1_*`/`p2_*`) e `ControleIA`, ambos fornecendo as mesmas intenções ao Lutador.
- `Lutador.configurar(dados, jogador_id)` é chamado em runtime pela `Luta`: define layers/masks de Hurtbox e Hitbox.

### Colisões

| Nó | Layer | Mask |
|---|---|---|
| Lutador (corpo) | Corpo | Mundo + Plataforma |
| Hurtbox P1 / P2 | HurtboxP1 / P2 | — |
| Hitbox P1 | HitboxP1 | HurtboxP2 |
| Hitbox P2 | HitboxP2 | HurtboxP1 |

Corpos não colidem entre si.

## 9. Dados (Resources)

**`DadosPersonagem`** (`extends Resource`):

- Identidade: `nome`, `icone`, `cor_tema`, `cena` (PackedScene do personagem), `arena` (DadosArena)
- Falas: `banca` (`Array[String]`, 6 frases) + `ordem_*` (um slot por momento; ver seção 13)
- Status: `vida_max`, `velocidade`, `forca_pulo`
- Ataques: `ataque1` / `ataque2` / `forte` (`Array[DadosAtaque]`, até 3 cada; só o índice 0 é obrigatório), `especial2` (`DadosAtaque`) `combos` (`Array[DadosCombo]`) e `buff` (opcional, só Goku e Kratos; seção 9c). O Special 1 é a **Repulsão universal** (`repulsao_padrao.tres`, compartilhada): cada personagem só tem a animação `special_1`. Ver seção 9b
- Barra: `ganho_ao_bater`, `ganho_ao_apanhar`

**`DadosArena`:** `nome`, `cena`, `miniatura`, `musica`.

> ⚠️ O `.tres` aponta para o `.tscn`, mas o `.tscn` **não** aponta de volta (evita referência circular). O Lutador recebe os dados em runtime.

## 9b. Ataques e combos

### Esquema de ataques

| Ataque | Botão (exemplo) | Custo de especial |
|---|---|---|
| Attack 1 | B | 0 |
| Attack 2 | N | 0 |
| Heavy attack | M | 0 |
| Special attack 1 (Repulsão) | B + M (junto) | 50 (sem dano, empurra e lança o inimigo longe) |
| Special attack 2 | N + M (junto) | 100 (especial do personagem) |

- **Acordes:** só valem com os dois botões apertados juntos (janela ~60–80ms). Apertados em sequência, o segundo vira ataque básico. Se o segundo botão chega enquanto o primeiro ataque ainda está em *startup* (antes de machucar), o ataque simples é cancelado e vira o especial (assim o ataque simples não ganha atraso).
- **Barra insuficiente:** o acorde é ignorado e o ataque que já começou continua (sinal visual de "negado" na barra).

### Special 1: Repulsão (universal)

- **Igual para todos os personagens**: um único `DadosAtaque` (`repulsao_padrao.tres`), tipo **Área** (círculo ao redor do lutador), `dano = 0`, `knockback` grande + `knockup`. O personagem só troca a animação `special_1` (pose de aura/carga) e usa o efeito compartilhado `repulsao.tscn` (anel de onda que se expande).
- **Função:** habilidade de fuga. O inimigo é lançado para longe e o jogador ganha espaço. Não machuca.
- **Proposta (a confirmar):** pode ser usada **durante o hitstun** (quando o lutador está preso apanhando), cancelando o combo do inimigo; ~0,2 s de invulnerabilidade na abertura para o próximo golpe do combo não interrompê-la; não funciona depois do KO; ignora a defesa do inimigo; o inimigo fica ~0,5 s sem agir ao ser lançado.
- Sem fala própria.

### Tipos de ataque

| Tipo | Comportamento | Implementação | Parâmetros |
|---|---|---|---|
| **Corpo a corpo** | Golpeia à frente do personagem | Hitbox à frente, ativa nos frames de hit | offset, tamanho, frames |
| **Projétil** | Arremessa objeto com colisão até distância máxima ou fim da tela. Ex.: soco sério do Saitama, bola de energia do Goku | Instância de `projetil.tscn` | `alcance_max` (0 = até o fim da tela), velocidade, frame do disparo |
| **Feixe** | Quase um projétil, mas a área entre o emissor e a ponta também causa dano. Ex.: visão de calor do Superman, Kamehameha do Goku | Instância de `feixe.tscn` presa ao emissor; retângulo cresce da origem até a ponta | alcance, duração, velocidade de crescimento |
| **Bilateral** | Dano na frente e atrás do personagem | Hitbox centrada no corpo, larga e baixa | tamanho, frames |
| **Área** | Dano em volta (dois lados, em cima e embaixo) | Hitbox centrada, circular | raio, frames |

### `DadosAtaque` (sub-Resource)

`tipo`, `dano`, `custo_especial` (0, 50 ou 100), `knockback`, `tempo_atordoamento`, `frame_inicio_hit` / `frame_fim_hit` (ou `frame_disparo`), tamanho e posição da hitbox, `cena_efeito` (projétil ou feixe), `cooldown` (evita spam de projétil), animação.

### Combos: até 3 animações por botão básico

- Cada botão básico (B, N, M) tem até **3 slots** de animação/`DadosAtaque`: **9 slots no total** (3 obrigatórios, os primeiros; 6 opcionais).
- A animação usada depende de **quantas vezes aquele botão foi apertado no combo**, não da posição na sequência:

| Sequência | Usa |
|---|---|
| B B B | B1, B2, B3 |
| B N B | B1, N1, B2 |
| B M B | B1, M1, B2 |
| B N B B | B1, N1, B2, B3 |

- **Slot faltando = ciclar:** com 1 preenchido, sempre o mesmo; com 2: B1, B2, B1...; com 3: B1, B2, B3, B1...
- Quem preencher só o slot 1 de cada botão já tem um personagem completo.
- Cada slot é um `DadosAtaque` completo (ex.: o B3 do Goku pode ser projétil e os outros corpo a corpo).

### Janela e buffer (sugestão, ainda ajustável)

- O próximo golpe vale se apertado até ~0,4s depois do fim do anterior; um aperto durante o golpe fica guardado (buffer de 1) e sai quando ele termina.
- O combo zera se passar a janela, se o lutador apanhar, pular, der dash ou usar especial.
- Combo vale só por sequência de botões (não exige que os golpes acertem).

### `DadosCombo` (finalizador com knockback/knockup)

```
sequencia: [B, N, B, B]
knockback: Vector2     # x = longe, y = para cima (knockup)
dano_extra: int
tempo_atordoamento: float
```

Quando a sequência termina no golpe atual, esse golpe aplica o knockback do combo. Se mais de um combo casar, vale o mais longo. Ex.: no Goku, B N B B empurra o inimigo para longe.

### Regras gerais de ataque (sugestão; feixe de dano único já confirmado)

- A defesa vale para todos os tipos (projétil, feixe e área também): −90% e pequeno empurrão.
- Cada golpe acerta o mesmo alvo **uma vez só** (sem dano por frame).
- Feixe: **dano único** por feixe (decidido). Dano contínuo com ticks (~0,15s) fica como opção futura.
- Ataques só no chão na v1; ataque aéreo fica para depois.
- **Implementação:** modelar `Array[DadosAtaque]` e `DadosCombo` já na E0. A lógica de encadeamento entra em etapa própria (~30–45 min) depois do combate básico funcionar; é o **primeiro corte** se o tempo apertar.

## 9c. Sprites, especiais e buffs (Goku e Kratos)

### Auditoria das spritesheets recebidas

Todas as sheets são **layouts soltos** (não são grade): o `Add Frames from Sprite Sheet` do Godot não serve. Os frames precisam ser recortados em arquivos individuais (ou `AtlasTexture`). Todos os personagens olham para a **direita**. Altura do corpo em 1x: Saitama ~47 px, Goku ~50–55 px (com cabelo), Superman ~42–46 px, Kratos ~45 px. As do Saitama e do Goku Blue são **JPG** (borda suja ao tirar o fundo branco); se houver PNG original, preferir.

| Personagem | Sheet | Tem | Falta / plano B |
|---|---|---|---|
| Saitama | Madinson53, 1000×1000 | idle, run, jump/fall, hurt, guarda, vários golpes, deitado (death), win (3 frames), soco consecutivo, soco longo, soco sério (com efeitos) | dash: reaproveitar `run` rápido |
| Goku SSJ2 | qsab101, 1088×1512 | idle, run, jump, dash (com rastro), golpes e chutes, hurt, deitado, bola de ki, Kamehameha com feixe, auras | win: usar pose de idle/aura |
| Goku SSB Kaio-ken | Peculiardoc, 944×2056 | set completo azul **e** set Kaio-ken (rosa): stances, movimentos, melee, hurt/KO, bola de ki, Kamehameha; explosões de aura azul e rosa | win: idem |
| Superman | 900×1712 | idle, run, voo, golpes e chutes, hurt, deitado, carga e visão de calor (linha vermelha) | win e defend: reaproveitar hurt/idle |
| Kratos | 896×1138 (fundo ciano) | idle, golpes, caminhada, hurt, deitado, Espada do Olimpo (dourada), Lâminas do Caos com corrente longa | dash, win: reaproveitar run/pose da espada; defend: usar o frame agachado |

- **Kratos:** usar só o conjunto pequeno do topo (~45 px). Os Kratos grandes da parte de baixo têm outro estilo e escala: **não usar**.
- **Superman:** a sheet tem 2 cópias do mesmo conjunto (variações de paleta); usar uma só.
- **Escala (proposta):** `Visual.scale = 2` para todos (corpo de ~85–110 px na tela de 360 px de altura), com `Nearest`. Ajuste fino por personagem no inspetor.

### Especiais por personagem

O Special 1 é a Repulsão universal (seção 9b). O **Special 2** (custa 100) é de cada personagem:

| Personagem | Special 2 | Tipo |
|---|---|---|
| Goku | Transformação; já transformado, vira o Kamehameha potencializado | Buff, depois Feixe |
| Superman | Visão de calor | Feixe |
| Saitama | Soco sério | Projétil |
| Kratos | Espada do Olimpo | Buff + Projétil de luz |

### Buffs com tempo (Goku e Kratos)

Mecânica comum: o Special 2 exige a barra cheia (100) e **ativa um buff**: o lutador troca de sprite set, ganha **status aumentados** e a **barra de especial desce até 0**; ao zerar, o buff acaba e ele volta ao normal.

**Parâmetros propostos (a confirmar):**

| Item | Proposta |
|---|---|
| Duração | a barra vai de 100 a 0 em ~15 s (~6,7/s) |
| Ganho de barra com buff ativo | nenhum (só drena) |
| Bônus | +25% de dano e +15% de velocidade (multiplicadores no `.tres`) |
| Animação de ativar | ~1,2 s, lutador invulnerável durante ela |
| Special 1 (Repulsão) com buff | continua disponível se a barra tiver 50 ou mais (gasta 50 da barra restante) |
| Fim do round | o buff acaba e a barra reinicia |

**Dados:** `DadosPersonagem.buff` (opcional): `sprite_frames_buff`, `mult_dano`, `mult_velocidade`, `dreno_por_segundo`, `ataque_ativar` (`tipo = buff`), `ataque_especial2_buff` (opcional), `projetil_extra` (opcional). Ao ativar, o `Lutador` troca o `Sprite.sprite_frames`; os nomes das animações são os mesmos nos dois sets.

#### Goku: Transformação (decidido)

- 2 sprite sets: base **SSJ2** e transformado **SSB Kaio-ken** (conjunto rosa).
- Special 2 sem buff: **transforma**. Animação: SSJ2 → explosão de aura **azul** (SSB) → explosão de aura **rosa** (Kaio-ken); depois o lutador usa o set Kaio-ken.
- Transformado, o Special 2 (N+M) vira o **Kamehameha potencializado** (feixe do set Kaio-ken, dano maior que o do base), que **zera a barra** e portanto destransforma.

#### Kratos: Espada do Olimpo (decidido, detalhes a confirmar)

- Kratos **padrão** luta com as **Lâminas do Caos** (ataques com a corrente).
- Special 2: ele **pega a Espada do Olimpo** (a sheet tem a pose com a espada dourada erguida). É o mesmo esquema de buff do Goku: a barra vai caindo até 0 e ele volta às Lâminas.
- Com a espada: usa os sprites de golpe dourados da sheet e **todos os ataques emitem projéteis de luz** (`projetil_extra`, instanciado em cada `attack_1`, `attack_2` e `heavy` junto do golpe). Os sprites do projétil de luz serão montados à parte (pegar de outro pack).
- **A decidir:** o que o N+M faz com a espada ativa (proposta: nada, vira ataque básico); dano do projétil extra (proposta: ~4).

**Corte:** se o tempo apertar, os buffs saem antes dos outros especiais: o Goku usa o Kamehameha do SSJ2 como Special 2 e o Kratos usa um golpe simples de corrente longa (projétil); só o set base é recortado.

## 10. Arena

### Conceito

Arena = **imagem de fundo (sem plataformas)** + **nós no Godot** para chão, paredes e plataformas. Assim cada arena pode ter plataformas em quantidade, posição, largura e visual diferentes.

### Cena da arena

```
Arena (Node2D)                       [arena.gd]
├─ Fundo (Sprite2D)                  ← imagem de fundo, sem plataformas
├─ Chao (StaticBody2D)               [layer Mundo] — colisão invisível alinhada à arte
│  └─ Colisao (CollisionShape2D)
├─ ParedeEsq / ParedeDir (StaticBody2D)  [layer Mundo] — limites da tela
├─ Plataformas (Node2D)
│  ├─ PlataformaEsq (instância de plataforma.tscn)
│  ├─ PlataformaCentro (instância de plataforma.tscn)
│  └─ PlataformaDir (instância de plataforma.tscn)
├─ SpawnP1 (Marker2D)
└─ SpawnP2 (Marker2D)
```

Câmera fixa, sem scroll. O fundo ocupa exatamente o viewport (640×360).

### Cena reutilizável: `plataforma.tscn`

```
Plataforma (StaticBody2D)            [plataforma.gd, @tool]  [layer Plataforma]
├─ Colisao (CollisionShape2D)        ← RectangleShape2D fino, one_way_collision = true
└─ Visual (NinePatchRect)            ← textura esticada na largura
```

No inspetor de cada instância (dentro de cada arena):

| Campo | Para quê |
|---|---|
| `largura` | Largura da plataforma; o script `@tool` redimensiona colisão e visual ao vivo no editor |
| `textura` | Visual da plataforma daquela arena (cada arena pode ter a sua) |
| `position` | Posição na arena |

- **One-way:** o lutador atravessa por baixo ao pular e aterrissa por cima.
- Para criar uma plataforma nova: instanciar `plataforma.tscn` em `Plataformas`, ajustar `largura`, `textura` e posição.

### Regras de level design

1. **Alcance:** altura da plataforma (chão até o topo) ≤ ~70% da altura máxima do pulo.
2. **Largura mínima:** pelo menos 2× a largura do corpo do lutador.
3. **Espaço:** deixar vão suficiente entre plataformas e entre plataforma e parede para circular.
4. **Descer da plataforma:** tecla `baixo` sobre a plataforma desativa por ~0,25s a colisão com a camada Plataforma (ver seção 8).
5. **IA:** sem pathfinding. Pula quando o oponente está acima (diferença de Y maior que um limiar) e alinhado em X.

### Assets por arena

```
assets/arenas/<arena>/
├─ fundo.png         ← 640×360, SEM plataformas
└─ plataforma.png    ← recorte da plataforma (textura do NinePatchRect)
```

- **Caminho completo:** exportar o fundo limpo (sem plataformas) e as plataformas recortadas em arquivos separados.
- **Caminho rápido (plano B se faltar tempo):** usar as imagens atuais (com as 3 plataformas desenhadas) e instanciar `plataforma.tscn` com `Visual` oculto, alinhando só a colisão com a arte. As arenas ficam iguais por enquanto, mas o sistema já está pronto para diferenciá-las depois.

### Layout das plataformas por arena

**Decidido:** as 4 arenas usam o mesmo desenho de layout (as **3 plataformas** das imagens: 2 laterais altas + 1 central mais baixa) na jam. Se sobrar tempo, cada arena ganha um layout próprio (o sistema `plataforma.tscn` já permite).

**Medidas das imagens atuais** (1672×941, 16:9; escala para 640×360 = ×0,383). Valores em px de 640×360, medidos na borda superior de cada plataforma, com margem de ~±2 px. A linha do chão é a borda superior da faixa de piso; os pés podem ficar um pouco abaixo dela (ajustar jogando).

| Arena (arquivo) | Chão (y) | Lateral esq. (x · y) | Centro (x · y) | Lateral dir. (x · y) |
|---|---|---|---|---|
| Torneio de Artes Marciais (`budokai.png`) | 264 | 45–169 · 169 | 256–379 · 198 | 471–595 · 169 |
| Fortaleza da Solidão (`fortaleza.png`) | 281 | 46–198 · 162 | 250–390 · 190 | 442–594 · 162 |
| Supermercado (`supermercado.png`) | 281 | 41–198 · 159 | 250–390 · 189 | 444–599 · 159 |
| Monte Olimpo (`gaia.png`) | 284 | 36–198 · 162 | 250–389 · 190 | 438–598 · 162 |

- Fortaleza, Supermercado e Monte Olimpo são quase iguais. O **Torneio** é o diferente: chão mais alto (264) e plataformas mais curtas e mais baixas.
- Largura de cada plataforma = `x_fim − x_ini` (ex.: Supermercado, lateral esq.: 157 px).
- Os fundos de 1672×941 devem ser reduzidos para 640×360 com filtro de qualidade (Lanczos) antes de importar, ou usar filtro linear só no `Fundo` da arena. Reduzir com `Nearest` deixa os pixels irregulares.
- Se for refazer as imagens sem plataforma, manter a mesma moldura (16:9) e o mesmo chão, para estas medidas continuarem valendo.

## 11. Luta (a partida)

```
Luta (Node)                      [luta.gd]
├─ ContainerArena (Node2D)       ← arena instanciada em runtime
├─ ContainerLutadores (Node2D)   ← P1 e P2 instanciados em runtime
├─ GerenciadorFalas (Node)       ← escuta sinais e cria balões
├─ HUD (instância de hud.tscn)
├─ Anuncio (instância de anuncio.tscn)   ← ROUND 1 / FIGHT! / KO
├─ Pause (instância)
└─ Musica (AudioStreamPlayer)
```

`luta.gd`: spawn, rounds (1, 3 ou 5 conforme `Opcoes`), cronômetro do round, reset de vida/posição entre rounds, detecção de KO, emissão dos sinais de momento (ver seção 13), chamada do resultado.

**Autoload `Jogo`:** `modo`, `dados_p1`, `dados_p2`, `arena`, `ordem_arcade` (embaralhada), `indice_oponente`, função `ir_para(caminho)`.

## 11b. Opções e regras de round configuráveis

Botão **Opções** no menu inicial e no pause. As duas telas são a **mesma cena** (`opcoes.tscn`); aberta pelo pause, os itens de regra ficam desabilitados.

### Opções da jam (v1)

| Opção | Valores | Editável no pause? |
|---|---|---|
| Volume geral | slider 0–100% | Sim |
| Dificuldade (só arcade) | 3 níveis (Fácil, Normal, Difícil) | **Não** |
| Tempo de round | 60 s, 120 s ou infinito | **Não** |
| Número de rounds | 1, 3 ou 5 | **Não** |
| Tela cheia | liga/desliga | Sim |
| Falas de fã | liga/desliga | Sim |
| Mapeamento de teclado | Padrão (com numpad), TKL (sem numpad) ou Personalizado | Sim |

- **Mapeamento de teclado entra na jam**: sem ele, quem não tem numpad não consegue jogar PVP. Ver "Mapeamento de teclado" abaixo. Fica editável no pause porque é preferência, não regra.
- **Autoload `Opcoes`** (`opcoes.gd`): `volume_geral`, `dificuldade`, `tempo_round` (60, 120 ou 0 = infinito), `n_rounds`, `tela_cheia`, `falas_ligadas`, `mapeamento` (`padrao`, `tkl` ou `personalizado`), `teclas_personalizadas` (dicionário ação → `physical_keycode`). Volume: `AudioServer.set_bus_volume_db` no bus `Master`. Tela cheia: `DisplayServer.window_set_mode`. `GerenciadorFalas` só cria balões se `falas_ligadas`.
- **Dificuldade (sugestão):** mexe só na `ControleIA` (3 presets de tempo de reação, frequência de ataque, chance de defender e de usar especial), sem alterar o dano. No PVP o item aparece desabilitado.

### Mapeamento de teclado

Critérios: estilo luta (mão esquerda move, mão direita ataca), **Heavy no meio** do trio de ataques (os acordes `ataque1+heavy` e `ataque2+heavy` ficam em teclas vizinhas), dash na mesma mão do movimento, e as mãos dos dois jogadores separadas ao máximo. Usar `physical_keycode`. As teclas são **sugestão**: validar no teclado real (ghosting e conforto).

**Padrão** (teclado com numpad):

| Ação | P1 (esquerda) | P2 (direita) |
|---|---|---|
| Esquerda / Direita | `A` / `D` | `←` / `→` |
| Pular / Descer | `W` / `S` | `↑` / `↓` |
| Dash | `Shift esq` | `Num 0` |
| Ataque 1 · Heavy · Ataque 2 | `J` · `K` · `L` | `Num 1` · `Num 2` · `Num 3` |

**TKL** (sem numpad): P1 recua os ataques para não encostar em P2, e P2 passa o movimento para a mão esquerda e os ataques para as setas.

| Ação | P1 (esquerda) | P2 (direita) |
|---|---|---|
| Esquerda / Direita | `A` / `D` | `J` / `L` |
| Pular / Descer | `W` / `S` | `I` / `K` |
| Dash | `Shift esq` | `↑` |
| Ataque 1 · Heavy · Ataque 2 | `F` · `G` · `H` | `←` · `↓` · `→` |

**Personalizado:** tela de remapeamento (dentro das Opções) com as 16 ações (8 por jogador): clica na ação, aperta a tecla. **Recusa conflito** (tecla já usada por qualquer ação) e tem o botão "Restaurar padrão". Começa copiando o mapeamento ativo e salva em `teclas_personalizadas`.

- **Seletor nas Opções:** Padrão / TKL / Personalizado. Troca na hora (sem reiniciar).
- **No TKL** os dois jogadores dividem o bloco de letras e ficam bem apertados (`H` de P1 ao lado de `J` de P2): validar no teclado real. Gamepad continua sendo a melhor saída (configurar no InputMap como extra).
- **Corte, se o tempo apertar:** o Personalizado sai primeiro (Padrão e TKL são só dois conjuntos de teclas, ~10 min).

### Persistência

As Opções são salvas em `user://opcoes.cfg` (`ConfigFile`): lê ao abrir o jogo e grava a cada alteração. Valem para todas as opções da tabela acima (inclusive o mapeamento de teclado e as teclas personalizadas). Sem arquivo, usa os padrões: volume 100%, dificuldade Normal, tempo 120 s, 3 rounds, tela cheia desligada, falas ligadas.

### Fim de round por tempo e empate (draw)

- O round acaba em KO ou quando o cronômetro chega a 0 (com tempo infinito, só por KO).
- **Hoje (v1): empate = draw.** Quando o tempo acaba, **os dois ganham o ponto do round**, independentemente da vida de cada um. KO duplo simultâneo também é draw.
- Se, graças ao draw, **apenas um** dos dois atingir as vitórias para fechar a partida, **ele vence a partida**.
- **Round decisivo:** se **os dois** atingirem as vitórias para fechar ao mesmo tempo (ex.: 1 a 1 em 3 rounds e draw → 2 a 2; ou draw no modo de 1 round), joga-se um round extra; quem vencer leva a partida. Se o decisivo também der draw, outro round decisivo, até alguém vencer. Vale para **arcade e PVP** (no arcade, o jogador só perde se perder o decisivo). O `Anuncio` mostra "ROUND DECISIVO".
- Em draw não há fala de vitória/derrota de round.

### Futuro: critério de desempate configurável

Nova opção em Opções (travada no pause), com 3 valores:

| Critério | Efeito |
|---|---|
| Empate | Os dois ganham o ponto (comportamento da v1) |
| Mais vida | Vence o round quem tiver mais vida; se igual, empate |
| Morte súbita | A luta continua e a vida de **ambos** diminui passivamente na mesma quantidade a cada segundo, até um perder |

### Configurações futuras (pós-jam)

- **Sempre editáveis:** volume separado de música e SFX (buses `Musica` e `SFX`); mostrar hitboxes (debug); tremor de tela (liga/desliga).
- **Travadas no pause:** vida do lutador (75%, 100% ou 150% sobre `vida_max`); dano de especial / ganho de barra (normal ou rápido); critério de desempate (acima).
- **Mais para frente:** legendas/idioma, modo daltônico, remapear gamepad por jogador, velocidade de jogo (0,8x a 1,2x).

## 12. HUD

```
HUD (CanvasLayer)                [hud.gd]
└─ Margem (MarginContainer)
   └─ Topo (HBoxContainer)
      ├─ PainelP1: Nome, BarraVida, BarrasEspecial (2 ProgressBar), Vitorias (HBox de ícones)
      ├─ Centro: Label "ROUND N" + Label do tempo (`∞` se infinito)
      └─ PainelP2 (espelhado; fill_mode da barra invertido)
```

## 13. Falas de fã

### Conceito: banca + ordem

- **Banca de falas:** lista de frases possíveis do personagem (`banca`, 6 inicialmente).
- **Ordem:** um espaço (slot) por momento da luta. Cada slot funciona como um **SELECT** e tem três modos:

| Modo | Como configurar | Comportamento |
|---|---|---|
| **Sortear** (padrão) | slot vazio (`-1`) | Sorteia uma frase da banca na hora, a cada ocorrência do momento |
| **Selecionada** | frase escolhida, `fixar = false` | Aquele momento dispara **sempre** essa frase. A frase **continua no sorteio** dos outros momentos |
| **Fixada** | frase escolhida, `fixar = true` | Aquele momento dispara **sempre** essa frase. A frase **só pode ser dita naquele slot** (fica fora do sorteio) |

- Preencher é **opcional**, slot por slot.

Exemplo: `ordem_perfect` = "O Goku venceu o Jiren sem tomar nenhum dano" com `fixar_perfect = true` → só aparece em um Perfect. Com `fixar_perfect = false` → aparece sempre no Perfect, mas também pode sair por sorteio em outros momentos.

### Momentos (slots da ordem)

| ID | Slot no inspetor | Quem fala | Condição |
|---|---|---|---|
| `INICIO_LUTA` | `ordem_inicio_luta` | Os dois | Logo após o primeiro "FIGHT!" da partida (o segundo fala ~0,4s depois) |
| `PRIMEIRO_GOLPE` | `ordem_primeiro_golpe` | Quem acertou | Primeiro golpe do round |
| `COMBO` | `ordem_combo` | Quem está batendo | 3+ golpes seguidos em ≤ 2s sem ser atingido |
| `APANHANDO` | `ordem_apanhando` | Quem apanha | Vida cai abaixo de 30% (quase derrota, 1x por round) |
| `ESPECIAL` | `ordem_especial` | Quem usou | Início do especial de nível 2 |
| `PERFECT` | `ordem_perfect` | Vencedor do round | Venceu o round sem sofrer nenhum dano |
| `VIRADA` | `ordem_virada` | Vencedor do round | Venceu o round com menos de 20% de vida |
| `VENCER_1_ROUND` | `ordem_vencer_1_round` | Vencedor do round | Venceu um round e tem **1 ponto** (se fechar a partida, junto da animação `win`) |
| `VENCER_2_ROUNDS` | `ordem_vencer_2_rounds` | Vencedor do round | Venceu um round e tem **2 pontos** (se fechar a partida, junto de `win`) |
| `VENCER_3_ROUNDS` | `ordem_vencer_3_rounds` | Vencedor do round | Venceu um round e tem **3 pontos** (em 5 rounds, fecha a partida) |
| `DERROTA_ROUND` | `ordem_derrota_round` | Perdedor do round | Após o KO que **não** encerra a partida (no KO final, o perdedor não fala) |

Fora do escopo: fala da Repulsão (Special 1).

### Regras de exibição

1. **Fim de round** (um só momento de vitória por jogador): o `VENCER_N` que **fecha a partida** > `PERFECT` > `VIRADA` > `VENCER_N` que não fecha.
   - `N` = pontos do vencedor, limitado a 3 (`min(pontos, 3)`; o round decisivo pode passar de 3). Draw dá o ponto, mas **não dispara** fala.
2. **Derrota:** o perdedor fala ~1s depois do vencedor, para não sobrepor balões.
3. **Sorteio (slot em modo Sortear):**
   - Sorteia na hora, a cada ocorrência.
   - **Não repete** frase já falada por aquele lutador **naquela luta, em qualquer round**. Toda frase dita (por sorteio **ou** por slot) conta como falada.
   - **Candidatas** = banca − frases **Fixadas** − frases já faladas.
   - Quando **todas as candidatas** já foram faladas, a lista de faladas é **zerada** e o sorteio recomeça (sem repetir só a última frase dita, se houver outra opção).
   - Se não sobrar nenhuma candidata por causa das Fixadas (todas fixadas), sorteia da banca inteira.
4. **Slot Selecionado ou Fixado** dispara sempre a mesma frase, mesmo que ela já tenha sido falada. Se o momento ocorrer 2x na luta, a frase se repete.
5. **Cooldown** de ~4s entre falas do mesmo lutador. `INICIO_LUTA` e momentos de fim de round **ignoram** o cooldown.
6. **Um balão por lutador;** momento de maior prioridade substitui o atual.
7. **Duração** ~2,5s, com fade. Posição: `PontoFala` do lutador.
8. **Não aparecem** durante pause nem durante o texto de `Anuncio` (exceto `INICIO_LUTA`).
9. A lista de "já faladas" é **por lutador**, vive na `Luta` e **reinicia a cada nova luta** (não a cada round).

### No inspetor (DadosPersonagem)

```
banca: Array[String]

@export_group("Ordem de falas")
ordem_inicio_luta: int = -1      fixar_inicio_luta: bool = false
ordem_primeiro_golpe: int = -1   fixar_primeiro_golpe: bool = false
ordem_combo: int = -1            fixar_combo: bool = false
ordem_apanhando: int = -1        fixar_apanhando: bool = false
ordem_especial: int = -1         fixar_especial: bool = false
ordem_perfect: int = -1          fixar_perfect: bool = false
ordem_virada: int = -1           fixar_virada: bool = false
ordem_vencer_1_round: int = -1   fixar_vencer_1_round: bool = false
ordem_vencer_2_rounds: int = -1  fixar_vencer_2_rounds: bool = false
ordem_vencer_3_rounds: int = -1  fixar_vencer_3_rounds: bool = false
ordem_derrota_round: int = -1    fixar_derrota_round: bool = false
```

- `ordem_*` = `-1` → **Sortear**. `0..N` → índice da frase na banca.
- `fixar_*` só faz efeito se `ordem_*` estiver preenchido.
- Uma frase Fixada em um slot **não deve ser usada em outro slot** (o jogo avisa no console ao carregar).
- **Fase 1 (E0):** campos numéricos (índice) + checkbox.
- **Fase 2 (se sobrar tempo):** `@tool` + `_validate_property` transformam cada `ordem_*` em **dropdown com o texto das frases**. Mesmo dado, sem retrabalho.

### Implementação (resumo)

- `enum Momento { INICIO_LUTA, PRIMEIRO_GOLPE, COMBO, APANHANDO, ESPECIAL, PERFECT, VIRADA, VENCER_1_ROUND, VENCER_2_ROUNDS, VENCER_3_ROUNDS, DERROTA_ROUND }`
- `DadosPersonagem.obter_fala(momento, ja_faladas) -> int` (devolve o índice na banca):
  1. Se o slot do momento está preenchido → devolve esse índice.
  2. Senão, monta as candidatas (regra 3) e sorteia.
  3. Quem chamou registra o índice em `ja_faladas`.
- Sinais do Lutador: `golpe_acertado`, `dano_recebido`, `especial_usado`.
- Sinais da Luta: `round_iniciado`, `round_encerrado(vencedor, perfect, virada)`, `partida_encerrada(vencedor)`.
- `GerenciadorFalas` escuta tudo, decide o momento, aplica as regras e cria o `BalaoFala` (`PanelContainer > Label` com autowrap + Timer + fade). Mantém `ja_faladas` de cada lutador.

### Escrita das frases

- **Fixadas:** podem ser bem específicas ("venceu o Jiren sem tomar dano"), pois só aparecem no seu momento.
- **Selecionadas e sem slot:** entram no sorteio de outros momentos, então devem ser argumentos gerais.

## 14. Áudio

- SFX: batida, alguns golpes, defesa, especial (gerar com jsfxr/sfxr).
- Música: telas iniciais + uma por arena (**corte primeiro** se o tempo apertar: usar 1–2 faixas).
- `Audio` (autoload) toca música e SFX; `DadosArena.musica` define a trilha da luta.

## 15. Cronograma (4h)

| Tempo | Etapa | Entrega |
|---|---|---|
| 0:00–0:15 | E0 Setup | Projeto, pastas, InputMap, autoloads, Resources |
| 0:15–1:15 | E1+E2 Fighter | Movimento, hitbox/hurtbox, vida, defend, dash, barra de especial; Goku vs dummy |
| 1:15–1:45 | E3 Partida | Rounds, ready-fight, KO, win/lose, HUD |
| 1:45–2:30 | E4 Personagens | Saitama, Superman, Kratos + arenas, especiais simples |
| 2:30–3:15 | E5+E6 Fluxo | Início, seleções, pause, PVP, arcade + IA, tela final |
| 3:15–3:40 | E7+E8 | Falas e áudio |
| 3:40–4:00 | Buffer | Bugs, export, envio |

**Opções:** volume, tela cheia, falas, rounds, tempo e mapeamento Padrão/TKL entram junto das telas (E5+E6, ~35–40 min); dificuldade depende da `ControleIA` ter os 3 presets. A tela de Personalizado soma ~15–20 min (primeiro corte das Opções).

**Ordem de corte:** encadeamento de combos/`DadosCombo` → buffs de Goku e Kratos → mapeamento Personalizado → música por arena → especiais únicos → seleção de mapa → pause. **Não cortar:** combate, rounds, falas.

## 16. Ordem de montagem no editor

1. Project Settings + Input Map + layers + pastas
2. Scripts de dados + `goku.tres`
3. `lutador.tscn` + `goku.tscn` + arena de teste → **jogável**
4. `luta.tscn` + HUD + anúncios
5. Demais personagens e arenas
6. Telas e fluxo (PVP e arcade)
7. Falas e áudio

## 17. Em aberto

- [ ] Versão exata da Godot 4.x
- [x] Sprites: spritesheets em layout solto (não grade); corpo de ~42–55 px em 1x (seção 9c)
- [ ] Recortar os frames em arquivos individuais por animação (ainda não gerado)
- [ ] Confirmar os parâmetros dos buffs de Goku e Kratos (seção 9c) e as regras da Repulsão (se cancela hitstun; seção 9b)
- [ ] Sprites do projétil de luz do Kratos (a montar)
- [ ] Arenas: tamanho (px) das imagens atuais e se dá para exportar o fundo **sem** as plataformas, com as plataformas recortadas em arquivo separado
- [x] Esquema de ataques e combos: confirmado (seção 9b)
- [x] Feixe: dano único (confirmado)
- [x] Animações de ataque: todos têm vários golpes e especiais (seção 9c)
- [ ] Validar as teclas padrão no teclado real (ghosting e conforto de P1 e P2)
- [x] Teclas e mapeamento: Padrão, TKL e Personalizado, **na jam** (seção 11b)
- [x] Layout das plataformas: iguais nas 4 arenas; personalizar se sobrar tempo
- [x] Draw que fecha a partida para os dois: round decisivo (arcade e PVP)
- [x] Persistência das Opções em `user://opcoes.cfg`
- [x] Falas por vitória: `VENCER_1/2/3_ROUNDS` por pontos do vencedor (seção 13)

## 18. Histórico de versões

- **0.14** — Special 1 vira **Repulsão universal** (50, área, sem dano, knockback + knockup, fuga); Special 2 por personagem: Goku (transformação, depois Kamehameha potencializado), Superman (visão de calor), Saitama (soco sério), Kratos (Espada do Olimpo: buff com barra que cai + projétil de luz em todos os ataques); `DadosPersonagem.buff` generalizado.
- **0.13** — Seção 9c: auditoria das 5 spritesheets (layout solto, escala ×2, o que tem e o que falta por personagem), especiais propostos por personagem, e a transformação do Goku (SSJ2 → Blue → Kaio-ken, barra drena até 0, Kamehameha potencializado zera a barra); `DadosPersonagem.transformacao`; transformação entra na ordem de corte.
- **0.12** — Arenas recebidas (1672×941, 16:9): são **3 plataformas** por arena (2 laterais altas + 1 central), não 2; medidas de chão e plataformas em 640×360 por arena (seção 10); Torneio tem chão e plataformas diferentes das outras três.
- **0.11** — Mapeamento de teclado (Padrão, TKL, Personalizado) sai de "futuro" e entra na jam como opção sempre editável; tabela completa do TKL; tela de remapeamento com recusa de conflito; mapeamento aplicado em runtime no InputMap; Personalizado é o primeiro corte das Opções.
- **0.10** — Feixe de dano único confirmado; teclas padrão (P1 `WASD` + `J K L`, P2 setas + numpad, Heavy no meio); futuro: mapeamento selecionável (Padrão / TKL / Personalizado); plataformas iguais nas 4 arenas; round decisivo quando os dois fecham a partida por draw (arcade e PVP); Opções persistidas em `user://opcoes.cfg`; nova fala `VENCER_3_ROUNDS` e falas de vitória por pontos.
- **0.9** — Seção 11b: tela Opções (Início e Pause) com volume geral, dificuldade (3 níveis, arcade), tempo de round (60 s/120 s/∞), rounds (1/3/5), tela cheia e falas de fã; dificuldade, tempo e rounds travados no pause; autoload `Opcoes`; draw por tempo esgotado (os dois ganham o ponto, e pode fechar a partida); futuros: critério de desempate (Empate/Mais vida/Morte súbita) e demais configurações; HUD ganha timer.
- **0.8** — Seção 9b: esquema de ataques (Attack 1/2, Heavy, Special 1 = B+M custo 50, Special 2 = N+M custo 100), 5 tipos de ataque, `DadosAtaque`/`DadosCombo`, até 3 animações por botão básico (contagem por botão, ciclo quando faltar slot), combos com knockback/knockup; Input Map com acordes; estado único `ATACANDO`.
- **0.7** — Defesa por segurar a direção oposta ao oponente + olhar automático (sem botão de defesa); `baixo` desce da plataforma; camada 8 Plataforma.
- **0.6** — Arena = fundo sem plataformas + nós (`plataforma.tscn` reutilizável, one-way, `@tool`); derrota de round só quando o round não encerra a partida; regras de level design.
- **0.5** — Derrota só por round (removido o slot de derrota de partida); decisões de falas confirmadas.
- **0.4** — Falas: slots com modo Selecionada (continua no sorteio) e Fixada (só no slot); sorteio sem repetir frase já falada na luta, zerando quando todas foram faladas.
- **0.3** — Falas: banca + ordem (slot por momento, select opcional); extras Virada e Primeiro golpe aprovados; derrota adicionada.
- **0.2** — Falas definidas por momentos (frase aleatória da lista); regras de exibição.
- **0.1** — Estrutura completa: Project Settings, pastas, Lutador, Resources, Arena, Luta, HUD, telas, cronograma.
