# Configuracao Google Play e AdMob — WORLD LEGENDS

## Google Play: envio automatizado para teste interno

O workflow `.github/workflows/google-play-internal.yml` foi preparado para gerar um Android App Bundle (AAB) assinado e enviar somente para a faixa **Internal testing**. Ele e manual (`workflow_dispatch`) e nao publica em producao.

Antes de executar, o responsavel precisa:

1. Criar e verificar uma conta Google Play Console.
2. Criar o aplicativo com o identificador exato `com.worldlegends.game`.
3. Ativar a Google Play Developer API no projeto Google Cloud.
4. Criar uma conta de servico, conceder a ela permissao de gerenciamento de lancamentos de teste no app e gerar uma chave JSON.
5. Criar uma chave de assinatura Android (keystore de release) e guardar uma copia offline segura. Perder essa chave pode impedir atualizacoes futuras, dependendo da configuracao de Play App Signing.

## GitHub Actions Secrets obrigatorios

No repositorio, abrir **Settings → Secrets and variables → Actions → New repository secret** e cadastrar:

| Nome | Conteudo |
|---|---|
| `PLAY_SERVICE_ACCOUNT_JSON` | Conteudo integral do arquivo JSON da conta de servico Google |
| `ANDROID_KEYSTORE_BASE64` | Keystore de release codificado em Base64 |
| `ANDROID_KEYSTORE_PASSWORD` | Senha do keystore |
| `ANDROID_KEY_ALIAS` | Alias da chave |
| `ANDROID_KEY_PASSWORD` | Senha da chave |

Nunca inserir estes valores em arquivos versionados, issues, mensagens ou logs. Nao enviar o keystore para o repositorio.

Quando todos estiverem cadastrados e o app criado no Play Console, abrir **Actions → WORLD LEGENDS - Google Play Internal Testing → Run workflow**.

## AdMob: configuracao ainda pendente

O prototipo atual tem apenas botoes/avisos de monetizacao. O SDK/plugin AdMob para Godot ainda nao foi integrado; portanto, nao ha anuncios reais nem receita ativa.

Depois de criar a conta AdMob e cadastrar o app Android:

- Guardar o App ID do AdMob e o ID da unidade de anuncio recompensado.
- Integrar um plugin Android compativel com Godot 4.4.1 e validar o callback de recompensa.
- Usar IDs de teste durante o desenvolvimento.
- Nao liberar moedas por um simples clique: creditar somente apos callback de recompensa validado pelo SDK.
- Configurar consentimento e privacidade antes de disponibilizar anuncios reais.

Os IDs do AdMob nao substituem o SDK/plugin. Nao existe uma integracao funcional apenas por cadastrar Secrets.

## Limites de seguranca e publicacao

- O workflow envia somente para **teste interno**.
- Nao existe etapa automatica de producao; a publicacao publica deve continuar dependendo de aprovacao humana.
- A carteira local do prototipo pode ser adulterada. Antes de vender moedas, VIP ou passe, implementar validacao de compra e direitos no servidor.
- A primeira publicacao pode exigir verificacoes, testes e requisitos adicionais impostos pelo Google Play Console.
