extends RefCounted
## The solo scoreboard: fewest turns first.

const KEEP := 10
const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]


## Adds a result and returns its place counting from 0, or -1 if it missed the board.
## A tie goes below the earlier result.
static func add(board: Array, turns: int, date: String, seconds := 0.0, name := "") -> int:
	var place := 0
	while place < board.size() and board[place].turns <= turns:
		place += 1
	if place >= KEEP:
		return -1
	board.insert(place, {"turns": turns, "date": date, "seconds": seconds, "name": name})
	board.resize(mini(board.size(), KEEP))
	return place


## The board as lines of place, name, turns, time and date.
static func as_rows(board: Array) -> Array:
	var rows := []
	for i in board.size():
		var seconds: float = board[i].get("seconds", 0.0)
		rows.append(["%d." % (i + 1), board[i].get("name", ""), "%d turns" % board[i].turns, clock(seconds) if seconds > 0.0 else "", board[i].date])
	return rows


static func clock(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]


static func today() -> String:
	var now := Time.get_date_dict_from_system()
	return "%d %s %d" % [now.day, MONTHS[now.month - 1], now.year]
