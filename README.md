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
