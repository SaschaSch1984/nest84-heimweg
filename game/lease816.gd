extends RefCounted
## Prepaid stays. The existing "house" flag continues to mean ownership only.
const Coins=preload("res://coins810.gd")
const PRICE=48*Coins.GOLD
const DAY_RATE=Coins.SILVER
const BOND=7*Coins.SILVER
const BED=120
const MAX_DAYS=90
var g
var _showing:=false
var _quote:Dictionary={}

func setup(game):
	g=game
	_showing=false
	_quote.clear()
	var s=g.s
	var old=s.get("lease816")
	s.lease816={"v":1,"home_end":0,"bond":0,"bed_end":0}
	if old is Dictionary and old.get("v")==1:
		var end=old.get("home_end")
		var paid=old.get("bond")
		var stay=old.get("bed_end")
		if stay is int and s.day<stay and stay<=s.day+MAX_DAYS:
			s.lease816.bed_end=stay
		if not s.house and end is int and end>=8 and end<=s.day+MAX_DAYS and paid is int and paid==BOND:
			s.lease816.home_end=end
			s.lease816.bond=BOND
			_settle()
	# Loading inside an expired or incomplete rental never grants the key.
	if s.room=="haus" and not home_access():
		s.room=""
		s.pos=s.origin if s.origin is Vector2 and s.origin.is_finite() else g.START
		s.goal="haus"

func bed()->bool:
	return g.s.lease816.bed_end>g.s.day

func renting()->bool:
	return not g.s.house and g.s.lease816.home_end>g.s.day

func home_access()->bool:
	return g.s.house or renting()

func may_enter()->bool:
	return _showing or home_access()

func title()->String:
	if g.s.house:return "Dein Stadthaus"
	if renting():
		var days=g.s.lease816.home_end-g.s.day
		return "Stadthaus · letzter Miettag" if days==1 else "Stadthaus · noch %d Tage"%days
	return "Stadthaus" if g.room!="haus" else "Stadthaus · Besichtigung"

func _clear_home():
	g.s.lease816.home_end=0
	g.s.lease816.bond=0

func _settle()->bool:
	var s=g.s
	if s.lease816.home_end<=0 or s.lease816.home_end>s.day:return false
	if s.coins>Coins.LIMIT-s.lease816.bond:return false
	s.coins+=s.lease816.bond
	_clear_home()
	return true

func dawn():
	var s=g.s
	if not s.has("lease816"):return
	if s.lease816.bed_end<=s.day:s.lease816.bed_end=0
	var returned=_settle()
	if g.room=="" and "haus" in g.npcs:g.npcs.haus.title=title()
	if returned:g.toast("Hausmiete abgelaufen · Kaution zurück · Lager bei der Gilde")
	elif s.lease816.home_end==s.day+1:g.toast("Letzter Miettag · Verlängern an der Haustür")

func _say(who:String,what:String,opts:Array):
	g.atlas.say(who,what,opts)

func _at_inn()->bool:
	return g.room=="taverne" and "innkeeper" in g.npcs and g.a.distance_to(g.npcs.innkeeper.p)<=3.15

func _at_door()->bool:
	return g.atlas.at_house()

func _can_sign()->bool:
	return _at_door() and not g.s.house and not g.s.done.is_empty() and (renting() or g.s.lease816.bond==0)

func _refund()->int:
	# Today's rent is earned. Return every unused full day and the bond.
	if not renting():return 0
	return g.s.lease816.bond+maxi(0,g.s.lease816.home_end-g.s.day-1)*DAY_RATE

func door():
	if not _at_door():return
	_quote.clear()
	var s=g.s
	if s.house:
		g.enter("haus")
		return
	if _settle():g.save_game()
	if not renting() and s.lease816.bond>0:
		_say("Kaution liegt bereit","Dein Geldbeutel ist voll. Schaffe Platz für die Erstattung und komm zur Tür zurück.",[["Weiter","close"]])
		return
	if renting():
		var until=s.lease816.home_end
		_say("Dein Mietschlüssel","Bezahlt bis einschließlich Tag %d. Die Kaution von %s liegt beim Hauswirt. Ohne Verlängerung erhältst du sie am Tag %d zurück. Dein Lager bleibt in der Gilde erreichbar."%[until-1,Coins.full(BOND),until],[["Eintreten","a:lease_enter"],["Verlängern","a:lease_terms"],["Kaufen","a:lease_offer"],["Kündigen","a:lease_cancel"]])
	elif s.done.is_empty():
		_say("Ein Schlüssel am roten Band","Mira bürgt nach dem ersten abgerechneten Gildenauftrag für dich. Rang F genügt. Schau dich ruhig schon um. Beim Wirt gibt es einen Schlafplatz für 30 Tage für %s."%Coins.full(BED),[["Zu Mira","walk:mira"],["Zur Taverne","walk:taverne"],["Besichtigen","a:lease_tour"],["Später","close"]])
	else:
		_say("Ein Schlüssel am roten Band","Das Stadthaus am Markt kostet %s. Zur Miete zahlst du 7 Silber pro Woche oder 30 Silber für 30 Tage und einmalig 7 Silber Kaution. Bett, Herd und Lager sind inklusive."%Coins.full(PRICE),[["Mieten","a:lease_terms"],["Kaufen","a:lease_offer"],["Besichtigen","a:lease_tour"],["Zur Taverne","walk:taverne"]])

func _terms():
	if not _can_sign():return
	var s=g.s
	var k=0 if renting() else BOND
	var note="Die Kaution liegt schon beim Hauswirt." if renting() else "Beim Einzug sind 7 Silber Kaution enthalten."
	var opts=[]
	var remaining=MAX_DAYS-maxi(0,s.lease816.home_end-s.day)
	if remaining>=7:opts.append(["7 Tage","a:lease_week"])
	if remaining>=30:opts.append(["30 Tage","a:lease_month"])
	opts.append(["Zurück","a:lease_door"])
	_say("Laufzeit wählen","7 Tage kosten jetzt %s, 30 Tage %s. %s Insgesamt kannst du bis zu 90 Tage im Voraus bezahlen. Die Miete endet automatisch."%[Coins.full(7*DAY_RATE+k),Coins.full(30*DAY_RATE+k),note],opts)

func inn_dialog(k):
	var s=g.s
	var detail="Eine Nacht kostet sechs Kupfer."
	if bed():detail="Dein Schlafplatz ist bis einschließlich Tag %d bezahlt."%(s.lease816.bed_end-1)
	var opts=[["Übernachten","a:sleep"]]
	if k=="innkeeper" and s.lease816.bed_end<=s.day+MAX_DAYS-30:
		opts.append(["Verlängern" if bed() else "30 Tage mieten","a:lease_bed"])
	elif k=="bed" and not bed():opts.append(["Zum Wirt","walk:innkeeper"])
	opts.append(["Weiter","close"])
	_say("Zur Laterne",detail+" Acht Stunden Schlaf füllen Leben und Mana auf. Ein fester Schlafplatz kostet beim Wirt %s für 30 Tage."%Coins.full(BED),opts)

func _arm(action:String,amount:int,who:String,line:String,label:String):
	var s=g.s
	var back="close" if action=="lease_pay_bed" else "a:lease_door"
	var opts=[]
	_quote.clear()
	if amount>s.coins:
		line+=" Dir fehlen %s."%Coins.full(amount-s.coins)
	elif amount<0 and s.coins>Coins.LIMIT+amount:
		line+=" Dein Geldbeutel ist voll."
	else:
		_quote={"action":action,"amount":amount,"day":s.day,"until":s.lease816.home_end,"bed":s.lease816.bed_end}
		opts.append([label,"a:"+action])
	opts.append(["Zurück",back])
	_say(who,line,opts)

func _offer(action):
	var s=g.s
	if action=="lease_bed":
		if not _at_inn():return
		var start=maxi(s.day,s.lease816.bed_end)
		if start+30>s.day+MAX_DAYS:return
		_arm("lease_pay_bed",BED,"Ein Bett in der Laterne","Für %s schläfst du von Tag %d bis einschließlich Tag %d in der Taverne. Keine Kaution, keine automatische Verlängerung. Der Wirt erstattet ungenutzte Tage nicht."%[Coins.full(BED),start,start+29],"Schlafplatz buchen")
		return
	if not _can_sign():return
	var credit=_refund()
	match action:
		"lease_offer":
			var price=PRICE-credit
			var line="Kaufpreis %s. "%Coins.full(PRICE)
			if credit:line+="Für Kaution und volle Miettage ab morgen werden %s angerechnet. "%Coins.full(credit)
			line+="Du zahlst jetzt %s. Das Haus bleibt dauerhaft deins."%Coins.full(price)
			_arm("buy_house",price,"Die Kaufurkunde",line,"Verbindlich kaufen")
		"lease_week","lease_month":
			var days=7 if action=="lease_week" else 30
			var start=maxi(s.day,s.lease816.home_end)
			if start+days>s.day+MAX_DAYS:return
			var bond=0 if renting() else BOND
			var amount=days*DAY_RATE+bond
			var line="Tag %d bis einschließlich Tag %d. Miete %s. "%[start,start+days-1,Coins.full(days*DAY_RATE)]
			line+=("Die Kaution ist bezahlt." if not bond else "Kaution %s."%Coins.full(bond))
			line+=" Heute fällig %s."%Coins.full(amount)
			_arm("lease_pay_"+str(days),amount,"Mietvertrag am Brückenmarkt",line,"Vertrag schließen")
		"lease_cancel":
			if not renting():return
			_arm("lease_end",-credit,"Schlüssel zurückgeben","Du gibst das Haus jetzt ab. Für Kaution und volle Miettage ab morgen erhältst du %s zurück. Auf deine Sachen kannst du in der Gildenhalle zugreifen."%Coins.full(credit),"Jetzt kündigen")

func _sign(action):
	var s=g.s
	if _quote.is_empty() or _quote.action!=action or _quote.day!=s.day or _quote.until!=s.lease816.home_end or _quote.bed!=s.lease816.bed_end:return
	var amount=_quote.amount
	_quote.clear()
	var is_bed=action=="lease_pay_bed"
	if (not _at_inn() if is_bed else not _can_sign()):return
	var old_money=s.coins
	var old_lease=s.lease816.duplicate()
	if action=="lease_end":
		if not renting() or amount!=-_refund() or s.coins>Coins.LIMIT+amount:return
		s.coins-=amount
		_clear_home()
	elif action=="buy_house":
		if amount!=PRICE-_refund() or not Coins.debit(s,amount):return
		_clear_home()
		s.house=true
	elif is_bed:
		if not Coins.debit(s,amount):return
		s.lease816.bed_end=maxi(s.day,s.lease816.bed_end)+30
	else:
		if not Coins.debit(s,amount):return
		s.lease816.home_end=maxi(s.day,s.lease816.home_end)+(7 if action=="lease_pay_7" else 30)
		s.lease816.bond=BOND
	if not g.save_game():
		s.coins=old_money
		s.lease816=old_lease
		if action=="buy_house":s.house=false
		_say("Vertrag nicht gespeichert","Die Buchung wurde zurückgenommen. Bitte versuche es erneut.",[["Weiter","close"]])
		return
	g.snd("loot")
	if is_bed:
		inn_dialog("innkeeper")
		return
	g.npcs.haus.title=title()
	if action=="lease_end":
		_say("Der Schlüssel hängt wieder am Band","Du hast %s zurückbekommen. Die Gilde bewahrt deine Sachen weiter auf."%Coins.full(-amount),[["Zur Gilde","walk:gilde"],["Weiter","close"]])
	elif action=="buy_house":
		g.enter("haus")
		_say("Der erste eigene Schlüssel","Die Dielen knarzen unter deinen Stiefeln. Dieses Haus gehört jetzt dir.",[["Zur Truhe","walk:chest"],["Umsehen","close"]])
	else:door()

func act(id):
	# A stale click, arbitrary action ID or a second tap cannot repeat a purchase.
	if g.menu!="dialog":return
	var offered=false
	for opt in g.story.options:
		if opt[1]=="a:"+id:offered=true
	if not offered:return
	match id:
		"lease_door":door()
		"lease_tour":
			if not _at_door() or home_access():return
			_showing=true
			g.enter("haus")
			_showing=false
			_say("Besichtigung","Sieh dir das Haus in Ruhe an. Bett, Herd und Lager stehen dir nach dem Einzug zur Verfügung. Den Vertrag schließt du draußen an der Haustür.",[["Umsehen","close"],["Zum Ausgang","walk:leave"]])
		"lease_enter":
			if _at_door() and renting():g.enter("haus")
		"lease_terms":_terms()
		"lease_week","lease_month","lease_offer","lease_cancel","lease_bed":_offer(id)
		"lease_pay_7","lease_pay_30","lease_end","buy_house","lease_pay_bed":_sign(id)
