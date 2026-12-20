class_name Craneos
extends RefCounted
## El cráneo que marca en el recuadro del rival a un dino que ya se capturó (como la marca de
## capturado de los juegos de bolsillo). Cada especie lleva el cráneo de su familia; los dibujó el
## autor y los recorta tests/herramientas/craneos_dd2.py.

const CARPETA: String = "res://assets/sprites/ui/craneos/"

const FAMILIA: Dictionary = {
	&"t_rey": "teropodo", &"t_doom": "teropodo", &"veloraz": "teropodo", &"uthabite": "teropodo",
	&"carnivex": "teropodo", &"carnopress": "teropodo", &"dracobeast": "teropodo", &"pyrobeast": "teropodo",
	&"criolophus": "teropodo", &"glacitaurus": "teropodo", &"yutyrano": "teropodo",
	&"trice": "ceratopsido", &"styleaf": "ceratopsido",
	&"brontopress": "brontosaurio", &"parasiphon": "brontosaurio", &"lambeaurorus": "brontosaurio",
	&"mozza": "acuatico", &"deprax": "acuatico", &"ictiorey": "acuatico", &"shastatitan": "acuatico",
	&"elasmodraco": "acuatico", &"manglespino": "acuatico", &"deltaspino": "acuatico",
	&"dunkletipus": "pez", &"xiphaudax": "pez",
	&"pterocatcher": "ave", &"quetzalodon": "ave", &"phorusrhacos": "ave", &"titanis": "ave",
	&"hieratorei": "ave", &"argelenken": "ave", &"beipiaosaurus": "ave", &"therizinosaurus": "ave",
	&"saberbeast": "felino", &"meganflow": "felino", &"wakaleo": "felino", &"thylacoleo": "felino",
	&"arctodus": "oso", &"angusurus": "oso",
	&"mamuthus": "mamut", &"tundruthus": "mamut",
	&"spirokraken": "pulpo", &"gigactopus": "pulpo",
	&"minmetal": "anquilosaurio", &"ankylomaza": "anquilosaurio", &"estegostrius": "anquilosaurio",
	&"mirambique": "anquilosaurio", &"pachydomo": "anquilosaurio", &"stygiferro": "anquilosaurio",
	&"diploquake": "diplodocus",
	&"lavasuchus": "cocodrilo",
	&"komodo": "komodo", &"megalania": "komodo",
	&"jabalodon": "entelodonte", &"entherror": "entelodonte",
	&"gigantopitlan": "gigantopiteco",
	&"silvatherium": "macrauquenia",
	&"voltardilla": "roedor", &"fulgopetauro": "roedor",
	&"ferroboa": "serpiente", &"tormentoboa": "serpiente",
	&"truenolobo": "lobo", &"aenoborus": "lobo",
}


## El cráneo de la especie, o null si su familia aún no tiene dibujo.
static func de(id_especie: StringName) -> Texture2D:
	var ruta: String = CARPETA + String(FAMILIA.get(id_especie, "teropodo")) + ".png"
	return load(ruta) if ResourceLoader.exists(ruta) else null
