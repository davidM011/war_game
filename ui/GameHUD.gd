extends CanvasLayer
const D = preload("res://data/GameDefs.gd")
const Army = preload("res://entities/ArmyStack.gd")
const Province = preload("res://map/Province.gd")
const GOLD := Color("f2ca83")
const PALE := Color("dad5bd")
const MINT := Color("b5e3bb")
var game:Node
var resources:Dictionary = {}
var speeds:Dictionary = {}
var actions:Dictionary = {}
var date:Label
var points:Label
var title:Label
var details:Label
var queue:Label
var progress:ColorRect
var split:Button
var roster:RichTextLabel
var note:Label
var stage:Label
var declare:Button
const PINE:=Color("202e29fa")
var panel:Panel
var local:Panel
var next_jobs:Label
var city_name:Label
var shortcuts:Array[Button]=[]
var tabs:Array[Button]=[]
var cities:Dictionary={}
var tab:int=0
var bar:ColorRect

static func rect(parent:Node,pos:Vector2,dim:Vector2,tint:Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = dim
	r.color = tint
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

static func label(parent:Node,pos:Vector2,caption:String,font:int=16,tint:Color=Color.WHITE) -> Label:
	var l := Label.new()
	l.position = pos
	l.text = caption
	l.add_theme_font_size_override("font_size",font)
	l.add_theme_color_override("font_color",tint)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

static func card(parent:Node,pos:Vector2,dim:Vector2,tint:Color,radius:int=14)->Panel:
	var p:=Panel.new()
	p.position=pos
	p.size=dim
	var s:=StyleBoxFlat.new()
	s.bg_color=tint
	s.set_corner_radius_all(radius)
	s.border_color=Color("edce8b40")
	s.set_border_width_all(1)
	s.shadow_color=Color("0d100f38")
	s.shadow_size=5
	p.add_theme_stylebox_override("panel",s)
	parent.add_child(p)
	return p

func badge(parent:Node,pos:Vector2)->void:
	for side:int in [-1,1]:
		for i:int in 3:
			var wing:=Polygon2D.new()
			parent.add_child(wing)
			wing.position=pos+Vector2(0,i*5-6)
			wing.scale.x=side
			wing.polygon=PackedVector2Array([Vector2(15,0),Vector2(42-i*7,-4),Vector2(37-i*7,0),Vector2(14,3)])
			wing.color=GOLD
	var star:=Polygon2D.new()
	parent.add_child(star)
	star.position=pos
	var pts:=PackedVector2Array()
	for i:int in 10:
		pts.append(Vector2.UP.rotated(i*PI/5)*(14 if i%2==0 else 6.5))
	star.polygon=pts
	star.color=GOLD

func button(parent:Node,pos:Vector2,w:int,caption:String,action:Callable)->Button:
	var b:=Button.new()
	b.position=pos
	b.size=Vector2(w,36)
	b.text=caption
	b.add_theme_font_size_override("font_size",15)
	b.add_theme_color_override("font_color",Color("f9f1de"))
	b.add_theme_color_override("font_disabled_color",Color("bdbba9"))
	b.add_theme_color_override("font_pressed_color",Color("222f29"))
	for state:String in ["normal","hover","pressed","hover_pressed","disabled"]:
		var style:=StyleBoxFlat.new()
		style.bg_color={"normal":Color("456155"),"hover":Color("5b7964"),"pressed":GOLD,"hover_pressed":GOLD,"disabled":Color("38433d")}[state]
		style.set_corner_radius_all(8)
		b.add_theme_stylebox_override(state,style)
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func setup(g:Node)->void:
	game=g
	for p:Province in game.world.lands:
		if not p.is_urban:
			continue
		var tag:=button(self,Vector2.ZERO,156,"",game.visit_city.bind(p.id))
		tag.add_theme_font_size_override("font_size",14)
		cities[p.id]=tag
	card(self,Vector2(16,12),Vector2(1408,72),PINE)
	var x:int=34
	for k:String in D.RES:
		label(self,Vector2(x,22),D.RES[k].to_upper(),12,PALE)
		resources[k]=label(self,Vector2(x,42),"",17,MINT)
		x+=174
		rect(self,Vector2(x-15,29),Vector2(1,38),Color("657367"))
	points=label(self,Vector2(733,22),"",15,GOLD)
	date=label(self,Vector2(733,45),"",15)
	x=949
	for s:int in [0,1,3,10]:
		var b:=button(self,Vector2(x,30),109,{0:"Pausa",1:"Normal 1×",3:"Rápido 3×",10:"Turbo 10×"}[s],g.set_speed.bind(s))
		b.toggle_mode=true
		speeds[s]=b
		x+=116
	card(self,Vector2(336,94),Vector2(1088,46),PINE)
	stage=label(self,Vector2(354,105),"",16,GOLD)
	declare=button(self,Vector2(1245,99),169,"Declarar guerra",g.mobilize)
	label(self,Vector2(982,107),"●   Aliança Azul",14,Color("9fcbff"))
	label(self,Vector2(1114,107),"●   Liga Rubra",14,Color("ffa48a"))
	panel=card(self,Vector2(16,94),Vector2(306,790),PINE)
	badge(panel,Vector2(57,36))
	label(panel,Vector2(109,17),"FRENTE BOREAL",18,GOLD)
	label(panel,Vector2(109,43),"CAMPANHA   /   1942",12,PALE)
	rect(panel,Vector2(18,75),Vector2(270,1),Color("82795e"))
	title=label(panel,Vector2(18,87),"",28,Color("fff1d3"))
	details=label(panel,Vector2(18,133),"",15,PALE)
	details.add_theme_constant_override("line_spacing",0)
	card(panel,Vector2(14,429),Vector2(278,123),Color("303f38"),10)
	queue=label(panel,Vector2(25,442),"",15,GOLD)
	bar=rect(panel,Vector2(25,472),Vector2(256,6),Color("596459"))
	progress=rect(bar,Vector2.ZERO,Vector2(0,6),MINT)
	next_jobs=label(panel,Vector2(25,488),"",13,PALE)
	next_jobs.size=Vector2(254,57)
	next_jobs.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label(panel,Vector2(18,572),"SUAS CIDADES",13,GOLD)
	for i:int in 4:
		var jump:=button(panel,Vector2(17,601+i*44),272,"",jump_city.bind(i))
		shortcuts.append(jump)
	roster=RichTextLabel.new()
	roster.position=Vector2(18,275)
	roster.size=Vector2(270,149)
	panel.add_child(roster)
	split=button(panel,Vector2(24,470),258,"Dividir exército",g.split_army)
	card(self,Vector2(336,815),Vector2(1088,69),PINE)
	note=label(self,Vector2(352,824),"",16,MINT)
	label(self,Vector2(352,853),"Clique na cidade para administrar    •    Direito   Marchar    •    WASD   Mover    •    Roda   Zoom    •    Q/E   Girar    •    Esc   Voltar",14,PALE)
	setup_city()

func jump_city(index:int)->void:
	game.visit_city(shortcuts[index].get_meta("city"))

func place_city(p:Province,center:Vector2)->void:
	var b:Button=cities[p.id]
	b.visible=not game.city_open and game.camera.distance>10 and center.x>398 and center.y>129 and center.y<761
	b.position=center+Vector2(-78,13)
	b.disabled=p.owner_id!=1
	b.text=("◆  " if p.production_queue.is_empty() else "◷  ")+p.name+"   "+str(p.morale)+"%"
	b.add_theme_color_override("font_disabled_color",Color("ffad95"))
	b.add_theme_color_override("font_color",GOLD)
	b.tooltip_text="Administrar "+p.name if p.owner_id==1 else "Cidade inimiga"
	if b.disabled:
		b.mouse_filter=Control.MOUSE_FILTER_IGNORE
	else:
		b.mouse_filter=Control.MOUSE_FILTER_STOP

func setup_city()->void:
	local=card(self,Vector2(1044,159),Vector2(380,636),PINE)
	label(local,Vector2(20,18),"ADMINISTRAÇÃO MUNICIPAL",12,GOLD)
	city_name=label(local,Vector2(20,39),"",25)
	button(local,Vector2(283,21),79,"Mapa",game.leave_city)
	for i:int in 3:
		var b:=button(local,Vector2(14+118*i,88),114,["Construir","Melhorar","Recrutar"][i],change_tab.bind(i))
		b.toggle_mode=true
		tabs.append(b)
	for k:String in D.BUILDINGS.keys()+D.CIVIL.keys()+D.UNITS.keys():
		var b:=button(local,Vector2.ZERO,344,"",game.purchase.bind(k))
		b.size.y=104
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size",15)
		b.add_theme_constant_override("h_separation",0)
		actions[k]=b
	label(local,Vector2(18,602),"Pedidos entram na fila desta cidade.",14,PALE)

func change_tab(i:int)->void:
	tab=i
	refresh()

func refresh_city(p:Province)->void:
	local.visible=game.city_open and p.is_urban and p.owner_id==1 and game.selected==null
	city_name.text=p.name
	for i:int in 3:
		tabs[i].set_pressed_no_signal(i==tab)
	var items:Array=[["industry","barracks","ordnance_foundry","fortification"],["industry","fortification"],["truck","infantry","artillery","light_tank"]][tab]
	for k:String in actions:
		var b:Button=actions[k]
		b.visible=k in items
		if not b.visible:
			continue
		b.position=Vector2(18,139+items.find(k)*114)
		var d:=D.definition(k)
		var level:int=p.buildings.get(k,0)
		var planned:int=level
		for j:Dictionary in p.production_queue:
			if j.key==k:
				planned+=1
		var hint:String=""
		var status:String=""
		if tab<2:
			hint=d.info
			if tab==0:
				if level>0:
					status="Já construído"
				elif planned>0:
					status="Na fila"
			elif level==0:
				status="Construa primeiro"
			elif planned>=d.max:
				status="Nível máximo" if level==planned else "Na fila"
		else:
			hint={"infantry":"Defesa e ocupação","artillery":"Bombardeio de províncias vizinhas","light_tank":"Ataque móvel e blindagem","truck":"+60% na produção local"}[k]
			if not p.buildings.has(d.requires):
				status="Requer "+D.BUILDINGS[d.requires].name
			elif k=="truck" and (p.truck or planned>0):
				status="Em serviço" if p.truck else "Na fila"
		if status=="" and not game.can_buy(p,k,1):
			status="Fila cheia" if p.production_queue.size()>=5 else "Recursos insuficientes"
		b.disabled=status!=""
		var price:PackedStringArray=[]
		for res:String in d.cost:
			price.append(str(d.cost[res])+" "+{"money":"$","oil":"petr.","supplies":"supr.","manpower":"pess."}[res])
		var caption:String=d.name
		if tab==1:
			caption+="  ·  Nv. %d → %d"%[planned,mini(planned+1,d.max)]
		b.text="   "+caption+"   ·   %d s\n   "%d.time+hint+"\n   "+(status if status!="" else "   ".join(price))
		b.tooltip_text="   ".join(price)+"\n"+hint

func refresh() -> void:
	var r:Vector3i=game.readiness(1)
	declare.visible=not game.war
	declare.disabled=r.x<1 or r.y<1 or r.z<2
	stage.text="GUERRA   /   Controle 3 das 4 cidades" if game.war else "PAZ    /    Indústria %d/1     Caminhão %d/1     Tropas %d/2"%[mini(1,r.x),mini(1,r.y),mini(2,r.z)]
	for k:String in resources:
		resources[k].text="%d   %+.1f/h"%[game.stock[1][k],game.rates[1][k]*2.5]
	for s:int in speeds:
		speeds[s].set_pressed_no_signal(game.clock.speed==s)
	points.text="VP   Azul %d/4    Rubra %d/4"%[game.vp[1],game.vp[2]]
	date.text=game.clock.stamp()
	var a:Army=game.selected
	var p:Province=game.focus
	refresh_city(p)
	var count:int=0
	for city:Province in game.world.lands:
		if city.is_urban and city.owner_id==1:
			var jump:=shortcuts[count]
			jump.text=city.name+"    ·    "+("Livre" if city.production_queue.is_empty() else str(city.production_queue.size())+" na fila")
			jump.set_meta("city",city.id)
			count+=1
	for i:int in shortcuts.size():
		shortcuts[i].visible=i<count
	next_jobs.visible=a==null
	queue.visible=a==null
	bar.visible=a==null
	roster.visible=a!=null
	split.visible=a!=null and a.side==1
	if a!=null:
		title.text="Exército · %d"%a.units.size()
		var state:String="Parado"
		if not a.path.is_empty():
			state="Movendo para "+game.world.lands[a.path[-1]].name
		if a.fighting or a.firing:
			state="Atacando"
		details.text="%s\n%s\n\nHP   %.0f / %d\nVelocidade   %d\n\nCOMPOSIÇÃO"%[D.SIDES[a.side],state,a.hp(),a.hp(true),a.speed()]
		var rows:String=""
		for u:Dictionary in a.units:
			rows+="%s   %.0f/%d HP\n"%[D.UNITS[u.key].name,u.hp,D.UNITS[u.key].hp]
		if roster.text!=rows:
			roster.text=rows
		split.disabled=a.units.size()<2 or a.fighting or not a.path.is_empty()
		return
	title.text=p.name
	var info:String="%s   ·   %s\nMoral %d%%   ·   %s\nPRODUÇÃO / HORA\n"%[D.SIDES[p.owner_id],"Cidade" if p.is_urban else "Campo",p.morale,"Núcleo" if p.is_core else "Periferia"]
	for k:String in D.RES:
		info+="%s   +%.2f\n"%[D.RES[k],p.base_production[k]*p.factor()*2.5]
	info+="ESTRUTURAS   •   Logística +60%\n" if p.truck else "ESTRUTURAS\n"
	for k:String in p.buildings:
		info+="%s   %d\n"%[D.BUILDINGS[k].name,p.buildings[k]]
	details.text=info+"—" if p.buildings.is_empty() else info
	details.add_theme_font_size_override("font_size",14)
	queue.text="Fila de produção" if p.is_urban else "Zona rural"
	next_jobs.text="Abra a cidade no mapa para dar ordens." if p.is_urban else "Fornece recursos à nação. Construção e recrutamento ficam nas cidades."
	if p.owner_id!=1:
		next_jobs.text="Fora do seu controle."
	if not game.war:
		if r.x==0:
			note.text="1   •   Clique em Cedro ou Lago e construa uma indústria para aumentar a renda e liberar caminhões."
		elif r.y==0:
			note.text="2   •   Na cidade com indústria, abra Recrutar e produza um caminhão para elevar a produção em 60%."
		elif r.z<2:
			note.text="3   •   Construa um quartel em uma cidade dourada e treine duas tropas."
		else:
			note.text="Nação preparada. Continue investindo ou clique em Declarar guerra."
	progress.size.x=0
	var tips:String=""
	for j:Dictionary in p.production_queue:
		tips+=D.definition(j.key).name+"\n"
	queue.mouse_filter=Control.MOUSE_FILTER_STOP
	queue.tooltip_text=tips
	if not p.production_queue.is_empty():
		var job:Dictionary=p.production_queue[0]
		var d:=D.definition(job.key)
		queue.text="%s · %ds  (+%d)"%[d.name,ceili(job.left),p.production_queue.size()-1]
		var pending:PackedStringArray=[]
		for i:int in range(1,p.production_queue.size()):
			pending.append(D.definition(p.production_queue[i].key).name)
		next_jobs.text="Em seguida • "+"  /  ".join(pending) if pending.size()>0 else "Sem outros pedidos"
		progress.size.x=256*(1-job.left/d.time)

func finish(winner:int) -> void:
	var shade:=rect(self,Vector2.ZERO,Vector2(1440,900),Color(0.02,0.05,0.09,0.86))
	shade.mouse_filter=Control.MOUSE_FILTER_STOP
	var box:=rect(shade,Vector2(500,320),Vector2(440,260),Color("283d33"))
	label(box,Vector2(48,32),"VITÓRIA" if winner==1 else "DERROTA",40,GOLD)
	label(box,Vector2(48,104),D.SIDES[winner]+" controla 3 cidades.",19)
	button(box,Vector2(48,173),344,"Reiniciar campanha",get_tree().reload_current_scene)
