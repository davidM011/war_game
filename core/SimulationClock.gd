extends RefCounted

var speed:int = 1
var steps:int = 0
var pending:float = 0.0
const DT := 0.05

func stamp() -> String:
	var minutes:int = floori(steps*DT*24)
	return "DIA %02d   %02d:%02d" % [floori(minutes/1440.0)+1,floori(minutes/60.0)%24,minutes%60]
