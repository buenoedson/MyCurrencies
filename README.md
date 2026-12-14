# My Currencies Tracker

Addon para **World of Warcraft (Retail)** que monitora moedas, moedas ocultas e itens colecionáveis por expansão ou mapa atual em um quadro compacto na tela.

## Pré-requisitos

- **World of Warcraft Retail** `12.1.7` (`## Interface: 120107`)
- Nenhuma dependência externa ou biblioteca de terceiros é necessária.

## Instalação

1. Copie ou extraia a pasta `MyCurrencies` para:
   ```text
   World of Warcraft\_retail_\Interface\AddOns\MyCurrencies
   ```
2. Reinicie o jogo ou execute `/reload` no chat.

## Comandos e Uso

```text
/mycurrencies         Abre o painel de opções (atalhos: /mycur, /mc, /myc)
/mycurrencies toggle  Alterna a visibilidade do quadro na tela
/mycurrencies reset   Reseta o quadro para a posição central padrão
/mycurrencies version Exibe a versão carregada no chat (alias: ver)
```

- **Arrastar:** segure o botão esquerdo do mouse sobre o quadro ou ícones para reposicionar (salvo automaticamente em `MyCurrenciesDB.position`).
- **Configurar:** clique com o botão direito do mouse sobre o quadro ou ícones para abrir o painel de opções.

## Configurações e Recursos

A interface de configurações é uma janela standalone dark flat (com 4 abas laterais, arrastável pelo cabeçalho e fechável com `ESC`), independente dos templates visuais padrão da Blizzard, acessível por `/mc`, clique direito no HUD ou pelo botão **Abrir Configurações** no menu de AddOns do jogo:

- **Moedas:** busca em tempo real, botões *Marcar Todos* / *Desmarcar* sobre o filtro atual, acordeão expansível/recolhível por categoria e grid de 2 colunas com ícone e tooltip nativo do item/moeda.
- **Aparência & Filtros:**
  - **Layout do HUD:** sliders com campo numérico para **Tamanho do Ícone** (`16`–`64`), **Tamanho do Texto** (`8`–`24`) e **Colunas por Linha** (`1`–`20`).
  - **Regras de Exibição:** **Mostrar apenas em Áreas de Descanso**, **Mostrar apenas moedas da expansão do mapa atual** (ponte `Classic` ↔ `Cataclysm` + moedas neutras globais), **Mostrar apenas moedas da expansão atual** (mutuamente exclusivo com o filtro por mapa) e **Ocultar durante o combate**.
  - **Idioma (10 idiomas):** detecção automática (`enUS`, `ptBR`, `esES`/`esMX`, `frFR`, `deDE`, `itIT`, `ruRU`, `zhCN`, `zhTW`, `koKR`) com seleção manual (requer `/reload`).
- **Customizados:** adição por ID ou busca na mochila/*Reagent Bag* com seletor Item/Moeda, detecção automática de categoria de expansão e lista gerenciável para remoção individual.
- **Debug:** toggles do quadro flutuante de mapa e log de mapas não mapeados, diagnóstico ao vivo no painel e botões para imprimir informações/hierarquia no chat.

## Limitações Conhecidas

- **Painel bloqueado em combate:** a abertura das configurações é bloqueada durante o combate (`InCombatLockdown()`) para evitar erros de interface/taint.
- **Mudança de idioma:** exige `/reload` manual para reconstruir os rótulos já instanciados.
- **Moedas ocultas e cache de itens:** moedas não descobertas sem quantidade podem não ser exibidas; itens fora do cache local têm o nome resolvido assincronamente via `GET_ITEM_INFO_RECEIVED`.
- **Documentação de API 12.x na wiki:** as páginas dedicadas `Patch_12.x/API_changes` não estão indexadas com esse caminho em `warcraft.wiki.gg`; recomenda-se validar a janela standalone (`ConfigUI.lua`) in-game no cliente `12.1.7`.

## Estrutura do Projeto

```text
MyCurrencies/
├── Localization.lua    # Tabelas de tradução (10 idiomas) via namespace privado (ns.L)
├── MapData.lua         # Mapeamento hierárquico de mapas para expansões e chaves de localização
├── MyCurrencies.lua    # Motor de varredura C_CurrencyInfo, HUD, modo debug e comandos slash
├── ConfigUI.lua        # Janela standalone dark flat de configurações e atalho em Settings
├── MyCurrencies.toc    # Manifesto do addon (Interface 120107, SavedVariables: MyCurrenciesDB)
├── CHANGELOG.md        # Histórico de alterações técnicas e de API
└── README.md           # Documentação do projeto
```

**Versão Atual:** `2026.12.13.1` | **Compatibilidade:** WoW Retail `12.1.7` (`120107`)
