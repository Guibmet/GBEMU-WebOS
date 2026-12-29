# GB-EMU para LG webOS TV (5.0 ou mais novo, 2020+)

## Gerar o .ipk
**Pelo GitHub (sem instalar nada):** envie este projeto para um repositório seu, abra
Actions → "Build webOS IPK" → Run workflow e baixe o artefato `gbemu-webos-ipk`.

**No Linux/WSL:** com o emsdk ativado, cmake e Node instalados: `./build-webos.sh`

## Instalar na TV
1. Na TV, instale o app **Developer Mode**, entre com uma conta LG Developer e ative o
   Dev Mode Status e o Key Server.
2. No PC:

       npm i -g @webos-tools/cli
       ares-setup-device              # adicione a TV: IP, porta 9922, usuário prisoner, nome "tv"
       ares-novacom --device tv --getkey   # informe a passphrase mostrada na TV
       ares-install --device tv dist/*.ipk
       ares-launch --device tv com.gbemu.webos

A sessão do Developer Mode expira; renove-a no app da TV.

## ROMs
- Coloque arquivos `.gb`/`.gbc` em `roms/` antes de gerar o pacote (não publique ROMs comerciais).
- Ou rode `python3 tools/serve-roms.py` no PC e use no menu "Set ROM Server" e depois
  "Download ROMs (Wi-Fi)".
- Não há leitura de pendrive: apps web no webOS não têm esse acesso como no Tizen.

## Controles
| Controle LG | Game Boy |
|---|---|
| Setas | Direcional |
| OK | A |
| Vermelho / Play / Pause | B |
| Verde | SELECT |
| Amarelo | START |
| Voltar / Azul | Menu |

O menu também tem "Press START" e "Press SELECT". Para segurar botões, use um gamepad.
