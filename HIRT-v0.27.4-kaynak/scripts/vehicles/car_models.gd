class_name CarModels
extends RefCounted






const CLASS_NAMES: = {
	"super": "Süper Spor", "spor": "Spor Sedan", "sedan": "Sedan", "klasik": "Klasik", 
	"hatch": "Hatchback", "suv": "Arazi (SUV)", "station": "Station Wagon", "taksi": "Taksi", "polis": "Polis", "sivil_polis": "Sivil Polis", "zirhli": "Çevik Kuvvet", 
}



const MODELS: = {
	# v0.54.0: GitHub'daki Khronos glTF örneklerinden "Car Concept" (CC BY 4.0, Eric Chadwick / Darmstadt Graphics Group).
	# Gövde, iç kabin ve tekerlekler hazır modelden gelir; ölçüler (koltuk, çarpışma, modifiye parçaları) bu tanımdan.
	"konsept": {"ad": "Yıldırım Konsept", "sinif": "super", "fiyat": 9000, 
		"L": 4.34, "W": 2.22, "wr": 0.38, "wb": 2.8, "foh": 0.905, "gc": 0.1, "n": 2.6, "taper": 0.16, 
		"belt": [[0.0, 0.5], [0.1, 0.62], [0.3, 0.78], [0.6, 0.86], [0.85, 0.84], [1.0, 0.72]], 
		"cabin": [0.17, 0.54, 0.66, 0.86, 1.13, 0.8, 0.12], "pillar": "fast", 
		"head": "super", "tail": "strip", "wing": false, "rim": "dark", "exhaust": 0, "grille": false, 
		"vmax": 54.0, "accel": 16.5, "brake": 32.0, "steer": 2.6, 
		"glb": "res://assets/cars/konsept/konsept.glb", "glb_z": 0.22, "wx": 0.98, 
		"colors": [Color(0.62, 0.04, 0.06), Color(0.92, 0.92, 0.94), Color(0.06, 0.06, 0.07), Color(0.1, 0.3, 0.7)]}, 
	"toro": {"ad": "Toro Furioso", "sinif": "super", "fiyat": 7000, 
		"L": 4.55, "W": 2.0, "wr": 0.36, "wb": 2.62, "foh": 1.02, "gc": 0.12, "n": 3.0, "taper": 0.14, 
		"belt": [[0.0, 0.46], [0.08, 0.6], [0.3, 0.74], [0.6, 0.84], [0.88, 0.9], [1.0, 0.84]], 
		"cabin": [0.3, 0.47, 0.6, 0.9, 1.13, 0.8, 0.32], "pillar": "fast", 
		"head": "super", "tail": "strip", "wing": true, "rim": "dark", "exhaust": 4, "grille": false, 
		"vmax": 50.0, "accel": 15.0, "brake": 30.0, "steer": 2.5, "colors": [Color(0.55, 0.8, 0.05), Color(0.95, 0.5, 0.02), Color(0.95, 0.8, 0.05), Color(0.08, 0.08, 0.09)]}, 
	"rapida": {"ad": "Rapida Veloce", "sinif": "super", "fiyat": 5500, 
		"L": 4.6, "W": 1.96, "wr": 0.35, "wb": 2.65, "foh": 1.0, "gc": 0.12, "n": 2.6, "taper": 0.16, 
		"belt": [[0.0, 0.5], [0.1, 0.66], [0.25, 0.74], [0.5, 0.79], [0.8, 0.86], [1.0, 0.8]], 
		"cabin": [0.33, 0.48, 0.62, 0.86, 1.19, 0.8, 0.3], "pillar": "fast", 
		"head": "slim", "tail": "round", "wing": false, "rim": "silver", "exhaust": 2, "grille": true, 
		"vmax": 47.0, "accel": 14.0, "brake": 28.0, "steer": 2.45, "colors": [Color(0.75, 0.03, 0.03), Color(0.95, 0.85, 0.1), Color(0.9, 0.9, 0.9)]}, 
	"bavyera": {"ad": "BWM F30", "sinif": "spor", "fiyat": 2500, 
		"L": 4.9, "W": 1.86, "wr": 0.34, "wb": 2.95, "foh": 0.86, "gc": 0.15, "n": 4.2, "taper": 0.1, 
		"belt": [[0.0, 0.62], [0.07, 0.8], [0.25, 0.9], [0.72, 0.95], [0.92, 0.98], [1.0, 0.9]], 
		"cabin": [0.3, 0.43, 0.68, 0.81, 1.45, 0.86, 0.25], "pillar": "sedan", 
		"head": "slim", "tail": "slim", "wing": false, "rim": "silver", "exhaust": 2, "grille": true, 
		"vmax": 40.0, "accel": 11.5, "brake": 26.0, "steer": 2.25, "colors": [Color(0.08, 0.1, 0.18), Color(0.85, 0.86, 0.88), Color(0.05, 0.05, 0.05), Color(0.35, 0.4, 0.45)]}, 
	"mrc_c63": {"ad": "MRC C63", "sinif": "spor", "fiyat": 3700, 
		"L": 4.72, "W": 1.9, "wr": 0.36, "wb": 2.79, "foh": 0.91, "gc": 0.14, "n": 3.4, "taper": 0.12, 
		"belt": [[0.0, 0.54], [0.08, 0.76], [0.25, 0.88], [0.73, 0.91], [0.94, 0.86], [1.0, 0.77]], 
		"cabin": [0.29, 0.43, 0.68, 0.82, 1.38, 0.83, 0.26], "pillar": "fast", 
		"head": "slim", "tail": "strip", "wing": false, "rim": "dark", "exhaust": 4, "grille": true, 
		"vmax": 44.0, "accel": 13.0, "brake": 28.0, "steer": 2.35, "colors": [Color(0.12, 0.12, 0.13), Color(0.73, 0.75, 0.78), Color(0.38, 0.05, 0.07)]}, 
	"auda_rs6": {"ad": "Auda RS6 Avant", "sinif": "station", "fiyat": 3900, 
		"L": 4.96, "W": 1.94, "wr": 0.36, "wb": 2.94, "foh": 0.94, "gc": 0.16, "n": 3.6, "taper": 0.1, 
		"belt": [[0.0, 0.59], [0.09, 0.79], [0.24, 0.91], [0.75, 0.96], [0.98, 0.91], [1.0, 0.82]], 
		"cabin": [0.28, 0.39, 0.88, 0.97, 1.48, 0.85, 0.2], "pillar": "wagon", 
		"head": "slim", "tail": "strip", "wing": false, "rim": "silver", "exhaust": 2, "grille": true, 
		"vmax": 42.0, "accel": 12.0, "brake": 27.0, "steer": 2.15, "colors": [Color(0.14, 0.25, 0.34), Color(0.69, 0.71, 0.74), Color(0.07, 0.08, 0.09)]}, 
	"volk_gti": {"ad": "Volk GTI", "sinif": "hatch", "fiyat": 1600, 
		"L": 4.08, "W": 1.78, "wr": 0.32, "wb": 2.56, "foh": 0.73, "gc": 0.16, "n": 4.1, "taper": 0.11, 
		"belt": [[0.0, 0.57], [0.12, 0.78], [0.28, 0.88], [0.88, 0.93], [1.0, 0.81]], 
		"cabin": [0.27, 0.4, 0.81, 0.96, 1.48, 0.87, 0.2], "pillar": "hatch", 
		"head": "slim", "tail": "round", "wing": false, "rim": "dark", "exhaust": 2, "grille": true, 
		"vmax": 36.0, "accel": 10.5, "brake": 25.0, "steer": 2.45, "colors": [Color(0.7, 0.06, 0.07), Color(0.07, 0.1, 0.13), Color(0.86, 0.86, 0.84)]}, 
	"rongo_x90": {"ad": "Rongo X90", "sinif": "suv", "fiyat": 2300, 
		"L": 4.88, "W": 2.01, "wr": 0.41, "wb": 2.89, "foh": 0.9, "gc": 0.28, "n": 5.1, "taper": 0.07, 
		"belt": [[0.0, 0.82], [0.08, 1.01], [0.26, 1.14], [0.91, 1.18], [1.0, 1.04]], 
		"cabin": [0.25, 0.38, 0.87, 0.97, 1.85, 0.88, 0.14], "pillar": "wagon", 
		"head": "slim", "tail": "slim", "wing": false, "rim": "dark", "exhaust": 2, "grille": true, 
		"vmax": 35.0, "accel": 9.5, "brake": 24.0, "steer": 2.05, "colors": [Color(0.12, 0.18, 0.15), Color(0.2, 0.22, 0.24), Color(0.79, 0.77, 0.68)]}, 
	"anka": {"ad": "Anka Sedan", "sinif": "sedan", "fiyat": 1000, 
		"L": 4.55, "W": 1.8, "wr": 0.32, "wb": 2.7, "foh": 0.84, "gc": 0.16, "n": 4.0, "taper": 0.1, 
		"belt": [[0.0, 0.62], [0.08, 0.8], [0.25, 0.9], [0.75, 0.94], [1.0, 0.88]], 
		"cabin": [0.3, 0.42, 0.68, 0.8, 1.47, 0.87, 0.22], "pillar": "sedan", 
		"head": "slim", "tail": "slim", "wing": false, "rim": "silver", "exhaust": 1, "grille": true, 
		"vmax": 33.0, "accel": 9.0, "brake": 24.0, "steer": 2.15, "colors": [Color(0.85, 0.85, 0.86), Color(0.2, 0.22, 0.25), Color(0.5, 0.06, 0.06), Color(0.55, 0.57, 0.6), Color(0.12, 0.25, 0.45)]}, 
	"tofik": {"ad": "Tofik Şahan", "sinif": "klasik", "fiyat": 400, 
		"L": 4.35, "W": 1.66, "wr": 0.3, "wb": 2.45, "foh": 0.86, "gc": 0.18, "n": 7.0, "taper": 0.04, 
		"belt": [[0.0, 0.74], [0.04, 0.86], [0.25, 0.89], [0.75, 0.9], [0.96, 0.88], [1.0, 0.76]], 
		"cabin": [0.29, 0.38, 0.66, 0.76, 1.41, 0.9, 0.12], "pillar": "sedan", 
		"head": "classic", "tail": "classic", "wing": false, "rim": "steel", "exhaust": 1, "grille": true, "chrome_bumper": true, 
		"vmax": 27.0, "accel": 6.5, "brake": 18.0, "steer": 1.95, "colors": [Color(0.92, 0.92, 0.9), Color(0.65, 0.08, 0.06), Color(0.8, 0.72, 0.52), Color(0.2, 0.32, 0.5), Color(0.3, 0.35, 0.22)]}, 
	"kartal": {"ad": "Tofik Atmaca SW", "sinif": "station", "fiyat": 500, 
		"L": 4.4, "W": 1.66, "wr": 0.3, "wb": 2.45, "foh": 0.86, "gc": 0.18, "n": 7.0, "taper": 0.04, 
		"belt": [[0.0, 0.74], [0.04, 0.86], [0.25, 0.89], [0.75, 0.9], [0.97, 0.9], [1.0, 0.78]], 
		"cabin": [0.29, 0.38, 0.95, 0.985, 1.43, 0.9, 0.1], "pillar": "wagon", 
		"head": "classic", "tail": "classic", "wing": false, "rim": "steel", "exhaust": 1, "grille": true, "chrome_bumper": true, 
		"vmax": 26.0, "accel": 6.0, "brake": 18.0, "steer": 1.9, "colors": [Color(0.92, 0.92, 0.9), Color(0.55, 0.42, 0.3), Color(0.25, 0.3, 0.4)]}, 
	"pirpir": {"ad": "Pırpır Hatch", "sinif": "hatch", "fiyat": 700, 
		"L": 3.85, "W": 1.68, "wr": 0.3, "wb": 2.4, "foh": 0.7, "gc": 0.16, "n": 4.5, "taper": 0.12, 
		"belt": [[0.0, 0.6], [0.12, 0.83], [0.3, 0.92], [0.95, 0.98], [1.0, 0.9]], 
		"cabin": [0.28, 0.43, 0.86, 0.975, 1.46, 0.88, 0.18], "pillar": "hatch", 
		"head": "slim", "tail": "slim", "wing": false, "rim": "steel", "exhaust": 1, "grille": true, 
		"vmax": 30.0, "accel": 8.5, "brake": 22.0, "steer": 2.3, "colors": [Color(0.15, 0.4, 0.25), Color(0.9, 0.9, 0.88), Color(0.6, 0.1, 0.15), Color(0.95, 0.6, 0.1)]}, 
	# v0.58.0: Şahin Motors için yeni modeller
	"kuzgun": {"ad": "Kuzgun Coupe", "sinif": "spor", "fiyat": 2900, 
		"L": 4.62, "W": 1.9, "wr": 0.35, "wb": 2.74, "foh": 0.9, "gc": 0.13, "n": 3.6, "taper": 0.13, 
		"belt": [[0.0, 0.55], [0.08, 0.75], [0.25, 0.86], [0.72, 0.9], [0.94, 0.88], [1.0, 0.78]], 
		"cabin": [0.31, 0.45, 0.64, 0.86, 1.33, 0.82, 0.28], "pillar": "fast", 
		"head": "slim", "tail": "strip", "wing": false, "rim": "dark", "exhaust": 2, "grille": true, 
		"vmax": 43.0, "accel": 12.5, "brake": 27.0, "steer": 2.4, "colors": [Color(0.06, 0.06, 0.07), Color(0.95, 0.45, 0.05), Color(0.82, 0.84, 0.86), Color(0.1, 0.3, 0.75)]}, 
	"volta": {"ad": "Volta E (elektrikli)", "sinif": "sedan", "fiyat": 2100, 
		"L": 4.7, "W": 1.86, "wr": 0.34, "wb": 2.88, "foh": 0.84, "gc": 0.14, "n": 3.2, "taper": 0.14, 
		"belt": [[0.0, 0.55], [0.1, 0.74], [0.3, 0.86], [0.75, 0.9], [1.0, 0.84]], 
		"cabin": [0.27, 0.4, 0.7, 0.88, 1.43, 0.86, 0.24], "pillar": "fast", 
		"head": "super", "tail": "strip", "wing": false, "rim": "silver", "exhaust": 0, "grille": false, 
		"vmax": 38.0, "accel": 13.0, "brake": 26.0, "steer": 2.2, "colors": [Color(0.94, 0.94, 0.95), Color(0.1, 0.12, 0.16), Color(0.55, 0.06, 0.08), Color(0.25, 0.42, 0.6)]}, 
	"doruk": {"ad": "Doruk Lux SUV", "sinif": "suv", "fiyat": 3300, 
		"L": 5.05, "W": 2.02, "wr": 0.41, "wb": 3.0, "foh": 0.92, "gc": 0.27, "n": 5.4, "taper": 0.08, 
		"belt": [[0.0, 0.84], [0.07, 1.03], [0.26, 1.15], [0.93, 1.19], [1.0, 1.06]], 
		"cabin": [0.26, 0.39, 0.88, 0.97, 1.88, 0.88, 0.15], "pillar": "wagon", 
		"head": "slim", "tail": "strip", "wing": false, "rim": "silver", "exhaust": 2, "grille": true, 
		"vmax": 37.0, "accel": 10.5, "brake": 25.0, "steer": 2.05, "colors": [Color(0.05, 0.05, 0.06), Color(0.92, 0.92, 0.9), Color(0.32, 0.22, 0.14), Color(0.15, 0.2, 0.3)]}, 
	"dogan": {"ad": "Tofik Doğan SLX", "sinif": "klasik", "fiyat": 650, 
		"L": 4.42, "W": 1.68, "wr": 0.3, "wb": 2.5, "foh": 0.84, "gc": 0.17, "n": 6.5, "taper": 0.05, 
		"belt": [[0.0, 0.72], [0.05, 0.85], [0.25, 0.88], [0.75, 0.89], [0.96, 0.87], [1.0, 0.75]], 
		"cabin": [0.3, 0.39, 0.67, 0.77, 1.4, 0.9, 0.13], "pillar": "sedan", 
		"head": "classic", "tail": "classic", "wing": false, "rim": "steel", "exhaust": 1, "grille": true, "chrome_bumper": true, 
		"vmax": 29.0, "accel": 7.2, "brake": 19.0, "steer": 2.0, "colors": [Color(0.12, 0.2, 0.42), Color(0.88, 0.86, 0.8), Color(0.5, 0.08, 0.06), Color(0.15, 0.15, 0.16)]}, 
	"minik": {"ad": "Minik City", "sinif": "hatch", "fiyat": 550, 
		"L": 3.55, "W": 1.62, "wr": 0.29, "wb": 2.3, "foh": 0.62, "gc": 0.15, "n": 4.2, "taper": 0.14, 
		"belt": [[0.0, 0.6], [0.12, 0.82], [0.3, 0.9], [0.96, 0.96], [1.0, 0.88]], 
		"cabin": [0.26, 0.42, 0.88, 0.98, 1.5, 0.88, 0.16], "pillar": "hatch", 
		"head": "slim", "tail": "round", "wing": false, "rim": "steel", "exhaust": 1, "grille": true, 
		"vmax": 28.0, "accel": 8.0, "brake": 22.0, "steer": 2.5, "colors": [Color(0.95, 0.8, 0.1), Color(0.4, 0.75, 0.9), Color(0.9, 0.3, 0.45), Color(0.92, 0.92, 0.9)]}, 
	"ceylan": {"ad": "Ceylan Aile Van", "sinif": "station", "fiyat": 1300, 
		"L": 4.75, "W": 1.88, "wr": 0.33, "wb": 2.9, "foh": 0.82, "gc": 0.18, "n": 5.6, "taper": 0.06, 
		"belt": [[0.0, 0.7], [0.06, 0.9], [0.22, 1.0], [0.96, 1.04], [1.0, 0.94]], 
		"cabin": [0.2, 0.33, 0.95, 0.99, 1.86, 0.92, 0.1], "pillar": "wagon", 
		"head": "slim", "tail": "slim", "wing": false, "rim": "silver", "exhaust": 1, "grille": true, 
		"vmax": 31.0, "accel": 8.0, "brake": 22.0, "steer": 1.95, "colors": [Color(0.75, 0.78, 0.8), Color(0.1, 0.25, 0.45), Color(0.92, 0.92, 0.9), Color(0.45, 0.1, 0.12)]}, 
	"atlas": {"ad": "Atlas 4x4", "sinif": "suv", "fiyat": 1500, 
		"L": 4.7, "W": 1.94, "wr": 0.39, "wb": 2.8, "foh": 0.86, "gc": 0.26, "n": 5.5, "taper": 0.07, 
		"belt": [[0.0, 0.86], [0.07, 1.04], [0.3, 1.1], [0.97, 1.12], [1.0, 1.02]], 
		"cabin": [0.28, 0.4, 0.92, 0.975, 1.8, 0.88, 0.12], "pillar": "wagon", 
		"head": "slim", "tail": "slim", "wing": false, "rim": "silver", "exhaust": 1, "grille": true, 
		"vmax": 33.0, "accel": 9.0, "brake": 23.0, "steer": 2.0, "colors": [Color(0.12, 0.12, 0.13), Color(0.85, 0.85, 0.85), Color(0.3, 0.35, 0.28), Color(0.45, 0.32, 0.2)]}, 
}


const CIVIL_WEIGHTS: = {"tofik": 22, "kartal": 10, "pirpir": 18, "anka": 20, "atlas": 10, "bavyera": 8, "volk_gti": 6, "rongo_x90": 4, "mrc_c63": 3, "auda_rs6": 3, "rapida": 2, "toro": 2,
	"dogan": 10, "minik": 9, "ceylan": 8, "volta": 5, "kuzgun": 3, "doruk": 3}

static var _mesh_cache: Dictionary = {}
static var _wheel_cache: Dictionary = {}
static var _shared: Dictionary = {}

static func random_civil(rng: RandomNumberGenerator) -> String:
	var total: = 0
	for k in CIVIL_WEIGHTS:
		total += CIVIL_WEIGHTS[k]
	var r: = rng.randi_range(0, total - 1)
	for k in CIVIL_WEIGHTS:
		r -= CIVIL_WEIGHTS[k]
		if r < 0:
			return k
	return "anka"


const POLICE_MODELS: = ["polis", "sivil_polis", "zirhli"]

static func def(id: String) -> Dictionary:
	if id == "sivil_polis":
		var ds: Dictionary = MODELS["bavyera"].duplicate(true)
		ds["sinif"] = id
		ds["ad"] = "Sivil Ekip Aracı"
		ds["vmax"] = 42.0
		ds["accel"] = 12.5
		return ds
	if id == "zirhli":
		var dz: Dictionary = MODELS["atlas"].duplicate(true)
		dz["sinif"] = id
		dz["ad"] = "Çevik Kuvvet Aracı"
		dz["L"] = 5.2
		dz["W"] = 2.1
		dz["wb"] = 3.1
		dz["gc"] = 0.3
		dz["belt"] = [[0.0, 0.95], [0.06, 1.18], [0.25, 1.25], [0.97, 1.28], [1.0, 1.15]]
		dz["cabin"] = [0.24, 0.33, 0.95, 0.98, 2.15, 0.92, 0.06]
		dz["vmax"] = 31.0
		dz["accel"] = 8.0
		dz["rim"] = "steel"
		return dz
	if id == "ambulans":
		# v0.48.0: gerçekçi ambulans — yüksek tavanlı, uzun dingil mesafeli panelvan gövde
		var da: Dictionary = MODELS["atlas"].duplicate(true)
		da["sinif"] = id
		da["ad"] = "Ambulans"
		da["L"] = 5.75
		da["W"] = 2.05
		da["wr"] = 0.36
		da["wb"] = 3.6
		da["foh"] = 0.82
		da["gc"] = 0.2
		da["n"] = 8.0
		da["taper"] = 0.03
		da["belt"] = [[0.0, 0.82], [0.05, 1.02], [0.16, 1.12], [0.97, 1.16], [1.0, 1.06]]
		da["cabin"] = [0.15, 0.24, 0.985, 0.995, 2.62, 0.96, 0.03]
		da["pillar"] = "wagon"
		da["rim"] = "steel"
		da["grille"] = true
		da["vmax"] = 34.0
		da["accel"] = 8.0
		da["brake"] = 22.0
		da["steer"] = 1.85
		da["colors"] = [Color(0.97, 0.97, 0.96)]
		return da
	if id == "taksi" or id == "polis":
		var d: Dictionary = MODELS["anka"].duplicate(true)
		d["sinif"] = id
		d["ad"] = "Taksi" if id == "taksi" else "Polis Aracı"
		if id == "polis":
			d["vmax"] = 40.0
			d["accel"] = 12.0
		return d
	return MODELS.get(id, MODELS["anka"])

static func body_id(id: String) -> String:
	if id == "sivil_polis":
		return "bavyera"
	if id == "zirhli":
		return "atlas"
	return "anka" if id in ["taksi", "polis"] else id


## v0.53.0: iç döşeme tonları (Tuncay'dan değiştirilebilir). Koltuklar açık nötr renkte pişirilir, bu ton ile çarpılır.
const INTERIOR_TINTS: = {"kumas": Color(0.36, 0.38, 0.46), "siyah_deri": Color(0.2, 0.2, 0.21), "bej_deri": Color(0.98, 0.84, 0.64),
	"kirmizi_deri": Color(0.85, 0.16, 0.12), "taba_deri": Color(0.72, 0.42, 0.2), "beyaz_deri": Color(1.0, 1.0, 0.98)}
const SEAT_BASE: = Color(0.7, 0.68, 0.66)

static func interior_mat(tint_key: String) -> StandardMaterial3D:
	var k: = "interior_" + tint_key
	if _shared.has(k):
		return _shared[k]
	var m: StandardMaterial3D = shared("interior").duplicate()
	m.albedo_color = INTERIOR_TINTS.get(tint_key, INTERIOR_TINTS["kumas"])
	m.roughness = 0.5 if tint_key.ends_with("deri") else 0.85
	_shared[k] = m
	return m

static func shared(key: String) -> StandardMaterial3D:
	if _shared.has(key):
		return _shared[key]
	var m: = StandardMaterial3D.new()
	match key:
		"glass":
			# v0.57.0: berrak cam — buğu/bulanıklık ve kenar parlaması kalktı; içerideki koltuklar ve oturanlar net görünür
			m.albedo_color = Color(0.16, 0.2, 0.24, 0.32)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.06
			m.metallic = 0.0
			m.metallic_specular = 0.5
			m.cull_mode = BaseMaterial3D.CULL_BACK
		"trim":
			m.albedo_color = Color(0.04, 0.04, 0.045)
			m.roughness = 0.55
		"dark":
			m.albedo_color = Color(0.02, 0.02, 0.02)
			m.roughness = 0.95
		"chrome":
			m.albedo_color = Color(0.85, 0.86, 0.88)
			m.metallic = 1.0
			m.roughness = 0.1
		"interior":
			# v0.53.0: iç kabin parçalarının kendi renkleri (koltuk, torpido, direksiyon) görünür; bu renk döşeme tonudur
			m.albedo_color = INTERIOR_TINTS["kumas"]
			m.vertex_color_use_as_albedo = true
			m.roughness = 0.85
		"plate":
			m.albedo_color = Color(0.95, 0.95, 0.95)
			m.roughness = 0.4
		"plate_tr":
			m.albedo_color = Color(0.05, 0.15, 0.6)
			m.roughness = 0.4
		"tire":
			m.albedo_color = Color(0.035, 0.035, 0.035)
			m.roughness = 0.88
		"rim_silver":
			m.albedo_color = Color(0.84, 0.85, 0.87)
			m.metallic = 0.6
			m.roughness = 0.26
		"rim_dark":
			m.albedo_color = Color(0.13, 0.13, 0.14)
			m.metallic = 0.7
			m.roughness = 0.3
		"rim_steel":
			m.albedo_color = Color(0.55, 0.56, 0.58)
			m.metallic = 0.7
			m.roughness = 0.4
		"brake_disc":
			m.albedo_color = Color(0.22, 0.22, 0.23)
			m.metallic = 0.6
			m.roughness = 0.55
		"signal":
			m.albedo_color = Color(1.0, 0.55, 0.1)
			m.roughness = 0.1
		"caliper":
			m.albedo_color = Color(0.3, 0.3, 0.32)
			m.metallic = 0.6
			m.roughness = 0.5
		"caliper_red":
			m.albedo_color = Color(0.75, 0.08, 0.06)
			m.roughness = 0.35
	_shared[key] = m
	return m

static func paint_mat(c: Color) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.vertex_color_use_as_albedo = true
	m.metallic = 0.5
	m.roughness = 0.32
	m.metallic_specular = 0.6
	m.clearcoat_enabled = true
	m.clearcoat = 1.0
	m.clearcoat_roughness = 0.04
	return m

static func head_mat() -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.9, 0.92, 0.95)
	m.roughness = 0.05
	m.metallic = 0.3
	m.emission_enabled = true
	m.emission = Color(1.0, 0.95, 0.85)
	m.emission_energy_multiplier = 0.45   # v0.57.0: mercekler ve gündüz ledi gündüz de seçilir
	return m

static func tail_mat() -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.7, 0.03, 0.03)
	m.roughness = 0.1
	m.emission_enabled = true
	m.emission = Color(1.0, 0.05, 0.03)
	m.emission_energy_multiplier = 0.6
	return m


static func _interp(pts: Array, t: float) -> float:
	if t <= pts[0][0]:
		return pts[0][1]
	for i in range(1, pts.size()):
		if t <= pts[i][0]:
			var a: Array = pts[i - 1]
			var b: Array = pts[i]
			var f: = (t - float(a[0])) / maxf(0.0001, float(b[0]) - float(a[0]))
			f = f * f * (3.0 - 2.0 * f)
			return lerpf(a[1], b[1], f)
	return pts[pts.size() - 1][1]

## v0.27.5: gövde üst çizgisi — burun ve bagaj ucu yükseltilir (eskiden uçlar çok alçak ve hap gibi daralıyordu)
static func _belt_y(d: Dictionary, t: float) -> float:
	var y: float = _interp(d["belt"], t)
	if d["sinif"] == "super":
		return y
	var mid: float = _interp(d["belt"], 0.5)
	var tf: = 0.8 if str(d["head"]) != "classic" else 0.9
	var w: = clampf(1.0 - t / 0.14, 0.0, 1.0)
	var target: = mid * tf
	if w > 0.0 and y < target:
		y = lerpf(y, target, w * w * (3.0 - 2.0 * w))
	var w2: = clampf(1.0 - (1.0 - t) / 0.12, 0.0, 1.0)
	var target2: = mid * (0.88 if d["pillar"] in ["sedan", "fast"] else 0.84)
	if w2 > 0.0 and y < target2:
		y = lerpf(y, target2, w2 * w2 * (3.0 - 2.0 * w2))
	return y

static func _se(v: float, n: float) -> float:
	return signf(v) * pow(absf(v), 2.0 / n)


const SURF: = ["paint", "glass", "trim", "dark", "chrome", "interior", "head", "tail", "plate", "plate_tr", "signal"]

const BAKED: = "res://assets/baked_cars/"
const ALL_MODELS: = ["tofik", "kartal", "pirpir", "anka", "atlas", "bavyera", "volk_gti", "rongo_x90", "mrc_c63", "auda_rs6", "rapida", "toro", "taksi", "polis", "sivil_polis", "zirhli",
	"kuzgun", "volta", "doruk", "dogan", "minik", "ceylan"]

static func body_mesh(id: String) -> ArrayMesh:
	if _mesh_cache.has(id):
		return _mesh_cache[id]

	if ResourceLoader.exists(BAKED + id + ".res"):
		var bm: ArrayMesh = load(BAKED + id + ".res")
		if bm != null and bm.get_surface_count() == SURF.size():
			for i in SURF.size():
				var key0: String = SURF[i]
				bm.surface_set_material(i, shared(key0) if key0 in ["glass", "trim", "dark", "chrome", "interior", "plate", "plate_tr", "signal"] else null)
			_mesh_cache[id] = bm
			return bm
	return build_body_mesh(id)


## v0.79.0: yarış kovası koltuk takılınca fabrika ön koltukları gövde örgüsünden çıkarılır (kova koltuk onların yerine oturur,
## iç içe geçip kabinin içini bozmasın). İç kabin yüzeyinden ön koltuk hacmindeki üçgenler atılır; sonuç önbelleğe alınır.
static func body_mesh_noseats(id: String) -> ArrayMesh:
	var key: = id + "#koltuksuz"
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var src: = body_mesh(id)
	var d: = def(id)
	var hip: = seat_hip(d)
	var sp: Dictionary = seat_points(id)
	var boxes: Array = []
	for i in mini(2, (sp["seats"] as Array).size()):
		var s: Vector3 = sp["seats"][i]
		var zs: = s.z + 0.22
		boxes.append(AABB(Vector3(s.x - 0.25, hip - 0.13, zs - 0.56), Vector3(0.5, 0.95, 0.86)))
	var am: = ArrayMesh.new()
	var inter: = SURF.find("interior")
	for si in src.get_surface_count():
		var arr: Array = src.surface_get_arrays(si)
		if si == inter:
			arr = _filter_tris(arr, boxes)
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(si, src.surface_get_material(si))
	_mesh_cache[key] = am
	return am

static func _filter_tris(arr: Array, boxes: Array) -> Array:
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if idx.is_empty():
		idx.resize(vs.size())
		for i in vs.size():
			idx[i] = i
	var keep: = PackedInt32Array()
	for t in idx.size() / 3:
		var a: = vs[idx[t * 3]]
		var b: = vs[idx[t * 3 + 1]]
		var c: = vs[idx[t * 3 + 2]]
		var inside: = false
		for bx in boxes:
			if (bx as AABB).has_point(a) and (bx as AABB).has_point(b) and (bx as AABB).has_point(c):
				inside = true
				break
		if not inside:
			keep.append(idx[t * 3])
			keep.append(idx[t * 3 + 1])
			keep.append(idx[t * 3 + 2])
	var out: = arr.duplicate()
	out[Mesh.ARRAY_INDEX] = keep
	return out

static func build_body_mesh(id: String) -> ArrayMesh:
	var d: = def(id)
	var police: = id in ["polis", "zirhli"]
	var sts: Dictionary = {}
	for k in SURF:
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		sts[k] = st
	var L: float = d["L"]
	var W: float = d["W"]
	var wr: float = d["wr"]
	var gc: float = d["gc"]
	var nexp: float = d["n"]
	var taper: float = d["taper"]
	var belt: Array = d["belt"]
	var cab: Array = d["cabin"]
	var tf: float = float(d["foh"]) / L
	var tr: float = (float(d["foh"]) + float(d["wb"])) / L
	var arch_r: = wr + 0.07
	var NZ: = 64
	var NR: = 28

	# v0.27.5: tampon uçları yuvarlatıldı — eskiden gövde uçta düz bir diskle kapanıyordu (sabun kalıbı görünümü).
	# Ana gövde [R, L-R] aralığında lofllanır; iki uca çeyrek daire profilli halkalar eklenir, kesit içe doğru daralır.
	var R_end: float = 0.07 if str(d["head"]) == "classic" else (0.11 if d["sinif"] == "super" else 0.15)
	var NE: = 5
	var grid: Array = []
	var ts: Array = []
	var section: = func(t: float, z: float, inset: float) -> Array:
		var e: = clampf(minf(t, 1.0 - t) / taper, 0.0, 1.0)
		e = sin(e * PI * 0.5)
		var hw: = W * 0.5 * (0.72 + 0.28 * e) - inset
		var ytop: float = _belt_y(d, t) - inset * 0.85
		var ybot: = gc + (1.0 - e) * 0.12 + inset * 0.55
		for ta in [tf, tr]:
			var dz: = absf(z - ( - L * 0.5 + ta * L))
			if dz < arch_r:
				ybot = maxf(ybot, wr + sqrt(arch_r * arch_r - dz * dz) - 0.02)
		ybot = minf(ybot, ytop - 0.08)
		var yc: = (ytop + ybot) * 0.5
		var hh: = (ytop - ybot) * 0.5
		var ring: Array = []
		for j in NR:
			var th: = - PI * 0.5 + float(j) / NR * TAU
			ring.append(Vector3(maxf(0.02, hw) * _se(cos(th), nexp), yc + hh * _se(sin(th), nexp), z))
		return ring
	var t0: = R_end / L
	var t1: = 1.0 - R_end / L
	for i in range(NE, 0, -1):
		var a: = float(i) / NE * PI * 0.5
		ts.append(0.0)
		grid.append(section.call(t0, - L * 0.5 + R_end - R_end * sin(a), R_end * (1.0 - cos(a))))
	for k in NZ + 1:
		var t: = lerpf(t0, t1, float(k) / NZ)
		ts.append(t)
		grid.append(section.call(t, - L * 0.5 + t * L, 0.0))
	for i in range(1, NE + 1):
		var a2: = float(i) / NE * PI * 0.5
		ts.append(1.0)
		grid.append(section.call(t1, L * 0.5 - R_end + R_end * sin(a2), R_end * (1.0 - cos(a2))))
	NZ = grid.size() - 1
	var chrome_b: bool = d.get("chrome_bumper", false)
	# v0.61.0: gövde tüpünün bel hizasındaki üst yüzü kabinin içini kapatıyordu (kokpitten bakınca koltukların ve
	# konsolun üstünde kırmızı bir "kapak") — kabin açıklığındaki üst yüzler atlanır, yerine iç döşeme kabuğu konur
	var cab_hw: float = W * 0.5 * float(cab[5]) * (1.0 - float(cab[6])) * 0.9
	var cab_t0: float = float(cab[0]) + 0.03
	var cab_t1: float = float(cab[3]) - 0.015
	var pick_body: = func(c: Vector3, n: Vector3, t: float) -> String:
		if n.y > 0.55 and t > cab_t0 and t < cab_t1 and absf(c.x) < cab_hw + 0.02:
			return ""
		if n.y < -0.35:
			return "dark"
		if chrome_b and (t < 0.025 or t > 0.975) and c.y < _interp(belt, t) - 0.1:
			return "chrome"
		return "paint"
	_loft(grid, true, pick_body, ts, sts, police, belt)
	_cap_end(grid[0], sts["paint"], true)
	_cap_end(grid[NZ], sts["paint"], false)

	var ws: float = cab[0]
	var rf: float = cab[1]
	var rr: float = cab[2]
	var rb: float = cab[3]
	var roof: float = cab[4]
	var cw: float = cab[5]
	var tumble: float = cab[6]
	var NC: = 36
	var NG: = 16
	var cgrid: Array = []
	var cts: Array = []
	for k in NC + 1:
		var t: = lerpf(ws, rb, float(k) / NC)
		cts.append(t)
		var z: = - L * 0.5 + t * L
		var e: = clampf(minf(t, 1.0 - t) / taper, 0.0, 1.0)
		e = sin(e * PI * 0.5)
		var hw: = W * 0.5 * (0.72 + 0.28 * e) * cw
		var ylo: float = _interp(belt, t) - 0.02
		var yhi: = ylo
		var ybw: float = _interp(belt, ws)
		var ybr: float = _interp(belt, rb)
		if t < rf:
			var f: = (t - ws) / maxf(0.001, rf - ws)
			yhi = lerpf(ybw, roof, pow(f, 0.75))
		elif t <= rr:
			var f2: = (t - rf) / maxf(0.001, rr - rf)
			yhi = roof + sin(f2 * PI) * 0.015
		else:
			var f3: = (t - rr) / maxf(0.001, rb - rr)
			yhi = lerpf(roof, ybr, pow(f3, 1.3 if d["pillar"] != "wagon" else 2.6))
		yhi = maxf(yhi, ylo + 0.005)
		var ring: Array = []
		for j in NG + 1:
			var th: = float(j) / NG * PI
			var x: = hw * _se(cos(th), 4.0)
			var hgt: = yhi - ylo
			var y: = ylo + hgt * _se(sin(th), 4.0)
			var up: = clampf((y - ylo) / maxf(0.001, hgt), 0.0, 1.0)
			x *= 1.0 - tumble * up
			ring.append(Vector3(x, y, z))
		cgrid.append(ring)
	var tb: = (rf + rr) * 0.5
	var pillar: String = d["pillar"]


	var pick_cab: = func(c: Vector3, n: Vector3, t: float, j: int) -> String:
		var side: = j <= 2 or j >= NG - 3
		var corner: = j == 3 or j == 4 or j == NG - 4 or j == NG - 5   # v0.54.0: tavan kenarı (gövde rengi) kalınlaştı — yandan bakınca araba üstü açık görünmesin
		var top: = not side and not corner
		if j == 0 or j == NG - 1:
			# v0.51.0: yan camın alt yarısı eskiden siyah kaplamaydı ("cam filmi" gibi görünüyordu) — artık cam
			return "glass"
		if t >= rf and t <= rr:
			# v0.57.0: tavan kenarı tek bant (eskiden iki bant — yandan bakınca tavan önünde büyük gövde rengi üçgen)
			if top or j == 3 or j == NG - 4:
				return "paint"
			if pillar != "fast" and absf(t - tb) < 0.03:
				return "paint"   # v0.54.0: B direği gövde renginde ve daha geniş
			if pillar in ["wagon", "hatch"] and absf(t - (rr - 0.05)) < 0.016:
				return "trim"
			return "glass"
		# v0.57.0: ön/arka camda yalnız ince direk (eskiden geniş gövde rengi şerit camın üstüne üçgen gibi taşıyordu)
		if j == 3 or j == NG - 4:
			return "paint"
		if corner:
			return "glass"
		if t > rr and side and pillar in ["sedan", "fast"]:
			# v0.57.0: C direği yalnız arka yarıda; önünde küçük arka yan cam (eskiden koca gövde rengi üçgen)
			return "paint" if t > rr + (rb - rr) * 0.5 else "glass"
		if t < rf and side and pillar == "fast":
			return "glass"
		return "glass"
	_loft(cgrid, false, pick_cab, cts, sts, police, belt)

	var ihw: = W * 0.5 * cw * (1.0 - tumble) * 0.9
	var ibelt: float = _interp(belt, (rf + rr) * 0.5)
	_interior(sts, d, L, W, ihw, ibelt, roof, ws, rf, rr, rb)

	var zf: = - L * 0.5
	var zr: = L * 0.5
	var yhf: float = _interp(belt, 0.0)
	var yhr: float = _interp(belt, 1.0)
	var classic: = str(d["head"]) == "classic"
	# v0.27.5: farlar, stoplar, ızgara ve tamponlar gövde yüzeyine oturtulur (_end_z), yuvarlatılmış uçta havada kalmaz
	var fx: = func(st: SurfaceTool, size: Vector3, x: float, y: float, rot: Vector3 = Vector3.ZERO, out: float = 0.004) -> void :
		var zs: float = _end_z(d, absf(x) + size.x * 0.35, y, true)
		_box(st, size, Vector3(x, y, zs + size.z * 0.5 - out), rot)
	var rx2: = func(st: SurfaceTool, size: Vector3, x: float, y: float, rot: Vector3 = Vector3.ZERO, out: float = 0.004) -> void :
		var zs2: float = _end_z(d, absf(x) + size.x * 0.35, y, false)
		_box(st, size, Vector3(x, y, zs2 - size.z * 0.5 + out), rot)
	var fcyl: = func(st: SurfaceTool, r: float, x: float, y: float, front: bool, h: float = 0.03, out: float = 0.004) -> void :
		var zc: float = _end_z(d, absf(x) + r, y, front)
		var cy: = CylinderMesh.new()
		cy.top_radius = r
		cy.bottom_radius = r
		cy.height = h
		cy.radial_segments = 20
		st_append(st, cy, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, y, zc + (h * 0.5 - out) * (1.0 if front else -1.0))))
	# ön/arka uç kesitine göre yerleşim: yükseklik ve genişlik oranları
	var Rq: float = 0.07 if classic else (0.11 if d["sinif"] == "super" else 0.15)
	var sf: Array = _station(d, Rq / L + 0.01)
	var sr: Array = _station(d, 1.0 - Rq / L - 0.01)
	var fhw: float = float(sf[0]) - Rq * 0.5
	var fy0: float = float(sf[2]) + Rq * 0.3
	var fy1: float = float(sf[1]) - Rq * 0.45
	var rhw: float = float(sr[0]) - Rq * 0.5
	var ry0: float = float(sr[2]) + Rq * 0.3
	var ry1: float = float(sr[1]) - Rq * 0.45
	var hy: = lerpf(fy0, fy1, 0.72)
	yhf = lerpf(fy0, fy1, 0.9)
	yhr = lerpf(ry0, ry1, 0.92)
	match str(d["head"]):
		"super":
			for sx in [-1.0, 1.0]:
				fx.call(sts["trim"], Vector3(0.46, 0.07, 0.06), sx * fhw * 0.6, hy, Vector3(0.0, sx * 0.22, sx * -0.08), 0.0)
				fx.call(sts["head"], Vector3(0.42, 0.035, 0.06), sx * fhw * 0.6, hy + 0.01, Vector3(0.0, sx * 0.22, sx * -0.08), 0.012)
				fx.call(sts["head"], Vector3(0.3, 0.014, 0.06), sx * fhw * 0.58, hy - 0.025, Vector3(0.0, sx * 0.22, sx * -0.08), 0.014)
		"classic":
			for sx in [-1.0, 1.0]:
				fx.call(sts["chrome"], Vector3(0.36, 0.2, 0.08), sx * fhw * 0.66, hy)
				fx.call(sts["head"], Vector3(0.31, 0.16, 0.08), sx * fhw * 0.66, hy, Vector3.ZERO, 0.01)
				fx.call(sts["trim"], Vector3(0.008, 0.16, 0.08), sx * fhw * 0.66, hy, Vector3.ZERO, 0.014)
				fx.call(sts["signal"], Vector3(0.1, 0.06, 0.07), sx * fhw * 0.78, lerpf(fy0, fy1, 0.35))
		_:
			for sx in [-1.0, 1.0]:
				var lx: float = sx * fhw * 0.6
				var rot: = Vector3(0.05, sx * 0.16, 0.0)
				# v0.57.0: detaylı far ünitesi — koyu yuva, krom reflektör zemin, iki projektör (krom çanak + parlayan mercek),
				# L biçimli gündüz ledi, sinyal ve üstte şeffaf far camı
				fx.call(sts["trim"], Vector3(0.46, 0.14, 0.06), lx, hy, rot, 0.0)
				fx.call(sts["dark"], Vector3(0.42, 0.11, 0.06), lx, hy + 0.004, rot, 0.006)
				for k in 2:
					var px: float = lx + sx * (k * 0.11 + 0.025)
					fcyl.call(sts["chrome"], 0.042, px, hy + 0.008, true, 0.07, 0.03)
					fcyl.call(sts["dark"], 0.034, px, hy + 0.008, true, 0.07, 0.034)
					fcyl.call(sts["head"], 0.024, px, hy + 0.008, true, 0.07, 0.038)
				fx.call(sts["head"], Vector3(0.36, 0.014, 0.06), lx + sx * 0.01, hy - 0.05, rot, 0.014)
				fx.call(sts["head"], Vector3(0.014, 0.07, 0.06), lx + sx * 0.19, hy - 0.02, rot, 0.014)
				fx.call(sts["signal"], Vector3(0.05, 0.035, 0.06), lx + sx * 0.2, hy + 0.035, Vector3(0.05, sx * 0.3, 0.0), 0.01)
				fx.call(sts["glass"], Vector3(0.45, 0.13, 0.02), lx, hy, rot, 0.045)
	# stop lambaları: arka yüzde küme + yanlara dönen parça + geri vites lambası
	var ty: = lerpf(ry0, ry1, 0.7)
	match str(d["tail"]):
		"strip":
			rx2.call(sts["trim"], Vector3(rhw * 1.5, 0.075, 0.08), 0.0, ty + 0.03)
			rx2.call(sts["tail"], Vector3(rhw * 1.46, 0.04, 0.08), 0.0, ty + 0.03, Vector3.ZERO, 0.012)
			for sx in [-1.0, 1.0]:
				rx2.call(sts["tail"], Vector3(0.24, 0.09, 0.08), sx * rhw * 0.68, ty, Vector3(0.0, sx * 0.3, 0.0), 0.012)
		"round":
			for sx in [-1.0, 1.0]:
				for k in 2:
					fcyl.call(sts["trim"], 0.078, sx * (rhw * 0.36 + k * 0.18), ty - 0.01, false, 0.04)
					fcyl.call(sts["tail"], 0.062, sx * (rhw * 0.36 + k * 0.18), ty - 0.01, false, 0.05)
		"classic":
			for sx in [-1.0, 1.0]:
				rx2.call(sts["chrome"], Vector3(0.46, 0.19, 0.05), sx * rhw * 0.6, ty)
				rx2.call(sts["tail"], Vector3(0.28, 0.15, 0.06), sx * rhw * 0.66, ty, Vector3.ZERO, 0.01)
				rx2.call(sts["signal"], Vector3(0.12, 0.15, 0.06), sx * rhw * 0.38, ty, Vector3.ZERO, 0.01)
		_:
			for sx in [-1.0, 1.0]:
				var rrot: = Vector3(0.0, - sx * 0.2, 0.0)
				# v0.57.0: stop ünitesi — koyu yuva, kırmızı lens, üç yatay led çubuğu, krom çizgi, şeffaf kapak
				rx2.call(sts["trim"], Vector3(0.44, 0.13, 0.06), sx * rhw * 0.62, ty, rrot, 0.0)
				rx2.call(sts["tail"], Vector3(0.41, 0.1, 0.06), sx * rhw * 0.62, ty, rrot, 0.03)
				for k in 3:
					rx2.call(sts["tail"], Vector3(0.34 - k * 0.04, 0.014, 0.06), sx * rhw * (0.62 + k * 0.02), ty + 0.03 - k * 0.03, rrot, 0.04)
				rx2.call(sts["chrome"], Vector3(0.38, 0.008, 0.06), sx * rhw * 0.62, ty - 0.048, rrot, 0.04)
				rx2.call(sts["glass"], Vector3(0.43, 0.12, 0.02), sx * rhw * 0.62, ty, rrot, 0.05)
	if not classic:
		for sx in [-1.0, 1.0]:
			rx2.call(sts["head"], Vector3(0.1, 0.035, 0.05), sx * rhw * 0.3, ty - 0.05, Vector3.ZERO, 0.01)
	# üçüncü stop (sedan/fastback arka cam üstü)
	if d["pillar"] in ["sedan", "fast", "hatch", "wagon"] and d["sinif"] != "super":
		var t3: = float(cab[2]) + 0.012
		_box(sts["tail"], Vector3(0.26, 0.025, 0.03), Vector3(0, float(cab[4]) - 0.04, - L * 0.5 + t3 * L + 0.02))
	# ızgara
	if d["grille"]:
		if classic:
			var gw: = fhw * 0.62
			fx.call(sts["trim"], Vector3(gw, 0.17, 0.06), 0.0, hy)
			fx.call(sts["chrome"], Vector3(gw + 0.04, 0.025, 0.07), 0.0, hy + 0.095)
			for k in 5:
				fx.call(sts["chrome"], Vector3(gw, 0.008, 0.06), 0.0, hy - 0.06 + k * 0.03, Vector3.ZERO, -0.002)
		else:
			var gw2: = minf(fhw * 0.62, 0.62) if d["sinif"] != "suv" else fhw * 0.8
			var gh: = 0.11 if d["sinif"] != "suv" else 0.16
			var gy: = hy
			fx.call(sts["chrome"], Vector3(gw2 + 0.03, gh + 0.03, 0.06), 0.0, gy)
			fx.call(sts["trim"], Vector3(gw2, gh, 0.06), 0.0, gy, Vector3.ZERO, -0.003)
			for k in 3:
				fx.call(sts["dark"], Vector3(gw2 - 0.04, 0.012, 0.06), 0.0, gy - gh * 0.3 + k * gh * 0.3, Vector3.ZERO, -0.006)
	# ön tampon: alt hava girişi, sis farları, tampon çizgisi; arka: difüzör ve reflektörler
	if not classic:
		var iy: = lerpf(fy0, fy1, 0.12)
		fx.call(sts["trim"], Vector3(fhw * 0.9, 0.09, 0.06), 0.0, iy)
		for sx in [-1.0, 1.0]:
			fx.call(sts["trim"], Vector3(0.16, 0.08, 0.06), sx * fhw * 0.72, iy + 0.01)
			fcyl.call(sts["head"], 0.026, sx * fhw * 0.72, iy + 0.01, true, 0.02)
		rx2.call(sts["trim"], Vector3(rhw * 1.2, 0.09, 0.06), 0.0, lerpf(ry0, ry1, 0.06))
		for sx in [-1.0, 1.0]:
			rx2.call(sts["tail"], Vector3(0.1, 0.025, 0.04), sx * rhw * 0.75, lerpf(ry0, ry1, 0.24), Vector3.ZERO, 0.0)
	if d["sinif"] == "super":
		fx.call(sts["trim"], Vector3(W * 0.62, 0.05, 0.12), 0.0, gc + 0.1)
		for k in 4:
			rx2.call(sts["dark"], Vector3(0.02, 0.12, 0.2), (float(k) - 1.5) * 0.18, gc + 0.12)
	if chrome_b:
		_box(sts["chrome"], Vector3(W * 0.88, 0.1, 0.12), Vector3(0, gc + 0.22, _end_z(d, W * 0.44, gc + 0.22, true) + 0.03))
		_box(sts["chrome"], Vector3(W * 0.88, 0.1, 0.12), Vector3(0, gc + 0.22, _end_z(d, W * 0.44, gc + 0.22, false) - 0.03))
	# plakalar (yüzeye oturur)
	fx.call(sts["plate"], Vector3(0.52, 0.11, 0.03), 0.02, gc + 0.24)
	fx.call(sts["plate_tr"], Vector3(0.05, 0.11, 0.035), -0.235, gc + 0.24, Vector3.ZERO, 0.008)
	rx2.call(sts["plate"], Vector3(0.52, 0.11, 0.03), 0.02, gc + 0.36)
	rx2.call(sts["plate_tr"], Vector3(0.05, 0.11, 0.035), -0.235, gc + 0.36, Vector3.ZERO, 0.008)

	var mz: = - L * 0.5 + (ws + 0.02) * L
	var myb: float = _interp(belt, ws + 0.02)
	var mhw: = W * 0.5 * cw + 0.07
	for sx in [-1.0, 1.0]:
		_mirror(sts, sx, mhw, myb, mz)

	var doors: = [ws + 0.08, tb + 0.06] if d["sinif"] != "super" else [ws + 0.12]
	for dt in doors:
		var tt: = float(dt)
		var dz: = - L * 0.5 + tt * L
		var dhy: = _interp(belt, tt) - 0.11
		var hx: = _side_x(d, tt, dhy)
		for sx in [-1.0, 1.0]:
			_box(sts["chrome"] if chrome_b else sts["trim"], Vector3(0.03, 0.025, 0.13), Vector3(sx * (hx + 0.005), dhy, dz))

	var seams: = [ws + 0.015, tb + 0.13] if d["sinif"] == "super" else [ws + 0.015, (ws + tb) * 0.5 + 0.03, tb + 0.15]
	for stt in seams:
		var tt2: = float(stt)
		var zz: = - L * 0.5 + tt2 * L
		var ytop2: float = _interp(belt, tt2) - 0.03
		var ybot2: float = gc + 0.24
		var nseg: = 5
		for k in nseg:
			var y0: float = lerpf(ybot2, ytop2, float(k) / nseg)
			var y1: float = lerpf(ybot2, ytop2, float(k + 1) / nseg)
			var ym: = (y0 + y1) * 0.5
			var sx2: = _side_x(d, tt2, ym)
			for sx in [-1.0, 1.0]:
				_box(sts["dark"], Vector3(0.012, y1 - y0 + 0.004, 0.008), Vector3(sx * (sx2 + 0.002), ym, zz))

	for sx in [-1.0, 1.0]:
		var k2: = 0
		while k2 < 8:
			var ta: = lerpf(tf + 0.08, tr - 0.08, float(k2) / 8.0)
			var tb2: = lerpf(tf + 0.08, tr - 0.08, float(k2 + 1) / 8.0)
			var ys: = gc + 0.2
			var xa: = (_side_x(d, ta, ys) + _side_x(d, tb2, ys)) * 0.5
			_box(sts["trim"], Vector3(0.02, 0.05, (tb2 - ta) * L + 0.01), Vector3(sx * (xa + 0.004), ys, - L * 0.5 + (ta + tb2) * 0.5 * L))
			k2 += 1

	# v0.27.5: polis / çevik kuvvet şeridi — gövde yanına oturan net mavi bant
	if police:
		for sx in [-1.0, 1.0]:
			var nseg2: = 28
			for k3 in nseg2:
				var ta2: = lerpf(0.1, 0.92, float(k3) / nseg2)
				var tb3: = lerpf(0.1, 0.92, float(k3 + 1) / nseg2)
				var tm: = (ta2 + tb3) * 0.5
				var bym: float = _interp(belt, clampf(tm, 0.16, 0.86))
				var ys2: = bym - 0.3
				var zm: = - L * 0.5 + tm * L
				var on_arch: = false
				for ta3 in [tf, tr]:
					var dz3: = absf(zm - ( - L * 0.5 + ta3 * L))
					if dz3 < arch_r + 0.05 and wr + sqrt(maxf(0.0, (arch_r + 0.05) * (arch_r + 0.05) - dz3 * dz3)) > ys2 - 0.17:
						on_arch = true
				if on_arch:
					continue
				var xs2: = _side_x(d, tm, ys2)
				var seg_len: = (tb3 - ta2) * L + 0.004
				var ang: float = atan2(_side_x(d, tb3, ys2) - _side_x(d, ta2, ys2), (tb3 - ta2) * L) * sx
				_box(sts["plate_tr"], Vector3(0.008, 0.13, seg_len), Vector3(sx * (xs2 + 0.003), ys2, - L * 0.5 + tm * L), Vector3(0, ang, 0))
				var ys3: = ys2 - 0.105
				var xs3: = _side_x(d, tm, ys3)
				_box(sts["trim"], Vector3(0.008, 0.035, seg_len), Vector3(sx * (xs3 + 0.003), ys3, - L * 0.5 + tm * L), Vector3(0, atan2(_side_x(d, tb3, ys3) - _side_x(d, ta2, ys3), (tb3 - ta2) * L) * sx, 0))

	var ne: int = d["exhaust"]
	for i in ne:
		var ex: = CylinderMesh.new()
		ex.top_radius = 0.045
		ex.bottom_radius = 0.045
		ex.height = 0.16
		ex.radial_segments = 12
		var exx: = (float(i) - (ne - 1) * 0.5) * 0.14 + (0.0 if ne > 1 else W * 0.3)
		var exz: float = _end_z(d, absf(exx) + 0.05, gc + 0.2, false)
		st_append(sts["chrome"], ex, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(exx, gc + 0.14, exz - 0.02)))

	_exterior_details(sts, d, L, W, gc, ws, rf, rr, rb, roof, cw, tumble, yhf, yhr, zf, zr, classic, chrome_b)

	if d["wing"]:
		var wy: float = _interp(belt, 0.96) + 0.24
		_box(sts["trim"], Vector3(W * 0.86, 0.025, 0.28), Vector3(0, wy, zr - 0.25), Vector3(-0.08, 0, 0))
		for sx in [-0.45, 0.45]:
			_box(sts["trim"], Vector3(0.03, 0.24, 0.1), Vector3(sx * W * 0.6, wy - 0.12, zr - 0.25))
	var am: = ArrayMesh.new()
	for k in SURF:
		var st: SurfaceTool = sts[k]
		st.index()   # v0.27.5: ortak köşeler birleşir — dosya ve bellek ~5 kat küçülür
		var arr: = st.commit_to_arrays()
		if arr[Mesh.ARRAY_VERTEX] == null or (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():

			var tiny: = BoxMesh.new()
			tiny.size = Vector3(0.001, 0.001, 0.001)
			var st2: = SurfaceTool.new()
			st2.begin(Mesh.PRIMITIVE_TRIANGLES)
			st_append(st2, tiny, Transform3D(Basis.IDENTITY, Vector3(0, 0.5, 0)))
			arr = st2.commit_to_arrays()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	for i in SURF.size():
		var key: String = SURF[i]
		if key in ["glass", "trim", "dark", "chrome", "interior", "plate", "plate_tr", "signal"]:
			am.surface_set_material(i, shared(key))
	_mesh_cache[id] = am
	return am


static func _loft(grid: Array, closed: bool, pick: Callable, tvals: Array, sts: Dictionary, police: bool, belt: Array) -> void :
	var nk: = grid.size()
	var nj: int = (grid[0] as Array).size()

	var normals: Array = []
	for k in nk:
		var row: Array = []
		var cy: = 0.0
		for q in nj:
			cy += (grid[k][q] as Vector3).y
		cy /= nj
		for j in nj:
			var p: Vector3 = grid[k][j]
			var pk1: Vector3 = grid[mini(k + 1, nk - 1)][j]
			var pk0: Vector3 = grid[maxi(k - 1, 0)][j]
			var jn: = (j + 1) % nj if closed else mini(j + 1, nj - 1)
			var jp: = (j - 1 + nj) % nj if closed else maxi(j - 1, 0)
			var pj1: Vector3 = grid[k][jn]
			var pj0: Vector3 = grid[k][jp]
			var n: = (pj1 - pj0).cross(pk1 - pk0)
			if n.length() < 1e-05:
				n = Vector3(p.x, p.y - 0.6, 0)
			n = n.normalized()

			var out: = Vector3(p.x, p.y - cy, p.z * 0.15)
			if n.dot(out) < 0.0:
				n = - n
			row.append(n)
		normals.append(row)
	var jmax: = nj if closed else nj - 1
	for k in nk - 1:
		for j in jmax:
			var j2: = (j + 1) % nj
			var a: Vector3 = grid[k][j]
			var b: Vector3 = grid[k][j2]
			var c: Vector3 = grid[k + 1][j2]
			var dd: Vector3 = grid[k + 1][j]
			var na: Vector3 = normals[k][j]
			var nb: Vector3 = normals[k][j2]
			var nc: Vector3 = normals[k + 1][j2]
			var nd: Vector3 = normals[k + 1][j]
			var cen: = (a + b + c + dd) * 0.25
			var nf: = (na + nb + nc + nd).normalized()
			var t: = (float(tvals[k]) + float(tvals[k + 1])) * 0.5
			var key: String = pick.call(cen, nf, t, j) if pick.get_argument_count() == 4 else pick.call(cen, nf, t)
			if key == "":
				continue
			var st: SurfaceTool = sts[key]
			var livery: = police and key == "paint"
			var by: float = _interp(belt, clampf(t, 0.16, 0.86))

			var face_n: = (b - a).cross(dd - a)
			var flip: = face_n.dot(nf) > 0.0
			var tri: = [[a, na], [b, nb], [c, nc], [a, na], [c, nc], [dd, nd]]
			if flip:
				tri = [[a, na], [c, nc], [b, nb], [a, na], [dd, nd], [c, nc]]
			# v0.27.5: polis şeridi yüz başına net renk (eskiden köşe rengi karışıp bulanık leke oluyordu)
			var vc: = Color(1, 1, 1)
			# (polis şeridi artık ayrı şerit parçaları ile çiziliyor — build_body_mesh)
			for v in tri:
				st.set_color(vc)
				st.set_normal(v[1])
				st.add_vertex(v[0])

static func _cap_end(ring: Array, st: SurfaceTool, front: bool) -> void :
	var cen: = Vector3.ZERO
	for p in ring:
		cen += p
	cen /= ring.size()
	var n: = Vector3(0, 0, -1 if front else 1)
	for j in ring.size():
		var a: Vector3 = ring[j]
		var b: Vector3 = ring[(j + 1) % ring.size()]
		var tri: = [cen, a, b]
		var fn: = (a - cen).cross(b - cen)
		if fn.dot(n) > 0.0:
			tri = [cen, b, a]
		for v in tri:
			st.set_color(Color(1, 1, 1))
			st.set_normal(n)
			st.add_vertex(v)



static func st_append(st: SurfaceTool, mesh: Mesh, xf: Transform3D) -> void :
	var arr: = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var idx = arr[Mesh.ARRAY_INDEX]
	var cols = arr[Mesh.ARRAY_COLOR]    # v0.53.0: Kit renkleri korunur (iç döşeme renkli görünsün)
	var has_c: bool = cols != null and (cols as PackedColorArray).size() == v.size()
	var nb: = xf.basis.inverse().transposed()
	var order: PackedInt32Array = idx if idx != null else PackedInt32Array(range(v.size()))
	for i in order:
		st.set_color((cols as PackedColorArray)[i] if has_c else Color(1, 1, 1))
		st.set_normal((nb * n[i]).normalized())
		st.add_vertex(xf * v[i])


static func _station(d: Dictionary, t: float) -> Array:
	var W: float = d["W"]
	var e: = clampf(minf(t, 1.0 - t) / float(d["taper"]), 0.0, 1.0)
	e = sin(e * PI * 0.5)
	var hw: = W * 0.5 * (0.72 + 0.28 * e)
	var ytop: float = _belt_y(d, t)
	var ybot: float = float(d["gc"]) + (1.0 - e) * 0.12
	return [hw, ytop, ybot]


## v0.27.5: (x, y) noktasında gövdenin ön (front) ya da arka yüzeyinin z'si — yuvarlak tampon ucu dahil
static func _end_z(d: Dictionary, x: float, y: float, front: bool) -> float:
	var L: float = d["L"]
	var R: float = 0.07 if str(d["head"]) == "classic" else (0.11 if d["sinif"] == "super" else 0.15)
	var t0: = R / L
	var sgn: = -1.0 if front else 1.0
	var inside: = func(t: float, inset: float) -> bool:
		var e: = clampf(minf(t, 1.0 - t) / float(d["taper"]), 0.0, 1.0)
		e = sin(e * PI * 0.5)
		var hw: = float(d["W"]) * 0.5 * (0.72 + 0.28 * e) - inset
		var ytop: float = _belt_y(d, t) - inset * 0.85
		var ybot: = float(d["gc"]) + (1.0 - e) * 0.12 + inset * 0.55
		var hh: = (ytop - ybot) * 0.5
		if hw <= 0.0 or hh <= 0.0:
			return false
		var n: float = d["n"]
		return pow(absf(x) / hw, n) + pow(absf(y - (ytop + ybot) * 0.5) / hh, n) <= 1.0
	var te: = t0 if front else 1.0 - t0
	for i in range(24, -1, -1):
		var a: = float(i) / 24.0 * PI * 0.5
		if inside.call(te, R * (1.0 - cos(a))):
			return sgn * (L * 0.5 - R + R * sin(a))
	for k in 40:
		var tt: = t0 + float(k) * 0.005
		var t2: = tt if front else 1.0 - tt
		if inside.call(t2, 0.0):
			return - L * 0.5 + t2 * L
	return sgn * (L * 0.5 - R)

static func _side_x(d: Dictionary, t: float, y: float) -> float:
	var st: = _station(d, t)
	var hw: float = st[0]
	var yc: = (float(st[1]) + float(st[2])) * 0.5
	var hh: = (float(st[1]) - float(st[2])) * 0.5
	var f: = clampf((y - yc) / maxf(0.01, hh), -1.0, 1.0)
	var n: float = d["n"]
	var sn: = pow(absf(f), n * 0.5)
	var cs: = sqrt(maxf(0.0, 1.0 - sn * sn))
	return hw * pow(cs, 2.0 / n)

static func _box(st: SurfaceTool, size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> void :
	var b: = BoxMesh.new()
	b.size = size
	st_append(st, b, Transform3D(Basis.from_euler(rot), pos))





static var _far_cache: Dictionary = {}
const FAR_D: = 45.0
static func far_mesh(id: String, wheel_pos: Array) -> ArrayMesh:
	var key: = id
	if _far_cache.has(key):
		return _far_cache[key]
	var bm: = body_mesh(id)
	var am: = ArrayMesh.new()
	var keep: = {0: true, 6: true, 7: true}
	for si in [0, 6, 7]:
		if si < bm.get_surface_count():
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, bm.surface_get_arrays(si))
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var parts: Array = []
	for si in bm.get_surface_count():
		if not keep.has(si):
			parts.append([bm, si, Transform3D.IDENTITY])
	var wm: = wheel_mesh(id)
	for wp in wheel_pos:
		for si in wm.get_surface_count():
			parts.append([wm, si, Transform3D(Basis(Vector3.UP, PI if (wp as Vector3).x < 0 else 0.0), wp)])
	for pt in parts:
		var m: Mesh = pt[0]
		var si: int = pt[1]
		var xf: Transform3D = pt[2]
		var mat: = m.surface_get_material(si) as BaseMaterial3D
		var col: = Color(0.2, 0.2, 0.22)
		var rough: = 0.5
		var metal: = 0.2
		if mat != null:
			col = mat.albedo_color
			rough = mat.roughness
			metal = mat.metallic
		col.a = 1.0
		var arr: = m.surface_get_arrays(si)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var idx = arr[Mesh.ARRAY_INDEX]
		var order: PackedInt32Array = idx if idx != null and (idx as PackedInt32Array).size() > 0 else PackedInt32Array(range(v.size()))
		for i in order:
			st.set_color(col)
			st.set_uv2(Vector2(rough, metal))
			st.set_normal((xf.basis * n[i]).normalized() if n.size() > i else Vector3.UP)
			st.add_vertex(xf * v[i])
	st.index()
	st.commit(am)
	am.surface_set_material(am.get_surface_count() - 1, Kit.vc_material())
	_far_cache[key] = am
	return am

const RIM_STYLES: = ["silver", "dark", "steel", "sport5", "mesh", "deep"]
static func wheel_mesh(id: String, style_override: String = "") -> ArrayMesh:
	var d: = def(id)
	var style: String = d["rim"] if style_override == "" else style_override
	var key: = "%s_%s_%s" % [style, str(d["wr"]), str(d["sinif"] == "super")]
	if _wheel_cache.has(key):
		return _wheel_cache[key]
	var wr: float = d["wr"]
	var tw: = 0.24 if d["sinif"] != "super" else 0.3
	var rim_r: = wr * (0.62 if style not in ["dark", "sport5", "mesh", "deep"] else 0.7)
	var st_t: = SurfaceTool.new()
	st_t.begin(Mesh.PRIMITIVE_TRIANGLES)

	var prof: = [Vector2(rim_r, - tw * 0.5), Vector2(wr - 0.035, - tw * 0.5), Vector2(wr - 0.012, - tw * 0.46), Vector2(wr - 0.004, - tw * 0.4)]
	for gk in 9:
		var gy: = lerpf( - tw * 0.36, tw * 0.36, float(gk) / 8.0)
		var gr: = wr - (0.008 if gk % 2 == 1 else 0.0)
		prof.append(Vector2(gr, gy - 0.003))
		prof.append(Vector2(gr, gy + 0.003))
	prof.append_array([Vector2(wr - 0.004, tw * 0.4), Vector2(wr - 0.012, tw * 0.46), Vector2(wr - 0.035, tw * 0.5), Vector2(rim_r, tw * 0.5)])
	var seg: = 28
	var rc: = (rim_r + wr) * 0.5
	for i in seg:
		var a0: = float(i) / seg * TAU
		var a1: = float(i + 1) / seg * TAU
		for p in prof.size() - 1:
			var p0: Vector2 = prof[p]
			var p1: Vector2 = prof[p + 1]
			var v00: = Vector3(p0.y, cos(a0) * p0.x, sin(a0) * p0.x)
			var v01: = Vector3(p0.y, cos(a1) * p0.x, sin(a1) * p0.x)
			var v10: = Vector3(p1.y, cos(a0) * p1.x, sin(a0) * p1.x)
			var v11: = Vector3(p1.y, cos(a1) * p1.x, sin(a1) * p1.x)
			var am2: = (a0 + a1) * 0.5
			var mid: = (v00 + v01 + v10 + v11) * 0.25
			var out: = (mid - Vector3(0, cos(am2) * rc, sin(am2) * rc)).normalized()
			var face: = [v00, v10, v11, v00, v11, v01]
			if (v10 - v00).cross(v11 - v00).dot(out) > 0.0:
				face = [v00, v11, v10, v00, v01, v11]
			for v in face:
				st_t.set_normal(out)
				st_t.add_vertex(v)
	var st_r: = SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim_mat_key: = "rim_" + (style if style in ["silver", "dark", "steel"] else ("dark" if style == "deep" else "silver"))


	var rx: = Basis(Vector3(0, 0, 1), PI * 0.5)
	var face_x: = tw * 0.5 - 0.035
	var barrel: = CylinderMesh.new()
	barrel.top_radius = rim_r
	barrel.bottom_radius = rim_r
	barrel.height = tw * 0.8
	barrel.radial_segments = 28
	barrel.cap_top = false
	barrel.cap_bottom = false
	st_r.append_from(barrel, 0, Transform3D(rx, Vector3(0, 0, 0)))
	var lip: = CylinderMesh.new()
	lip.top_radius = rim_r + 0.012
	lip.bottom_radius = rim_r + 0.012
	lip.height = 0.022
	lip.radial_segments = 28
	lip.cap_top = false
	lip.cap_bottom = false
	st_r.append_from(lip, 0, Transform3D(rx, Vector3(face_x + 0.01, 0, 0)))

	var rim_ring: = TorusMesh.new()
	rim_ring.inner_radius = rim_r - 0.012
	rim_ring.outer_radius = rim_r + 0.014
	rim_ring.rings = 28
	rim_ring.ring_segments = 6
	st_r.append_from(rim_ring, 0, Transform3D(rx, Vector3(face_x + 0.018, 0, 0)))
	var nspoke: = 10 if style == "silver" else (6 if style == "dark" else 0)
	# v0.53.0: yeni jant tipleri — beş kalın kollu spor, ince örgü (mesh), derin çanaklı
	if style == "sport5":
		for i in 5:
			var ang5: = float(i) / 5.0 * TAU
			var sp5: = BoxMesh.new()
			sp5.size = Vector3(0.06, rim_r * 0.86, 0.075)
			st_r.append_from(sp5, 0, Transform3D(Basis(Vector3.RIGHT, ang5) * Basis(Vector3.UP, 0.25), Vector3(face_x - 0.008, 0, 0)).translated_local(Vector3(0, rim_r * 0.48, 0)))
	elif style == "mesh":
		for i in 14:
			for tw2 in [-0.35, 0.35]:
				var angm: = float(i) / 14.0 * TAU
				var spm: = BoxMesh.new()
				spm.size = Vector3(0.025, rim_r * 0.9, 0.014)
				st_r.append_from(spm, 0, Transform3D(Basis(Vector3.RIGHT, angm) * Basis(Vector3.FORWARD, 0.0) * Basis(Vector3.RIGHT, tw2), Vector3(face_x - 0.006, 0, 0)).translated_local(Vector3(0, rim_r * 0.5, 0)))
	elif style == "deep":
		var dish: = CylinderMesh.new()
		dish.top_radius = rim_r * 0.98
		dish.bottom_radius = rim_r * 0.55
		dish.height = 0.07
		dish.radial_segments = 28
		dish.cap_top = false
		dish.cap_bottom = false
		st_r.append_from(dish, 0, Transform3D(rx, Vector3(face_x - 0.03, 0, 0)))
		for i in 8:
			var angd: = float(i) / 8.0 * TAU
			var spd: = BoxMesh.new()
			spd.size = Vector3(0.04, rim_r * 0.5, 0.05)
			st_r.append_from(spd, 0, Transform3D(Basis(Vector3.RIGHT, angd), Vector3(face_x - 0.06, 0, 0)).translated_local(Vector3(0, rim_r * 0.32, 0)))
	for i in nspoke:
		var ang: = float(i) / nspoke * TAU
		var sp: = BoxMesh.new()
		sp.size = Vector3(0.05, rim_r * 0.82, 0.024 if style == "silver" else 0.04)

		st_r.append_from(sp, 0, Transform3D(Basis(Vector3.RIGHT, ang) * Basis(Vector3.FORWARD, 0.0), Vector3(face_x - 0.012, 0, 0)).translated_local(Vector3(0, rim_r * 0.5, 0)))
	if style == "steel":
		var cap: = SphereMesh.new()
		cap.radius = rim_r * 0.92
		cap.height = rim_r * 0.35
		cap.radial_segments = 24
		cap.rings = 6
		st_r.append_from(cap, 0, Transform3D(rx, Vector3(face_x - 0.03, 0, 0)))
	else:
		var cap2: = CylinderMesh.new()
		cap2.top_radius = 0.045
		cap2.bottom_radius = 0.055
		cap2.height = 0.03
		cap2.radial_segments = 14
		st_r.append_from(cap2, 0, Transform3D(rx, Vector3(face_x + 0.005, 0, 0)))
		for i in 5:
			var la: = float(i) / 5.0 * TAU + 0.3
			var nut: = CylinderMesh.new()
			nut.top_radius = 0.011
			nut.bottom_radius = 0.011
			nut.height = 0.025
			nut.radial_segments = 6
			st_r.append_from(nut, 0, Transform3D(rx, Vector3(face_x - 0.002, cos(la) * 0.075, sin(la) * 0.075)))
	var st_in: = SurfaceTool.new()
	st_in.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inner: = CylinderMesh.new()
	inner.top_radius = rim_r - 0.005
	inner.bottom_radius = rim_r - 0.005
	inner.height = 0.01
	inner.radial_segments = 24
	st_in.append_from(inner, 0, Transform3D(rx, Vector3( - tw * 0.15, 0, 0)))

	var cal: = BoxMesh.new()
	cal.size = Vector3(0.05, 0.14, 0.09)
	var st_c: = SurfaceTool.new()
	st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_c.append_from(cal, 0, Transform3D(Basis.IDENTITY, Vector3(face_x - 0.07, rim_r * 0.55, - rim_r * 0.35)))
	var st_d: = SurfaceTool.new()
	st_d.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bd: = CylinderMesh.new()
	bd.top_radius = rim_r * 0.82
	bd.bottom_radius = rim_r * 0.82
	bd.height = 0.025
	bd.radial_segments = 24
	st_d.append_from(bd, 0, Transform3D(rx, Vector3(0, 0, 0)))
	var am: = ArrayMesh.new()
	st_t.commit(am)
	st_r.commit(am)
	st_d.commit(am)
	st_in.commit(am)
	st_c.commit(am)
	am.surface_set_material(0, shared("tire"))
	am.surface_set_material(1, shared(rim_mat_key))
	am.surface_set_material(2, shared("brake_disc"))
	am.surface_set_material(3, shared("dark"))
	am.surface_set_material(4, shared("caliper_red" if style == "dark" else "caliper"))
	_wheel_cache[key] = am
	return am



static func _kit_into(st: SurfaceTool, k: Kit, xf: Transform3D = Transform3D.IDENTITY) -> void :

	var m: = k.mesh()
	if m.get_surface_count() > 0:
		st_append(st, m, xf)

static func _interior(sts: Dictionary, d: Dictionary, L: float, W: float, ihw: float, ibelt: float, roof: float, ws: float, rf: float, rr: float, rb: float) -> void :
	var k: = Kit.new()
	var zof: = func(t: float) -> float: return - L * 0.5 + t * L
	var two_seat: bool = d["sinif"] == "super"

	var zd: float = zof.call(ws + 0.035)
	# v0.57.0: iki tonlu, katmanlı torpido: üst yumuşak kaplama, alt panel, ahşap/alüminyum şerit, gösterge kaputu,
	# orta ekran ve havalandırma ızgaraları; göstergeler ışıklı (far yüzeyinde, gece daha parlak)
	var dash_top: = Color(0.09, 0.09, 0.1)
	var dash_low: = Color(0.2, 0.2, 0.21)
	var accent: = Color(0.42, 0.28, 0.16) if d["sinif"] in ["sedan", "suv", "station"] else Color(0.55, 0.56, 0.58)
	k.rbox(Vector3(ihw * 2.0, 0.1, 0.46), Vector3(0, ibelt - 0.03, zd - 0.02), dash_top, 0.3)
	k.rbox(Vector3(ihw * 2.0 - 0.02, 0.16, 0.12), Vector3(0, ibelt - 0.15, zd + 0.17), dash_low, 0.25)
	k.box(Vector3(ihw * 2.0 - 0.06, 0.025, 0.01), Vector3(0, ibelt - 0.09, zd + 0.235), accent)
	k.rbox(Vector3(0.38, 0.09, 0.16), Vector3( - W * 0.2, ibelt + 0.03, zd + 0.1), dash_top, 0.35)
	k.box(Vector3(0.33, 0.1, 0.012), Vector3( - W * 0.2, ibelt - 0.005, zd + 0.17), Color(0.02, 0.02, 0.025), Vector3(-0.25, 0, 0))
	k.rbox(Vector3(0.24, 0.15, 0.02), Vector3(0.0, ibelt + 0.02, zd + 0.2), Color(0.02, 0.02, 0.03), 0.2, Vector3(-0.3, 0, 0))
	for vx in [-1.0, -0.35, 0.35, 1.0]:
		var vxx: float = vx * (ihw - 0.12) if absf(vx) > 0.5 else vx * 0.32
		k.rbox(Vector3(0.1, 0.045, 0.02), Vector3(vxx, ibelt - 0.075, zd + 0.24), Color(0.04, 0.04, 0.045), 0.3)
		for g in 3:
			k.box(Vector3(0.085, 0.004, 0.006), Vector3(vxx, ibelt - 0.09 + g * 0.014, zd + 0.252), Color(0.3, 0.3, 0.32))
	# kapı panelleri: kolçak, cep, krom açma kolu
	for sx2 in [-1.0, 1.0]:
		var dx: float = sx2 * (ihw - 0.02)
		var zc: float = zof.call(lerpf(rf, rr, 0.32))
		k.rbox(Vector3(0.04, 0.3, (rr - rf) * L * 0.55), Vector3(dx, ibelt - 0.2, zc), dash_low, 0.2)
		k.rbox(Vector3(0.08, 0.04, 0.32), Vector3(dx - sx2 * 0.04, ibelt - 0.2, zc + 0.04), dash_top, 0.4)
		k.box(Vector3(0.02, 0.025, 0.08), Vector3(dx - sx2 * 0.025, ibelt - 0.08, zc - 0.12), Color(0.75, 0.76, 0.78))
		k.box(Vector3(0.012, 0.012, (rr - rf) * L * 0.5), Vector3(dx - sx2 * 0.022, ibelt - 0.06, zc), accent)

	var hip: = seat_hip(d)
	var sw: = Vector3( - W * 0.2, minf(ibelt + 0.03, hip + 0.55), zd + 0.3)
	# v0.61.0: direksiyon simidi artık ayrı ve direksiyonla dönüyor (Car._build_visual / CarCockpit.wheel_mesh);
	# burada yalnız direksiyon mili, mil kapağı ve iki kumanda kolu (sinyal / silecek)
	k.tube([sw + Vector3(0, -0.012, -0.02), sw + Vector3(0, -0.12, -0.22)], 0.025, "black", 8)
	k.rbox(Vector3(0.085, 0.075, 0.17), sw + Vector3(0, -0.07, -0.13), Color(0.06, 0.06, 0.065), 0.35, Vector3(-0.5, 0, 0))
	for stx in [-1.0, 1.0]:
		k.rbox(Vector3(0.1, 0.012, 0.014), sw + Vector3(stx * 0.085, -0.05, -0.09), Color(0.05, 0.05, 0.055), 0.4, Vector3(-0.5, 0, stx * -0.12))
		k.box(Vector3(0.02, 0.014, 0.016), sw + Vector3(stx * 0.135, -0.056, -0.088), Color(0.18, 0.18, 0.2))
	_cabin_details(k, d, L, W, ihw, ibelt, roof, ws, rf, rr, rb, hip, zd, dash_low, dash_top, accent)

	var kg: = Kit.new()
	for gx in [-0.065, 0.065]:
		kg.cyl(0.045, 0.006, Vector3( - W * 0.2 + gx, ibelt + 0.002, zd + 0.165), Color.WHITE, 18, Vector3(PI * 0.5 - 0.25, 0, 0))
	kg.box(Vector3(0.2, 0.11, 0.004), Vector3(0.0, ibelt + 0.02, zd + 0.21), Color.WHITE, Vector3(-0.3, 0, 0))
	_kit_into(sts["head"], kg)
	# v0.54.0: tavan döşemesi — camdan bakınca tavanın içi görünür (araba üstü açık gibi görünmüyordu)
	k.rbox(Vector3(ihw * 2.0 - 0.04, 0.03, (rr - rf) * L + 0.1), Vector3(0, roof - 0.045, zof.call((rf + rr) * 0.5)), Color(0.78, 0.77, 0.75), 0.05)
	k.rbox(Vector3(0.18, 0.05, 0.06), Vector3(0, roof - 0.08, zof.call(rf) + 0.12), "black", 0.2)   # iç dikiz aynası
	var zs: float = zof.call(lerpf(rf, rr, 0.38 if not two_seat else 0.55))
	for sx in ([-1.0, 1.0]):
		var x: float = sx * W * 0.2
		k.rbox(Vector3(0.46, 0.14, 0.5), Vector3(x, hip - 0.03, zs - 0.28), SEAT_BASE, 0.25)
		k.rbox(Vector3(0.46, 0.62, 0.13), Vector3(x, hip + 0.28, zs), SEAT_BASE, 0.25, Vector3(-0.22, 0, 0))
		# v0.57.0: yan destekler ve dikişli orta panel (kova koltuk görünümü)
		for bx in [-1.0, 1.0]:
			k.rbox(Vector3(0.07, 0.1, 0.46), Vector3(x + bx * 0.2, hip + 0.03, zs - 0.28), SEAT_BASE.darkened(0.12), 0.45)
			k.rbox(Vector3(0.07, 0.5, 0.12), Vector3(x + bx * 0.2, hip + 0.27, zs - 0.03), SEAT_BASE.darkened(0.12), 0.45, Vector3(-0.22, 0, 0))
		k.rbox(Vector3(0.26, 0.42, 0.02), Vector3(x, hip + 0.3, zs - 0.07), SEAT_BASE.darkened(0.2), 0.3, Vector3(-0.22, 0, 0))
		k.box(Vector3(0.28, 0.25, 0.01), Vector3(x, hip + 0.05, zs - 0.3), SEAT_BASE.darkened(0.2), Vector3(PI * 0.5, 0, 0))
		k.rbox(Vector3(0.24, 0.17, 0.1), Vector3(x, hip + 0.69, zs + 0.06), SEAT_BASE, 0.4, Vector3(-0.15, 0, 0))
		k.cyl(0.008, 0.08, Vector3(x - 0.06, hip + 0.6, zs + 0.05), "chrome", 6)
		k.cyl(0.008, 0.08, Vector3(x + 0.06, hip + 0.6, zs + 0.05), "chrome", 6)

	# v0.57.0: orta konsol — vites körüğü ve topuzu, bardaklık, el freni, kolçak
	k.rbox(Vector3(0.2, 0.2, 0.7), Vector3(0, ibelt - 0.31, zs - 0.36), Color(0.07, 0.07, 0.08), 0.25)
	k.box(Vector3(0.18, 0.006, 0.66), Vector3(0, ibelt - 0.205, zs - 0.36), accent)
	k.cyl(0.035, 0.03, Vector3(0, ibelt - 0.19, zd + 0.48), Color(0.03, 0.03, 0.03), 12)
	k.cyl(0.009, 0.14, Vector3(0, ibelt - 0.12, zd + 0.48), "chrome", 6)
	k.sphere(0.03, Vector3(0, ibelt - 0.04, zd + 0.48), Color(0.05, 0.05, 0.055), 10, Vector3(1, 1.2, 1))
	for cz in [0.0, 0.09]:
		k.cyl(0.035, 0.012, Vector3(0, ibelt - 0.205, zs - 0.6 + cz), Color(0.01, 0.01, 0.01), 12)
	k.rbox(Vector3(0.04, 0.03, 0.2), Vector3(0.04, ibelt - 0.19, zs - 0.42), Color(0.1, 0.1, 0.11), 0.4, Vector3(-0.25, 0, 0))
	k.rbox(Vector3(0.2, 0.06, 0.28), Vector3(0, ibelt - 0.18, zs - 0.12), dash_low, 0.45)
	if not two_seat:

		var zb: float = zof.call(lerpf(rf, rr, REAR_T))
		k.rbox(Vector3(ihw * 1.9, 0.14, 0.45), Vector3(0, hip - 0.03, zb - 0.28), SEAT_BASE, 0.25)
		k.rbox(Vector3(ihw * 1.9, 0.55, 0.14), Vector3(0, hip + 0.26, zb), SEAT_BASE, 0.25, Vector3(-0.2, 0, 0))
		for sx in [-0.55, 0.55]:
			k.rbox(Vector3(0.22, 0.13, 0.09), Vector3(sx * ihw, hip + 0.62, zb + 0.06), SEAT_BASE, 0.4)
		if d["pillar"] in ["sedan", "fast"]:
			k.box(Vector3(ihw * 1.9, 0.02, 0.35), Vector3(0, ibelt - 0.02, zof.call(rb) - 0.25), "black")
	_kit_into(sts["interior"], k)

## v0.61.0: kabin kabuğu ve ayrıntılar — gövde tüpünün kabin üstü açıldığı için taban, yan döşemeler, ön (torpido arkası)
## ve arka bölmeler, orta tünel; pedallar, paspaslar, güneşlikler, tavan lambası, klima düğmeleri, dörtlü flaşör,
## torpido gözü, kapı hoparlörleri, cam düğmeleri ve ön emniyet kemerleri
static func _cabin_details(k: Kit, d: Dictionary, L: float, W: float, ihw: float, ibelt: float, roof: float, ws: float, rf: float, rr: float, rb: float, hip: float, zd: float, dash_low: Color, dash_top: Color, accent: Color) -> void:
	var zof: = func(t: float) -> float: return - L * 0.5 + t * L
	var belt: Array = d["belt"]
	var gc: float = d["gc"]
	var two_seat: bool = d["sinif"] == "super"
	var t0: = ws + 0.03
	var t1: = rb - 0.015
	var z0: float = zof.call(t0)
	var z1: float = zof.call(t1)
	var floor_y: = maxf(gc + 0.1, hip - 0.46 * seat_scale(d) - 0.03)
	var carpet: = Color(0.055, 0.055, 0.06)
	var trim: = Color(0.12, 0.12, 0.13)
	var wx: = ihw + 0.022
	# tekerlek davlumbazı tabanı yükseltir (taban davlumbazdan dışarı taşmasın)
	var arch_r: float = float(d["wr"]) + 0.07
	var tf: float = float(d["foh"]) / L
	var tr: float = (float(d["foh"]) + float(d["wb"])) / L
	var NSEG: = 10
	for i in NSEG:
		var ta: = lerpf(t0, t1, float(i) / NSEG)
		var tb: = lerpf(t0, t1, float(i + 1) / NSEG)
		var tm: = (ta + tb) * 0.5
		var za: float = zof.call(ta)
		var zb: float = zof.call(tb)
		var zm: = (za + zb) * 0.5
		var fy: = floor_y
		for tax in [tf, tr]:
			var ax_z: float = zof.call(tax)
			var dz: = maxf(0.0, absf(zm - ax_z) - (zb - za) * 0.5)
			if dz < arch_r:
				fy = maxf(fy, float(d["wr"]) + sqrt(arch_r * arch_r - dz * dz) + 0.01)
		var by: float = _interp(belt, tm)
		k.box(Vector3(wx * 2.0, 0.02, zb - za + 0.004), Vector3(0, fy, zm), carpet)
		for sx in [-1.0, 1.0]:
			var h: = by - 0.012 - fy
			k.box(Vector3(0.02, h, zb - za + 0.004), Vector3(sx * wx, fy + h * 0.5, zm), trim)
			k.box(Vector3(0.06, 0.02, zb - za + 0.004), Vector3(sx * (ihw + 0.02), by - 0.008, zm), dash_top)
	var by0: float = _interp(belt, t0)
	var by1: float = _interp(belt, t1)
	k.box(Vector3(wx * 2.0 + 0.04, by0 - floor_y, 0.02), Vector3(0, (by0 + floor_y) * 0.5, z0), trim)
	k.box(Vector3(wx * 2.0 + 0.04, by1 - floor_y, 0.02), Vector3(0, (by1 + floor_y) * 0.5, z1), trim)
	k.box(Vector3(wx * 2.0, 0.02, 0.2), Vector3(0, by1 - 0.012, z1 - 0.1), dash_top)
	# B direği iç kaplaması (cama bakınca direğin içi gövde rengi görünmesin)
	if not two_seat and str(d["pillar"]) != "fast":
		var ztb: float = zof.call((rf + rr) * 0.5)
		var ph2: = roof - 0.06 - ibelt
		for sx in [-1.0, 1.0]:
			k.rbox(Vector3(0.03, ph2, 0.06 * L - 0.02), Vector3(sx * (ihw + 0.005), ibelt + ph2 * 0.5, ztb), trim, 0.3)
	# orta tünel
	var zs: float = zof.call(lerpf(rf, rr, 0.38 if not two_seat else 0.55))
	k.rbox(Vector3(0.24, 0.14, zs - z0), Vector3(0, floor_y + 0.07, (z0 + zs) * 0.5), carpet, 0.3)
	# pedallar ve paspaslar
	var px: = - W * 0.2
	for pdl in 3:
		var ox: = (float(pdl) - 1.0) * 0.085
		var gas: = pdl == 2
		var ph: = 0.1 if gas else 0.07
		var pz: = z0 + 0.13
		k.tube([Vector3(px + ox, floor_y + 0.22, z0 + 0.06), Vector3(px + ox, floor_y + 0.06 + ph * 0.5, pz)], 0.007, "dark_steel", 6)
		k.rbox(Vector3(0.05 if gas else 0.065, ph, 0.012), Vector3(px + ox, floor_y + 0.06, pz), Color(0.1, 0.1, 0.11), 0.3, Vector3(-0.6, 0, 0))
		k.box(Vector3(0.04 if gas else 0.055, ph * 0.8, 0.003), Vector3(px + ox, floor_y + 0.062, pz + 0.007), "alu", Vector3(-0.6, 0, 0))
	for sx in [-1.0, 1.0]:
		k.box(Vector3(0.42, 0.006, 0.5), Vector3(sx * W * 0.2, floor_y + 0.013, zs - 0.62), Color(0.025, 0.025, 0.03))
		if not two_seat:
			var zb2: float = zof.call(lerpf(rf, rr, REAR_T))
			k.box(Vector3(0.38, 0.006, 0.34), Vector3(sx * W * 0.2, floor_y + 0.013, zb2 - 0.55), Color(0.025, 0.025, 0.03))
	# güneşlikler, tavan lambası
	for sx in [-1.0, 1.0]:
		k.rbox(Vector3(0.34, 0.016, 0.16), Vector3(sx * W * 0.2, roof - 0.07, zof.call(rf) + 0.1), Color(0.72, 0.71, 0.69), 0.3, Vector3(0.18, 0, 0))
		k.cyl(0.006, 0.05, Vector3(sx * (W * 0.2 - 0.15), roof - 0.06, zof.call(rf) + 0.04), "black", 6, Vector3(0, 0, PI * 0.5))
	var zl: float = zof.call(lerpf(rf, rr, 0.18))
	k.rbox(Vector3(0.22, 0.03, 0.11), Vector3(0, roof - 0.065, zl), Color(0.2, 0.2, 0.21), 0.35)
	k.rbox(Vector3(0.14, 0.012, 0.07), Vector3(0, roof - 0.082, zl), Color(0.95, 0.93, 0.85), 0.3)
	# klima düğmeleri, dörtlü flaşör
	for kx in [-0.075, 0.0, 0.075]:
		k.cyl(0.02, 0.018, Vector3(kx, ibelt - 0.125, zd + 0.24), Color(0.08, 0.08, 0.09), 16, Vector3(PI * 0.5, 0, 0))
		k.cyl(0.021, 0.004, Vector3(kx, ibelt - 0.125, zd + 0.244), "chrome", 16, Vector3(PI * 0.5, 0, 0))
		k.box(Vector3(0.003, 0.012, 0.003), Vector3(kx, ibelt - 0.115, zd + 0.25), Color(0.9, 0.9, 0.9))
	k.rbox(Vector3(0.03, 0.02, 0.012), Vector3(0, ibelt - 0.058, zd + 0.248), Color(0.7, 0.08, 0.05), 0.3)
	# torpido gözü (yolcu tarafı)
	var gx: = W * 0.2
	var gy: = ibelt - 0.168
	var gz: = zd + 0.232
	k.box(Vector3(0.32, 0.004, 0.003), Vector3(gx, gy + 0.055, gz), Color(0.03, 0.03, 0.035))
	k.box(Vector3(0.32, 0.004, 0.003), Vector3(gx, gy - 0.055, gz), Color(0.03, 0.03, 0.035))
	for sx in [-1.0, 1.0]:
		k.box(Vector3(0.004, 0.11, 0.003), Vector3(gx + sx * 0.16, gy, gz), Color(0.03, 0.03, 0.035))
	k.rbox(Vector3(0.07, 0.014, 0.012), Vector3(gx, gy + 0.03, gz + 0.004), "chrome", 0.4)
	# kapı hoparlörü, cam düğmeleri, kemerler
	var zc: float = zof.call(lerpf(rf, rr, 0.32))
	for sx2 in [-1.0, 1.0]:
		var dx: float = sx2 * (ihw - 0.02)
		k.cyl(0.055, 0.008, Vector3(dx - sx2 * 0.022, ibelt - 0.29, zc + 0.16), Color(0.025, 0.025, 0.03), 18, Vector3(0, 0, PI * 0.5))
		k.cyl(0.045, 0.004, Vector3(dx - sx2 * 0.027, ibelt - 0.29, zc + 0.16), Color(0.12, 0.12, 0.13), 18, Vector3(0, 0, PI * 0.5))
		k.cyl(0.015, 0.006, Vector3(dx - sx2 * 0.029, ibelt - 0.29, zc + 0.16), "chrome", 12, Vector3(0, 0, PI * 0.5))
		for wsw in 2:
			k.rbox(Vector3(0.022, 0.008, 0.03), Vector3(dx - sx2 * 0.05, ibelt - 0.176, zc + 0.12 + wsw * 0.04), Color(0.03, 0.03, 0.035), 0.4)
		var bx: float = sx2 * W * 0.2
		var top: = Vector3(sx2 * (ihw - 0.035), hip + 0.6, zs + 0.06)
		var low: = Vector3(sx2 * (ihw - 0.05), hip + 0.03, zs - 0.06)
		k.tube([top, top.lerp(low, 0.5) + Vector3(0, 0, 0.012), low], 0.008, Color(0.1, 0.1, 0.11), 6)
		k.rbox(Vector3(0.025, 0.05, 0.03), top + Vector3(0, 0.02, 0), Color(0.07, 0.07, 0.075), 0.4)
		var bk: = Vector3(bx - sx2 * 0.27, hip + 0.06, zs - 0.12)
		k.rbox(Vector3(0.03, 0.07, 0.035), bk, Color(0.05, 0.05, 0.055), 0.4)
		k.box(Vector3(0.016, 0.012, 0.02), bk + Vector3(0, 0.037, 0), Color(0.7, 0.08, 0.05))

## v0.46.0: koltuklar (araç yerel koordinatında, oturan modelin kök noktası; model kökü kalçanın 0,46 m altında).
## [sürücü, ön yolcu, arka sol, arka sağ] — iki kişilik spor arabada yalnız ilk ikisi. "wheel": direksiyon merkezi.
static var _seat_cache: Dictionary = {}
## v0.51.0: oturan kişinin ölçeği ve kalçadan baş tepesine yükseklik (ölçekli) — kafa tavana değmesin
const SEAT_SCALE: = 0.93
const SEATED_H: = 1.02
## Koltukta kalça yüksekliği (gövde yerel): bel çizgisinin biraz altı, ama baş tavanın 5 cm altında kalacak kadar
static func seat_hip(d: Dictionary) -> float:
	var cab: Array = d["cabin"]
	var ibelt: float = _interp(d["belt"], (float(cab[1]) + float(cab[2])) * 0.5)
	return minf(ibelt - 0.3, float(cab[4]) - 0.05 - SEATED_H * seat_scale(d))

## v0.54.0: çok basık arabalarda (konsept, süper) oturan kişi biraz küçültülür ki yere gömülmeden tavana sığsın
static func seat_scale(d: Dictionary) -> float:
	var cab: Array = d["cabin"]
	var ibelt: float = _interp(d["belt"], (float(cab[1]) + float(cab[2])) * 0.5)
	var hip_min: = maxf(ibelt - 0.62, float(d["gc"]) + 0.12)
	return clampf((float(cab[4]) - 0.05 - hip_min) / SEATED_H, 0.82, SEAT_SCALE)
## v0.51.0: arka koltuk sırası tavanın düz kısmına alındı (eskiden 0,92 — arka cam eğimine denk geliyor, kafalar tavandan çıkıyordu)
const REAR_T: = 0.84
static func seat_points(id: String) -> Dictionary:
	if _seat_cache.has(id):
		return _seat_cache[id]
	var d: = def(id)
	var L: float = d["L"]
	var W: float = d["W"]
	var cab: Array = d["cabin"]
	var ws: float = cab[0]
	var rf: float = cab[1]
	var rr: float = cab[2]
	var ibelt: float = _interp(d["belt"], (rf + rr) * 0.5)
	var two_seat: bool = d["sinif"] == "super"
	var zof: = func(t: float) -> float: return - L * 0.5 + t * L
	var zs: float = zof.call(lerpf(rf, rr, 0.38 if not two_seat else 0.55))
	var hip_y: = seat_hip(d)
	var root_y: = hip_y - 0.46 * seat_scale(d)
	var seats: Array = []
	for sx in [-1.0, 1.0]:
		seats.append(Vector3(sx * W * 0.2, root_y, zs - 0.22))
	if not two_seat:
		var zb: float = zof.call(lerpf(rf, rr, REAR_T))
		for sx in [-1.0, 1.0]:
			seats.append(Vector3(sx * W * 0.21, root_y, zb - 0.2))
	var zd: float = zof.call(ws + 0.035)
	var out: = {"seats": seats, "wheel": Vector3(- W * 0.2, hip_y + 0.55, zd + 0.3)}
	_seat_cache[id] = out
	return out

static func _mirror(sts: Dictionary, sx: float, mhw: float, myb: float, mz: float) -> void :

	var kt: = Kit.new()
	kt.box(Vector3(0.07, 0.025, 0.05), Vector3(sx * (mhw - 0.06), myb + 0.07, mz + 0.01), "black")
	_kit_into(sts["trim"], kt)
	var kp: = Kit.new()
	kp.rbox(Vector3(0.17, 0.1, 0.075), Vector3(sx * (mhw + 0.02), myb + 0.11, mz), Color.WHITE, 0.3, Vector3(0, - sx * 0.12, 0))
	_kit_into(sts["paint"], kp)
	var kc: = Kit.new()
	kc.box(Vector3(0.14, 0.075, 0.006), Vector3(sx * (mhw + 0.025), myb + 0.11, mz + 0.04), "chrome", Vector3(0, - sx * 0.12, 0))
	_kit_into(sts["chrome"], kc)

static func _exterior_details(sts: Dictionary, d: Dictionary, L: float, W: float, gc: float, ws: float, rf: float, rr: float, rb: float, roof: float, cw: float, tumble: float, yhf: float, yhr: float, zf: float, zr: float, classic: bool, chrome_b: bool) -> void :
	var belt: Array = d["belt"]
	var sinif: String = d["sinif"]

	var wz: = - L * 0.5 + (ws + 0.012) * L
	var wy: float = _interp(belt, ws + 0.012) + 0.025
	var kw: = Kit.new()
	for sx in [-1.0, 1.0]:
		kw.box(Vector3(0.48, 0.012, 0.018), Vector3(sx * W * 0.14 - 0.06, wy, wz + 0.02), "black", Vector3(0, 0, sx * 0.05))
		kw.cyl(0.014, 0.025, Vector3(sx * W * 0.14 + 0.16 * sx, wy - 0.008, wz), "black", 8)

	var az: = - L * 0.5 + (rr - 0.01) * L
	kw.tube([Vector3(W * 0.12, roof - 0.005, az), Vector3(W * 0.12, roof + 0.03, az + 0.02), Vector3(W * 0.12, roof + 0.2, az + 0.12)], [0.012, 0.004, 0.002], "black", 5)

	# v0.27.5: ön alt ızgara artık ana tampon detaylarında (build_body_mesh)
	if classic or sinif == "suv":
		var tr: = (float(d["foh"]) + float(d["wb"])) / L
		for sx in [-1.0, 1.0]:
			kw.box(Vector3(0.24, 0.22, 0.012), Vector3(sx * (W * 0.5 - 0.17), gc + 0.12, - L * 0.5 + tr * L + float(d["wr"]) + 0.12), "black")

	if sinif in ["suv", "station"]:
		var t0: = rf + 0.02
		var t1: = rr - 0.02
		for sx in [-1.0, 1.0]:
			var xr: float = W * 0.5 * cw * (1.0 - tumble) * 0.86 * sx
			kw.box(Vector3(0.035, 0.035, (t1 - t0) * L), Vector3(xr, roof + 0.06, - L * 0.5 + (t0 + t1) * 0.5 * L), "black")
			for tt in [t0, t1]:
				kw.box(Vector3(0.04, 0.06, 0.06), Vector3(xr, roof + 0.03, - L * 0.5 + tt * L), "black")
	_kit_into(sts["trim"], kw)

	var ks: = Kit.new()
	for sx in [-1.0, 1.0]:
		var tz: = - L * 0.5 + (float(d["foh"]) / L + 0.06) * L
		var hy: float = _interp(belt, 0.15) - 0.1
		ks.box(Vector3(0.012, 0.03, 0.07), Vector3(sx * (_side_x(d, 0.15, hy) + 0.004), hy, tz), "orange")
	_kit_into(sts["signal"], ks)

	# amblemler: ön kaput ucu ve bagaj kapağı, yüzeye oturur
	var kc: = Kit.new()
	var ey: = yhf - 0.06
	kc.cyl(0.04, 0.012, Vector3(0, ey, _end_z(d, 0.04, ey, true) - 0.002), "chrome", 14, Vector3(PI * 0.5, 0, 0))
	var ey2: = yhr - 0.05
	kc.cyl(0.035, 0.012, Vector3(0, ey2, _end_z(d, 0.04, ey2, false) + 0.002), "chrome", 14, Vector3(PI * 0.5, 0, 0))
	_kit_into(sts["chrome"], kc)
	var kd: = Kit.new()
	var fy: float = _interp(belt, 0.82) - 0.14
	kd.cyl(0.06, 0.006, Vector3(_side_x(d, 0.82, fy) + 0.002, fy, - L * 0.5 + 0.82 * L), "black", 14, Vector3(0, 0, PI * 0.5))
	_kit_into(sts["dark"], kd)


static func add_plate_labels(body: Node3D, id: String, text: String) -> void :
	var d: = def(id)
	var L: float = d["L"]
	var gc: float = d["gc"]
	for front in [true, false]:
		var lb: = Label3D.new()
		lb.text = text
		# v0.57.0: plaka yazısı yüksek çözünürlükte (yakından bulanık değil), daha uzaktan okunur
		lb.font_size = 72
		lb.pixel_size = 0.00135
		lb.modulate = Color(0.03, 0.03, 0.04)
		lb.outline_size = 0
		lb.double_sided = false
		lb.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		lb.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
		lb.visibility_range_end = 40.0
		lb.position = Vector3(0.035, gc + (0.24 if front else 0.36), _end_z(d, 0.28, gc + (0.24 if front else 0.36), front) + (-0.024 if front else 0.024))
		lb.rotation.y = PI if front else 0.0
		lb.set_meta("plaka", text)   # v0.79.0: özel plaka bu etiketleri bulur (eski piksel boyu eşleştirmesi bozulmuştu)
		body.add_child(lb)
		var tr: = Label3D.new()
		tr.text = "TR"
		tr.font_size = 30
		tr.pixel_size = 0.00135
		tr.modulate = Color(1, 1, 1)
		tr.outline_size = 0
		tr.double_sided = false
		tr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		tr.visibility_range_end = 25.0
		tr.position = Vector3(-0.235, lb.position.y - 0.025, lb.position.z + (-0.006 if front else 0.006))
		tr.rotation.y = lb.rotation.y
		body.add_child(tr)

static func random_plate(rng: RandomNumberGenerator = null) -> String:
	var r: = rng
	if r == null:
		r = RandomNumberGenerator.new()
		r.randomize()
	var letters: = "ABCDEFGHJKLMNPRSTUVYZ"
	var n: = r.randi_range(1, 3)
	var s: = ""
	for i in n:
		s += letters[r.randi() % letters.length()]
	return "34 %s %d" % [s, r.randi_range(10, 9999) if n == 1 else (r.randi_range(10, 999) if n == 2 else r.randi_range(10, 99))]



const STICKERS: = ["MAŞALLAH", "Allah Korusun", "Nazar Değmesin", "Hız Değil Huzur", "Yavaş Gel Abi", "ANNEMİN DUASI"]
static func add_decor(body: Node3D, id: String, rng: RandomNumberGenerator = null) -> void :
	var r: = rng
	if r == null:
		r = RandomNumberGenerator.new()
		r.randomize()
	var d: = def(id)
	var L: float = d["L"]
	var cab: Array = d["cabin"]
	var rf: float = cab[1]
	var rb: float = cab[3]
	var roof: float = cab[4]
	var belt: Array = d["belt"]
	var mz: = - L * 0.5 + (rf + 0.02) * L
	var mi: = MeshInstance3D.new()
	var kind: = r.randi() % 4
	mi.mesh = Kit.cached("car_deco_%d" % kind, func(k: Kit): _deco(k, kind))
	mi.position = Vector3(0, roof - 0.05, mz)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 25.0
	body.add_child(mi)

	if d["pillar"] in ["sedan", "fast"] and r.randf() < 0.45:
		var tb: = MeshInstance3D.new()
		tb.mesh = Kit.cached("car_tissue", _tissue)
		tb.position = Vector3(0.25, _interp(belt, rb) - 0.02, - L * 0.5 + rb * L - 0.2)
		tb.visibility_range_end = 25.0
		body.add_child(tb)

	if r.randf() < 0.35:
		var lb: = Label3D.new()
		lb.text = STICKERS[r.randi() % STICKERS.size()]
		lb.font_size = 40
		lb.pixel_size = 0.004
		lb.modulate = Color(0.95, 0.95, 0.95)
		lb.outline_size = 0
		lb.double_sided = false
		lb.visibility_range_end = 30.0
		# v0.27.5: yazı arka camın yüzeyine, camın eğimiyle; daha küçük
		lb.pixel_size = 0.0026
		var rr2: float = cab[2]
		var p_of: = func(f: float) -> Vector3:
			var tt: = lerpf(rr2, rb, f)
			var yb2: float = _interp(belt, rb)
			var yy: = lerpf(roof, yb2, pow(f, 1.3 if d["pillar"] != "wagon" else 2.6))
			return Vector3(0, yy, - L * 0.5 + tt * L)
		var pa: Vector3 = p_of.call(0.5)
		var pb: Vector3 = p_of.call(0.62)
		var dirv: = (pb - pa).normalized()
		var nrm: = Vector3(0, dirv.z, -dirv.y)
		if nrm.z < 0.0:
			nrm = -nrm
		lb.position = pa + nrm * 0.012
		lb.rotation = Vector3(atan2(-dirv.y, dirv.z) - PI * 0.5, 0, 0)
		body.add_child(lb)

static func _tissue(k: Kit) -> void :
	k.rbox(Vector3(0.24, 0.09, 0.12), Vector3(0, 0.045, 0), Color(0.85, 0.4, 0.5), 0.15)
	k.rbox(Vector3(0.08, 0.04, 0.05), Vector3(0, 0.1, 0), "white", 0.6)


static func _deco(k: Kit, kind: int) -> void :
	k.rbox(Vector3(0.24, 0.07, 0.03), Vector3(0, -0.08, 0), "black", 0.3)
	k.box(Vector3(0.22, 0.055, 0.004), Vector3(0, -0.08, -0.017), "chrome")
	k.cyl(0.008, 0.06, Vector3(0, -0.03, 0.01), "black", 6)
	if kind == 0:
		k.tube([Vector3(0, -0.1, 0), Vector3(0, -0.2, 0)], 0.002, "red", 4, false)
		k.cyl(0.03, 0.01, Vector3(0, -0.23, 0), Color(0.05, 0.2, 0.75), 16, Vector3(PI * 0.5, 0, 0))
		k.cyl(0.02, 0.012, Vector3(0, -0.23, 0), "white", 14, Vector3(PI * 0.5, 0, 0))
		k.cyl(0.012, 0.014, Vector3(0, -0.23, 0), Color(0.3, 0.6, 0.95), 12, Vector3(PI * 0.5, 0, 0))
		k.cyl(0.005, 0.016, Vector3(0, -0.23, 0), "black", 8, Vector3(PI * 0.5, 0, 0))
	elif kind == 1:
		for i in 14:
			var a: = PI * i / 13.0
			k.sphere(0.008, Vector3(sin(a) * 0.05, -0.1 - sin(a) * 0.09 - (1.0 - cos(a)) * 0.02, 0), Color(0.45, 0.2, 0.08), 5)
		k.cyl(0.006, 0.04, Vector3(0, -0.24, 0), Color(0.45, 0.2, 0.08), 6)
	elif kind == 2:
		k.tube([Vector3(0, -0.1, 0), Vector3(0, -0.16, 0)], 0.0015, "white", 4, false)
		k.extrude(PackedVector2Array([Vector2(0, 0), Vector2(0.035, -0.04), Vector2(0.018, -0.04), Vector2(0.04, -0.08), Vector2(0.01, -0.08), Vector2(0.01, -0.1), Vector2(-0.01, -0.1), Vector2(-0.01, -0.08), Vector2(-0.04, -0.08), Vector2(-0.018, -0.04), Vector2(-0.035, -0.04)]), 0.003, Vector3(0, -0.16, 0), "green")


## v0.81.0: uzak araç vekili — gövde kutusu + camlı kabin (yamuk prizma) + 4 tekerlek kutusu, ~110 üçgen, tek yüzey,
## köşe renkli (boya rengi gömülü). Gerçek modelin 50 bin üçgeni yerine uzakta bu çizilir.
static var _proxy_cache: Dictionary = {}
static func proxy_mesh(id: String, paint: Color) -> ArrayMesh:
	var key: = "%s_%s" % [id, paint.to_html(false)]
	if _proxy_cache.has(key):
		return _proxy_cache[key]
	var d: = def(id)
	var L: float = d["L"]
	var W: float = d["W"]
	var gc: float = d["gc"]
	var cab: Array = d["cabin"]
	var roof: float = cab[4]
	var belt: = 0.0
	for bp in d.get("belt", [[0.0, roof * 0.6]]):
		belt += float(bp[1])
	belt /= maxf(1.0, float((d.get("belt", [[0, 0]]) as Array).size()))
	belt = clampf(belt, gc + 0.3, roof - 0.15)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glass: = Color(0.12, 0.15, 0.18)
	var dark: = Color(0.06, 0.06, 0.07)
	var z0: = -L * 0.5
	# alt gövde
	_pbox(st, Vector3(-W * 0.5, gc + 0.12, z0 + 0.05), Vector3(W * 0.5, belt, -z0 - 0.05), paint)
	# kabin: alt kenar cam çizgisinde t0..t3, tavan t1..t2
	var cw: = W * float(cab[5]) * 0.5
	var zb0: = z0 + float(cab[0]) * L
	var zb1: = z0 + float(cab[3]) * L
	var zt0: = z0 + float(cab[1]) * L
	var zt1: = z0 + float(cab[2]) * L
	var p: = [Vector3(-cw, belt, zb0), Vector3(cw, belt, zb0), Vector3(cw, belt, zb1), Vector3(-cw, belt, zb1),
		Vector3(-cw * 0.92, roof, zt0), Vector3(cw * 0.92, roof, zt0), Vector3(cw * 0.92, roof, zt1), Vector3(-cw * 0.92, roof, zt1)]
	_pquad(st, p[4], p[5], p[6], p[7], paint)          # tavan
	_pquad(st, p[0], p[1], p[5], p[4], glass)          # ön cam
	_pquad(st, p[2], p[3], p[7], p[6], glass)          # arka cam
	_pquad(st, p[1], p[2], p[6], p[5], glass)          # sağ camlar
	_pquad(st, p[3], p[0], p[4], p[7], glass)          # sol camlar
	# tekerlekler
	var wr: float = d["wr"]
	var wx: = W * 0.5 - 0.12
	var zf: = z0 + float(d["foh"])
	var zr: = zf + float(d["wb"])
	for wz in [zf, zr]:
		for sx in [-1.0, 1.0]:
			_pbox(st, Vector3(sx * wx - 0.12, 0.0, wz - wr * 0.9), Vector3(sx * wx + 0.12, wr * 2.0, wz + wr * 0.9), dark)
	st.generate_normals()
	var am: = st.commit()
	am.surface_set_material(0, Kit.vc_material())
	_proxy_cache[key] = am
	return am

static func _pquad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, e: Vector3, col: Color) -> void:
	# dışa bakan yüz: noktalar dışarıdan bakınca saat yönünün tersine verilir, Godot için ters çevrilir
	for v in [a, c, b, a, e, c]:
		st.set_color(col)
		st.set_uv2(Vector2(0.5, 0.1))
		st.add_vertex(v)

static func _pbox(st: SurfaceTool, mn: Vector3, mx: Vector3, col: Color) -> void:
	var c: = func(i: int) -> Vector3: return Vector3(mx.x if i & 4 else mn.x, mx.y if i & 2 else mn.y, mx.z if i & 1 else mn.z)
	_pquad(st, c.call(0), c.call(1), c.call(3), c.call(2), col)   # -x
	_pquad(st, c.call(4), c.call(6), c.call(7), c.call(5), col)   # +x
	_pquad(st, c.call(2), c.call(3), c.call(7), c.call(6), col)   # üst
	_pquad(st, c.call(0), c.call(4), c.call(5), c.call(1), col)   # alt
	_pquad(st, c.call(0), c.call(2), c.call(6), c.call(4), col)   # -z
	_pquad(st, c.call(1), c.call(5), c.call(7), c.call(3), col)   # +z

## dünyaya yerleştirilmiş sabit (dekor) araçlar: ağır gövde 45 m'den sonra vekile geçer
static func lod_static_cars(root: Node) -> int:
	var heavy: = {}
	for k in _mesh_cache:
		heavy[_mesh_cache[k]] = str(k).split("#")[0]
	var n: = 0
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var gi: MeshInstance3D = mi
		if gi.mesh == null or not heavy.has(gi.mesh) or gi.has_meta("vekil"):
			continue
		if _in_car(gi):
			continue
		var id: String = heavy[gi.mesh]
		var paint: = Color(0.6, 0.6, 0.6)
		var pm = gi.get_surface_override_material(0)
		if pm is BaseMaterial3D:
			paint = (pm as BaseMaterial3D).albedo_color
		gi.visibility_range_end = FAR_D
		gi.visibility_range_end_margin = 4.0
		gi.set_meta("vekil", true)
		# kardeş tekerlekler de kısa menzil
		for sib in gi.get_parent().get_children():
			if sib is MeshInstance3D and sib != gi and (sib as MeshInstance3D).visibility_range_end == 0.0:
				(sib as MeshInstance3D).visibility_range_end = FAR_D
		var px: = MeshInstance3D.new()
		px.name = "AracVekil"
		px.mesh = proxy_mesh(id, paint)
		px.position = Vector3(0, -float(def(id)["gc"]) - 0.05, 0)
		px.visibility_range_begin = FAR_D
		px.visibility_range_begin_margin = 4.0
		px.visibility_range_end = 170.0
		px.visibility_range_end_margin = 10.0
		px.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gi.add_sibling(px)
		n += 1
	return n

static func _in_car(n: Node) -> bool:
	var p: = n.get_parent()
	while p != null:
		if p is Car:
			return true
		p = p.get_parent()
	return false
