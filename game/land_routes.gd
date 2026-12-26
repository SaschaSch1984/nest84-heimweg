extends RefCounted

const Windpass=preload("res://ost/osttor.gd")

## Each spoke leaves an existing stop. The outer loop crosses the river on
## four new bridges. Its vertices also drive the street mask and tree clearance.
const TRAILS=[
	[Vector2(-315,-336),Vector2(-325,-319),Vector2(-334,-316),Vector2(-343,-318),Vector2(-396,-378),Vector2(-465,-494),Vector2(-607,-539),Vector2(-750,-673),Vector2(-760,-674)],
	[Vector2(90,-373),Vector2(107,-387),Vector2(142,-448),Vector2(125,-545),Vector2(30,-640),Vector2(-14,-775),Vector2(18,-844)],
	[Vector2(367,-247),Vector2(377,-250),Vector2(393,-253),Vector2(470,-289),Vector2(475,-290),Vector2(519,-409),Vector2(642,-517),Vector2(686,-666),Vector2(747,-719)],
	[Vector2(402,85),Vector2(417,65),Vector2(441,63),Vector2(471,45),Vector2(586,66),Vector2(660,42),Vector2(660,-38),Vector2(714,-98),Vector2(809,-142),Vector2(828,-147)],
	[Vector2(301,325),Vector2(315,342),Vector2(359,368),Vector2(366,370),Vector2(414,401),Vector2(536,431),Vector2(617,555),Vector2(770,673),Vector2(788,676)],
	[Vector2(-44,359),Vector2(-31,456),Vector2(-97,553),Vector2(-46,696),Vector2(-19,736),Vector2(53,824),Vector2(56,840)],
	[Vector2(-358,348),Vector2(-358,361),Vector2(-438,484),Vector2(-541,552),Vector2(-633,674),Vector2(-729,734)],
	[Vector2(-343,137),Vector2(-357,153),Vector2(-362,156),Vector2(-369,154),Vector2(-406,125),Vector2(-443,94),Vector2(-548,105),Vector2(-638,167),Vector2(-736,180),Vector2(-821,148)],
	[Vector2(-760,-674),Vector2(-650,-728),Vector2(-547,-732),Vector2(-491,-731),Vector2(-348,-813),Vector2(-258,-799),Vector2(-75,-864),Vector2(18,-844)],
	[Vector2(18,-844),Vector2(153,-806),Vector2(288,-858),Vector2(449,-873),Vector2(537,-789),Vector2(671,-758),Vector2(747,-719)],
	[Vector2(747,-719),Vector2(762,-686),Vector2(801,-638),Vector2(803,-633),Vector2(804,-520),Vector2(864,-403),Vector2(876,-303),Vector2(835,-174),Vector2(831,-167),Vector2(828,-147)],
	[Vector2(828,-147),Vector2(880,-63),Vector2(880,53),Vector2(828,138),Vector2(869,258),Vector2(882,423),Vector2(797,522),Vector2(788,676)],
	[Vector2(788,676),Vector2(703,767),Vector2(583,804),Vector2(431,740),Vector2(302,783),Vector2(178,825),Vector2(56,840)],
	[Vector2(56,840),Vector2(-86,819),Vector2(-216,872),Vector2(-359,803),Vector2(-503,767),Vector2(-599,816),Vector2(-698,740),Vector2(-720,728),Vector2(-729,734)],
	[Vector2(-729,734),Vector2(-741,695),Vector2(-779,646),Vector2(-789,624),Vector2(-768,503),Vector2(-847,411),Vector2(-880,273),Vector2(-822,156),Vector2(-821,148)],
	[Vector2(-821,148),Vector2(-880,48),Vector2(-880,-31),Vector2(-836,-120),Vector2(-856,-258),Vector2(-781,-429),Vector2(-806,-557),Vector2(-760,-674)],
	[Vector2(-638,167),Vector2(-660,41),Vector2(-660,-57),Vector2(-604,-212),Vector2(-669,-370),Vector2(-606,-534),Vector2(-607,-539)],
	[Vector2(660,42),Vector2(678,141),Vector2(695,184),Vector2(629,286),Vector2(536,431)],
	[Vector2(-35,13),Vector2(-64,13),Vector2(-80,7),Vector2(-80,3)],
	[Vector2(45,12),Vector2(80,7),Vector2(80,3)],
	[Vector2(-80,7),Vector2(-80,39),Vector2(-57,39),Vector2(-57,52)],
	[Vector2(80,7),Vector2(80,44),Vector2(76,75),Vector2(73,77),Vector2(66,77),Vector2(63,71)],
	[Vector2(-34,-43),Vector2(-8,-43),Vector2(0,-45),Vector2(11,-43),Vector2(29,-40)],
	[Vector2(-80,7),Vector2(-80,-29),Vector2(-70,-58)],
	[Vector2(80,7),Vector2(80,-22),Vector2(62,-55)],
	# A 6 m way with clear shoulders. Keep the 2 m raster brush inside the heightfield.
	[Vector2(828,-147),Vector2(1020,-147)]
]

# Keep trees away from the roadside bollards. These lines lie OUTSIDE
# the six-metre carriageway and must not appear as paths on the map.
const WINDPASS_VERGES=[
	[Vector2(857,-152),Vector2(1020,-152)],
	[Vector2(857,-142),Vector2(1020,-142)]
]

## Mountain chain, copper plateau, high steppe, salt flats and orchards.
## Local terraces flatten the surface around the eight permanent structures.
static func height(x:float,z:float,edge:float)->float:
	var hill:=sin(x*.024+z*.017)*5.+cos(x*.037-z*.016)*4.+sin(z*.05+x*.006)*2.1
	var rolling:=cos(z*.017-x*.003)*7.+6.*sin(x*.019+z*.007)+hill
	var h:=18.+rolling
	var pad:Vector2
	var level:float
	if z< -474.:
		var crag:=1.-absf(sin(x*.013+z*.004)+.15*sin(z*.037))
		h+=smoothstep(474.,640.,-z)*(20.+13.*cos(z*.013-x*.017)+23.*crag*crag)
		if x< -380.:
			pad=Vector2(-760,-674)
			level=45.
		elif x>380.:
			pad=Vector2(747,-719)
			level=56.
		else:
			pad=Vector2(18,-844)
			level=69.
	elif z>449.:
		if x< -380.:
			pad=Vector2(-729,734)
			level=19.
		elif x>380.:
			pad=Vector2(788,676)
			level=5.
		else:
			pad=Vector2(56,840)
			level=13.
	else:
		if x<0.:
			pad=Vector2(-821,148)
			level=14.
		else:
			pad=Vector2(828,-147)
			level=21.
	if x>346. and z>280.:
		h=lerpf(h,7.+rolling*.32,smoothstep(346.,604.,x)*smoothstep(280.,555.,z))
	if x< -550.:
		h+=smoothstep(550.,789.,-x)*smoothstep(-570.,-290.,z)*(1.-smoothstep(280.,558.,z))*(13.+9.*sin(x*.061+z*.026))
	var ds:=pad.distance_squared_to(Vector2(x,z))
	if ds<98.*98.:h=lerpf(level,h,smoothstep(35.,98.,sqrt(ds)))
	h+=smoothstep(905.,1046.,edge)*(62.+13.*sin(x*.05+z*.063))
	if x>=828. and absf(z+147.)<78.:
		# A daylight cutting rather than a tunnel through the synthetic perimeter.
		var gap:=absf(z+147.)
		var ramp:=Windpass.height(x,clampf(z,-157.,-137.))
		var bevel:=lerpf(19.,76.,smoothstep(854.,970.,x))+sin(.089*x+z*.08)*1.6
		h=lerpf(ramp,h,smoothstep(10.,bevel,gap))
	return maxf(.4,h)*smoothstep(11.,74.,absf(z-22.))

static func color(x:float,z:float,h:float,road:float)->Color:
	var warmth:=.5+.23*sin(x*.132+z*.107)+.17*cos(z*.079-x*.064)
	var hue:=Color("648b47").lerp(Color("acbe67"),warmth)
	hue=hue.lerp(Color("497a6a"),1.-smoothstep(-630.,-310.,z))
	if x>346. and z>280.:
		hue=hue.lerp(Color("d3c28b").lerp(Color("eadfc2"),warmth),smoothstep(346.,618.,x)*smoothstep(280.,601.,z))
	if x< -440.:
		hue=hue.lerp(Color("a85434").lerp(Color("db9758"),warmth),smoothstep(440.,712.,-x)*smoothstep(-548.,-118.,z))
	elif z>510.:
		hue=hue.lerp(Color("c3b64c"),smoothstep(510.,770.,z)*(1.-smoothstep(256.,614.,x))*.58)
	if h>29.:
		hue=hue.lerp(Color("757688"),smoothstep(29.,41.,h))
		hue=hue.lerp(Color("dfedf4"),smoothstep(39.,53.,h+sin(x*.34+z*.24)*2.))
	if x>=828. and absf(z+147.)<14.:
		# Taper the approach to a warm gravel track, not three separate tree masks.
		road=1.-smoothstep(2.95,4.25,absf(z+147.))
	return hue.lerp(Color("bf9461"),road)
