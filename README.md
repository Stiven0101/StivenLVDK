<p align="center"><img src="bin/assets/logo.png" alt="StivenLarp" width="460"></p>

# StivenLarp

> [!IMPORTANT]
> **Para jogar, baixe o `StivenLarp-vX.Y.zip` em [Releases](https://github.com/Stiven0101/StivenLarpVI/releases/latest)**, na parte *Assets*.
> O botão verde **Code → Download ZIP** e o *Source code* trazem só o código-fonte, **sem o `larp.exe` e as DLLs**, e o jogo não abre.

**StivenLarp é um fork do [Larp (LarpCity)](https://github.com/larpcity/larp), adaptado para placas RTX 3000 (com o MFG Super Motion) e AMD (MVFG e FSR 3 FG).**

Traz um launcher próprio, em preto e rosa, onde você escolhe o gerador de quadros, o multiplicador e o console antes de jogar, e configurações já ajustadas para rodar liso em placas intermediárias.

> **Não inclui arquivos do jogo.** Você precisa da sua própria pasta do jogo (a que tem `game_scarlett_master.exe`).

## Download

Baixe o `.zip` em **[Releases](../../releases)**. É o pacote completo e pronto para jogar. Este repositório guarda só os arquivos de texto (launcher, scripts e configurações). Os binários (larp.exe e as DLLs da NVIDIA e da AMD) vão na Release.

## Como jogar

1. Extraia o `.zip` em qualquer pasta.
2. Abra **`StivenLarp Launcher.exe`**. Na primeira vez ele pede a pasta do jogo.
3. Escolha o gerador de quadros, o multiplicador e Series S ou X, e clique em **JOGAR**.
4. Na primeira abertura o jogo compila os shaders e cria a pasta `cache\`. Essa vez demora (cerca de 11 minutos numa RTX 3060, de 30 a 60 em PCs mais fracos) e engasga mais; depois fica normal. Atualizar para uma versão com `larp.exe` novo, como a v1.4, também refaz essa compilação uma vez.

### Atualizar sem baixar tudo de novo

Quem já tem uma versão anterior baixa só o **`StivenLarp-update-vX.Y.zip`** da Release (poucos KB), fecha o jogo e o launcher, e copia o conteúdo da pasta `copie-para-dentro-da-StivenLarp` para dentro da sua pasta StivenLarp, substituindo os arquivos. Saves, cache de shaders e a pasta do jogo continuam.

### Se algo der errado

O jogo grava `logs\play.log` a cada abertura. Mande esse arquivo para quem for te ajudar.

O Windows pode avisar na primeira vez, porque o `.exe` não tem assinatura digital. Clique em *Mais informações* e depois em *Executar assim mesmo*.

## Geradores de quadros

| Opção | Placas | Multiplicador |
|---|---|---|
| **MFG Super Motion** (recomendado): DLSS Frame Generation liberado pelo dlssg_sm86 | NVIDIA RTX 20 e 30 | 2x a 6x (3x recomendado) |
| &nbsp;&nbsp;Estilo *Fluidez alta, com imagem mais limpa* (recomendado) | Preset A (modelo completo), imagem mais definida | |
| &nbsp;&nbsp;Estilo *Fluidez Máxima* | Preset C (FG Lite), movimento mais liso | |
| **DLSS FG nativo**: Streamline da NVIDIA, sem mod | RTX 40 e 50 | RTX 50 até 6x, RTX 40 2x |
| **MVFG**: gerador do próprio Larp | qualquer placa | até 6x |
| **FSR 3 FG** | qualquer placa (AMD incluída) | 2x |

O launcher detecta a placa e desativa o que ela não suporta. Numa AMD, por exemplo, ele já abre no MVFG.

## Requisitos

- Windows 10 (2004 ou mais novo) ou Windows 11.
- Para o MFG Super Motion: NVIDIA RTX 20 ou 30, driver recente e **Agendamento de GPU acelerado por hardware ligado** (Configurações > Sistema > Vídeo > Gráficos, depois reinicie o PC). Sem ele a NVIDIA não liga o DLSS Frame Generation e o MFG Super Motion não carrega. O launcher avisa se estiver desligado.
- 16 GB de RAM funcionam, mas ficam no limite: feche navegador e Discord antes de jogar.

## O que muda em relação ao Larp

- Launcher gráfico (`bin/launcher.ps1`), aberto por `StivenLarp Launcher.exe` (fonte em `bin/assets/launcher-exe.cs`).
- Modos de frame generation em `bin/launch.ps1`: `-Sm86` (MFG Super Motion), `-NativeFg` (Streamline nativo) e `-Mvfg`.
- Configurações otimizadas em `data/7952987A/settings.ini` (1080p, upscaler em desempenho, LOD e grama 0.5, Reflex boost), com menos engasgos de shader e de RAM.
- Título da janela "StivenLarp (LarpCity v1.2.4)": o `larp.exe` da Release é o do [LarpCity v1.2.4](https://github.com/larpcity/larp/releases/tag/v1.2.4) com o patch de `tools/patch_title.js` (`node tools/patch_title.js larp.exe`). Fora o título, é o mesmo exe.
- "Restaurar padrão" no launcher, que volta as configurações do StivenLarp.

## Créditos

- **Larp (LarpCity)**, o projeto original, código aberto (GPL-3.0-or-later): <https://github.com/larpcity/larp>
- **MFG Super Motion / dlssg_sm86**, de sdli1995, licença MIT (`bin/sm86/licencas/`).
- **NVIDIA Streamline e DLSS**, da NVIDIA. **AMD FidelityFX (FSR)**, da AMD.

## Licença

GPL-3.0-or-later, a mesma do Larp (veja `LICENSE`). Os componentes de terceiros seguem as próprias licenças.

Projeto de fã, sem nenhuma ligação com a Rockstar Games ou a Take-Two Interactive.
