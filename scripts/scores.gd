extends RefCounted
## The solo scoreboard: fewest turns first.

const KEEP := 10
const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]


## Adds a result and returns its place counting from 0, or -1 if it missed the board.
## A tie goes below the earlier result.
static func add(board: Array, turns: int, date: String, seconds := 0.0) -> int:
	var place := 0
	while place < board.size() and board[place].turns <= turns:
		place += 1
	if place >= KEEP:
		return -1
	board.insert(place, {"turns": turns, "date": date, "seconds": seconds})
	board.resize(mini(board.size(), KEEP))
	return place


static func as_text(board: Array, newest := -1) -> String:
	if board.is_empty():
		return "No finished solo games yet."
	var lines: Array[String] = []
	for i in board.size():
		var line := "%d.   %d turns" % [i + 1, board[i].turns]
		if board[i].get("seconds", 0.0) > 0.0:
			line += "   -   " + clock(board[i].seconds)
		if board[i].date != "":
			line += "   -   " + board[i].date
		if i == newest:
			line += "   (new)"
		lines.append(line)
	return "\n".join(lines)


static func clock(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]


static func today() -> String:
	var now := Time.get_date_dict_from_system()
	return "%d %s %d" % [now.day, MONTHS[now.month - 1], now.year]
