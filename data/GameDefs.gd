extends RefCounted

const RES := {"money":"Dinheiro","supplies":"Suprimentos","oil":"Petróleo","manpower":"Mão de obra"}
const SIDES := ["Neutro","Aliança Azul","Liga Rubra"]
const UNITS := {
	"infantry":{"name":"Infantaria","armor":"Unarmored","hp":100,"speed":35,"time":15,"requires":"barracks",
		"cost":{"money":150,"supplies":100,"manpower":50},"attack":{"Unarmored":18,"Light":8,"Heavy":4,"Building":5}},
	"light_tank":{"name":"Tanque leve","armor":"Light","hp":180,"speed":60,"time":25,"requires":"ordnance_foundry",
		"cost":{"money":350,"oil":150,"manpower":40},"attack":{"Unarmored":32,"Light":22,"Heavy":12,"Building":15}},
	"artillery":{"name":"Artilharia","armor":"Unarmored","hp":80,"speed":25,"time":20,"requires":"barracks",
		"cost":{"money":300,"supplies":150,"manpower":40},"attack":{"Unarmored":35,"Light":25,"Heavy":20,"Building":40}}
}
const CIVIL := {
	"truck":{"name":"Caminhão","time":14,"requires":"industry","cost":{"money":180,"oil":40,"manpower":20},"info":"Distribui a produção local e amplia todas as receitas em 60%"}
}
const BUILDINGS := {
	"barracks":{"name":"Quartel","max":1,"urban":true,"time":12,"cost":{"money":200,"supplies":100},"info":"Libera infantaria e artilharia"},
	"ordnance_foundry":{"name":"Fábrica de blindados","max":1,"urban":true,"time":18,"cost":{"money":400,"supplies":150},"info":"Libera tanques leves"},
	"industry":{"name":"Indústria local","max":3,"urban":true,"time":15,"cost":{"money":250,"supplies":100},"info":"+50% de produção por nível"},
	"fortification":{"name":"Bunker","max":3,"urban":true,"time":12,"cost":{"money":180,"supplies":120},"info":"−25% de dano na defesa por nível"}
}

static func definition(key:String) -> Dictionary:
	return UNITS.get(key,BUILDINGS.get(key,CIVIL.get(key)))
