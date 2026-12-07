<div align="center">

# HaruFit

**Exercícios de respiração guiada para iPhone, com sequência de dias, histórico de prática e integração com o Apple Saúde.**

![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS%2018.6%2B-0A84FF?logo=apple&logoColor=white)
![HealthKit](https://img.shields.io/badge/HealthKit-Mindful%20Minutes-FF2D55?logo=apple&logoColor=white)
![Idiomas](https://img.shields.io/badge/idiomas-EN%20%7C%20pt--BR-FF87F7)

<!-- TODO: gravar docs/media/hero.gif e descomentar: ![HaruFit](docs/media/hero.gif) -->

</div>

O HaruFit (publicado com o nome de exibição **HaruMeditation**) conduz sessões curtas de respiração: um círculo que cresce na inspiração e encolhe na expiração, com sinais sonoros para cada fase. A ideia é tornar a prática diária leve e constante, por isso o app acompanha a sua sequência de dias, guarda cada sessão concluída e registra o tempo no Apple Saúde como Minutos de Atenção Plena.

Tudo roda no aparelho: não há contas, rede, analytics nem bibliotecas de terceiros, apenas frameworks da Apple.

<!-- TODO: status de distribuição (App Store? TestFlight?) e link da loja, se houver. A versão no projeto é 1.2. -->

## Funcionalidades

- **Quatro técnicas de respiração**, cada uma com seu ritmo e número de ciclos padrão:

  | Técnica | Ritmo (segundos) | Ciclos |
  |---|---|---|
  | Equilíbrio | inspira 5 · expira 5 | 6 |
  | Vigor | inspira 6 · expira 4 | 8 |
  | Foco | inspira 4 · segura 4 · expira 4 · descansa 4 | 5 |
  | Relaxamento | inspira 4 · segura 7 · expira 8 | 4 |

- **Sessão guiada**: círculo animado no ritmo de cada fase, rótulo da fase atual, contagem regressiva, pausa e retomada, número de ciclos ajustável antes de começar. A tela não bloqueia durante a sessão.
- **Áudio**: sinais distintos para inspirar, segurar e expirar, efeitos sonoros nos botões e uma trilha ambiente na tela inicial, que pode ser desligada nos ajustes.
- **Sequência de dias**: cartão na tela inicial com a semana atual e a contagem de dias seguidos, com um dia de tolerância (a sequência só quebra quando o dia realmente passa).
- **Histórico de prática**: calendário mensal dos dias praticados, totais (sessões, tempo, maior sequência) e divisão por técnica.
- **Apple Saúde**: cada sessão concluída é gravada como Minutos de Atenção Plena. A permissão é pedida ao fim da primeira sessão ou pelos ajustes, e o app funciona normalmente se ela for negada.
- **Lembrete diário** opcional, no horário escolhido, via notificação local. Se o sistema negar a permissão, o interruptor volta a ficar desligado.
- **Saudação personalizada**: no primeiro uso o app pergunta um apelido (até 9 caracteres) e cumprimenta conforme a hora do dia.
- **Acessibilidade**: rótulos de VoiceOver em todos os controles da sessão, valores ajustáveis por gesto e suporte a Reduzir Movimento (a transição de tela cheia e o efeito de máquina de escrever dão lugar a texto estático).
- **Localização** em inglês (padrão) e português do Brasil.

## Telas

| Início | Sessão | Histórico | Ajustes |
|:---:|:---:|:---:|:---:|
| ![Tela inicial](docs/media/home.png) | ![Sessão de respiração](docs/media/sessao.png) | ![Histórico de prática](docs/media/historico.png) | ![Ajustes](docs/media/ajustes.png) |

## Stack

| | |
|---|---|
| Linguagem e UI | Swift 5, SwiftUI |
| Saúde | HealthKit (`HKCategoryType` `.mindfulSession`) |
| Áudio | AVFoundation (`AVAudioPlayer`, `AVAudioSession` em modo playback) |
| Lembretes | UserNotifications (`UNCalendarNotificationTrigger` diário) |
| Persistência | `UserDefaults` (sessões codificadas em JSON) |
| Plataforma | iPhone, iOS 18.6 ou superior, somente retrato |
| Localização | String Catalogs (`Localizable.xcstrings`, `InfoPlist.xcstrings`): `en`, `pt-BR` |
| Tipografia | Chillax (Indian Type Foundry) nos títulos, SF Rounded no corpo |
| Dependências externas | nenhuma |

## Arquitetura

```
HaruFit/
├── HaruFitApp.swift   # ponto de entrada; registra as fontes Chillax
├── Model/             # BreathingTechnique, SessionRecord
├── View/              # telas: Home, Player, SessionEnding, History, Settings, NamePrompt
├── Components/        # design system e componentes reutilizáveis
└── Util/              # stores e managers (estado, áudio, Saúde, notificações)
website/               # página estática com Política de Privacidade e Termos (EN/pt-BR)
```

- **Modelo** ([`Model/`](HaruFit/Model)): [`BreathingTechnique`](HaruFit/Model/BreathingTechnique.swift) descreve cada técnica (durações das quatro fases, ciclos padrão, imagem) e gera o `SessionDetails` que alimenta a sessão. [`SessionRecord`](HaruFit/Model/SessionRecord.swift) é uma sessão concluída, `Codable`, com técnica, ciclos e duração real.
- **Estado** ([`Util/`](HaruFit/Util)): stores `ObservableObject` com instância compartilhada, cada uma dona de um assunto e persistindo em `UserDefaults`:
  - [`StreakStore`](HaruFit/Util/StreakStore.swift): sessões, dias concluídos, sequência atual e recorde, grade do mês e totais por técnica.
  - [`ReminderStore`](HaruFit/Util/ReminderStore.swift): lembrete diário e a notificação pendente que o sustenta.
  - [`AmbientSoundStore`](HaruFit/Util/AmbientSoundStore.swift): liga e desliga a trilha da tela inicial.
  - [`UserProfileStore`](HaruFit/Util/UserProfileStore.swift): apelido e saudação.
- **Serviços**: [`SessionAudioManager`](HaruFit/Util/SessionAudioManager.swift) é o relógio da sessão (máquina de estados inspira → segura → expira → descansa, com callbacks por segundo, por fase e ao terminar); [`AudioManager`](HaruFit/Util/AudioManager.swift) toca trilha, efeitos e sinais de respiração; [`HealthKitManager`](HaruFit/Util/HealthKitManager.swift) grava as sessões no Saúde.
- **Design system** ([`Components/`](HaruFit/Components)): paleta em [`Palette`](HaruFit/Components/Palette.swift); a superfície "adesivo" ([`StickerSurface`](HaruFit/Components/StickerSurface.swift): contorno fino, sombra interna, sombra projetada e brilho opcional) é a base de cartões, botões, do botão de fechar ([`CloseButton`](HaruFit/Components/CloseButton.swift)), do seletor de hora ([`HaruTimePicker`](HaruFit/Components/HaruTimePicker.swift)) e do interruptor ([`HaruToggleStyle`](HaruFit/Components/HaruToggleStyle.swift)). Também ficam aqui o círculo da sessão ([`InvertedCircleView`](HaruFit/Components/InvertedCircleView.swift)), o texto com efeito de máquina de escrever ([`Typewriter`](HaruFit/Components/Typewriter.swift)), o fundo listrado e o esmaecimento das bordas de rolagem.

## Decisões técnicas

- **A animação segue o relógio da sessão.** O `SessionAudioManager` avança as fases com um `DispatchSourceTimer` de 1 s e avisa cada troca de fase. A tela responde animando o círculo com a mesma duração da fase (cresce na inspiração, encolhe e esmaece na expiração, fica parado nas pausas) e o `AudioManager` toca o sinal correspondente, com fade out pouco antes da fase seguinte. Um único relógio mantém imagem e som no mesmo compasso.
- **Players de áudio separados por papel.** Trilha, sinais de respiração e efeitos de botão usam players diferentes, para que um toque rápido não corte o sinal da sessão. Cada efeito de botão ganha o próprio player, então toques seguidos se sobrepõem em vez de se interromperem. O fade da trilha pode ser cancelado, e ela não volta a tocar sozinha ao reabrir o app se tiver sido desligada.
- **Círculo como recorte.** [`InvertedCircleView`](HaruFit/Components/InvertedCircleView.swift) é uma camada branca com um círculo removido via `blendMode(.destinationOut)`, revelando o fundo por baixo em vez de desenhar um círculo por cima.
- **Saúde é um extra, nunca um requisito.** As sessões são sempre salvas localmente. A gravação no Saúde só acontece com permissão concedida e falha em silêncio caso contrário; o app só pede a permissão uma vez.
- **Layout pensado em proporções de iPhone.** [`AdaptiveLayout`](HaruFit/Components/AdaptiveLayout.swift) deixa o conteúdo ocupar toda a largura em telas compactas e o limita à caixa de referência (393 × 852 pt) em janelas mais largas, como o modo de compatibilidade do iPad. O círculo da sessão também encolhe em telas estreitas para caber junto dos botões de ciclo.

## Como rodar

**Requisitos:** macOS com Xcode 26 ou superior (o ícone usa o formato do Icon Composer) e um simulador ou iPhone com iOS 18.6+.

1. Clone o repositório e abra `HaruFit.xcodeproj`.
2. Selecione o scheme **HaruFit** e um simulador de iPhone.
3. Rode com `Cmd + R`.

Para rodar em um aparelho físico, em **Signing & Capabilities** troque o Team para o seu e, se necessário, o bundle identifier (`dev.netho.HaruFit`). O target usa a capability **HealthKit** ([`HaruFit.entitlements`](HaruFit/HaruFit.entitlements)), que exige um perfil de provisionamento com ela habilitada.

As sessões gravadas no Saúde podem ser conferidas no app Saúde, em Atenção Plena. Lembretes e trilha ambiente podem ser testados pela tela de ajustes.

O site com a Política de Privacidade e os Termos de Uso fica em [`website/`](website); veja [`website/README.md`](website/README.md) para pré-visualizar e publicar.

<!-- TODO: licença do projeto (não há arquivo LICENSE). As fontes Chillax são da Indian Type Foundry e têm licença própria. -->

---

<div align="center">

Feito por [Angelo Andrioli](https://github.com/angelonetho)

</div>
