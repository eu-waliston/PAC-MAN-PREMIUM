# 🎮 PAC-MAN PREMIUM - Edição Especial

<img width="1536" height="1024" alt="Image" src="https://github.com/user-attachments/assets/ba363da1-0ad5-41e9-9e70-bc9a6e19f9c2" />

[![LÖVE](https://img.shields.io/badge/LÖVE-11.5-blue.svg)](https://love2d.org/)
[![Lua](https://img.shields.io/badge/Lua-5.3-blue.svg)](https://www.lua.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Made with Love](https://img.shields.io/badge/Made%20with-LÖVE-red.svg)](https://love2d.org/)

> Uma versão premium e aprimorada do clássico Pac-Man, com gráficos modernos, IA avançada, múltiplas áreas temáticas e sistemas inovadores de gameplay.

## ✨ Demonstração

<!-- Adicione um GIF ou vídeo do jogo aqui -->
![Gameplay Demo](demo.gif)

## 🎯 Características Principais

### 🎨 **Gráficos e Estilo**
- Sprites animados para Pac-Man (4 direções, 3 frames cada)
- Fantasmas com visuais únicos e expressões faciais
- 6 áreas temáticas com efeitos visuais dinâmicos:
  - 🔥 **Área do Fogo** - Chamas dançantes
  - 💧 **Área da Água** - Bolhas flutuantes
  - 🌳 **Área da Floresta** - Folhas caindo
  - ⚡ **Área Elétrica** - Faíscas pulsantes
  - 💎 **Área de Cristais** - Brilho iridescente
  - 🌟 **Portais Mágicos** - Teletransporte

### 🧠 **Inteligência Artificial Avançada**
Cada fantasma tem personalidade única e comportamento estratégico:

- 🔴 **Blinky (Perseguidor)** - Caça implacável, fica mais agressivo com o progresso
- 🩷 **Pinky (Emboscadora)** - Prediz seus movimentos e corta caminho
- 🩵 **Inky (Aleatório)** - Movimentação imprevisível e caótica
- 🧡 **Clyde (Patrulheiro)** - Alterna entre patrulha e perseguição

### 🎮 **Gameplay Inovador**

#### ✨ **Power-Ups e Bônus**
- ⭐ **Zonas de Bônus** - 4 áreas especiais (100-250 pontos)
- 🍎 **Itens Colecionáveis** - 5 tipos que spawnam aleatoriamente (100-500 pontos)
- 💥 **Paredes Destrutíveis** - Quebram durante o Power Mode
- 🌀 **Túneis de Teletransporte** - Travessia instantânea do mapa

#### 📊 **Sistema de Progressão**
- Efeitos visuais diferentes para cada área temática
- Sistema de pontuação diferenciado por área
- Power Mode com duração de 6 segundos
- Modo invencibilidade pós-morte (2 segundos)

### 🎵 **Áudio e Interface**
- Sistema de música dinâmica
- Efeitos sonoros para cada ação (comer, power-up, morte)
- Interface intuitiva com feedback visual
- Tela de início animada com sprites customizados

## 🚀 Como Executar

### Pré-requisitos
- [LÖVE 11.5+](https://love2d.org/) instalado
- Sistema operacional: Windows, macOS ou Linux

### Instalação

```bash
# Clone o repositório
git clone https://github.com/seu-usuario/pacman-premium.git

# Entre no diretório
cd pacman-premium

# Execute com LÖVE
love .
```

## 🏗️ Arquitetura do Projeto

```bash
pacman-premium/
├── main.lua           # Ponto de entrada principal
├── constants.lua      # Constantes globais
├── utils.lua         # Funções utilitárias
├── player.lua        # Classe do Pac-Man
├── ghost.lua         # Classe dos fantasmas (IA avançada)
├── maze.lua          # Gerenciamento do labirinto
├── audio.lua         # Sistema de áudio
├── screens.lua       # Gerenciador de telas
└── sprites/          # Recursos gráficos
    ├── right_1.png   # Sprites do Pac-Man
    ├── blinky.png    # Sprite do fantasma
    └── strawberry.png # Sprite do item
```


# 🎓 Conceitos Técnicos Implementados

## 🧮 Algoritmos
- Pathfinding baseado em Manhattan Distance

- Sistemas de decisão por máquina de estados

- Spawn preditivo de itens

- Movimento suave com interpolação de posição

## 🎨 Gráficos
- Renderização com blend modes

- Sistema de spritesheets

- Efeitos de animação procedural

- Iluminação dinâmica (overlay)

## 🧠 Game Design
- Curva de dificuldade progressiva

- Balanceamento de pontuação

- Sistema de recompensas variadas

- Feedback visual e sonoro

## 📈 Estatísticas do Jogo
- Total de pontos no mapa: ~240 pontos

- Power Pellets: 4 (50 pontos cada)

- Zonas de Bônus: 4 (100-250 pontos)

- Itens Especiais: 5 tipos (100-500 pontos)

- Número de fantasmas: 4 com IAs distintas

- Duração média da partida: 5-10 minutos

## 🛠️ Próximas Features Planejadas
- Sistema de salvamento de high score

- Níveis adicionais com dificuldade progressiva

- Power-ups especiais (speed, freeze, magnet)

- Modo multiplayer local

- Editor de mapas integrado

- Suporte a controles

- Conquistas e desafios

## 🤝 Contribuições
Contribuições são bem-vindas! Sinta-se à vontade para:

1. Fork o projeto

2. Crie sua feature branch (git checkout -b feature/AmazingFeature)

3. Commit suas mudanças (git commit -m 'Add some AmazingFeature')

4. Push para a branch (git push origin feature/AmazingFeature)

5. Abra um Pull Request

## 📝 Licença
Este projeto está sob a licença MIT. Veja o arquivo LICENSE para mais detalhes.

## 🙏 Agradecimentos

- LÖVE Framework - Pela incrível engine

- Comunidade Lua - Pelo suporte e documentação

- Clássico Pac-Man - Pela inspiração



- Link do Projeto: https://github.com/seu-usuario/pacman-premium

### ⭐️ Não esqueça de dar uma estrela no GitHub! ⭐️

### Desenvolvido com 💛 e LÖVE
