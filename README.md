# WORLD LEGENDS

Projeto de jogo 3D para Android, desenvolvido com Godot 4.

## Estado atual
- Repositorio inicializado.
- Automacao inicial do GitHub Actions adicionada em `.github/workflows/godot-ci.yml`.
- O pipeline verifica a presenca do projeto Godot e executa uma validacao headless quando `project.godot` estiver no repositorio.
- APK/AAB e publicacao na Google Play ainda nao estao configurados.

## Proximas etapas
1. Enviar os arquivos do projeto Godot (incluindo `project.godot`, cenas, scripts e assets).
2. Validar e corrigir o projeto no Godot.
3. Configurar exportacao Android e assinatura segura.
4. Configurar upload para a faixa de testes da Google Play.
5. Manter publicacao em producao bloqueada ate aprovacao manual do responsavel.

## Seguranca
Nunca coloque senhas, chaves privadas, arquivos keystore ou credenciais de conta de servico no repositorio. Esses dados devem ser configurados como GitHub Actions Secrets depois que a conta Play Console estiver pronta.


## Monetizacao preparada (prototipo)
- Carteira de moedas virtuais e recompensa por atividade de jogo.
- Loja interna com item cosmetico compravel usando moedas virtuais.
- Ponto de integracao para anuncios recompensados; a recompensa so pode ser concedida apos callback validado do SDK.
- Botoes informativos para VIP e passe de temporada; pagamentos reais permanecem bloqueados ate integrar Google Play Billing.
- Nenhum anuncio, pagamento ou compra real esta ativo neste momento.

## Antes de publicar
1. Integrar um plugin AdMob compativel com a versao Godot/Android e testar callbacks de anuncio recompensado.
2. Integrar Google Play Billing para produtos consumiveis, nao consumiveis e assinatura VIP.
3. Configurar IDs reais de produtos e unidades de anuncio no painel do desenvolvedor.
4. Implementar persistencia segura da carteira/inventario e validacao de compras no servidor.
5. Testar em faixa interna da Play Console; nunca usar IDs de producao em testes locais.


## Android
- Identificador do aplicativo: `com.worldlegends.game`.
- Preset de exportacao Android Debug APK em `export_presets.cfg`.
- Workflow de compilacao em `.github/workflows/android-apk.yml`; quando executado com sucesso, publica o APK como artefato do GitHub Actions por 14 dias.

## Estado real da monetizacao
- A carteira e o inventario do prototipo sao salvos localmente no dispositivo.
- Moedas locais e inventario podem ser adulterados; nao representam saldo comercial seguro.
- AdMob ainda nao esta integrado e nao ha anuncios reais sendo exibidos.
- Google Play Billing ainda nao esta integrado; VIP, passe e compras com dinheiro real estao desativados.
- Antes de lancar, implementar validacao de compra no servidor, restauracao de compras e politicas de privacidade/consentimento de anuncios.
