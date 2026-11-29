# Presente: protótipo

Banco MySQL + API + sistema web em containers Docker. **Dados fictícios.** O celular com o leitor biométrico (app Presente Terminal) conversa com este computador pela rede.

Precisa de: Docker Desktop, Git e Chrome ou Edge. Na 1ª vez precisa de internet (cerca de 300 MB).

## 1. Subir os containers

```powershell
git clone ENDERECO-DO-REPOSITORIO presente-prototipo
cd presente-prototipo
docker compose up -d --build
```

## 2. Abrir no navegador

http://localhost:8080/web/ (senha de todos: `demo123`)

| Perfil | Login |
| --- | --- |
| Secretaria | `ADM-0001` |
| Professor | `PRF-0001` |
| Aluno | `20260214` |

## 3. Liberar o firewall do Windows (uma vez, PowerShell como administrador)

```powershell
New-NetFirewallRule -DisplayName "Presente 8080" -Direction Inbound -Action Allow -Protocol TCP -LocalPort 8080 -Profile Any
```

## 4. Descobrir o IP do computador

```powershell
ipconfig
```

Use o IPv4 do Wi-Fi ou Ethernet (não o vEthernet/WSL).

## 5. Ligar o celular

Na mesma rede do computador. No app, 5 toques em "Presente" no topo:

- Endereço: `http://IP-DO-COMPUTADOR:8080` (sem `/web/`)
- Identificador: `tablet-teste-sala12`
- Credencial: `terminal-sala12`

## 6. Cadastrar as digitais

O banco começa sem digitais. Leitor na USB do computador (porta "com"), no Chrome ou Edge: Secretaria > Cadastro biométrico > um aluno do 2º Ano A (menos Lucas, sem termo, e Nicole, inativa). Depois feche a aba e passe o leitor para o celular.

## 7. Fazer a chamada

Professor > Minhas turmas > "2º Ano A (teste: horário o dia todo)" > Iniciar chamada > encostar o dedo no leitor.

## 8. Outros comandos

| Para quê | Comando |
| --- | --- |
| Parar (guarda os dados) | `docker compose down` |
| Zerar (**apaga as digitais também**) | `docker compose down -v` |
| Atualizar | `git pull` e depois `docker compose up -d --build` |
| Ver se está de pé | `docker compose ps` |
| Ver erros | `docker compose logs --tail 50 api` (ou `banco`) |
| Porta 8080 ocupada | `$env:PORTA="8090"; docker compose up -d` (usar 8090 também no site, no app e no firewall) |
