extends RefCounted
## One civic budget in copper. No player wallet, quest, combat or encounter calls.
## Only letters delivered by the previous evening may inform today's decisions.
const WATCH=1
const HOSPICE=2
const MARKET=5
const WINDOW=7

func read(raw,day):
	var c={"v":1,"cash":36,"balance":0,"risk":0,"quiet":day+7,"escort":0,
		"blocked":0,"fair":0,"guests":0,"origin":-1,"leave":0,"welcome":day+7,
		"raids":0,"saved":0,"hosted":0,"repairs":0,"work":day+2,"site":-1,
		"plan":"Die Gilden zahlen morgen den ersten Beitrag ein.","news":[]}
	if not raw is Dictionary or raw.get("v")!=1:return c
	for k in c:
		if not raw.get(k) is int:continue
		match k:
			"cash":c[k]=clampi(raw[k],0,999)
			"balance":c[k]=clampi(raw[k],-999,999)
			"risk":c[k]=clampi(raw[k],0,100)
			"site":c[k]=clampi(raw[k],-1,5)
			"guests":c[k]=clampi(raw[k],0,8)
			"origin":c[k]=clampi(raw[k],-1,11)
			"raids","saved","hosted","repairs":c[k]=clampi(raw[k],0,day*8)
			"quiet","escort","blocked","fair","leave","welcome","work":
				c[k]=clampi(raw[k],0,day+30)
	if raw.get("news") is Array:
		for entry in raw.news.slice(0,WINDOW):
			if entry is String:c.news.append(entry.left(112))
	if raw.get("plan") is String:c.plan=raw.plan.left(100)
	if c.origin<0 or c.guests==0 or c.leave<=day:
		c.guests=0
		c.origin=-1
	return c

func freight(a):
	var c=a.d.get("council812",{})
	if c.is_empty():return 0
	if a.d.last<c.blocked:return 15
	if a.d.last<c.fair:return -10
	return 0

func _note(a,text):
	var c=a.d.council812
	c.news.push_front("Tag %d   ·   "%a.d.last+text)
	if c.news.size()>WINDOW:c.news.pop_back()
	a._log(text)

func _letter(a,kind,title,text,via):
	if a.g.s.day==a.d.last:
		a.g.realms.civic_post(kind,title,text,via)

func _roll(a,salt,n):
	return posmod(hash([a.g.realms.d.seed,a.d.last,"Aurecanto",salt]),n)

func _shelter(a,route,war):
	var c=a.d.council812
	var day=a.d.last
	var r=a.g.realms
	if c.guests>0:
		var peace=r.d.known.war[c.origin]<0
		if peace or day>=c.leave:
			var line="Nach dem Frieden kehren %d Gäste heim."%c.guests if peace else "%d Gäste reisen mit einem Geleit weiter."%c.guests
			_note(a,line)
			c.guests=0
			c.origin=-1
			c.welcome=day+9
			a.dirty=true
	if c.guests==0 and day>=c.welcome and war:
		c.guests=2+_roll(a,17,5)
		c.origin=route
		c.hosted+=c.guests
		c.leave=day+9
		a.dirty=true
		var place=r.DATIVE[route]
		_note(a,"%d Menschen aus %s finden Schutz."%[c.guests,place])
		_letter(a,"shelter","Zelte am Kräuterhaus","Mit dem Handelszug aus %s sind %d Menschen vor dem Krieg geflohen. Das Brothaus teilt seine Vorräte. Die Stadtkasse bezahlt den Rest, solange das Geld reicht."%[place,c.guests],"Heilerinnen vom Auenweg")
	if c.guests==0:return
	# Always leave enough bread for the residents. Import missing rations.
	var need=(c.guests+1)/2
	if day==a.g.s.day:
		var stores=a.g.worldbook.d
		var meals=mini(need,maxi(0,stores.bread-15))
		stores.bread-=meals
		stores.supply=clampi(stores.bread/4,0,12)
		a.d.supplies=stores.supply
		need-=meals
	c.cash=maxi(0,c.cash-1-need)
	if day%3==0:
		a.d.sites[HOSPICE]=maxi(0,a.d.sites[HOSPICE]-maxi(1,4-a.bonus("health")))

func _road(a,war,pact):
	var day=a.d.last
	var c=a.d.council812
	var watch=a.bonus("safety")
	if day==c.blocked:
		_note(a,"Der Südweg ist frei. Die Frachtzulage entfällt.")
		a.dirty=true
	if day==c.fair:a.dirty=true
	var escort=day<c.escort
	c.risk=0 if day<c.quiet else clampi(7-watch+4*int(war)-int(pact)-2*int(escort)+2*int(a.d.supplies<4),1,15)
	if _roll(a,31,100)>=c.risk:return false
	c.quiet=day+8
	c.raids+=1
	if _roll(a,32,100)<8+watch*10+int(escort)*18+int(pact)*6:
		c.saved+=1
		_note(a,"Die Wache vertreibt die Räuber vor der Brücke.")
		return false
	# The raid happens outside the walls. Missing wagons interrupt maintenance.
	c.site=[WATCH,MARKET,4,0][_roll(a,33,4)]
	var lost=mini(a.d.stock,4+_roll(a,34,6))
	var damage=mini(a.d.sites[c.site],13+_roll(a,35,12)-watch*2)
	a.d.stock-=lost
	a.d.sites[c.site]-=damage
	c.cash=maxi(0,c.cash-9)
	c.work=day+1
	c.blocked=day+4
	c.fair=0
	a.dirty=true
	c.plan="Die Wache sperrt den Südweg für unbegleitete Wagen."
	a.d.event="Banditen am Südweg   ·   %s −%d   ·   Material −%d"%[a.NAMES[c.site],damage,lost]
	_note(a,a.d.event)
	_letter(a,"raid","Überfall am Südweg","Banditen überfallen einen Wagen vor den Toren. Die Lieferung für das Viertel %s fällt aus. Bis einschließlich Tag %d kosten Einkäufe bei der Karawane 15 %% mehr. Die Stadtmauer hält."%[a.DISTRICTS[c.site],c.blocked-1],"Südwache von Aurecanto")
	return true

func _spend(a,war):
	var c=a.d.council812
	var day=a.d.last
	var site=c.site if c.site>=0 else a.d.sites.find(a.d.sites.min())
	var weak=a.d.sites[site]<62
	var emergency=c.site>=0
	var cost=14-a.bonus("craft")
	c.plan="Die Zünfte legen Kupfer für den nächsten Ausbau zurück."
	if day>=c.work and (weak or emergency) and a.d.workers>=4 and a.d.stock>=2 and c.cash>=cost:
		var gain=mini(100-a.d.sites[site],6+a.bonus("study")+int(c.guests>0))
		if gain>0:
			c.cash-=cost
			a.d.stock-=2
			a.d.sites[site]+=gain
			c.work=day+3
			c.repairs+=1
			c.plan="Bautrupp   ·   %s +%d für %d Kupfer"%[a.NAMES[site],gain,cost]
			_note(a,c.plan)
		if emergency:c.site=-1
	elif day>=c.escort and c.cash>=20 and (war or day<c.blocked or a.bonus("safety")<2):
		c.cash-=11
		c.escort=day+5
		c.plan="Die Gilde bezahlt fünf Tage Geleit für den Südweg."
		_note(a,c.plan)
	elif not war and day>=c.blocked and day%7==0 and c.cash>=35 and a.bonus("trade")>=2 and a.d.supplies>=5:
		c.cash-=18
		c.fair=day+2
		c.plan="Marktfest   ·   Der Handelshof übernimmt 10 % der Fracht."
		_note(a,c.plan)
		a.dirty=true

func dawn(a,day):
	var r=a.g.realms
	if r.d.is_empty():return
	var c=a.d.council812
	var before=c.cash
	var route=r.caravan_id(day)
	var war=r.d.known.war[route]>=0
	var pact=r.d.known.ally[route]>=0
	var tolls=1+a.d.workers/5+a.bonus("trade")+int(pact)
	if war or day<c.blocked:tolls=tolls/2
	c.cash=mini(999,c.cash+tolls)
	_shelter(a,route,war)
	if not _road(a,war,pact):_spend(a,war)
	c.balance=c.cash-before
