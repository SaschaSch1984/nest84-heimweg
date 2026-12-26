extends RefCounted
## Monetary values stay in copper. No second balance, exchange rates, floats or save migration.
const SILVER := 100
const GOLD := SILVER * 100
const LIMIT := 9223372036854775807
# Example prices from Jorin and the estate office. Keep the market's daily rates separate.
const POTION := 12
const HORSE := 60
const ESTATE := 75 * GOLD
const METALS := ["Gold", "Silber", "Kupfer"]
const LETTERS := ["G", "S", "K"]

# Allow uncarried stacks too. Reject invalid or overflowing amounts before multiplication.
static func total(gold:int, silver:int, copper:int) -> int:
	if gold < 0 or silver < 0 or copper < 0:return -1
	if gold > (LIMIT - copper) / GOLD:return -1
	var sum := gold * GOLD + copper
	if silver > (LIMIT - sum) / SILVER:return -1
	return sum + silver * SILVER

static func split(value:int) -> Array[int]:
	if value < 0:return []
	return [value / GOLD, (value / SILVER) % SILVER, value % SILVER]

static func metal(value:int) -> int:
	return 0 if value >= GOLD else 1 if value >= SILVER else 2

static func affordable(value:int, cost:int) -> bool:
	return cost >= 0 and value >= cost

static func remaining(value:int, cost:int) -> int:
	return value - cost if affordable(value,cost) else -1

static func debit(state:Dictionary, cost:int) -> bool:
	if not state.get("coins") is int:return false
	var rest := remaining(state.coins, cost)
	if rest < 0:return false
	state.coins = rest
	return true

static func digits(value:int) -> String:
	var n := str(value)
	var pos := n.length()-3
	while pos > 0:
		n = n.insert(pos, ".")
		pos -= 3
	return n

static func _text(value:int, compact:bool) -> String:
	var parts := split(value)
	if parts.is_empty():return "—"
	var labels := PackedStringArray()
	for i in 3:
		if parts[i] > 0 or (i == 2 and value == 0):
			labels.append(digits(parts[i])+(" "+LETTERS[i] if compact else " "+METALS[i]))
	return " ".join(labels)

static func short(value:int) -> String:
	return _text(value, true)
static func full(value:int) -> String:
	return _text(value, false)
