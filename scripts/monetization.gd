extends Node
## Economia local do prototipo. Nunca usar esta carteira como prova de compra real.

signal wallet_changed(new_balance: int)
signal notice(message: String)

const SAVE_PATH := "user://world_legends_economy.cfg"
const GOLD_PAINT_COST := 100

var coins: int = 250
var owned_items: Array[String] = []
var vip_active: bool = false
var season_pass_active: bool = false

func _ready() -> void:
	load_economy()

func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	coins += amount
	save_economy()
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
	save_economy()
	wallet_changed.emit(coins)
	notice.emit("Pintura dourada desbloqueada!")
	return true

func request_rewarded_ad() -> void:
	## Nao concede recompensa. O plugin AdMob deve validar o callback antes de grant_verified_ad_reward.
	notice.emit("Anuncios recompensados ainda nao conectados. Nenhuma recompensa foi creditada.")

func grant_verified_ad_reward(reward_amount: int) -> void:
	## Chamar exclusivamente apos callback de recompensa verificado pelo SDK.
	if reward_amount > 0:
		add_coins(reward_amount)
		notice.emit("Anuncio validado: +%d moedas." % reward_amount)

func purchase_vip() -> void:
	notice.emit("VIP indisponivel: integrar e validar Google Play Billing.")

func purchase_season_pass() -> void:
	notice.emit("Passe indisponivel: integrar e validar Google Play Billing.")

func save_economy() -> void:
	var config := ConfigFile.new()
	config.set_value("wallet", "coins", coins)
	config.set_value("inventory", "owned_items", owned_items)
	config.set_value("entitlements", "vip_active", vip_active)
	config.set_value("entitlements", "season_pass_active", season_pass_active)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Nao foi possivel salvar a economia local: %s" % error_string(error))

func load_economy() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error != OK:
		return
	coins = max(0, int(config.get_value("wallet", "coins", 250)))
	var saved_items: Variant = config.get_value("inventory", "owned_items", [])
	owned_items.clear()
	for item in saved_items:
		owned_items.append(str(item))
	vip_active = bool(config.get_value("entitlements", "vip_active", false))
	season_pass_active = bool(config.get_value("entitlements", "season_pass_active", false))
	wallet_changed.emit(coins)
