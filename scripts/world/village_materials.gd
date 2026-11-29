class_name VillageMaterials
extends RefCounted
## VillageMaterials - Libreria unica di ShaderMaterial PBR stilo-realistici, fogliame 3D, acqua, alpi e ologrammi per Torino v1.3.

const SHADER_PATH := "res://assets/shaders/toon.gdshader"
const HOLO_SHADER_PATH := "res://assets/shaders/hologram.gdshader"
const FOLIAGE_SHADER_PATH := "res://assets/shaders/foliage.gdshader"
const ALPINE_SHADER_PATH := "res://assets/shaders/alpine_terrain.gdshader"
const WATER_SHADER_PATH := "res://assets/shaders/water_torino.gdshader"
const TEX_DIR := "res://assets/textures/village/"

const FABRIC_NORMAL_TEX: Texture2D = preload("res://assets/materials/fabric_normal.tres")
const CHAR_FACE_DETAIL_TEX: Texture2D = preload("res://assets/textures/characters/char_face_detail.png")
const CHAR_IRIS_DETAIL_TEX: Texture2D = preload("res://assets/textures/characters/char_iris_detail.png")

static var _shader: Shader = null
static var _holo_shader: Shader = null
static var _foliage_shader: Shader = null
static var _alpine_shader: Shader = null
static var _water_shader: Shader = null
static var _cache: Dictionary = {}
static var _tex_cache: Dictionary = {}

static func _get_shader() -> Shader:
	if _shader == null:
		_shader = load(SHADER_PATH)
	return _shader

static func _get_holo_shader() -> Shader:
	if _holo_shader == null:
		_holo_shader = load(HOLO_SHADER_PATH)
	return _holo_shader

static func _get_foliage_shader() -> Shader:
	if _foliage_shader == null:
		_foliage_shader = load(FOLIAGE_SHADER_PATH)
	return _foliage_shader

static func _get_alpine_shader() -> Shader:
	if _alpine_shader == null:
		_alpine_shader = load(ALPINE_SHADER_PATH)
	return _alpine_shader

static func _get_water_shader() -> Shader:
	if _water_shader == null:
		_water_shader = load(WATER_SHADER_PATH)
	return _water_shader

static func _get_tex(name: String) -> Texture2D:
	if name == "":
		return null
	if not _tex_cache.has(name):
		var path := TEX_DIR + name + ".png"
		if ResourceLoader.exists(path):
			_tex_cache[name] = load(path)
		else:
			_tex_cache[name] = null
	return _tex_cache[name]

static func enforce_character_material_rules(smat: StandardMaterial3D, kind: String, spec: Dictionary = {}) -> void:
	smat.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY
	smat.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	smat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	smat.vertex_color_use_as_albedo = true
	smat.subsurf_scatter_enabled = false
	smat.subsurf_scatter_skin_mode = false
	smat.subsurf_scatter_transmittance_enabled = false
	smat.heightmap_enabled = false
	smat.detail_enabled = false
	smat.backlight_enabled = false
	smat.uv1_scale = Vector3(1.0, 1.0, 1.0)
	smat.roughness_texture = null

	if kind == "skin" or kind == "hair" or kind == "hat":
		smat.normal_enabled = false
		smat.normal_texture = null
		smat.roughness = 0.75
		smat.metallic = 0.0
		smat.metallic_specular = clampf(float(spec.get("spec_val", 0.24)), 0.0, 1.0)
		smat.rim_enabled = true
		smat.rim = 0.25
		smat.rim_tint = 0.5
	elif kind == "cloth" or kind == "denim":
		smat.normal_enabled = true
		smat.normal_scale = 0.15
		smat.normal_texture = FABRIC_NORMAL_TEX
		smat.roughness = 0.75
		smat.metallic = 0.0
		smat.metallic_specular = clampf(float(spec.get("spec_val", 0.22)), 0.0, 1.0)
		smat.rim_enabled = true
		smat.rim = 0.25
		smat.rim_tint = 0.5
	elif kind == "leather":
		smat.normal_enabled = false
		smat.normal_texture = null
		smat.roughness = clampf(float(spec.get("rough", 0.54)), 0.05, 1.0)
		smat.metallic = 0.0
		smat.metallic_specular = clampf(float(spec.get("spec_val", 0.42)), 0.0, 1.0)
		smat.rim_enabled = true
		smat.rim = 0.25
		smat.rim_tint = 0.5
	elif kind == "eye":
		smat.normal_enabled = false
		smat.normal_texture = null
		smat.roughness = clampf(float(spec.get("rough", 0.12)), 0.05, 1.0)
		smat.metallic = 0.0
		smat.metallic_specular = clampf(float(spec.get("spec_val", 0.82)), 0.0, 1.0)
		smat.clearcoat_enabled = true
		smat.clearcoat = float(spec.get("clearcoat", 0.88))
		smat.clearcoat_roughness = 0.05
		smat.rim_enabled = false
	elif kind == "metal":
		smat.normal_enabled = false
		smat.normal_texture = null
		smat.roughness = clampf(float(spec.get("rough", 0.34)), 0.05, 1.0)
		smat.metallic = clampf(float(spec.get("metal", 0.48)), 0.0, 1.0)
		smat.metallic_specular = clampf(float(spec.get("spec_val", 0.62)), 0.0, 1.0)
		smat.rim_enabled = true
		smat.rim = 0.25
		smat.rim_tint = 0.5
	elif kind == "plastic_gloss":
		smat.normal_enabled = false
		smat.normal_texture = null
		smat.roughness = clampf(float(spec.get("rough", 0.24)), 0.05, 1.0)
		smat.metallic = 0.0
		smat.metallic_specular = clampf(float(spec.get("spec_val", 0.78)), 0.0, 1.0)
		smat.clearcoat_enabled = true
		smat.clearcoat = float(spec.get("clearcoat", 0.48))
		smat.clearcoat_roughness = 0.14
		smat.rim_enabled = true
		smat.rim = 0.25
		smat.rim_tint = 0.5
	elif kind == "lamp_emissive":
		smat.normal_enabled = false
		smat.normal_texture = null
		smat.roughness = clampf(float(spec.get("rough", 0.12)), 0.05, 1.0)
		smat.metallic = 0.0
		smat.metallic_specular = 0.88
		smat.emission_enabled = true
		smat.emission = spec.get("emit", Color("#ffe49a"))
		smat.emission_energy_multiplier = float(spec.get("emit_e", 1.85))
		smat.rim_enabled = true
		smat.rim = 0.25
		smat.rim_tint = 0.5

static var _char_fabric_tex_cache: Dictionary = {}

static func _get_char_fabric_texture(pattern: String) -> ImageTexture:
	if _char_fabric_tex_cache.has(pattern):
		return _char_fabric_tex_cache[pattern] as ImageTexture
	var sz := 128
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var inv := TAU / float(sz)
	for y in range(sz):
		var fy := float(y)
		for x in range(sz):
			var fx := float(x)
			var weave := sin(fx * inv * 32.0) * sin(fy * inv * 32.0)
			var micro := 0.012 * sin(fx * inv * 48.0 + fy * inv * 16.0)
			var v := 0.96 + weave * 0.028 + micro
			match pattern:
				"stripe":
					var band := 0.5 + 0.5 * cos(fx * inv * 8.0)
					var fine := 0.016 * sin(fx * inv * 32.0)
					v = 0.91 + 0.08 * pow(band, 3.0) + fine + weave * 0.015
				"plaid":
					var bx := pow(0.5 + 0.5 * cos(fx * inv * 4.0), 4.0)
					var by := pow(0.5 + 0.5 * cos(fy * inv * 4.0), 4.0)
					var thin_x := pow(0.5 - 0.5 * cos(fx * inv * 4.0), 14.0)
					var thin_y := pow(0.5 - 0.5 * cos(fy * inv * 4.0), 14.0)
					v = 0.95 - 0.10 * bx - 0.10 * by - 0.05 * (bx * by) + 0.045 * maxf(thin_x, thin_y) + weave * 0.018
				"denim_twill":
					var diag := sin((fx + fy) * inv * 24.0)
					var slub := 0.014 * sin(fx * inv * 7.0 + sin(fy * inv * 3.0))
					v = 0.925 + diag * 0.042 + slub + weave * 0.010
				"knit":
					var col_v := sin(fx * inv * 16.0)
					var chev := sin(fy * inv * 16.0 + absf(sin(fx * inv * 8.0)) * 2.1)
					v = 0.935 + col_v * 0.025 + chev * 0.032 + micro * 0.6
				"pinstripe":
					var pin := pow(0.5 + 0.5 * cos(fx * inv * 8.0), 10.0)
					v = 0.90 + 0.095 * pin + weave * 0.020
				_: # "oxford"
					v = 0.962 + weave * 0.026 + micro * 0.8
			v = clampf(v, 0.78, 1.0)
			img.set_pixel(x, y, Color(v, v, v, 1.0))
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_char_fabric_tex_cache[pattern] = tex
	return tex

static func _build_character_pbr_material(spec: Dictionary) -> StandardMaterial3D:
	var smat := StandardMaterial3D.new()
	smat.albedo_color = spec.get("tint", Color.WHITE)
	var kind: String = str(spec.get("kind", "cloth"))
	enforce_character_material_rules(smat, kind, spec)
	if spec.has("albedo_tex") and spec["albedo_tex"] != null:
		smat.albedo_texture = spec["albedo_tex"] as Texture2D
	elif kind == "cloth" or kind == "denim":
		var pat: String = str(spec.get("pattern", "denim_twill" if kind == "denim" else "oxford"))
		if pat != "":
			smat.albedo_texture = _get_char_fabric_texture(pat)
	return smat

static func clear_cache() -> void:
	_cache.clear()
	_char_fabric_tex_cache.clear()

static func mat(key: String) -> Material:
	if _cache.has(key):
		return _cache[key]
	var spec := _spec_for(key)
	var mode: String = str(spec.get("mode", "pbr"))

	if mode == "char_pbr":
		var smat := _build_character_pbr_material(spec)
		_cache[key] = smat
		return smat

	if mode == "glass_alpha":
		var gmat := StandardMaterial3D.new()
		gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		gmat.albedo_color = spec.get("tint", Color(0.62, 0.86, 0.98, 0.14))
		gmat.roughness = float(spec.get("rough", 0.06))
		gmat.metallic = float(spec.get("metal", 0.12))
		gmat.metallic_specular = float(spec.get("spec_val", 0.90))
		_cache[key] = gmat
		return gmat

	var m := ShaderMaterial.new()

	if mode == "holo" or bool(spec.get("holo", false)):
		m.shader = _get_holo_shader()
		m.set_shader_parameter("holo_color", spec.get("holo_color", Color(0.18, 0.92, 1.0, 1.0)))
		m.set_shader_parameter("alpha_base", float(spec.get("alpha", 0.36)))
		m.set_shader_parameter("rim_power", float(spec.get("rim_power", 2.0)))
		m.set_shader_parameter("pulse_speed", float(spec.get("pulse_speed", 2.6)))
		m.set_shader_parameter("scan_freq", float(spec.get("scan_freq", 26.0)))
		_cache[key] = m
		return m

	if mode == "foliage":
		m.shader = _get_foliage_shader()
		m.set_shader_parameter("tint", spec.get("tint", Color.WHITE))
		var ftex := _get_tex(str(spec.get("tex", "leaf_cluster")))
		if ftex != null:
			m.set_shader_parameter("albedo_tex", ftex)
		m.set_shader_parameter("uv_scale", float(spec.get("uv", 1.0)))
		m.set_shader_parameter("alpha_scissor", float(spec.get("scissor", 0.42)))
		m.set_shader_parameter("wind_sway", float(spec.get("sway", 0.055)))
		m.set_shader_parameter("translucency", float(spec.get("trans", 0.38)))
		m.set_shader_parameter("roughness_val", float(spec.get("rough", 0.66)))
		m.set_shader_parameter("macro_variation", float(spec.get("macro", 0.14)))
		_cache[key] = m
		return m

	if mode == "alpine":
		m.shader = _get_alpine_shader()
		m.set_shader_parameter("rock_dark", spec.get("rock_dark", Color(0.28, 0.32, 0.39)))
		m.set_shader_parameter("rock_light", spec.get("rock_light", Color(0.46, 0.49, 0.54)))
		m.set_shader_parameter("snow_color", spec.get("snow_color", Color(0.92, 0.95, 0.99)))
		m.set_shader_parameter("foothill_color", spec.get("foothill_color", Color(0.18, 0.30, 0.18)))
		m.set_shader_parameter("snow_line_y", float(spec.get("snow_y", 9.0)))
		m.set_shader_parameter("snow_slope_thr", float(spec.get("snow_thr", 0.52)))
		_cache[key] = m
		return m

	if mode == "water":
		m.shader = _get_water_shader()
		m.set_shader_parameter("shallow_color", spec.get("shallow", Color(0.16, 0.56, 0.70, 0.88)))
		m.set_shader_parameter("deep_color", spec.get("deep", Color(0.05, 0.28, 0.46, 0.95)))
		var wtex := _get_tex("water_nrm")
		if wtex != null:
			m.set_shader_parameter("water_nrm", wtex)
		m.set_shader_parameter("normal_depth", float(spec.get("ndepth", 0.75)))
		m.set_shader_parameter("uv_scale", float(spec.get("uv", 0.65)))
		m.set_shader_parameter("wave_speed", float(spec.get("speed", 0.045)))
		m.set_shader_parameter("foam_ring", float(spec.get("foam", 0.16)))
		m.set_shader_parameter("is_spray", float(spec.get("spray", 0.0)))
		_cache[key] = m
		return m

	# Default: stylized-realistic PBR shader (assets/shaders/toon.gdshader)
	m.shader = _get_shader()
	m.set_shader_parameter("tint", spec.get("tint", Color.WHITE))
	var tex_name: String = str(spec.get("tex", ""))
	var tex := _get_tex(tex_name)
	if tex != null:
		m.set_shader_parameter("albedo_tex", tex)
		m.set_shader_parameter("use_tex", 1.0)
		var pbr_tex := _get_tex(tex_name + "_pbr")
		if pbr_tex != null:
			m.set_shader_parameter("pbr_tex", pbr_tex)
			m.set_shader_parameter("use_pbr", 1.0)
		else:
			m.set_shader_parameter("use_pbr", 0.0)
	else:
		m.set_shader_parameter("use_tex", 0.0)
		m.set_shader_parameter("use_pbr", 0.0)

	m.set_shader_parameter("uv_scale", float(spec.get("uv", 0.35)))
	m.set_shader_parameter("brightness", float(spec.get("bright", 1.0)))
	m.set_shader_parameter("normal_depth", float(spec.get("ndepth", 1.15)))
	m.set_shader_parameter("roughness_base", float(spec.get("rough", 0.88)))
	m.set_shader_parameter("metallic_val", float(spec.get("metal", 0.0)))
	m.set_shader_parameter("specular_val", float(spec.get("spec_val", 0.35)))
	m.set_shader_parameter("ao_strength", float(spec.get("ao", 0.85)))
	m.set_shader_parameter("world_dirt_strength", float(spec.get("dirt", 0.0)))
	m.set_shader_parameter("macro_variation", float(spec.get("macro", 0.06)))
	m.set_shader_parameter("glass_mode", float(spec.get("glass", 0.0)))

	m.set_shader_parameter("emission_color", spec.get("emit", Color.BLACK))
	m.set_shader_parameter("emission_energy", float(spec.get("emit_e", 0.0)))
	m.set_shader_parameter("shade_floor", float(spec.get("floor", 0.42)))
	m.set_shader_parameter("rim_strength", float(spec.get("rim", 0.0)))
	m.set_shader_parameter("wind_sway", float(spec.get("sway", 0.0)))
	m.set_shader_parameter("spec_strength", float(spec.get("spec", 0.0)))
	m.set_shader_parameter("spec_shininess", float(spec.get("shininess", 28.0)))
	m.set_shader_parameter("spec_threshold", float(spec.get("spec_thr", 0.52)))
	m.set_shader_parameter("grain_strength", float(spec.get("grain", 0.015)))
	_cache[key] = m
	return m

static func _spec_for(key: String) -> Dictionary:
	match key:
		# Ologrammi 3D Blueprint (Officina Bellini & Waypoint Pads)
		"ghost_ready":       return {"mode": "holo", "holo_color": Color(0.18, 0.94, 1.0, 1.0), "alpha": 0.42, "pulse_speed": 2.8}
		"ghost_locked":      return {"mode": "holo", "holo_color": Color(1.0, 0.74, 0.22, 1.0), "alpha": 0.22, "pulse_speed": 1.4}
		"ghost_pad":         return {"mode": "holo", "holo_color": Color(0.22, 0.96, 0.78, 1.0), "alpha": 0.44, "pulse_speed": 2.2, "scan_freq": 18.0}

		# Fogliame 3D, prati e Alpi
		"leaves_canopy":     return {"mode": "foliage", "tex": "leaf_cluster", "tint": Color(0.96, 0.97, 0.90), "sway": 0.055, "trans": 0.40, "macro": 0.16}
		"leaves_canopy_dark":return {"mode": "foliage", "tex": "leaf_cluster", "tint": Color(0.76, 0.84, 0.72), "sway": 0.042, "trans": 0.28, "macro": 0.14}
		"grass_tuft":        return {"mode": "foliage", "tex": "grass_tuft", "tint": Color(0.88, 0.92, 0.84), "scissor": 0.38, "sway": 0.038, "trans": 0.32, "macro": 0.18}
		"alpine_peak":       return {"mode": "alpine", "snow_y": 13.5, "snow_thr": 0.66, "rock_dark": Color(0.18, 0.21, 0.27), "rock_light": Color(0.37, 0.41, 0.48), "snow_color": Color(0.76, 0.82, 0.90)}
		"alpine_hill":       return {"mode": "alpine", "snow_y": 99.0, "foothill_color": Color(0.20, 0.31, 0.17), "rock_dark": Color(0.22, 0.31, 0.18), "rock_light": Color(0.28, 0.38, 0.22)}
		"water":             return {"mode": "water", "shallow": Color(0.16, 0.56, 0.70, 0.88), "deep": Color(0.05, 0.28, 0.46, 0.95), "ndepth": 0.78, "uv": 0.65, "foam": 0.16, "spray": 0.0}
		"water_spray":       return {"mode": "water", "shallow": Color(0.82, 0.93, 0.98, 0.65), "deep": Color(0.50, 0.78, 0.90, 0.45), "ndepth": 0.90, "uv": 1.8, "speed": 0.32, "foam": 0.55, "spray": 1.0}

		# Intonaci piemontesi & calcestruzzo industriale con patina e normali
		"plaster_cream":     return {"tex": "plaster", "tint": Color("#ebe0cb"), "uv": 0.34, "ndepth": 1.32, "rough": 0.90, "ao": 0.90, "dirt": 0.28, "macro": 0.11}
		"plaster_ochre":     return {"tex": "plaster", "tint": Color("#d8a65e"), "uv": 0.34, "ndepth": 1.32, "rough": 0.88, "ao": 0.90, "dirt": 0.26, "macro": 0.11}
		"plaster_terracotta":return {"tex": "plaster", "tint": Color("#c26648"), "uv": 0.34, "ndepth": 1.38, "rough": 0.88, "ao": 0.92, "dirt": 0.28, "macro": 0.12}
		"plaster_sage":      return {"tex": "plaster", "tint": Color("#8da989"), "uv": 0.34, "ndepth": 1.35, "rough": 0.89, "ao": 0.92, "dirt": 0.28, "macro": 0.12}
		"plaster_rose":      return {"tex": "plaster", "tint": Color("#cf8d82"), "uv": 0.34, "ndepth": 1.32, "rough": 0.89, "ao": 0.90, "dirt": 0.26, "macro": 0.11}
		"plaster_sky":       return {"tex": "plaster", "tint": Color("#82a2b8"), "uv": 0.34, "ndepth": 1.32, "rough": 0.88, "ao": 0.90, "dirt": 0.24, "macro": 0.11}
		"plaster_studio":    return {"tex": "plaster", "tint": Color("#eae2d4"), "uv": 0.38, "ndepth": 1.22, "rough": 0.88, "ao": 0.88, "dirt": 0.24, "macro": 0.09}
		"plaster_rough":     return {"tex": "plaster_rough", "tint": Color("#d2cec5"), "uv": 0.42, "ndepth": 1.70, "rough": 0.92, "ao": 0.96, "dirt": 0.44, "macro": 0.15}

		# Muratura, pietra, strade e terreno
		"wall_garden":       return {"tex": "wall_garden", "tint": Color("#f3ede3"), "uv": 0.42, "ndepth": 1.50, "rough": 0.92, "ao": 0.96, "dirt": 0.36, "macro": 0.14}
		"brick":             return {"tex": "brick", "tint": Color("#f2ebe4"), "uv": 0.42, "ndepth": 1.48, "rough": 0.88, "ao": 0.96, "dirt": 0.24, "macro": 0.10}
		"brick_ogr":         return {"tex": "brick", "tint": Color("#b45b42"), "uv": 0.46, "ndepth": 1.55, "rough": 0.88, "ao": 0.96, "dirt": 0.28, "macro": 0.12}
		"ashlar":            return {"tex": "ashlar", "tint": Color("#c4b49e"), "uv": 0.38, "ndepth": 1.45, "rough": 0.86, "ao": 0.94, "dirt": 0.24}
		"stone_trim":        return {"tex": "ashlar", "tint": Color("#cfc6b3"), "uv": 0.48, "ndepth": 1.32, "rough": 0.84, "ao": 0.92, "dirt": 0.18}
		"stone_dark":        return {"tex": "ashlar", "tint": Color("#636c79"), "uv": 0.35, "ndepth": 1.42, "rough": 0.86, "ao": 0.94}
		"mountain_rock":     return {"mode": "alpine"}
		"mountain_snow":     return {"tint": Color("#e3ecf2"), "rough": 0.58, "spec_val": 0.35}
		"cobble":            return {"tex": "cobble", "tint": Color("#ded6c9"), "uv": 0.40, "ndepth": 1.10, "rough": 0.88, "ao": 0.92, "macro": 0.12, "grain": 0.0}
		"slabs":             return {"tex": "slabs", "tint": Color("#c6beb0"), "uv": 0.38, "ndepth": 0.86, "rough": 0.86, "ao": 0.88, "macro": 0.10, "grain": 0.0}
		"asphalt":           return {"tex": "asphalt", "tint": Color.WHITE, "uv": 0.28, "ndepth": 0.70, "rough": 0.90, "ao": 0.85, "macro": 0.14, "grain": 0.0}
		"gravel":            return {"tex": "gravel", "tint": Color("#aca292"), "uv": 0.92, "ndepth": 1.35, "rough": 0.95, "ao": 0.92, "macro": 0.18, "grain": 0.0}
		"grass":             return {"tex": "grass", "tint": Color("#93a882"), "uv": 0.34, "ndepth": 0.58, "rough": 0.95, "ao": 0.82, "macro": 0.20, "grain": 0.0}
		"concrete_ogr":      return {"tex": "concrete_ogr", "tint": Color("#e4e8ec"), "uv": 0.28, "ndepth": 0.78, "rough": 0.58, "spec_val": 0.44, "ao": 0.86, "macro": 0.12, "grain": 0.0}

		# Tetti & lamiere
		"roof_terracotta":   return {"tex": "roof_terracotta", "tint": Color.WHITE, "uv": 0.48, "ndepth": 1.35, "rough": 0.82, "ao": 0.92}
		"roof_slate":        return {"tex": "roof_slate", "tint": Color.WHITE, "uv": 0.48, "ndepth": 1.25, "rough": 0.78, "ao": 0.92}
		"corrugated_metal":  return {"tex": "corrugated_metal", "tint": Color("#a9b3be"), "uv": 0.50, "ndepth": 1.25, "rough": 0.50, "metal": 0.45, "spec_val": 0.58, "ao": 0.88}

		# Legni, marmo e pavimenti interni
		"wood_light":        return {"tex": "planks_light", "tint": Color("#f3e6d3"), "uv": 0.54, "ndepth": 0.76, "rough": 0.58, "spec_val": 0.42, "ao": 0.86, "grain": 0.0}
		"wood_dark":         return {"tex": "planks_dark", "tint": Color("#e8ddd0"), "uv": 0.54, "ndepth": 0.78, "rough": 0.58, "spec_val": 0.40, "ao": 0.86, "grain": 0.0}
		"wood_mid":          return {"tex": "planks_light", "tint": Color("#b4834b"), "uv": 0.54, "ndepth": 0.76, "rough": 0.58, "spec_val": 0.40, "ao": 0.86, "grain": 0.0}
		"marble_dark":       return {"tex": "marble_dark", "tint": Color.WHITE, "uv": 0.55, "ndepth": 0.62, "rough": 0.30, "spec_val": 0.62, "ao": 0.65, "grain": 0.0}
		"marble_light":      return {"tex": "plaster", "tint": Color("#e5dfd2"), "uv": 0.55, "ndepth": 0.40, "rough": 0.32, "spec_val": 0.60, "ao": 0.75, "grain": 0.0}
		"tile_rc":           return {"tex": "tile_check_rc", "tint": Color.WHITE, "uv": 0.58, "ndepth": 0.66, "rough": 0.62, "spec_val": 0.36, "ao": 0.86, "grain": 0.0}
		"tile_bw":           return {"tex": "tile_check_bw", "tint": Color.WHITE, "uv": 0.58, "ndepth": 0.66, "rough": 0.62, "spec_val": 0.36, "ao": 0.86, "grain": 0.0}
		"tile_cafe":         return {"tex": "tile_check_cafe", "tint": Color.WHITE, "uv": 0.58, "ndepth": 0.64, "rough": 0.62, "spec_val": 0.36, "ao": 0.85, "grain": 0.0}
		"tile_gray":         return {"tex": "tile_check_gray", "tint": Color.WHITE, "uv": 0.52, "ndepth": 0.66, "rough": 0.60, "spec_val": 0.38, "ao": 0.86, "grain": 0.0}

		# Tende da sole
		"awning_red":        return {"tex": "awning_red", "tint": Color.WHITE, "uv": 0.62, "ndepth": 1.15, "rough": 0.82}
		"awning_green":      return {"tex": "awning_green", "tint": Color.WHITE, "uv": 0.62, "ndepth": 1.15, "rough": 0.82}
		"awning_blue":       return {"tex": "awning_blue", "tint": Color.WHITE, "uv": 0.62, "ndepth": 1.15, "rough": 0.82}
		"awning_yellow":     return {"tex": "awning_yellow", "tint": Color.WHITE, "uv": 0.62, "ndepth": 1.15, "rough": 0.82}

		# Natura, cortecce, fibre & pane
		"leaves":            return {"tex": "leaves", "tint": Color("#6ead45"), "uv": 0.55, "ndepth": 1.20, "sway": 0.04, "rough": 0.74}
		"leaves_dark":       return {"tex": "leaves", "tint": Color("#468236"), "uv": 0.55, "ndepth": 1.20, "sway": 0.03, "rough": 0.78}
		"bark":              return {"tex": "bark", "tint": Color.WHITE, "uv": 0.70, "ndepth": 1.65, "rough": 0.94, "ao": 0.96, "macro": 0.10}
		"wicker":            return {"tex": "wicker", "tint": Color.WHITE, "uv": 1.40, "ndepth": 1.40, "rough": 0.84, "ao": 0.95}
		"burlap":            return {"tex": "burlap", "tint": Color.WHITE, "uv": 1.10, "ndepth": 1.35, "rough": 0.94, "ao": 0.90}
		"bread":             return {"tex": "bread_crust", "tint": Color("#f8e4cb"), "uv": 1.45, "ndepth": 1.30, "rough": 0.72, "ao": 0.90}
		"flour":             return {"tex": "plaster_rough", "tint": Color("#ebe2d0"), "uv": 1.80, "ndepth": 0.45, "rough": 0.98}
		"flower_red":        return {"tint": Color("#d6453e"), "rough": 0.65}
		"flower_yellow":     return {"tint": Color("#efc43b"), "rough": 0.65}
		"flower_purple":     return {"tint": Color("#9f5cc8"), "rough": 0.65}

		# Metalli, vetri architettonici, tessuti, LED
		"iron":              return {"tint": Color("#2a3038"), "rough": 0.48, "metal": 0.68, "spec_val": 0.58}
		"brass":             return {"tint": Color("#cfa046"), "rough": 0.28, "metal": 0.86, "spec_val": 0.80}
		"steel":             return {"tint": Color("#adb7c2"), "rough": 0.34, "metal": 0.74, "spec_val": 0.78}
		"steel_duct":        return {"tint": Color("#bcc6cf"), "rough": 0.28, "metal": 0.82, "spec_val": 0.86}
		"copper":            return {"tint": Color("#be6e3c"), "rough": 0.32, "metal": 0.82, "spec_val": 0.78}
		"glass_exterior":    return {"tint": Color("#1d2c3b"), "glass": 1.0, "rough": 0.06, "spec_val": 0.92}
		"glass_warm":        return {"tint": Color("#21303f"), "glass": 1.0, "rough": 0.06, "spec_val": 0.90}
		"glass_studio_day":  return {"tint": Color("#648ea8"), "glass": 1.0, "rough": 0.08, "spec_val": 0.86, "emit": Color("#9ad0ef"), "emit_e": 0.28}
		"glass_cool":        return {"tint": Color("#7fbbe0"), "rough": 0.14, "spec_val": 0.82, "emit": Color("#5cb8e6"), "emit_e": 0.32}
		"lamp_glow":         return {"tint": Color("#fff5d6"), "emit": Color("#ffdf8e"), "emit_e": 1.45, "rough": 0.22}
		"led_white":         return {"tint": Color("#f5fbff"), "emit": Color("#eaf5ff"), "emit_e": 1.85, "rough": 0.15}
		"ember_glow":        return {"tint": Color("#ff7c2c"), "emit": Color("#ff5714"), "emit_e": 1.65, "rough": 0.45}

		"fabric_blue":       return {"tex": "fabric", "tint": Color("#486d9e"), "uv": 1.3, "ndepth": 0.95, "rough": 0.86}
		"fabric_red":        return {"tex": "fabric", "tint": Color("#bc433b"), "uv": 1.3, "ndepth": 0.95, "rough": 0.86}
		"fabric_cream":      return {"tex": "fabric", "tint": Color("#ede4d2"), "uv": 1.3, "ndepth": 0.95, "rough": 0.88}
		"fabric_green":      return {"tex": "fabric", "tint": Color("#467e54"), "uv": 1.3, "ndepth": 0.95, "rough": 0.86}

		# Auto e furgoni (vernice lucida automobilistica)
		"car_red":           return {"tint": Color("#c83e36"), "rough": 0.24, "metal": 0.22, "spec_val": 0.80}
		"car_cream":         return {"tint": Color("#dad0bc"), "rough": 0.26, "metal": 0.14, "spec_val": 0.76}
		"car_sage":          return {"tint": Color("#649172"), "rough": 0.25, "metal": 0.18, "spec_val": 0.76}
		"car_blue":          return {"tint": Color("#386599"), "rough": 0.24, "metal": 0.24, "spec_val": 0.80}
		"tire":              return {"tint": Color("#1e2024"), "rough": 0.86, "spec_val": 0.15}

		# Frutta
		"apple":             return {"tint": Color("#cd3732"), "rough": 0.36, "spec_val": 0.55}
		"lemon":             return {"tint": Color("#ecc938"), "rough": 0.42, "spec_val": 0.45}
		"orange":            return {"tint": Color("#e47820"), "rough": 0.48, "spec_val": 0.40}

		# Personaggi v1.5+: StandardMaterial3D leggero (zero SSS/Heightmap/Detail, niente noise su pelle/capelli/cappelli, normal condivisa solo su tessuti, rim volume)
		"skin":              return {"mode": "char_pbr", "kind": "skin", "tint": Color("#dfb295"), "albedo_tex": CHAR_FACE_DETAIL_TEX, "rough": 0.75, "spec_val": 0.24}
		"skin_warm":         return {"mode": "char_pbr", "kind": "skin", "tint": Color("#d49e7b"), "albedo_tex": CHAR_FACE_DETAIL_TEX, "rough": 0.75, "spec_val": 0.24}
		"skin_cheek":        return {"mode": "char_pbr", "kind": "skin", "tint": Color("#d89c87"), "albedo_tex": CHAR_FACE_DETAIL_TEX, "rough": 0.75, "spec_val": 0.22}
		"skin_crevice":      return {"mode": "char_pbr", "kind": "skin", "tint": Color("#c8957a"), "rough": 0.75, "spec_val": 0.18}
		"lip_warm":          return {"mode": "char_pbr", "kind": "skin", "tint": Color("#cf8d78"), "rough": 0.75, "spec_val": 0.22}
		"lip_rose":          return {"mode": "char_pbr", "kind": "skin", "tint": Color("#ca7f77"), "rough": 0.75, "spec_val": 0.24}

		"hair_brown":        return {"mode": "char_pbr", "kind": "hair", "tint": Color("#4d2f1d"), "rough": 0.75, "spec_val": 0.24}
		"hair_chestnut":     return {"mode": "char_pbr", "kind": "hair", "tint": Color("#663822"), "rough": 0.75, "spec_val": 0.24}
		"hair_blonde":       return {"mode": "char_pbr", "kind": "hair", "tint": Color("#be8f46"), "rough": 0.75, "spec_val": 0.24}
		"hair_auburn":       return {"mode": "char_pbr", "kind": "hair", "tint": Color("#883b22"), "rough": 0.75, "spec_val": 0.24}
		"hair_dark":         return {"mode": "char_pbr", "kind": "hair", "tint": Color("#282328"), "rough": 0.75, "spec_val": 0.22}
		"hair_salt":         return {"mode": "char_pbr", "kind": "hair", "tint": Color("#757a82"), "rough": 0.75, "spec_val": 0.22}
		"eyebrow_dark":      return {"mode": "char_pbr", "kind": "hair", "tint": Color("#38261d"), "rough": 0.75, "spec_val": 0.16}

		"eye_white":         return {"mode": "char_pbr", "kind": "eye", "tint": Color("#ebe5dc"), "rough": 0.16, "spec_val": 0.72, "clearcoat": 0.82}
		"iris_brown":        return {"mode": "char_pbr", "kind": "eye", "tint": Color("#86502a"), "albedo_tex": CHAR_IRIS_DETAIL_TEX, "rough": 0.12, "spec_val": 0.85, "clearcoat": 0.92}
		"iris_blue":         return {"mode": "char_pbr", "kind": "eye", "tint": Color("#468fe0"), "albedo_tex": CHAR_IRIS_DETAIL_TEX, "rough": 0.12, "spec_val": 0.85, "clearcoat": 0.92}
		"iris_green":        return {"mode": "char_pbr", "kind": "eye", "tint": Color("#46a46d"), "albedo_tex": CHAR_IRIS_DETAIL_TEX, "rough": 0.12, "spec_val": 0.85, "clearcoat": 0.92}
		"limbal_dark":       return {"mode": "char_pbr", "kind": "eye", "tint": Color("#141216"), "rough": 0.10, "spec_val": 0.88, "clearcoat": 0.95}
		"eye_glint":         return {"mode": "char_pbr", "kind": "eye", "tint": Color("#ffffff"), "rough": 0.05, "spec_val": 1.0, "clearcoat": 1.0}
		"glass_frame":       return {"mode": "char_pbr", "kind": "metal", "tint": Color("#2a2420"), "rough": 0.34, "metal": 0.42, "spec_val": 0.62}

		"hat_chef":          return {"mode": "char_pbr", "kind": "hat", "tint": Color("#ede7dc"), "rough": 0.75, "spec_val": 0.20}
		"hat_baker":         return {"mode": "char_pbr", "kind": "hat", "tint": Color("#e8dfd0"), "rough": 0.75, "spec_val": 0.20}
		"hat_hardhat":       return {"mode": "char_pbr", "kind": "plastic_gloss", "tint": Color("#f0be1c"), "rough": 0.22, "spec_val": 0.78, "clearcoat": 0.48}
		"hat_trim":          return {"mode": "char_pbr", "kind": "leather", "tint": Color("#22262d"), "rough": 0.62, "spec_val": 0.34}
		"hat_bezel":         return {"mode": "char_pbr", "kind": "metal", "tint": Color("#b8c2ce"), "rough": 0.26, "metal": 0.88, "spec_val": 0.80}
		"hat_lamp":          return {"mode": "char_pbr", "kind": "lamp_emissive", "tint": Color("#fff9e6"), "emit": Color("#ffe49a"), "emit_e": 1.85}
		"suit_navy":           return {"mode": "char_pbr", "kind": "cloth", "pattern": "pinstripe", "tint": Color("#243248"), "rough": 0.75, "spec_val": 0.22}
		"hoodie_teal":         return {"mode": "char_pbr", "kind": "cloth", "pattern": "knit", "tint": Color("#2a5f6f"), "rough": 0.75, "spec_val": 0.20}
		"vest_sage":           return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#3b6647"), "rough": 0.75, "spec_val": 0.22}
		"vest_charcoal":       return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#2b313b"), "rough": 0.75, "spec_val": 0.22}
		"vest_navy":           return {"mode": "char_pbr", "kind": "cloth", "pattern": "pinstripe", "tint": Color("#22324a"), "rough": 0.75, "spec_val": 0.22}
		"vest_carbon":         return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#232832"), "rough": 0.75, "spec_val": 0.24}
		"shirt_ruby":          return {"mode": "char_pbr", "kind": "cloth", "pattern": "plaid", "tint": Color("#94302e"), "rough": 0.75, "spec_val": 0.22}
		"shirt_burgundy":      return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#822b2c"), "rough": 0.75, "spec_val": 0.22}
		"shirt_ochre":         return {"mode": "char_pbr", "kind": "cloth", "pattern": "plaid", "tint": Color("#ba823c"), "rough": 0.75, "spec_val": 0.22}
		"shirt_oatmeal":       return {"mode": "char_pbr", "kind": "cloth", "pattern": "knit", "tint": Color("#b49a74"), "rough": 0.75, "spec_val": 0.20}
		"shirt_linen_cream":   return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#cec3ae"), "rough": 0.75, "spec_val": 0.20}
		"shirt_olive_sage":    return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#36593d"), "rough": 0.75, "spec_val": 0.20}
		"shirt_sky":           return {"mode": "char_pbr", "kind": "cloth", "pattern": "stripe", "tint": Color("#4d7094"), "rough": 0.75, "spec_val": 0.24}
		"shirt_white":         return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#ddd8ce"), "rough": 0.75, "spec_val": 0.22}
		"chef_coat":           return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#ece6da"), "rough": 0.75, "spec_val": 0.22}
		"shirt_coral":         return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#cf5f4c"), "rough": 0.75, "spec_val": 0.22}
		"shirt_navy":          return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#243b5c"), "rough": 0.75, "spec_val": 0.22}
		"shirt_gold":          return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#cc9a34"), "rough": 0.75, "spec_val": 0.22}
		"shirt_rider_orange":  return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#df6822"), "rough": 0.75, "spec_val": 0.24}
		"shirt_flannel_blue":  return {"mode": "char_pbr", "kind": "cloth", "pattern": "plaid", "tint": Color("#385d82"), "rough": 0.75, "spec_val": 0.22}
		"shirt_stripe_mint":   return {"mode": "char_pbr", "kind": "cloth", "pattern": "stripe", "tint": Color("#5c988a"), "rough": 0.75, "spec_val": 0.22}
		"sweater_terracotta":  return {"mode": "char_pbr", "kind": "cloth", "pattern": "knit", "tint": Color("#a94a36"), "rough": 0.75, "spec_val": 0.20}
		"sweater_mustard":     return {"mode": "char_pbr", "kind": "cloth", "pattern": "knit", "tint": Color("#c6922c"), "rough": 0.75, "spec_val": 0.20}
		"shirt_plum":          return {"mode": "char_pbr", "kind": "cloth", "pattern": "stripe", "tint": Color("#6e3d5c"), "rough": 0.75, "spec_val": 0.22}
		"jacket_navy_poste":   return {"mode": "char_pbr", "kind": "cloth", "pattern": "pinstripe", "tint": Color("#1d3b70"), "rough": 0.75, "spec_val": 0.24}
		"apron_white":         return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#e0d9ce"), "rough": 0.75, "spec_val": 0.20}
		"apron_cream":         return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#dfd5c3"), "rough": 0.75, "spec_val": 0.20}
		"apron_red":           return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#8c2623"), "rough": 0.75, "spec_val": 0.20}
		"apron_seven_orange":  return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#df671d"), "rough": 0.75, "spec_val": 0.22}
		"ribbon_red":          return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#9f302c"), "rough": 0.75, "spec_val": 0.28}
		"denim":               return {"mode": "char_pbr", "kind": "denim", "pattern": "denim_twill", "tint": Color("#2e4460"), "rough": 0.75, "spec_val": 0.20}
		"pants_charcoal":      return {"mode": "char_pbr", "kind": "denim", "pattern": "denim_twill", "tint": Color("#262b33"), "rough": 0.75, "spec_val": 0.20}
		"pants_dark_grey":     return {"mode": "char_pbr", "kind": "denim", "pattern": "denim_twill", "tint": Color("#323842"), "rough": 0.75, "spec_val": 0.20}
		"pants_chino":         return {"mode": "char_pbr", "kind": "denim", "pattern": "oxford", "tint": Color("#7a6852"), "rough": 0.75, "spec_val": 0.20}
		"pants_khaki":         return {"mode": "char_pbr", "kind": "denim", "pattern": "denim_twill", "tint": Color("#8f8264"), "rough": 0.75, "spec_val": 0.20}
		"pants_navy":          return {"mode": "char_pbr", "kind": "denim", "pattern": "pinstripe", "tint": Color("#202d42"), "rough": 0.75, "spec_val": 0.20}
		"leather":             return {"mode": "char_pbr", "kind": "leather", "tint": Color("#40271b"), "rough": 0.52, "spec_val": 0.46}
		"shoe_black":          return {"mode": "char_pbr", "kind": "leather", "tint": Color("#232428"), "rough": 0.50, "spec_val": 0.48}
		"sneaker_white":       return {"mode": "char_pbr", "kind": "leather", "tint": Color("#d6d2c8"), "rough": 0.62, "spec_val": 0.30}
		"shoe_sole":           return {"mode": "char_pbr", "kind": "leather", "tint": Color("#cec8bc"), "rough": 0.72, "spec_val": 0.22}
		"belt_brass":          return {"mode": "char_pbr", "kind": "metal", "tint": Color("#cfa046"), "rough": 0.30, "metal": 0.84, "spec_val": 0.78}
		"badge_cyan":          return {"mode": "char_pbr", "kind": "eye", "tint": Color("#2cc6e8"), "rough": 0.22, "spec_val": 0.88, "clearcoat": 0.92}
		"gaming_black":        return {"tint": Color("#1d2026"), "rough": 0.44, "metal": 0.25, "spec_val": 0.55}
		"cyan_accent":         return {"tint": Color("#2cc6e8"), "emit": Color("#1aa3c8"), "emit_e": 0.45, "rough": 0.28}
		"white":               return {"tint": Color("#ece8df"), "rough": 0.78, "spec_val": 0.25}

		# Poste Torino Nord, Oltre-Po Collina, Mole v1.9 & GTA Smartphone
		"poste_blue":          return {"tint": Color("#12448c"), "rough": 0.36, "metal": 0.18, "spec_val": 0.62}
		"poste_yellow":        return {"tint": Color("#f3c316"), "rough": 0.34, "metal": 0.14, "spec_val": 0.66, "emit": Color("#d4a412"), "emit_e": 0.12}
		"poste_cargo":         return {"tint": Color("#eef1f5"), "rough": 0.38, "metal": 0.16, "spec_val": 0.60}
		"hill_green":          return {"tex": "grass", "tint": Color("#5d7f4b"), "uv": 0.24, "ndepth": 0.75, "rough": 0.94, "ao": 0.84, "macro": 0.22}
		"mole_copper":         return {"tex": "corrugated_metal", "tint": Color("#38564d"), "uv": 0.42, "ndepth": 0.85, "rough": 0.60, "metal": 0.42, "spec_val": 0.58}
		"mole_gold":           return {"tint": Color("#ffd859"), "emit": Color("#ffc633"), "emit_e": 1.65, "rough": 0.22, "metal": 0.86, "spec_val": 0.90}
		"phone_chassis":       return {"tint": Color("#151922"), "rough": 0.28, "metal": 0.78, "spec_val": 0.82}
		"phone_glass":         return {"tint": Color("#0b0f17"), "rough": 0.08, "spec_val": 0.92}

		# Borgo Valdocco, Mercato OGR & Officina Bellini
		"safety_yellow":     return {"mode": "char_pbr", "kind": "hat", "tint": Color("#deb022"), "rough": 0.75, "spec_val": 0.26}
		"metal_panel":       return {"tex": "plaster_rough", "tint": Color("#8b95a3"), "uv": 0.45, "ndepth": 0.90, "rough": 0.44, "metal": 0.55, "spec_val": 0.68}
		"road_line":         return {"tex": "asphalt", "tint": Color("#ecebe4"), "uv": 0.4, "ndepth": 0.4, "rough": 0.84}

		# Interni v1.4, Alimentari Rosa, Pizzeria Da Mario & OGR Enterprise
		"wood_plank":        return {"tex": "planks_light", "tint": Color("#b47d44"), "uv": 0.62, "ndepth": 0.78, "rough": 0.60, "spec_val": 0.38, "ao": 0.90, "grain": 0.0}
		"stone_counter":     return {"tex": "ashlar", "tint": Color("#b5aea2"), "uv": 0.52, "ndepth": 1.42, "rough": 0.72, "spec_val": 0.36, "ao": 0.92}
		"red_table":         return {"tint": Color("#b5342c"), "rough": 0.46, "spec_val": 0.45}
		"ogr_orange":        return {"tint": Color("#ea5c22"), "rough": 0.42, "spec_val": 0.52, "emit": Color("#cc4212"), "emit_e": 0.14}
		"paper_bag":         return {"tex": "burlap", "tint": Color("#c89f6e"), "uv": 1.35, "ndepth": 0.88, "rough": 0.90, "ao": 0.85}
		"jar_jam":           return {"tint": Color("#98222a"), "rough": 0.22, "spec_val": 0.78}
		"jar_green":         return {"tint": Color("#54784a"), "rough": 0.24, "spec_val": 0.72}
		"tin_red":           return {"tint": Color("#c22823"), "rough": 0.34, "metal": 0.35, "spec_val": 0.66}
		"tin_blue":          return {"tint": Color("#2a6792"), "rough": 0.34, "metal": 0.35, "spec_val": 0.66}
		"tin_gold":          return {"tint": Color("#d49b3e"), "rough": 0.30, "metal": 0.42, "spec_val": 0.72}
		"grate_dark":        return {"tex": "tile_check_gray", "tint": Color("#383f48"), "uv": 1.45, "ndepth": 1.55, "metal": 0.68, "rough": 0.50, "spec_val": 0.62, "ao": 0.92}
		"lounge_sofa":       return {"tex": "fabric", "tint": Color("#424852"), "uv": 1.50, "ndepth": 1.05, "rough": 0.88}
		"smoke_soft":        return {"tint": Color("#8c867f"), "rough": 0.96, "macro": 0.08}

		# Chiavi architettoniche / hardware completate (v1.5+)
		"concrete":          return {"tex": "concrete_ogr", "tint": Color("#b9bec4"), "uv": 0.34, "ndepth": 0.90, "rough": 0.84, "ao": 0.90, "macro": 0.14}
		"iron_dark":         return {"tint": Color("#1e232a"), "rough": 0.52, "metal": 0.72, "spec_val": 0.54}
		"metal":             return {"tint": Color("#7c8794"), "rough": 0.38, "metal": 0.74, "spec_val": 0.72}
		"server_body":       return {"tint": Color("#191e26"), "rough": 0.42, "metal": 0.45, "spec_val": 0.58}
		"server_glow":       return {"tint": Color("#2ee4ff"), "emit": Color("#1ec6eb"), "emit_e": 1.35, "rough": 0.22}
		"orange_accent":     return {"tint": Color("#ea6624"), "emit": Color("#cc4814"), "emit_e": 0.35, "rough": 0.34, "spec_val": 0.60}
		"purple_accent":     return {"tint": Color("#8b4ce6"), "emit": Color("#6d34c9"), "emit_e": 0.48, "rough": 0.28, "spec_val": 0.65}
		"factory_roof":      return {"tex": "corrugated_metal", "tint": Color("#6c7782"), "uv": 0.46, "ndepth": 1.30, "rough": 0.54, "metal": 0.48, "spec_val": 0.56, "ao": 0.90}
		"desk_top":          return {"tex": "planks_light", "tint": Color("#c99d66"), "uv": 0.58, "ndepth": 0.72, "rough": 0.54, "spec_val": 0.44, "ao": 0.86, "grain": 0.0}
		"terracotta":        return {"tex": "roof_terracotta", "tint": Color("#bf5d42"), "uv": 0.48, "ndepth": 1.32, "rough": 0.82, "ao": 0.92}

		# Miniera Alpina Val di Susa (v1.6)
		"leaves_pine":       return {"tex": "leaves", "tint": Color("#2d5a34"), "uv": 0.72, "ndepth": 1.35, "sway": 0.02, "rough": 0.80}
		"quarry_rock":       return {"tex": "plaster_rough", "tint": Color("#646b75"), "uv": 0.22, "ndepth": 1.90, "rough": 0.94, "ao": 0.98, "dirt": 0.38, "macro": 0.28}
		"quarry_slate":      return {"tex": "plaster_rough", "tint": Color("#484f58"), "uv": 0.20, "ndepth": 2.00, "rough": 0.95, "ao": 0.98, "dirt": 0.42, "macro": 0.30}
		"quarry_dirt":       return {"tex": "gravel", "tint": Color("#8e816e"), "uv": 0.68, "ndepth": 1.40, "rough": 0.96, "ao": 0.94, "macro": 0.20, "grain": 0.0}
		"mine_timber":       return {"tex": "planks_dark", "tint": Color("#7d5432"), "uv": 0.55, "ndepth": 1.25, "rough": 0.86, "ao": 0.94, "macro": 0.14}
		"rail_steel":        return {"tint": Color("#788390"), "rough": 0.30, "metal": 0.84, "spec_val": 0.82}
		"ore_copper":        return {"tint": Color("#d47136"), "emit": Color("#c25216"), "emit_e": 0.72, "rough": 0.28, "metal": 0.58, "spec_val": 0.82}
		"ore_silicon":       return {"tint": Color("#38d6f0"), "emit": Color("#1cb8e0"), "emit_e": 0.92, "rough": 0.20, "metal": 0.22, "spec_val": 0.90}
		"ore_rare":          return {"tint": Color("#b45eff"), "emit": Color("#9436ef"), "emit_e": 0.95, "rough": 0.22, "metal": 0.25, "spec_val": 0.92}
		"furnace_core":      return {"tint": Color("#ff942e"), "emit": Color("#ff5b0f"), "emit_e": 1.95, "rough": 0.35}
		"vest_safety":       return {"mode": "char_pbr", "kind": "cloth", "tint": Color("#d45d18"), "rough": 0.75, "spec_val": 0.22}

		# Illuminazione Notturna, Campus Einaudi & Galleria Montagna (v2.0)
		"lamp_warm":         return {"tint": Color("#ffecb8"), "emit": Color("#ffc85c"), "emit_e": 1.65, "rough": 0.20}
		"tunnel_amber":      return {"tint": Color("#ffb84d"), "emit": Color("#ff8a18"), "emit_e": 2.15, "rough": 0.22}
		"campus_white":      return {"tex": "concrete_ogr", "tint": Color("#eef3f7"), "uv": 0.24, "ndepth": 0.62, "rough": 0.48, "spec_val": 0.50, "ao": 0.84, "macro": 0.08}
		"campus_blue":       return {"tint": Color("#1b5299"), "rough": 0.32, "metal": 0.22, "spec_val": 0.65, "emit": Color("#144280"), "emit_e": 0.16}
		"campus_window":     return {"tint": Color("#64b0d8"), "rough": 0.10, "metal": 0.12, "spec_val": 0.90, "emit": Color("#48a0d4"), "emit_e": 0.26}
		"cheat_red":         return {"tint": Color("#ff4738"), "emit": Color("#ff3022"), "emit_e": 1.75, "rough": 0.25}
		"floor_tile":        return {"tex": "tile_check_gray", "tint": Color("#d8e0e8"), "uv": 0.55, "ndepth": 0.58, "rough": 0.44, "spec_val": 0.48, "ao": 0.78, "grain": 0.0}
		"wood_oak":          return {"tex": "planks_light", "tint": Color("#ba8248"), "uv": 0.56, "ndepth": 0.76, "rough": 0.56, "spec_val": 0.42, "ao": 0.86, "grain": 0.0}
		"paper_white":       return {"tint": Color("#f3efe6"), "rough": 0.82, "spec_val": 0.20}
		"screen_cyan":       return {"tint": Color("#2ee4ff"), "emit": Color("#1ec6eb"), "emit_e": 1.25, "rough": 0.20}
		"wall_dark":         return {"tint": Color("#1b2622"), "rough": 0.72, "spec_val": 0.25}
		"rock_mine":         return {"tex": "plaster_rough", "tint": Color("#666d76"), "uv": 0.22, "ndepth": 1.85, "rough": 0.94, "ao": 0.98, "dirt": 0.38, "macro": 0.28}
		"rock_pale":         return {"tex": "plaster_rough", "tint": Color("#8b949d"), "uv": 0.24, "ndepth": 1.65, "rough": 0.90, "ao": 0.95, "dirt": 0.26, "macro": 0.22}
		"grass_dark":        return {"tex": "grass", "tint": Color("#456d3d"), "uv": 0.26, "ndepth": 0.75, "rough": 0.94, "ao": 0.88, "macro": 0.22, "grain": 0.0}
		"concrete_light":    return {"tex": "concrete_ogr", "tint": Color("#ced4dc"), "uv": 0.32, "ndepth": 0.82, "rough": 0.72, "ao": 0.88, "macro": 0.14}
		"road_asphalt":      return {"tex": "asphalt", "tint": Color("#383e46"), "uv": 0.28, "ndepth": 0.70, "rough": 0.90, "ao": 0.85, "macro": 0.14, "grain": 0.0}
		"road_stripe":       return {"tint": Color("#e8b926"), "rough": 0.65, "spec_val": 0.35}

		# Campo Grano, Pizzeria d'Asporto, Cartelloni, Scooter & Esame Uni (v2.1)
		"wheat_soil":        return {"tex": "quarry_dirt", "tint": Color("#5d432a"), "uv": 0.62, "ndepth": 1.35, "rough": 0.96, "ao": 0.92, "macro": 0.18, "grain": 0.0}
		"wheat_gold":        return {"tint": Color("#e2b83e"), "rough": 0.80, "spec_val": 0.28, "emit": Color("#5a4208"), "emit_e": 0.08}
		"wheat_green":       return {"tex": "grass", "tint": Color("#75a83e"), "uv": 0.65, "ndepth": 0.95, "rough": 0.84}
		"blade_steel":       return {"tint": Color("#cfd8e3"), "rough": 0.22, "metal": 0.90, "spec_val": 0.90}
		"poster_orange":     return {"tint": Color("#f26d24"), "emit": Color("#e05212"), "emit_e": 0.22, "rough": 0.45}
		"pizza_box":         return {"tint": Color("#efe1c2"), "rough": 0.86, "spec_val": 0.16}
		"scooter_red":       return {"tint": Color("#d62b24"), "rough": 0.24, "metal": 0.35, "spec_val": 0.82}
		"cheat_phone_body":  return {"tint": Color("#16191f"), "rough": 0.32, "metal": 0.45}
		"cheat_phone_screen":return {"tint": Color("#70d6ff"), "emit": Color("#58ccff"), "emit_e": 1.35, "rough": 0.14}

		# Mappa 2 Città Direzionale, Ufficio Panoramico, CM Trap, Auto Autonoma & Pedoni Eleganti (v2.3 - v2.5)
		"glass_office_clear":return {"mode": "glass_alpha", "tint": Color(0.60, 0.85, 0.98, 0.18), "rough": 0.05, "metal": 0.14, "spec_val": 0.92}
		"skyscraper_glass":  return {"tex": "city_curtain_wall", "tint": Color("#88c4e8"), "uv": 0.26, "ndepth": 1.35, "glass": 1.0, "rough": 0.05, "metal": 0.28, "spec_val": 0.96, "ao": 0.92, "emit": Color("#2a72a8"), "emit_e": 0.22}
		"city_glass_curtain":return {"tex": "city_curtain_wall", "tint": Color("#7cb8de"), "uv": 0.28, "ndepth": 1.40, "glass": 1.0, "rough": 0.05, "metal": 0.30, "spec_val": 0.96, "ao": 0.92, "emit": Color("#286da3"), "emit_e": 0.20}
		"city_glass_warm":   return {"tex": "city_curtain_wall", "tint": Color("#d6c29f"), "uv": 0.28, "ndepth": 1.35, "glass": 1.0, "rough": 0.06, "metal": 0.24, "spec_val": 0.94, "ao": 0.90, "emit": Color("#e8a44a"), "emit_e": 0.26}
		"city_frame_dark":   return {"tex": "city_facade_panel", "tint": Color("#232b36"), "uv": 0.36, "ndepth": 1.10, "rough": 0.36, "metal": 0.62, "spec_val": 0.72, "ao": 0.88}
		"skyscraper_steel":  return {"tex": "city_facade_panel", "tint": Color("#cfd8e2"), "uv": 0.32, "ndepth": 1.05, "rough": 0.34, "metal": 0.48, "spec_val": 0.75, "ao": 0.88}
		"skyscraper_blue":   return {"tex": "city_facade_panel", "tint": Color("#2b4f73"), "uv": 0.32, "ndepth": 1.12, "rough": 0.35, "metal": 0.52, "spec_val": 0.74, "ao": 0.90}
		"skyscraper_dark":   return {"tex": "city_facade_panel", "tint": Color("#1b222c"), "uv": 0.32, "ndepth": 1.15, "rough": 0.38, "metal": 0.58, "spec_val": 0.70, "ao": 0.90}
		"stainless_steel":   return {"tex": "city_facade_panel", "tint": Color("#d8e0e8"), "uv": 0.48, "ndepth": 0.85, "rough": 0.24, "metal": 0.84, "spec_val": 0.90, "ao": 0.86}
		"asphalt_city":      return {"tex": "asphalt_city", "tint": Color("#e4e8ee"), "uv": 0.26, "ndepth": 0.95, "rough": 0.84, "ao": 0.88, "macro": 0.16, "grain": 0.0}
		"city_paver":        return {"tex": "city_paver", "tint": Color("#d6d0c8"), "uv": 0.44, "ndepth": 1.15, "rough": 0.78, "ao": 0.90, "macro": 0.10, "grain": 0.0}
		"curb_stone":        return {"tex": "city_paver", "tint": Color("#c4ccd6"), "uv": 0.48, "ndepth": 0.92, "rough": 0.74, "ao": 0.90, "macro": 0.10}
		"road_white":        return {"tex": "asphalt_city", "tint": Color("#f0f3f7"), "uv": 0.45, "ndepth": 0.45, "rough": 0.68, "spec_val": 0.34}
		"plaster_terracotta_tall": return {"tex": "terracotta_panel", "tint": Color("#e28568"), "uv": 0.36, "ndepth": 1.48, "rough": 0.74, "ao": 0.94, "dirt": 0.18, "macro": 0.12}
		"wood_parquet":      return {"tex": "planks_light", "tint": Color("#deb078"), "uv": 0.78, "ndepth": 0.92, "rough": 0.40, "spec_val": 0.58, "ao": 0.88, "grain": 0.0}
		"wardrobe_walnut":   return {"tex": "planks_dark", "tint": Color("#5c3d28"), "uv": 0.58, "ndepth": 0.85, "rough": 0.48, "spec_val": 0.48, "ao": 0.88}
		"sofa_cushion_beige":return {"tex": "fabric", "tint": Color("#e4d7c2"), "uv": 1.4, "ndepth": 0.92, "rough": 0.86}
		"sofa_teal":         return {"tex": "fabric", "tint": Color("#1f6e7a"), "uv": 1.3, "ndepth": 0.95, "rough": 0.84, "ao": 0.88}
		"sofa_red":          return {"tex": "fabric", "tint": Color("#b82c28"), "uv": 1.35, "ndepth": 0.95, "rough": 0.84, "ao": 0.88}
		"formica_yellow":    return {"tint": Color("#f5c636"), "rough": 0.26, "spec_val": 0.72}
		"office_carpet":     return {"tex": "fabric", "tint": Color("#7e9ab8"), "uv": 0.90, "ndepth": 0.65, "rough": 0.82, "spec_val": 0.24, "ao": 0.86}
		"office_wall":       return {"tex": "plaster", "tint": Color("#e6eef6"), "uv": 0.36, "ndepth": 0.65, "rough": 0.72, "ao": 0.86}
		"cm_trap_red":       return {"tex": "ceramic_wall", "tint": Color("#d82820"), "uv": 0.48, "ndepth": 1.05, "rough": 0.30, "spec_val": 0.72, "ao": 0.88, "emit": Color("#8c110c"), "emit_e": 0.10}
		"cm_trap_yellow":    return {"tex": "ceramic_wall", "tint": Color("#f8c41c"), "uv": 0.52, "ndepth": 0.85, "rough": 0.24, "spec_val": 0.80, "ao": 0.86, "emit": Color("#d49e08"), "emit_e": 0.24}
		"garage_floor":      return {"tex": "concrete_ogr", "tint": Color("#626a75"), "uv": 0.36, "ndepth": 0.82, "rough": 0.50, "spec_val": 0.52, "ao": 0.88}
		"auto_car_silver":   return {"tint": Color("#a4c6de"), "rough": 0.16, "metal": 0.56, "spec_val": 0.94}
		"auto_lidar_cyan":   return {"tint": Color("#28f0ff"), "emit": Color("#14d8ff"), "emit_e": 1.95, "rough": 0.14}
		"car_yellow":        return {"tint": Color("#eab824"), "rough": 0.22, "metal": 0.22, "spec_val": 0.82}
		"car_navy":          return {"tint": Color("#1e3658"), "rough": 0.22, "metal": 0.28, "spec_val": 0.84}
		"blue":              return {"tint": Color("#386599"), "rough": 0.24, "metal": 0.24, "spec_val": 0.80}
		"silver":            return {"tint": Color("#a4c6de"), "rough": 0.18, "metal": 0.52, "spec_val": 0.92}
		"green":             return {"tint": Color("#649172"), "rough": 0.25, "metal": 0.18, "spec_val": 0.76}
		"red":               return {"tint": Color("#c83e36"), "rough": 0.24, "metal": 0.22, "spec_val": 0.80}
		"navy":              return {"tint": Color("#1e3658"), "rough": 0.22, "metal": 0.28, "spec_val": 0.84}
		"rug_blue":          return {"tex": "fabric", "tint": Color("#386191"), "uv": 1.2, "ndepth": 0.95, "rough": 0.86}
		"pouf_green":        return {"tex": "fabric", "tint": Color("#2a6e39"), "uv": 1.2, "ndepth": 0.92, "rough": 0.84}
		"scooter_black":     return {"tint": Color("#13171e"), "rough": 0.15, "metal": 0.46, "spec_val": 0.94}
		"carbon_matte":      return {"tex": "city_facade_panel", "tint": Color("#222832"), "uv": 0.44, "ndepth": 0.95, "rough": 0.50, "metal": 0.24, "spec_val": 0.54, "ao": 0.88}
		"chrome_exhaust":    return {"tint": Color("#dce4ed"), "rough": 0.12, "metal": 0.94, "spec_val": 0.96}
		"fuel_green":        return {"tex": "ceramic_wall", "tint": Color("#188c4a"), "uv": 0.50, "ndepth": 0.85, "rough": 0.28, "metal": 0.18, "spec_val": 0.74, "emit": Color("#0e542a"), "emit_e": 0.16}
		"seven_orange":      return {"tex": "ceramic_wall", "tint": Color("#f46e1a"), "uv": 0.50, "ndepth": 0.85, "rough": 0.28, "spec_val": 0.72, "emit": Color("#c84d0c"), "emit_e": 0.20}
		"seven_green":       return {"tex": "ceramic_wall", "tint": Color("#148e48"), "uv": 0.50, "ndepth": 0.85, "rough": 0.30, "spec_val": 0.70, "emit": Color("#0d5c2e"), "emit_e": 0.18}
		"seven_red":         return {"tex": "ceramic_wall", "tint": Color("#dc2622"), "uv": 0.50, "ndepth": 0.85, "rough": 0.30, "spec_val": 0.70, "emit": Color("#9c1412"), "emit_e": 0.16}
		"court_blue":        return {"tex": "asphalt_city", "tint": Color("#2b6496"), "uv": 0.36, "ndepth": 0.65, "rough": 0.72, "ao": 0.86}
		"court_terra":       return {"tex": "asphalt_city", "tint": Color("#b44e3c"), "uv": 0.36, "ndepth": 0.65, "rough": 0.74, "ao": 0.86}
		"river_water":       return {"mode": "water", "shallow": Color(0.18, 0.62, 0.78, 0.88), "deep": Color(0.06, 0.34, 0.54, 0.95), "ndepth": 0.82, "uv": 0.75, "foam": 0.22, "spray": 0.0}
		"grass_warm":        return {"tex": "grass", "tint": Color("#7ca05a"), "uv": 0.36, "ndepth": 0.65, "rough": 0.92, "ao": 0.84}
		"holo_cyan":         return {"mode": "holo", "holo_color": Color(0.18, 0.94, 1.0, 1.0), "alpha": 0.42, "pulse_speed": 2.6}
		"metal_dark":        return {"tint": Color("#242a32"), "rough": 0.45, "metal": 0.70, "spec_val": 0.60}
		"screen_glow":       return {"tint": Color("#38e8ff"), "emit": Color("#20c8f0"), "emit_e": 1.45, "rough": 0.18}
		"wood":              return {"tex": "planks_light", "tint": Color("#c48c52"), "uv": 0.56, "ndepth": 0.76, "rough": 0.56, "spec_val": 0.42, "ao": 0.86}
		"crate_blue":        return {"tex": "city_facade_panel", "tint": Color("#2a5c8a"), "uv": 0.52, "ndepth": 0.90, "rough": 0.46, "metal": 0.28, "spec_val": 0.62}
		"stone_border":      return {"tex": "ashlar", "tint": Color("#b8afa0"), "uv": 0.44, "ndepth": 1.35, "rough": 0.84, "ao": 0.92}

		# Divise Nuovi Personaggi Città (CM Trap, MotoShop, 7/11, Pizzeria, Basket) (v2.4)
		"uniform_cm_red":    return {"mode": "char_pbr", "kind": "cloth", "pattern": "stripe", "tint": Color("#c8241e"), "rough": 0.72, "spec_val": 0.24}
		"uniform_moto_leather": return {"mode": "char_pbr", "kind": "leather", "tint": Color("#17191f"), "rough": 0.34, "spec_val": 0.62}
		"uniform_seven_green": return {"mode": "char_pbr", "kind": "cloth", "pattern": "stripe", "tint": Color("#167c44"), "rough": 0.72, "spec_val": 0.24}
		"uniform_pizza_striped": return {"mode": "char_pbr", "kind": "cloth", "pattern": "stripe", "tint": Color("#2a5e3c"), "rough": 0.74, "spec_val": 0.22}
		"jersey_street_cyan": return {"mode": "char_pbr", "kind": "cloth", "pattern": "knit", "tint": Color("#1c88b8"), "rough": 0.72, "spec_val": 0.22}
		"jersey_street_gold": return {"mode": "char_pbr", "kind": "cloth", "pattern": "knit", "tint": Color("#d6961e"), "rough": 0.72, "spec_val": 0.22}

		# Abiti Formali & Eleganti per 90% Pedoni Città (v2.3)
		"suit_charcoal":     return {"mode": "char_pbr", "kind": "cloth", "pattern": "pinstripe", "tint": Color("#232730"), "rough": 0.72, "spec_val": 0.26}
		"suit_burgundy":     return {"mode": "char_pbr", "kind": "cloth", "pattern": "pinstripe", "tint": Color("#541f2b"), "rough": 0.72, "spec_val": 0.26}
		"suit_black":        return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#171a21"), "rough": 0.70, "spec_val": 0.28}
		"blazer_camel":      return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#a88256"), "rough": 0.74, "spec_val": 0.24}
		"trench_beige":      return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#c4b299"), "rough": 0.74, "spec_val": 0.24}
		"shirt_silk_ivory":  return {"mode": "char_pbr", "kind": "cloth", "pattern": "oxford", "tint": Color("#ece5d8"), "rough": 0.68, "spec_val": 0.28}
		"tie_gold":          return {"mode": "char_pbr", "kind": "cloth", "pattern": "stripe", "tint": Color("#c99b2e"), "rough": 0.65, "spec_val": 0.32}
		"tie_crimson":       return {"mode": "char_pbr", "kind": "cloth", "pattern": "stripe", "tint": Color("#962228"), "rough": 0.65, "spec_val": 0.32}
		"tie_navy":          return {"mode": "char_pbr", "kind": "cloth", "pattern": "stripe", "tint": Color("#1e355e"), "rough": 0.65, "spec_val": 0.32}
		_:                   return {"tint": Color("#cccccc"), "rough": 0.82}

static func set_night_lighting_state(night_factor: float) -> void:
	var n := clampf(night_factor, 0.0, 1.0)
	for pair in [
		["glass_warm", Color(1.0, 0.80, 0.42), lerpf(0.02, 0.92, n)],
		["campus_window", Color(0.56, 0.86, 1.0), lerpf(0.24, 0.88, n)],
		["lamp_glow", Color(1.0, 0.86, 0.52), lerpf(0.35, 2.25, n)],
		["lamp_warm", Color(1.0, 0.78, 0.36), lerpf(0.45, 2.35, n)],
		["tunnel_amber", Color(1.0, 0.56, 0.10), lerpf(1.40, 2.65, n)],
		["skyscraper_glass", Color(0.52, 0.84, 1.0), lerpf(0.22, 1.15, n)],
		["city_glass_curtain", Color(0.58, 0.86, 1.0), lerpf(0.20, 1.08, n)],
		["city_glass_warm", Color(1.0, 0.82, 0.46), lerpf(0.24, 1.18, n)],
		["cm_trap_yellow", Color(1.0, 0.78, 0.12), lerpf(0.22, 0.85, n)],
		["seven_orange", Color(0.96, 0.42, 0.08), lerpf(0.18, 0.72, n)],
		["seven_green", Color(0.10, 0.68, 0.34), lerpf(0.16, 0.64, n)],
		["fuel_green", Color(0.12, 0.72, 0.36), lerpf(0.16, 0.68, n)]
	]:
		var m := mat(str(pair[0]))
		if m is ShaderMaterial:
			var sm := m as ShaderMaterial
			sm.set_shader_parameter("emission_color", pair[1])
			sm.set_shader_parameter("emission_energy", float(pair[2]))

