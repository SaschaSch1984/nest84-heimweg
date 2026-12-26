extends RefCounted

# Ortsdetails in lokalen Metern. Der Zellenversatz ist bereits in der Szene gesetzt.
var cell: Node3D

func piece(x:float,y:float,z:float,w:float,h:float,d:float,tint:String,angle:=0.0,near:=true):
	var group := cell.get_node("a12_detail" if near else "a12_bau")
	var mesh:MeshInstance3D = cell.part(group,Vector3(x-1792,y,z-1664),Vector3(w,h,d),tint)
	mesh.rotation_degrees.z=angle
	mesh.visibility_range_end=65 if near else 190
	var material:StandardMaterial3D=mesh.mesh.material
	material.roughness=.86
	if tint=="e7b952":
		material.metallic=.53
		material.roughness=.35
	if tint=="73c7c5":
		material.metallic=.25
		material.roughness=.19
	if tint=="ffe1a0":
		material.emission_enabled=true
		material.emission=Color("ffbd65")
		material.emission_energy_multiplier=.68

func house(x:float,y:float,z:float,w:float,h:float,d:float,roof:String):
	var front:=z+d*.5
	for side in [-1,1]:
		piece(x+side*w*.25,y+h+.78,z,w*.55,.29,d+.56,roof,-side*16.0,false)
		piece(x+side*(w*.5-.2),y+h*.5,front+.045,.24,h,.13,"59392c")
		piece(x+side*w*.31,y+2.07,front+.07,1.55,1.77,.11,"254555")
		for bar in [-1,0,1]:
			piece(x+side*w*.31+bar*.7,y+2.07,front+.15,.08,1.8,.09,"f1d6a6")
		piece(x+side*w*.31,y+2.06,front+.16,1.62,.1,.1,"f1d6a6")
	for i in range(5):
		piece(x,y+h+.15+i*.27,z,w*(1-i*.19),.29,d,"c88a58")
	piece(x,y+h+1.58,z,.35,.26,d+.5,"53382e")
	piece(x,y+1.25,front+.08,1.65,2.5,.13,"255654")
	piece(x+.55,y+1.1,front+.18,.12,.12,.12,"e7b952")
	piece(x,y+2.64,front+.21,2.3,.17,.45,"543b2c")
	piece(x,y+.3,front+.07,w,.6,.1,"685f55")

func populate(owner_cell:Node3D):
	cell=owner_cell
	match cell.name:
		"a12_134_30":
			house(-492,11,-2066,12,6,9,"37566b")
			house(-486,11,-2053,10,4,8,"903f32")
			for i in range(5):
				piece(-492,11.035,-2061+i*1.5,2.1,.045,1.32,"b98a5d")
		"a12_133_31":
			house(-523,11,-2009,10,4,8,"476675")
		"a12_133_30":
			for x in [-554,-546,-538]:
				for z in [-2088,-2080,-2072]:
					piece(x,15.26,z,2.56,1.04,2.4,"698d45")
					for i in range(4):
						piece(x-1.08+i*.71,14.2+sin(i*4.0)*.42,z+1.52,.23,.26,.23,"c4562c")
			for x in [-551,-544,-537]:
				for i in range(9):
					piece(x-2+i*.5,12,-2054.45,.035,1.95,.05,"e1c394",12)
				for i in range(4):
					piece(x,11.28+i*.45,-2054.4,4.8,.035,.05,"e1c394")
		"a12_135_52":
			house(-157,6,3443,11,6,10,"7e3e34")
			house(-103,6,3480,9,4,14,"365b64")
			for x in [-136,-132,-124,-120]:
				piece(x,8.5,3449.56,.33,5,.16,"63382a")
				piece(x,9.22,3449.8,.33,.56,.33,"ffe1a0")
				piece(x,9.55,3449.8,.52,.11,.49,"303932")
			piece(-128,10.42,3449.58,18.6,1.16,.26,"1d4547",0,false)
			piece(-128,11.15,3449,19.7,.34,2.25,"9b4936",0,false)
			for i in range(5):
				piece(-128,6.025,3450-i*2,3.7,.035,1.76,"baaa8c")
			piece(-128,7.225,3439,1.94,.045,.81,"ead5a1")
			piece(-126.4,7.36,3439,.32,.32,.32,"7c2e26")
			for x in [-135,-121]:
				for y in [7.2,8.4,9.6]:
					piece(x,y,3433.78,2.7,.12,.55,"704735")
					for i in range(6):
						piece(x-1+i*.38,y+.42,3433.8,.27,.72,.37,"41686a" if i%2 else "a46039")
		"a12_130_61","a12_131_61":
			var side:=1 if cell.name=="a12_131_61" else -1
			for i in range(4):
				piece(-1280+side*(1.15+2*i),12.25+.27*(i%2),5781,1.8,.66,3.9,"897865",side*7)
			for i in range(5):
				piece(-1280+side*11,9.44+i*.57,5776,2.1,.09,2.1,"455f5a")
			piece(-1280+side*11,12.25 if side<0 else 16.25,5776,2.3,.5,2.3,"73c7c5")
			for i in range(3):
				piece(-1280+side*(8-i*.62),12.68+i*1.07,5781,1.84,1.12,2.7,"637976",-side*13)
			if side==1:
				for x in [-1210,-1206]:
					piece(x,12.26,5766,1.58,.52,1.58,"73c7c5")
				piece(-1040,4.2,5842,1.6,.44,1.6,"73c7c5")
		"a12_143_45":
			for x in [29,35,41,47,53,59]:
				for z in [5.3,10.7]:
					piece(1792+x+.5,1.69,1664+z,.51,.12,.51,"d8bf82")
			for y in [2.94,4.21,5.39]:
				piece(1873,y,1694,1.52,.13,1.52,"293f43")
			piece(1873,4.8,1694,1.025,1.02,1.025,"ffe1a0")
			for s in [-1,1]:
				piece(1873+s*.54,4.8,1694,.075,1.16,1.12,"3e4541")
			piece(1817,1.84,1666,1.49,.1,1.49,"665d50")
			piece(1807.7,2.29,1652.6,.32,.08,.28,"a64033")
