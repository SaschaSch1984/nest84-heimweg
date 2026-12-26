extends RefCounted
# Lokale Attrappe. Nur bereits gesehene Motive gelangen in die Ausgabe.
var bekannt := false
var aufnahme := ""
var zugang := ""

func a04_erkundet(datum, zustand):
	bekannt = true
	aufnahme = datum
	zugang = zustand

func a04_ansicht():
	if not bekannt:
		return {}
	return {"stockwerk":"Oberfläche", "aufnahmedatum":aufnahme,
		"motiv":["Kerbstamm","Unterstand"], "zugang":zugang}
