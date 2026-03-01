# PACTE - Guide de développement

## Prérequis

- macOS 14+
- Xcode 15+
- Go 1.22.3+ (`brew install go`)
- Clone du repo Go `vjeantet/alpaca` côte à côte :
  ```bash
  git clone https://github.com/vjeantet/alpaca.git
  ```
- Variable d'environnement pointant vers le repo Go :
  ```bash
  export ALPACA_SRC_DIR=~/workspace/github.com/vjeantet/alpaca
  ```

## Lancer l'application

### Via Xcode

```bash
open PACTE.xcodeproj
```

Avant de lancer, configurer la variable d'environnement `ALPACA_SRC_DIR` dans le scheme (Product > Scheme > Edit Scheme > Run > Arguments > Environment Variables).

Puis `Cmd+R`. Le "Run Script" build phase compile le binaire Go depuis le repo externe et l'intègre dans le bundle.

Alternativement, si vous avez un binaire Go pré-compilé, utilisez `ALPACA_BINARY` à la place de `ALPACA_SRC_DIR`.

### Via le Makefile

```bash
export ALPACA_SRC_DIR=~/workspace/github.com/vjeantet/alpaca
make
```

Cela compile le binaire Go depuis le repo externe puis l'app Swift. L'application se trouve ensuite dans `build/Release/PACTE.app` :

```bash
open build/Release/PACTE.app
```

### Nettoyage

```bash
make clean
```

## Architecture

L'app SwiftUI lance le binaire Go en subprocess avec le flag `--json-logs`. Elle lit les logs JSON depuis stdout pour alimenter l'onglet Logging en temps réel.

- **Start** - l'app traduit sa config en flags CLI et lance le subprocess Go
- **Stop** - l'app envoie SIGTERM au subprocess
- **Config change** - nécessite un Stop + Start

Le binaire Go est copié dans `Contents/Resources/alpaca` dans le bundle de l'application.

Le code Go est maintenu dans un repo séparé : [vjeantet/alpaca](https://github.com/vjeantet/alpaca).

## Structure

```
pacte/
  PACTE.xcodeproj/
  PACTE/
    PACTEApp.swift                    - Point d'entrée
    Assets.xcassets/                   - Icônes de l'application
    example.pac.txt                   - Fichier PAC d'exemple
    Models/
      ProxyConfig.swift               - Configuration du proxy (Codable)
      LogEntry.swift                  - Entrée de log JSON (Codable)
    Services/
      ProxyProcessManager.swift       - Gestion du subprocess Go
      ConfigManager.swift             - Lecture/écriture de la config locale
      KeychainManager.swift           - Accès au trousseau macOS
    Views/
      ContentView.swift               - TabView (General, Logging, About)
      GeneralTab.swift                - Formulaire de configuration + Start/Stop
      LoggingTab.swift                - Table de logs en temps réel
      AboutTab.swift                  - Informations sur l'app
    ViewModels/
      ProxyViewModel.swift            - ObservableObject central
```

La config de l'app est stockée dans `~/Library/Application Support/PACTE/config.json`.
