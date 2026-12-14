# My Currencies Tracker

## [2026.12.13.1]
| API/Evento antigo | Substituto ou ação | Patch | Fonte |
|---|---|---|---|
| Templates visuais da Blizzard (`MinimalSliderWithSteppersTemplate`, `WowStyle1DropdownTemplate`, `ScrollFrameTemplate`, `UICheckButtonTemplate`, `GameMenuButtonTemplate`, `InputBoxTemplate`, `SearchBoxTemplate`) | Substituídos por janela standalone dark flat em [ConfigUI.lua](file:///c:/Program%20Files%20%28x86%29/World%20of%20Warcraft/_retail_/Interface/AddOns/MyCurrencies/ConfigUI.lua) com 4 abas (`Moedas`, `Aparência & Filtros`, `Customizados`, `Debug`), sliders/toggles/dropdowns/scrollbar próprios e fechamento via `UISpecialFrames` (`ESC`) | 12.1.7 | https://warcraft.wiki.gg/wiki/UISpecialFrames |
| Painel único rolável em `MyCurrencies.lua` | Extraído para `ConfigUI.lua` com construção sob demanda, acordeão de categorias, grid de 2 colunas com ícones e tooltips (`GameTooltip`), controle de colunas (`1`–`20`), lista gerenciável de customizados e launcher leve em `Settings` | 12.1.7 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |

## [2026.12.05.4]
| API/Evento antigo | Substituto ou ação | Patch | Fonte |
|---|---|---|---|
| Filtros simultâneos `showOnlyCurrentExpansion` + `showOnlyMapExpansion` | Tornados mutuamente exclusivos em `UpdateDisplay()`, `CreateOptionsPanel()` e normalizados em `ADDON_LOADED` (impedindo interseção vazia quando ambos ou `autoFilterRegion` estavam ativos) | 12.1.7 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |
| `manualData` sem `orderIndex` e `maxPasses = 10` | Adicionados `isManual = true` e `orderIndex` sequencial em `manualData` (evitando quebra de categoria no `table.sort`) e aumentado `maxPasses` para `50` na expansão da árvore de moedas | 12.1.7 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |

## [2026.12.05.3]
| API/Evento antigo | Substituto ou ação | Patch | Fonte |
|---|---|---|---|
| `## Interface: 120105` | Atualizado para `120107` (Patch `12.1.7`); página dedicada `Patch_12.1.7/API_changes` ausente na wiki | 12.1.7 | https://warcraft.wiki.gg/wiki/TOC_format |

## [2026.12.05.2]
| API/Evento antigo | Substituto ou ação | Patch | Fonte |
|---|---|---|---|
| N/A (novo recurso) | Exibição da versão do `.toc` via `C_AddOns.GetAddOnMetadata(addonName, "Version")` no cabeçalho do painel de opções e via `/mc version` (`/mycurrencies version`, `/mc ver`) | 12.1.5 | https://warcraft.wiki.gg/wiki/API_C_AddOns.GetAddOnMetadata |

## [2026.12.05.1]
| API/Evento antigo | Substituto ou ação | Patch | Fonte |
|---|---|---|---|
| `UIDropDownMenuTemplate` / `UIDropDownMenu_*` | Migrado para `DropdownButton` + `WowStyle1DropdownTemplate` (`SetupMenu`, `CreateRadio`, `OverrideText`) | 11.0.0 | https://warcraft.wiki.gg/wiki/Patch_11.0.0/API_changes |
| `InterfaceOptions_AddCategory` / `InterfaceOptionsFrame_OpenToCategory` | Removidos fallbacks mortos; uso exclusivo da API `Settings` (`RegisterCanvasLayoutCategory`, `OpenToCategory`) | 11.0.0 | https://warcraft.wiki.gg/wiki/Patch_11.0.0/API_changes |
| `OptionsSliderTemplate` | Migrado para `MinimalSliderWithSteppersTemplate` + `Settings.CreateSliderOptions` e `RegisterCallback` | 11.0.0 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |
| `UIPanelScrollFrameTemplate` | Migrado para `ScrollFrameTemplate` | 10.1.0 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |
| `_G.MyCurrenciesL` (global) | Movido para namespace privado `ns.L` e removidas chaves/tabelas órfãs | 12.1.5 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |
| Lógica de UI, persistência e tradução | Corrigida closure de `typeDropdown`, removida gravação de chave numérica em `visibility` (colisão item/moeda) e `MyCurrenciesDB._loggedMaps`, extraídos handlers estáticos em `UpdateOptionsList`, adicionado `/mycurrencies` e completadas 11 chaves em `frFR`, `deDE`, `itIT`, `ruRU`, `zhCN`, `zhTW` e `koKR` | 12.1.5 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |

## [2026.11.01.2]
| API/Evento antigo | Substituto ou ação | Patch | Fonte |
|---|---|---|---|
| `RequestUpdateDisplay()` (ordem léxica) | Adicionada forward declaration de `UpdateDisplay` e reposicionada `RequestUpdateDisplay()` após a definição de `UpdateDisplay` | 12.1.5 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |

## [2026.11.01.1]
| API/Evento antigo | Substituto ou ação | Patch | Fonte |
|---|---|---|---|
| `GET_ITEM_INFO_RECEIVED` (irrestrito) | Filtrado com guarda $O(1)$ por ID de item pendente (`pendingItemQueries`) | 12.1.5 | https://warcraft.wiki.gg/wiki/GET_ITEM_INFO_RECEIVED |
| `CURRENCY_DISPLAY_UPDATE` (`LoadGameCurrencies`) | Removida reinicialização da árvore de moedas; aciona apenas `RequestUpdateDisplay()` | 12.1.5 | https://warcraft.wiki.gg/wiki/CURRENCY_DISPLAY_UPDATE |
| Concatenações de string no laço de renderização | Precomputação de chaves `data.key` no carregamento da base | 12.1.5 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |
| `UpdateDebugDisplay` closures | Handlers estáticos de `OnEnter`/`OnLeave` atribuídos uma vez em `CreateDebugFrame` | 12.1.5 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |
| Disparos síncronos imediatos de renderização | Debounce de 50ms (`RequestUpdateDisplay`) consolidando múltiplos eventos | 12.1.5 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |
| Coleta de lixo pós-inicialização | Chamada pontual de `collectgarbage("collect")` após inicialização e mutação de itens | 12.1.5 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |

## [2026.10.13.1]
| API/Evento antigo | Substituto ou ação | Patch | Fonte |
|---|---|---|---|
| `## Interface: 120100` | Atualizado para `120105` | 12.1.5 | https://warcraft.wiki.gg/wiki/TOC_format |
| APIs `C_CurrencyInfo.*`, `C_Item.*`, `C_Container.*`, `C_Map.*` | Auditadas e validadas; total conformidade com o runtime 12.1.5 | 12.1.5 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |
| Restrições de Auras de Combate | Addon não consome dados de combate/auras; não afetado pelas restrições do Patch 12.1.5 | 12.1.5 | https://warcraft.wiki.gg/wiki/World_of_Warcraft_API |

## [v2026.09.15.1](https://github.com/buenoedson/MyCurrencies/tree/v2026.09.15.1) (2026-09-15)
[Full Changelog](https://github.com/buenoedson/MyCurrencies/compare/v2026.09.04.1...v2026.09.15.1) 

- update  
- update  
