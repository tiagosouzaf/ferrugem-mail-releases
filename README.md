# Ferrugem Mail

Cliente de e-mail de desktop, com o layout de três painéis (pastas, lista de
mensagens e leitura) de quem vem do Outlook. Várias contas, login com a
Microsoft, Gmail, Yahoo, iCloud e qualquer IMAP/SMTP. Feito em Rust.

Este repositório guarda só os instaladores. A versão mais nova está sempre na
**[página de Releases](https://github.com/tiagosouzaf/ferrugem-mail-releases/releases/latest)**.

## Windows

1. Baixe o `Ferrugem-Mail-<versão>-x86_64.msi`.
2. Dê dois cliques nele. Ele instala só para você (não pede senha de
   administrador), cria atalhos no menu Iniciar e na Área de Trabalho e abre o
   app no fim.

O Windows SmartScreen pode avisar que o app é de um editor desconhecido,
porque ele não é assinado: clique em **Mais informações** e em **Executar
assim mesmo**. Para desinstalar: Configurações > Aplicativos > Ferrugem Mail.

Prefere não instalar? Baixe o `.zip`, extraia e abra o `ferrugem-mail.exe`.

## macOS (11 ou mais novo)

1. Baixe o `Ferrugem-Mail-<versão>-macos.dmg` e abra.
2. Arraste o **Ferrugem Mail** para a pasta **Aplicativos**.
3. Na primeira vez, clique com o botão direito no app e escolha **Abrir**
   (o app não é autenticado pela Apple, então o macOS pede essa confirmação
   uma vez). Se o macOS 15 não mostrar a opção, vá em Ajustes do Sistema >
   Privacidade e Segurança e clique em **Abrir Mesmo Assim**.

## Linux: um comando só (Arch, Omarchy, Ubuntu, Fedora...)

```sh
curl -fsSL https://raw.githubusercontent.com/tiagosouzaf/ferrugem-mail-releases/main/install.sh | bash
```

O [`install.sh`](install.sh) baixa a versão mais recente, confere o SHA-256 e
instala: no Ubuntu/Debian, o `.deb` (pede a senha); nas outras distribuições,
em `~/.local`, com atalho no menu de aplicativos e sem sudo. Rodar de novo
atualiza. Para remover: `... | bash -s -- --uninstall`.

À mão: no Ubuntu/Debian, `sudo apt install ./ferrugem-mail_<versão>_amd64.deb`;
nas outras, extraia o `.tar.gz` e rode `cp -r bin share ~/.local/` dentro da pasta.

Precisa da glibc 2.35 ou mais nova (Ubuntu 22.04, Debian 12, Fedora 36 ou
mais novos).

## Atualizar

O próprio app avisa quando sai uma versão nova, com uma faixa no topo da
janela: clique em **Atualizar agora** e ele baixa, confere o SHA-256, instala e
reabre sozinho. Pelo terminal: `ferrugem-mail --atualizar`.

## Problemas e sugestões

Abra uma [issue](https://github.com/tiagosouzaf/ferrugem-mail-releases/issues).
