extends Node
## Camada de economia do prototipo. Compras reais e anuncios dependem de SDKs oficiais.

signal wallet_changed(new_balance: int)
signal notice(message: String)

var coins: int = 250
var owned_items: Array[String] = []
var vip_active: bool = false
var season_pass_active: bool = false

const GOLD_PAINT_COST := 100

func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	coins += amount
	wallet_changed.emit(coins)

func buy_gold_paint_with_coins() -> bool:
	if "gold_paint" in owned_items:
		notice.emit("A pintura dourada ja pertence a voce.")
		return false
	if coins < GOLD_PAINT_COST:
		notice.emit("Moedas insuficientes. Ganhe mais moedas jogando.")
		return false
	coins -= GOLD_PAINT_COST
	owned_items.append("gold_paint")
	wallet_changed.emit(coins)
	notice.emit("Pintura dourada desbloqueada!")
	return true

func request_rewarded_ad() -> void:
	## Nao concede recompensa aqui. Somente o callback validado do SDK pode chamar grant_verified_ad_reward.
	notice.emit("Anuncios recompensados ainda nao conectados. A recompensa so sera liberada apos validacao do AdMob.")

func grant_verified_ad_reward(reward_amount: int) -> void:
	## Chamar exclusivamente apos callback de recompensa verificado pelo SDK de anuncios.
	if reward_amount > 0:
		add_coins(reward_amount)
		notice.emit("Anuncio validado: +%d moedas." % reward_amount)

func purchase_vip() -> void:
	notice.emit("VIP: conectar Google Play Billing antes de aceitar pagamentos.")

func purchase_season_pass() -> void:
	notice.emit("Passe de temporada: conectar Google Play Billing antes de aceitar pagamentos.")
