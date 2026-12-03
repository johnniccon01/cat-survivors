class_name Enemy
extends Node2D
## One enemy. Movement and collision are driven centrally by EnemyManager
## (much cheaper than hundreds of physics bodies); this node only stores
## state and draws itself.

const KNOCK_SPEED := 120.0
const KNOCK_DECAY := 600.0
const OUTLINE := Color("2b1d14")

var id := ""
var max_hp := 1.0
var hp := 1.0
var speed := 30.0
var damage := 1.0
var radius := 6.0
var xp := 1.0
## How much of the spawn budget this enemy takes while alive.
var cost := 1.0
var knockback_resist := 0.0
var dead := false
var is_prop := false
var is_boss := false
## The last boss of a map. Its "fight" (data/enemies.json) is what makes it
## special: "arena" ("thorns" or "water", see BossArena), "ring" (rings of
## enemies), "portal", "hedges" (walls that shut the cat in), "pack" (a pack
## runs through at 2/3 and 1/3 health), "phase2" (new attacks at half health).
var is_final := false
var fight := {}
var _hedge_t := HEDGE_EVERY * 0.5
var _phase2 := false
var _packs_sent := 0
## Seconds left of fading in (enemies that appear inside the screen).
const SPAWN_IN := 0.6
const HALO := 0.09
## Boss specials: below this share of health a boss is angry (faster, attacks
## more often); it only starts a special this close to the cat.
const ENRAGE_AT := 0.3
const ENRAGE_SPEED := 1.3
const SPECIAL_RANGE := 420.0
const SPECIAL_EVERY := Vector2(4.5, 6.5)
## A boss's main attack (the first of its "specials") comes back this often;
## every RARE_EVERY-th special is one of the others instead.
const MAIN_EVERY := Vector2(2.4, 3.4)
const RARE_EVERY := 4
## Every so often (and whenever it falls far behind) a boss with "portal" steps through a
## portal: a dark swirl opens near the cat and it comes out of it.
const PORTAL_EVERY := Vector2(13.0, 18.0)
const PORTAL_OPEN := 1.0
## Final boss signatures (see _tick_signature).
const VORTEX_TIME := 2.6
const VORTEX_PULL := 85.0
const SWARM_WARN := 1.1
const SWARM_LANE := 90.0
const MOW_WARN := 0.9
const MOW_LENGTH := 520.0
const MOW_SPEED := 7.0
const TENTACLES := 6
const GRID_GAP := 120.0
const SIG_WARN := 0.9
## Lawnmower: hedges spring up round the cat this often and stand this long.
const HEDGE_EVERY := 11.0
const HEDGE_STAND := 5.0
## Set by the manager in big crowds (or with the effect saver): enemies stop
## their walk animation then, which saves thousands of redraws a second.
static var calm := false
var spawn_in := 0.0
## Walking round a wall corner (EnemyManager): how long it has stood pressed
## against terrain, and the way round it takes for a moment.
var blocked_t := 0.0
var anchor := Vector2.ZERO
var anchor_t := 0.0
var corner_along := Vector2.RIGHT
var detour := Vector2.ZERO
var detour_t := 0.0
## Detours in a row that left it in the same spot; the manager then moves it.
var stuck_cycles := 0
var stuck_at := Vector2.ZERO
var is_elite := false
## Set when a swarm enemy has run its course; the manager removes it.
var wants_despawn := false
var manager: EnemyManager
## Spots a signature attack marked (fetch).
var _sig_spots: Array[Vector2] = []

var _shape := "sock"
## "chase" (default), "dash" (winds up, then lunges) or "shooter" (keeps its
## distance and spits laser dots).
var _behavior := "chase"
var _cat_id := ""
var _state := "chase"
var _state_t := 2.0
var _dash_dir := Vector2.ZERO
var _shoot_t := 1.5
var _ring_t := 3.0
var _blink_t := 0.0
var _suck_t := 6.0
var _summon_t := 4.0
var _minion := ""
## Swarm events: run straight in one direction, then vanish.
var _charge_dir := Vector2.ZERO
var _charge_t := 0.0
## Final boss special: "suck" (pulls the cat in) or "roar" (rings of shots).
var _final_mode := "suck"
var _base_scale := 1.0
## Takes no damage while true (the devil cat before it weakens).
var immortal := false
## Survives clear_all (final boss arrival, debug wipe).
var persistent := false
## Its touch kills outright, through revivals and the angel (the devil cat).
var fatal := false
## Speed factor while caught in a web, and how long that lasts.
var _slow := 1.0
var _slow_t := 0.0
## Branch effects: burning (handled by the manager) and the chill tint.
## Champion affix (data/champions.json) or "".
var champion := ""
var champion_color := Color.WHITE
var _taken := 1.0
var _regen := 0.0
## Flee behaviour (the golden mouse): seconds left before it gets away.
var _flee_t := 0.0
## Mid-boss attacks: steam trail, bullet spiral, marked strikes.
var _trail_t := 0.0
var _spiral := 0.0
var _mortar_style := ""
## Marked strikes per volley and seconds between volleys (mortar enemies);
## the gap is shorter below half health. Bosses keep 3 strikes every 2.6 s.
var _mortar_shots := 3
var _mortar_every := 2.6
var burn_damage := 0.0
var burn_t := 0.0
var burn_tick := 0.0
var _chill_t := 0.0
## Wet (sprinkler, wave, milk): lightning jumps between wet enemies, and in
## frost they freeze.
var wet_t := 0.0
## Marked by the laser dot (combo Chase): toy mice hit it harder.
var mark_t := 0.0
## Health multiplier this enemy was spawned with (its splits and summons use it).
var hp_mult := 1.0
## Bosses that call in helpers: id, how many, how often. Helpers come as a
## pack of SUMMON_WAVES waves, SUMMON_SIZE times "summon_count" each, and the
## packs come SUMMON_SLOWER times less often than "summon_every" says.
const SUMMON_WAVES := 3
const SUMMON_WAVE_GAP := 0.8
const SUMMON_SIZE := 3
const SUMMON_SLOWER := 1.5
## No new helpers while this many enemies are about (the frame rate).
const SUMMON_CAP := 380
## A final boss's minions: a pack of waves this big this often, this much
## tougher than the boss's own health factor says.
const FINAL_MINIONS := 16
const FINAL_SUMMON_EVERY := 10.0
const FINAL_MINION_HP := 3.0
## No new pack while this many enemies are already about: they pile up and
## shield the boss in a long fight.
const FINAL_PACK_CAP := 40
var _pack_id := ""
var _pack_left := 0
var _pack_size := 0
var _pack_hp := 1.0
var _pack_t := 0.0
var _summon_id := ""
var _summon_count := 0
var _summon_every := 0.0
var _summon_timer := 0.0
## Soft glow under cats like the devil.
## Boss specials (data "specials"): a named attack every few seconds, on top
## of the usual behaviour, so every boss fights its own way.
var _specials: Array = []
var _special := ""
var _specials_used := 0
var _portal_t := randf_range(PORTAL_EVERY.x, PORTAL_EVERY.y)
## True while a boss is gone between two portals: it can't touch the cat.
var vanished := false
var _special_t := 4.0
var _special_step := 0
var _special_state_t := 0.0
var _special_at := Vector2.ZERO
var _special_dir := Vector2.ZERO
var _aura := Color(0, 0, 0, 0)
var _stripes := false
var _color := Color.WHITE
var _accent := Color.GRAY
var _knock := Vector2.ZERO
var _flash := 0.0
var _wobble := randf() * TAU
## Two-frame sprite animation.
var _anim := randf()
var _frame := 0


func setup(p_id: String, data: Dictionary, p_manager: EnemyManager) -> void:
	id = p_id
	manager = p_manager
	max_hp = data.get("hp", 1.0)
	hp = max_hp
	speed = data.get("speed", 30.0)
	damage = data.get("damage", 1.0)
	radius = data.get("radius", 6.0)
	xp = data.get("xp", 1.0)
	cost = 0.0 if data.get("boss", false) else float(data.get("cost", 1.0))
	knockback_resist = data.get("knockback_resist", 0.0)
	_shape = data.get("shape", "sock")
	_stripes = data.get("stripes", false)
	_color = Color(data.get("color", "#ffffff"))
	_accent = Color(data.get("accent", "#888888"))
	is_boss = data.get("boss", false)
	is_final = data.get("final", false)
	fight = data.get("fight", {})
	_behavior = data.get("behavior", "chase")
	_cat_id = data.get("cat", "")
	_minion = data.get("minion", "")
	_final_mode = data.get("final_mode", "suck")
	_base_scale = data.get("scale", 1.0)
	scale = Vector2(_base_scale, _base_scale)
	persistent = data.get("persistent", false)
	_flee_t = float(data.get("flee_time", 0.0))
	_mortar_style = data.get("mortar_style", "")
	_mortar_shots = int(data.get("mortar_shots", 3))
	_mortar_every = float(data.get("mortar_every", 2.6))
	_summon_id = data.get("summon", "")
	_summon_count = int(data.get("summon_count", 0))
	_summon_every = float(data.get("summon_every", 8.0)) * SUMMON_SLOWER
	_summon_timer = _summon_every * 0.4
	_specials = data.get("specials", [])
	_special_t = randf_range(3.0, 5.0)
	fatal = data.get("fatal", false)
	if data.has("aura"):
		_aura = Color(data["aura"])


## Slows the enemy to `factor` of its speed for `seconds` (webs); the
## strongest current slow wins.
func slow_down(factor: float, seconds: float) -> void:
	if _slow_t <= 0.0 or factor < _slow:
		_slow = factor
	_slow_t = maxf(_slow_t, seconds)


## Turns this enemy into a champion: tougher, with one special trait and a
## coloured aura; worth more XP.
func make_champion(affix: String) -> void:
	var c: Dictionary = GameData.champions[affix]
	champion = affix
	champion_color = Color(c.get("color", "#ffffff"))
	max_hp *= float(c.get("hp", 2.0))
	hp = max_hp
	speed *= float(c.get("speed", 1.0))
	damage *= float(c.get("damage", 1.0))
	_taken = float(c.get("taken", 1.0))
	_regen = float(c.get("regen", 0.0))
	knockback_resist = maxf(knockback_resist, float(c.get("knockback_resist", 0.5)))
	var grow := float(c.get("scale", 1.2))
	_base_scale *= grow
	radius *= grow
	scale = Vector2(_base_scale, _base_scale)
	xp *= 5.0
	manager.budget_used += cost * 2.0
	cost *= 3.0
	queue_redraw()


## Shows the frosty tint for `seconds` (the slow itself is slow_down).
func chill(seconds: float) -> void:
	_chill_t = maxf(_chill_t, seconds)


func is_chilled() -> bool:
	return _chill_t > 0.0


func is_frozen() -> bool:
	return _slow_t > 0.0 and _slow <= 0.01


## Rain wets everyone.
func is_wet() -> bool:
	return wet_t > 0.0 or Weather.rainy()


func make_wet(seconds: float) -> void:
	var was := wet_t > 0.0
	wet_t = maxf(wet_t, seconds)
	# A wet enemy in frost freezes solid for a moment (bosses only slow).
	if not was and Weather.current == "FROST":
		if is_boss:
			slow_down(0.6, 1.0)
		else:
			slow_down(0.0, 1.0)
		chill(2.0)


func charge(dir: Vector2, seconds: float) -> void:
	_charge_dir = dir
	_charge_t = seconds


func is_charging() -> bool:
	return _charge_t > 0.0


## Main colour, used for the death puff.
func tint() -> Color:
	return _color


## Turns a regular enemy into a tougher, bigger quest guard.
func make_elite(hp_factor: float) -> void:
	max_hp *= hp_factor
	hp = max_hp
	radius *= 1.5
	_base_scale *= 1.5
	scale = Vector2(_base_scale, _base_scale)
	knockback_resist = maxf(knockback_resist, 0.7)
	xp *= 10.0
	manager.budget_used += 6.0 - cost
	cost = 6.0
	is_elite = true
	is_boss = true


func tick(delta: float, target: Vector2, push: Vector2) -> void:
	# Appearing on screen: a shadow first, harmless and still, then the enemy.
	if spawn_in > 0.0:
		spawn_in -= delta
		self_modulate.a = clampf(1.0 - spawn_in / SPAWN_IN, 0.15, 1.0)
		queue_redraw()
		return
	var dir := (target - position).normalized()
	var move := dir * speed
	if _charge_t > 0.0:
		_charge_t -= delta
		if _charge_t <= 0.0:
			wants_despawn = true
			return
		dir = _charge_dir
		move = _charge_dir * speed * 2.2
	match _behavior if _charge_t <= 0.0 else "charge":
		"dash":
			move = _tick_dash(delta, dir)
		"shooter":
			move = _tick_shooter(delta, target, dir)
		"final":
			move = _tick_final(delta, target, dir)
		"spit":
			move = _tick_spit(delta, target, dir)
		"dive":
			move = _tick_dive(delta, target, dir)
		"flee":
			move = _tick_flee(delta, dir)
		"trail":
			move = _tick_trail(delta, dir)
		"spiral":
			move = _tick_spiral(delta, dir)
		"mortar":
			move = _tick_mortar(delta, target, dir)
	if is_boss and _charge_t <= 0.0:
		if not _specials.is_empty():
			var special_move := _tick_special(delta, target, dir)
			if special_move != Vector2.INF:
				move = special_move
		# Badly hurt bosses get angry: faster.
		if not is_elite and hp < max_hp * ENRAGE_AT and _special != "pounce" and _special != "rampage" and _special != "mow":
			move *= ENRAGE_SPEED
		if not fight.is_empty():
			_tick_fight(delta, target)
	if _summon_id != "":
		_summon_timer -= delta
		if _summon_timer <= 0.0:
			_summon_timer = _summon_every
			_call_pack(_summon_id, _summon_count * SUMMON_SIZE, hp_mult)
	if _pack_left > 0:
		_tick_pack(delta)
	if _slow_t > 0.0:
		_slow_t -= delta
		move *= _slow
	if _regen > 0.0 and hp < max_hp:
		hp = minf(max_hp, hp + max_hp * _regen * delta)
	if _chill_t > 0.0:
		_chill_t -= delta
	if wet_t > 0.0:
		wet_t -= delta
	if mark_t > 0.0:
		mark_t -= delta
	if Weather.current == "FROST":
		move *= Weather.FROST_SLOW
	# Frozen solid (Frozen Fish) looks icier than just chilled.
	var frozen := _slow_t > 0.0 and _slow <= 0.01
	modulate = Color(1.35, 0.8, 0.55) if burn_t > 0.0 else (Color(0.55, 0.85, 1.7) if frozen else (Color(0.7, 0.9, 1.4) if _chill_t > 0.0 else (Color(0.85, 0.95, 1.2) if wet_t > 0.0 else Color.WHITE)))
	position += (move + _knock + push) * delta
	_knock = _knock.move_toward(Vector2.ZERO, KNOCK_DECAY * delta)
	if absf(dir.x) > 0.2:
		scale.x = signf(dir.x) * _base_scale
	if _shape == "cat" and not calm:
		_wobble += delta * (12.0 if move.length_squared() > 1.0 else 3.0)
		rotation = sin(_wobble * 6.0) * 0.15 if _state == "windup" else 0.0
		queue_redraw()
	else:
		_wobble += delta * speed * 0.15
		rotation = sin(_wobble) * 0.12
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			queue_redraw()
	if not calm:
		_anim += delta * (4.0 + speed * 0.03)
	var f := int(_anim) % 2
	if f != _frame:
		_frame = f
		queue_redraw()


func _tick_dash(delta: float, dir: Vector2) -> Vector2:
	_state_t -= delta
	match _state:
		"windup":
			# The aim is locked when the wind-up starts and the enemy blinks,
			# so the cat can step out of the line.
			_flash = 0.05 if int(_state_t * 10.0) % 2 == 0 else 0.0
			if _state_t <= 0.0:
				_state = "dash"
				_state_t = 0.45
			return Vector2.ZERO
		"dash":
			if _state_t <= 0.0:
				_state = "chase"
				_state_t = randf_range(1.4, 2.0)
				# Lands with a ring of hairballs.
				for i in 6:
					manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 6.0 + randf()), damage * 0.4, "hair")
			return _dash_dir * speed * 5.0
	if _state_t <= 0.0:
		_state = "windup"
		_state_t = 0.7
		_dash_dir = dir
	return dir * speed


## Final boss: alternates chasing, sucking the cat in and spitting out
## minions; below half health it starts lunging too.
func _tick_final(delta: float, target: Vector2, dir: Vector2) -> Vector2:
	_summon_t -= delta
	if _summon_t <= 0.0 and _minion != "" and manager.enemies.size() < FINAL_PACK_CAP:
		_summon_t = FINAL_SUMMON_EVERY
		_call_pack(_minion, FINAL_MINIONS, hp_mult * FINAL_MINION_HP)
	if _final_mode == "roar":
		_suck_t -= delta
		if _suck_t <= 0.0:
			_suck_t = 5.0
			for i in 16:
				manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 16.0 + _wobble), damage * 0.4, "hair")
		if hp < max_hp * 0.5:
			return _tick_dash(delta, dir)
		return dir * speed
	if _state == "suck":
		_state_t -= delta
		manager.player.pull = (position - target).normalized() * 70.0
		queue_redraw()
		if _state_t <= 0.0:
			_state = "chase"
			_suck_t = 8.0
			queue_redraw()
		return dir * speed * 0.3
	if _state == "chase":
		_suck_t -= delta
		if _suck_t <= 0.0:
			_state = "suck"
			_state_t = 2.5
			return Vector2.ZERO
	if hp < max_hp * 0.5 and _state != "suck":
		return _tick_dash(delta, dir)
	return dir * speed


## Starts a pack of helpers: SUMMON_WAVES waves of `size`, a moment apart.
func _call_pack(id: String, size: int, pack_hp: float) -> void:
	# Another boss just called its pack: this one waits for the next time.
	if manager.pack_cooldown > 0.0:
		return
	manager.pack_cooldown = EnemyManager.PACK_GAP
	_pack_id = id
	_pack_size = size
	_pack_hp = pack_hp
	_pack_left = SUMMON_WAVES
	_pack_t = 0.0
	BotLog.event("summon_pack")


## Each wave stands in a ring round the boss, a bit wider than the last.
func _tick_pack(delta: float) -> void:
	_pack_t -= delta
	if _pack_t > 0.0:
		return
	_pack_t = SUMMON_WAVE_GAP
	var wave := SUMMON_WAVES - _pack_left
	_pack_left -= 1
	if manager.enemies.size() >= SUMMON_CAP:
		return
	var turn := randf() * TAU
	for i in _pack_size:
		manager.spawn(_pack_id, position + Vector2.from_angle(turn + TAU * i / _pack_size) * (radius * 1.6 + 26.0 * wave), _pack_hp)


## Boss specials. Every few seconds one of the boss's "specials" runs:
## "pounce" (marks the cat's spot, leaps on it, shockwave), "bark" (two fast
## fans of shots), "rampage" (three quick lunges), "rain" (a line of marked
## strikes rolling towards the cat), "puddles" (pools that burn), "wall" (a
## row of shots with one gap), "nova" (three rings in a row), "pull" (drags
## the cat in, then a ring), or a signature attack (see _tick_signature).
## Returns the move, or Vector2.INF to keep the usual one.
func _tick_special(delta: float, target: Vector2, dir: Vector2) -> Vector2:
	var angry := hp < max_hp * ENRAGE_AT
	if _special == "":
		_special_t -= delta * (1.5 if angry else 1.0)
		_portal_t -= delta
		var far := position.distance_to(target) > SPECIAL_RANGE
		if fight.get("portal", false) and (_portal_t <= 0.0 or (far and _portal_t < PORTAL_EVERY.x - 4.0)):
			_special = "portal"
		elif _special_t > 0.0 or far:
			return Vector2.INF
		elif _specials.size() > 1 and _specials_used % RARE_EVERY == RARE_EVERY - 1:
			# Now and then one of its other attacks.
			_special = _specials[1 + randi() % (_specials.size() - 1)]
		else:
			# The first special in the list is the boss's main attack: it
			# opens the fight and keeps coming back.
			_special = _specials[0]
		BotLog.event("special:" + _special)
		if _special != "portal":
			_specials_used += 1
		_special_step = 0
		_special_state_t = 0.0
		_special_at = target
		_special_dir = dir
	_special_state_t += delta
	var t := _special_state_t
	var shot := damage * 0.4
	match _special:
		"pounce":
			if _special_step == 0:
				_special_step = 1
				manager.spawn_hazard(_special_at, "strike", 34.0, 0.9, damage * 0.8)
				Audio.play("roar", -8.0, 0.2)
			if t < 0.6:
				_flash = 0.05 if int(t * 10.0) % 2 == 0 else 0.0
				return Vector2.ZERO
			if t < 0.9:
				return (_special_at - position) / maxf(0.9 - t, delta)
			for i in 10:
				manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 10.0), shot, "hair")
			return _end_special()
		"bark":
			if _special_step < 2 and t >= 0.45 + _special_step * 0.5:
				_special_step += 1
				_flash = 0.1
				var aim := (target - position).normalized()
				for i in 7:
					manager.spawn_bullet(position, aim.rotated((i - 3) * 0.17), shot, "hair", 150.0)
				Audio.play("hit", -8.0, 0.2)
			if _special_step >= 2 and t > 1.6:
				return _end_special()
			return Vector2.ZERO
		"rampage":
			# Each lunge aims first, then blinks still a moment with the aim locked.
			var leg := int(t / 0.75)
			if leg >= 3:
				return _end_special()
			var in_leg := fmod(t, 0.75)
			if in_leg < 0.4:
				if in_leg < 0.1:
					_special_dir = (target - position).normalized()
				_flash = 0.05 if int(in_leg * 10.0) % 2 == 0 else 0.0
				return Vector2.ZERO
			return _special_dir * speed * 5.5
		"rain":
			if _special_step == 0:
				_special_step = 1
				var aim := (target - position).normalized()
				for i in 8:
					var at := position + aim * (60.0 + i * 38.0) + aim.orthogonal() * randf_range(-12.0, 12.0)
					manager.spawn_hazard(at, "strike", 24.0, 0.8 + i * 0.12, damage * 0.8)
			if t > 0.8:
				return _end_special()
			return Vector2.ZERO
		"puddles":
			if _special_step == 0:
				_special_step = 1
				manager.spawn_hazard(target, "steam", 26.0, 5.0, damage * 0.3)
				for i in 5:
					manager.spawn_hazard(target + Vector2.from_angle(TAU * i / 5.0 + randf()) * randf_range(55.0, 95.0), "steam", 22.0, 5.0, damage * 0.3)
			return _end_special()
		"wall":
			if _special_step == 0:
				_special_step = 1
				var aim := (target - position).normalized()
				var gap := randi_range(3, 8)
				for i in 13:
					if i == gap or i == gap + 1:
						continue
					manager.spawn_bullet(position + aim.orthogonal() * (i - 6) * 15.0, aim, shot, "laser", 80.0)
			if t > 0.5:
				return _end_special()
			return Vector2.ZERO
		"nova":
			if _special_step < 3 and t >= _special_step * 0.35:
				for i in 14:
					manager.spawn_bullet(position, Vector2.from_angle(TAU * (i + 0.5 * _special_step) / 14.0), shot, "hair")
				_special_step += 1
			if _special_step >= 3:
				return _end_special()
			return dir * speed * 0.3
		"pull":
			if t < 1.8:
				manager.player.pull = (position - target).normalized() * 60.0
				return Vector2.ZERO
			for i in 12:
				manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 12.0), shot, "hair")
			return _end_special()
		_:
			return _tick_signature(t, target, shot)
	return _end_special()


## What makes a final boss's fight its own (see `fight`); the arena and the
## rings of enemies are run by BossArena.
func _tick_fight(delta: float, target: Vector2) -> void:
	if fight.get("hedges", false):
		_hedge_t -= delta
		if _hedge_t <= 0.0 and position.distance_to(target) < SPECIAL_RANGE:
			_hedge_t = HEDGE_EVERY
			BotLog.event("hedges")
			# Three hedges round the cat, open towards the mower.
			var toward := (position - target).normalized()
			for side in [toward.orthogonal(), -toward.orthogonal(), -toward]:
				HedgeWall.plant(get_parent(), target + side * 120.0, side, 260.0, HEDGE_STAND)
	if fight.has("pack"):
		var thresholds := [2.0 / 3.0, 1.0 / 3.0]
		if _packs_sent < thresholds.size() and hp < max_hp * thresholds[_packs_sent]:
			_packs_sent += 1
			BotLog.event("pack")
			manager.boss_event.emit(self, "pack")
	if fight.has("phase2") and not _phase2 and hp < max_hp * 0.5:
		_phase2 = true
		var p2: Dictionary = fight["phase2"]
		_specials = p2.get("specials", _specials)
		_specials_used = 0
		speed *= float(p2.get("speed", 1.0))
		_end_special()
		_special_t = 0.8
		_flash = 0.4
		BotLog.event("phase2")
		manager.boss_event.emit(self, "phase2")


## Signature attacks: each big boss has its own (listed first in its
## "specials"), always shown before it lands, so a good player can read it:
## "cross" (a + of strikes, then an x), "blink" (vanishes and lands where the
## cat stood, three times), "sweep" (a line of strikes turning round the boss
## like a clock hand), "meteor" (a ring closing in on the cat, then a big
## one on it), "chase" (strikes that follow the cat's steps), "cage" (a ring
## around the cat with one way out before the middle blows), "whirl" (two
## arms of shots spinning out), "bats" (a ring of shadows flies in, then a
## pillar of blood). "portal" (for a final boss with "portal" in its fight):
## a dark swirl opens near the cat and the boss steps out of it.
## Every final boss has one of its own nobody else uses: "vortex" (sucks the
## cat in while dust spirals in, then the ground round it blows), "swarm"
## (three lanes are marked, then rats stampede down them), "mow" (a marked
## lane, then it drives down it spraying cuttings), "tentacles" (bands slam
## down across the cat one after another), "grid" (laser rows, then columns:
## stand between them), "fetch" (balls land round the cat, the dog runs to
## each), "droppings" (a spiral of marks from the cat outwards), "bloodmoon"
## (three rings closing in, each with its gap somewhere else), "pincers"
## (bands from both sides close on the cat), "express" (a lane through the
## cat, then the boss and its gang race down it), "deathroll" (it lunges,
## then spins with four arms of shots and leaves burning pools), "feathers"
## (three rounds of feathers from every side, a gap in each), "dig" (three
## trenches fan out towards the cat), "squad" (lanes from four sides, then
## the pack charges down them), "barrels" (rescue barrels roll down five
## lanes fanning out), "howl" (three rings of sound, each with a gap),
## "zoomies" (it races a lap round the cat, then the lap strikes), "junk"
## (a spiral of junk lands round it, then bursts), "perfume" (clouds of
## perfume bloom round the cat like petals), "biscuits" (a tray of marks
## lands row by row), "sprint" (it dashes four times straight through the
## cat's spot), "hosebeam" (a water jet turns once round it), "lineup" (bands
## march in from far to near, one row after another), "injection" (quick
## small jabs exactly where the cat is), "wave" (a broad wave rolls out from
## it in three surges), "blizzard" (snow spirals in from every side while the
## cat is slowed), "drill" (hurdles: crossed bars over the cat, three times,
## turned each time), "catwalk" (it struts straight through the cat's spot,
## throwing hair to both sides), "artillery" (three volleys land round the
## cat, each closer, the last on it), "orders" (the General's three orders: a
## ring of strikes with a gap, a star of bars through the cat, then his dogs
## charge from both sides), "tusks" (three charges, each leaving a furrow of
## strikes behind), "packhunt" (wolves appear in a ring round the cat and
## lunge in), "burrow" (it digs under and bursts up by the cat three times),
## "logjam" (a square of logs round the cat closes in twice), "shadowpounce"
## (it vanishes and leaps out by the cat three times), "antlers" (two wide
## sweeps of its antlers, one each way), "talons" (three dives at the cat,
## each ending in a strike), "frostbite" (ice shards fly in from four
## corners while the cat is slowed), "sawblades" (three fans of saw blades,
## each turned, then a ring), "dronestrike" (drones swarm in round the cat
## while marks land on it), "bearhug" (it drags the cat in, then three rings
## of strikes slam round it), "laserfence" (a ring of laser fences round
## the cat with one gap, twice), "lockdown" (barriers cross through the
## cat, then cameras mark four spots round it), "scoop" (three huge scoops
## land in front of it, each nearer the cat), "taser" (a bolt jumps from it
## to the cat and on to three spots round it), "megadozer" (the director's
## bulldozer: two charges through the cat, its blade leaving strikes behind,
## then a scoop right on the cat).
func _tick_signature(t: float, target: Vector2, shot: float) -> Vector2:
	var hurt := damage * 0.8
	match _special:
		"vortex":
			if _special_step == 0:
				_special_step = 1
				manager.spawn_hazard(position, "strike", radius + 90.0, VORTEX_TIME, damage)
				Audio.play("roar", -8.0, 0.1)
			if t < VORTEX_TIME:
				manager.player.pull = (position - target).normalized() * VORTEX_PULL
				if t >= _special_step * 0.12:
					_special_step += 1
					var from := position + Vector2.from_angle(_special_step * 0.7) * 330.0
					manager.spawn_bullet(from, (position - from).normalized().rotated(0.35), shot, "hair", 120.0)
				return Vector2.ZERO
			for i in 16:
				manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 16.0), shot, "hair")
			return _end_special()
		"swarm":
			# Lanes cross the cat's path side to side; the rats come after the warning.
			if _special_step == 0:
				_special_step = 1
				var run := (target - position).normalized().orthogonal() * (1.0 if randf() < 0.5 else -1.0)
				_special_dir = run
				for lane in 3:
					var from := target + run.orthogonal() * (lane - 1) * SWARM_LANE - run * 340.0
					manager.spawn_beam(from, from + run * 680.0, 36.0, SWARM_WARN, 0.0, "rats")
			if _special_step == 1 and t >= SWARM_WARN:
				_special_step = 2
				var rat := _minion if _minion != "" else "RAT"
				for lane in 3:
					var from := _special_at + _special_dir.orthogonal() * (lane - 1) * SWARM_LANE - _special_dir * 340.0
					for i in 7:
						var e := manager.spawn(rat, from - _special_dir * i * 22.0, hp_mult)
						if e != null:
							e.spawn_in = 0.0
							e.charge(_special_dir, 900.0 / maxf(e.speed * 2.2, 1.0))
			if t > SWARM_WARN + 0.4:
				return _end_special()
			return Vector2.ZERO
		"mow":
			if _special_step == 0:
				_special_step = 1
				_special_dir = (target - position).normalized()
				manager.spawn_beam(position, position + _special_dir * MOW_LENGTH, radius * 2.0, MOW_WARN, 0.0, "mow")
				Audio.play("roar", -8.0, 0.1)
			if t < MOW_WARN:
				_flash = 0.05 if int(t * 10.0) % 2 == 0 else 0.0
				return Vector2.ZERO
			var drive := MOW_LENGTH / (speed * MOW_SPEED)
			if t >= MOW_WARN + drive:
				return _end_special()
			if t >= MOW_WARN + (_special_step - 1) * 0.12:
				_special_step += 1
				for side in [-1.0, 1.0]:
					manager.spawn_bullet(position, _special_dir.orthogonal() * side, shot, "hair", 110.0)
			return _special_dir * speed * MOW_SPEED
		"lineup":
			if _special_step == 0:
				_special_dir = (target - position).normalized()
			if _special_step < 6 and t >= _special_step * 0.3:
				var mid := _special_at + _special_dir * (150.0 - _special_step * 60.0)
				manager.spawn_beam(mid - _special_dir.orthogonal() * 260.0, mid + _special_dir.orthogonal() * 260.0, 34.0, 0.9, hurt, "laser")
				_special_step += 1
			if t > 2.8:
				return _end_special()
			return Vector2.ZERO
		"injection":
			if _special_step < 7 and t >= _special_step * 0.3:
				manager.spawn_hazard(target, "strike", 22.0, 0.45, hurt)
				_special_step += 1
			if t > 2.6:
				return _end_special()
			return Vector2.ZERO
		"wave":
			if _special_step == 0:
				_special_dir = (target - position).normalized()
			if _special_step < 3 and t >= _special_step * 0.6:
				var d := _special_dir.rotated((_special_step - 1) * 0.35)
				manager.spawn_beam(position, position + d * 440.0, 110.0, 0.9, hurt, "tentacle")
				_special_step += 1
			if t > 2.4:
				return _end_special()
			return Vector2.ZERO
		"blizzard":
			if t < 2.4:
				manager.player.pull = (position - target).normalized() * 25.0
				if t >= _special_step * 0.1:
					_special_step += 1
					var from := target + Vector2.from_angle(_special_step * 0.9) * 320.0
					manager.spawn_bullet(from, (target - from).normalized().rotated(0.4), shot, "hair", 110.0)
				return Vector2.ZERO
			return _end_special()
		"megadozer":
			var run := int(t / 1.0)
			if run >= 2:
				if _special_step == 4:
					_special_step = 5
					for k in 3:
						manager.spawn_hazard(target + Vector2((k - 1) * 50.0, 0.0), "strike", 44.0, 0.8, hurt)
				if t > 3.0:
					return _end_special()
				return Vector2.ZERO
			if _special_step == run * 2:
				_special_step += 1
				_special_dir = (target - position).normalized()
				manager.spawn_beam(position, position + _special_dir * 560.0, radius * 2.0, 0.5, 0.0, "mow")
				Audio.play("roar", -8.0, 0.1)
			if fmod(t, 1.0) < 0.5:
				return Vector2.ZERO
			if _special_step == run * 2 + 1 and fmod(t, 1.0) > 0.75:
				_special_step += 1
				manager.spawn_hazard(position, "strike", 36.0, 0.6, hurt)
			return _special_dir * speed * 9.0
		"lockdown":
			if _special_step == 0:
				_special_step = 1
				for k in 2:
					var d := Vector2.from_angle(k * PI * 0.5 + randf() * 0.3)
					manager.spawn_beam(_special_at - d * 320.0, _special_at + d * 320.0, 30.0, SIG_WARN, hurt, "laser")
				Audio.play("bell", -6.0, 0.4)
			if _special_step == 1 and t >= 1.0:
				_special_step = 2
				for k in 4:
					manager.spawn_hazard(target + Vector2.from_angle(PI * 0.25 + k * PI * 0.5) * 70.0, "strike", 40.0, 0.7, hurt)
			if t > 2.0:
				return _end_special()
			return Vector2.ZERO
		"scoop":
			if _special_step == 0:
				_special_dir = (target - position).normalized()
			for bite in 3:
				if _special_step == bite and t >= bite * 0.7:
					_special_step += 1
					var reach := position.distance_to(target) * (0.5 + bite * 0.25)
					var at := position + _special_dir * reach
					for k in 3:
						manager.spawn_hazard(at + _special_dir.orthogonal() * (k - 1) * 50.0, "strike", 40.0, 0.7, hurt)
			if t > 2.4:
				return _end_special()
			return Vector2.ZERO
		"taser":
			if _special_step == 0:
				_special_step = 1
				var points := [position, target]
				for k in 3:
					points.append(target + Vector2.from_angle(randf() * TAU) * randf_range(90.0, 160.0))
				for k in points.size() - 1:
					manager.spawn_beam(points[k], points[k + 1], 22.0, SIG_WARN, hurt, "laser")
				Audio.play("whoosh", -6.0, 0.5)
			if t > SIG_WARN + 0.4:
				return _end_special()
			return Vector2.ZERO
		"sawblades":
			for volley in 3:
				if _special_step == volley and t >= volley * 0.6:
					_special_step += 1
					var aim := (target - position).normalized().rotated((volley - 1) * 0.25)
					for k in 5:
						manager.spawn_bullet(position, aim.rotated((k - 2) * 0.22), shot, "ball", 150.0)
			if _special_step == 3 and t >= 2.0:
				_special_step = 4
				for i in 12:
					manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 12.0), shot, "ball", 110.0)
			if t > 2.4:
				return _end_special()
			return Vector2.ZERO
		"dronestrike":
			if _special_step == 0:
				_special_step = 1
				var drone := _minion if _minion != "" else "SURVEY_DRONE"
				for i in 6:
					var e := manager.spawn(drone, _special_at + Vector2.from_angle(TAU * i / 6.0) * 240.0, hp_mult)
					if e != null:
						e.spawn_in = 0.0
			for mark in 4:
				if _special_step == mark + 1 and t >= 0.4 + mark * 0.45:
					_special_step += 1
					manager.spawn_hazard(target, "strike", 36.0, 0.6, hurt)
			if t > 2.6:
				return _end_special()
			return Vector2.ZERO
		"bearhug":
			if t < 1.4:
				manager.player.pull = (position - target).normalized() * 70.0
				return Vector2.ZERO
			for ring in 3:
				if _special_step == ring and t >= 1.4 + ring * 0.4:
					_special_step += 1
					for i in 10:
						manager.spawn_hazard(position + Vector2.from_angle(TAU * i / 10.0 + ring) * (90.0 + ring * 60.0), "strike", 30.0, 0.6, hurt)
					Audio.play("roar", -8.0, 0.2)
			if t > 3.0:
				return _end_special()
			return Vector2.ZERO
		"laserfence":
			for ring in 2:
				if _special_step == ring and t >= ring * 1.2:
					_special_step += 1
					var gap := randi() % 8
					var r := 200.0 - ring * 70.0
					for i in 8:
						if i == gap:
							continue
						var a := Vector2.from_angle(TAU * i / 8.0) * r
						var b := Vector2.from_angle(TAU * (i + 1) / 8.0) * r
						manager.spawn_beam(_special_at + a, _special_at + b, 26.0, SIG_WARN, hurt, "laser")
			if t > 2.6:
				return _end_special()
			return Vector2.ZERO
		"shadowpounce":
			for leap in 3:
				if _special_step == leap * 2 and t >= leap * 0.9:
					_special_step += 1
					var side := Vector2.from_angle(randf() * TAU)
					position = target + side * 130.0
					reset_physics_interpolation()
					manager.spawn_beam(position, target - side * 40.0, radius * 1.4, 0.5, 0.0, "mow")
				if _special_step == leap * 2 + 1 and t >= leap * 0.9 + 0.5:
					_special_step += 1
					manager.spawn_hazard(target, "strike", 40.0, 0.35, hurt)
			if t > 2.9:
				return _end_special()
			return Vector2.ZERO
		"antlers":
			if _special_step == 0:
				_special_dir = (target - position).normalized()
			for sweep in 2:
				for k in 7:
					var n := sweep * 7 + k
					if _special_step == n and t >= sweep * 1.0 + k * 0.08:
						_special_step += 1
						var a := (k - 3) * 0.32 * (1.0 if sweep == 0 else -1.0)
						var d := _special_dir.rotated(a)
						manager.spawn_beam(position + d * radius, position + d * (radius + 260.0), 34.0, 0.5, hurt, "mow")
			if t > 2.4:
				return _end_special()
			return Vector2.ZERO
		"talons":
			var dive := int(t / 0.9)
			if dive >= 3:
				return _end_special()
			if _special_step == dive * 2:
				_special_step += 1
				_special_dir = (target - position).normalized()
				manager.spawn_beam(position, target, radius * 1.4, 0.45, 0.0, "mow")
				_special_at = target
			if _special_step == dive * 2 + 1 and fmod(t, 0.9) >= 0.75:
				_special_step += 1
				manager.spawn_hazard(_special_at, "strike", 44.0, 0.2, hurt)
			if fmod(t, 0.9) < 0.45:
				return Vector2.ZERO
			return (_special_at - position) / maxf(0.3, delta_guess() * 4.0)
		"frostbite":
			if t < 2.6:
				manager.player.pull = (position - target).normalized() * 20.0
				if t >= _special_step * 0.22:
					_special_step += 1
					var corner := Vector2(1, 1).rotated(PI * 0.5 * (_special_step % 4)) * 260.0
					manager.spawn_bullet(target + corner, -corner.normalized(), shot, "hair", 120.0)
				return Vector2.ZERO
			return _end_special()
		"tusks":
			var leg := int(t / 0.8)
			if leg >= 3:
				return _end_special()
			if _special_step == leg:
				_special_step += 1
				_special_dir = (target - position).normalized()
				manager.spawn_beam(position, position + _special_dir * 420.0, radius * 1.6, 0.4, 0.0, "mow")
			if fmod(t, 0.8) < 0.4:
				return Vector2.ZERO
			if randf() < 0.25:
				manager.spawn_hazard(position, "strike", 26.0, 0.6, hurt)
			return _special_dir * speed * 8.0
		"packhunt":
			if _special_step == 0:
				_special_step = 1
				for i in 8:
					var at := _special_at + Vector2.from_angle(TAU * i / 8.0) * 260.0
					manager.spawn_beam(at, _special_at, 26.0, SIG_WARN, 0.0, "rats")
				Audio.play("roar", -8.0, 0.6)
			if _special_step == 1 and t >= SIG_WARN:
				_special_step = 2
				var wolf := _minion if _minion != "" else "YOUNG_WOLF"
				for i in 8:
					var run := -Vector2.from_angle(TAU * i / 8.0)
					var e := manager.spawn(wolf, _special_at - run * 260.0, hp_mult)
					if e != null:
						e.spawn_in = 0.0
						e.charge(run, 520.0 / maxf(e.speed * 2.2, 1.0))
			if t > SIG_WARN + 0.5:
				return _end_special()
			return Vector2.ZERO
		"burrow":
			for hole in 3:
				if _special_step == hole and t >= hole * 0.9:
					_special_step += 1
					var spot := target + Vector2.from_angle(randf() * TAU) * 40.0
					manager.spawn_hazard(spot, "strike", 46.0, 0.8, hurt)
					position = spot + Vector2(0, 60)
					reset_physics_interpolation()
			if t > 2.8:
				return _end_special()
			return Vector2.ZERO
		"logjam":
			for ring in 2:
				if _special_step == ring and t >= ring * 1.0:
					_special_step += 1
					var half := 170.0 - ring * 70.0
					for k in 4:
						var d := Vector2.from_angle(k * PI * 0.5)
						var mid := _special_at + d * half
						manager.spawn_beam(mid - d.orthogonal() * half, mid + d.orthogonal() * half, 30.0, SIG_WARN, hurt, "mow")
			if t > 2.2:
				return _end_special()
			return Vector2.ZERO
		"drill":
			for round in 3:
				if _special_step == round and t >= round * 0.7:
					_special_step += 1
					for k in 2:
						var d := Vector2.from_angle(k * PI * 0.5 + (PI * 0.25 if round == 1 else 0.0))
						manager.spawn_beam(target - d * 300.0, target + d * 300.0, 28.0, SIG_WARN, hurt, "laser")
					Audio.play("bell", -8.0, 0.3)
			if t > 2.6:
				return _end_special()
			return Vector2.ZERO
		"catwalk":
			if _special_step == 0:
				_special_step = 1
				_special_dir = (target - position).normalized()
				manager.spawn_beam(position, position + _special_dir * 520.0, radius * 2.0, 0.6, 0.0, "mow")
			if t < 0.6:
				return Vector2.ZERO
			if t > 1.8:
				return _end_special()
			if t >= 0.6 + _special_step * 0.1:
				_special_step += 1
				for side: float in [-1.0, 1.0]:
					manager.spawn_bullet(position, _special_dir.orthogonal() * side, shot, "hair", 95.0)
			return _special_dir * speed * 7.0
		"artillery":
			for volley in 3:
				if _special_step == volley and t >= volley * 0.6:
					_special_step += 1
					for i in 6:
						manager.spawn_hazard(target + Vector2.from_angle(TAU * i / 6.0 + volley) * (130.0 - volley * 45.0), "strike", 34.0, 0.9, hurt)
					if volley == 2:
						manager.spawn_hazard(target, "strike", 50.0, 1.0, hurt)
					Audio.play("roar", -12.0, 0.4)
			if t > 2.6:
				return _end_special()
			return Vector2.ZERO
		"orders":
			if _special_step == 0:
				_special_step = 1
				var gap := randi() % 12
				for i in 12:
					if i == gap or i == (gap + 1) % 12:
						continue
					manager.spawn_hazard(_special_at + Vector2.from_angle(TAU * i / 12.0) * 110.0, "strike", 30.0, 1.0, hurt)
				Audio.play("roar", -8.0, 0.1)
			if _special_step == 1 and t >= 1.1:
				_special_step = 2
				for k in 4:
					var d := Vector2.from_angle(k * PI * 0.25)
					manager.spawn_beam(target - d * 320.0, target + d * 320.0, 26.0, SIG_WARN, hurt, "laser")
				_special_dir = (target - position).normalized().orthogonal()
				for side: float in [-1.0, 1.0]:
					var from := target + _special_dir * side * 320.0
					manager.spawn_beam(from, from - _special_dir * side * 640.0, 40.0, 1.0, 0.0, "rats")
			if _special_step == 2 and t >= 2.2:
				_special_step = 3
				var dog := _minion if _minion != "" else "DOBERMAN"
				for side: float in [-1.0, 1.0]:
					var run := -_special_dir * side
					for i in 4:
						var e := manager.spawn(dog, target - run * (320.0 + i * 26.0), hp_mult)
						if e != null:
							e.spawn_in = 0.0
							e.charge(run, 640.0 / maxf(e.speed * 2.2, 1.0))
			if t > 2.8:
				return _end_special()
			return Vector2.ZERO
		"perfume":
			if _special_step == 0:
				_special_step = 1
				for i in 6:
					manager.spawn_hazard(_special_at + Vector2.from_angle(TAU * i / 6.0) * 90.0, "steam", 30.0, 4.0, damage * 0.3)
				manager.spawn_hazard(_special_at, "strike", 60.0, 1.4, hurt)
				Audio.play("whoosh", -8.0)
			if t > 1.5:
				return _end_special()
			return Vector2.ZERO
		"biscuits":
			for row in 4:
				if _special_step == row and t >= row * 0.35:
					_special_step += 1
					for col in 5:
						manager.spawn_hazard(_special_at + Vector2((col - 2) * 60.0, (row - 1.5) * 60.0), "strike", 26.0, 0.8, hurt)
			if t > 2.4:
				return _end_special()
			return Vector2.ZERO
		"sprint":
			var dash := int(t / 0.9)
			if dash >= 4:
				return _end_special()
			if _special_step == dash:
				_special_step += 1
				_special_dir = (target - position).normalized()
				manager.spawn_beam(position, position + _special_dir * 500.0, radius * 2.0, 0.5, 0.0, "mow")
			if fmod(t, 0.9) < 0.5:
				return Vector2.ZERO
			return _special_dir * speed * 9.0
		"hosebeam":
			if _special_step == 0:
				_special_dir = (target - position).normalized().rotated(-PI * 0.5)
			if _special_step < 16 and t >= _special_step * 0.15:
				var aim := _special_dir.rotated(_special_step * TAU / 16.0)
				manager.spawn_beam(position + aim * radius, position + aim * (radius + 320.0), 30.0, 0.6, hurt, "laser")
				_special_step += 1
			if t > 3.0:
				return _end_special()
			return Vector2.ZERO
		"barrels":
			if _special_step == 0:
				_special_step = 1
				_special_dir = (target - position).normalized()
				for lane in 5:
					var d := _special_dir.rotated((lane - 2) * 0.3)
					manager.spawn_beam(position, position + d * 420.0, 30.0, SIG_WARN, 0.0, "mow")
				Audio.play("roar", -8.0, 0.1)
			if _special_step == 1 and t >= SIG_WARN:
				_special_step = 2
				for lane in 5:
					var d := _special_dir.rotated((lane - 2) * 0.3)
					for i in 3:
						manager.spawn_bullet(position - d * i * 18.0, d, shot * 1.5, "ball", 180.0)
			if t > SIG_WARN + 0.6:
				return _end_special()
			return Vector2.ZERO
		"howl":
			for ring in 3:
				if _special_step == ring and t >= ring * 0.55:
					_special_step += 1
					var gap := randi() % 20
					for i in 20:
						if posmod(i - gap, 20) < 3:
							continue
						manager.spawn_bullet(position, Vector2.from_angle(TAU * (i + ring * 0.33) / 20.0), shot, "hair", 85.0)
					Audio.play("roar", -10.0, 0.3)
			if t > 1.9:
				return _end_special()
			return Vector2.ZERO
		"zoomies":
			var lap := 1.6
			if _special_step == 0:
				_special_step = 1
				_special_dir = (position - _special_at).normalized()
			if t < lap:
				var a := _special_dir.angle() + TAU * t / lap
				var want := _special_at + Vector2.from_angle(a) * 170.0
				if int(t * 10.0) > _special_step:
					_special_step = int(t * 10.0)
					manager.spawn_hazard(want, "strike", 26.0, 0.8, hurt)
				return (want - position) / maxf(delta_guess() * 2.0, 0.01)
			if t > lap + 0.9:
				return _end_special()
			return Vector2.ZERO
		"junk":
			if _special_step == 0:
				_special_step = 1
				var a := randf() * TAU
				for i in 12:
					manager.spawn_hazard(position + Vector2.from_angle(a + i * 0.55) * (60.0 + i * 16.0), "strike", 30.0, 0.6 + i * 0.1, hurt)
				Audio.play("break", -6.0)
			if t > 1.9:
				for i in 12:
					manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 12.0), shot, "hair")
				return _end_special()
			return Vector2.ZERO
		"fetch":
			if _special_step == 0:
				_special_step = 1
				_sig_spots.clear()
				var a := randf() * TAU
				for i in 3:
					var spot := Terrain.fix(target + Vector2.from_angle(a + TAU * i / 3.0) * 110.0, radius)
					_sig_spots.append(spot)
					manager.spawn_hazard(spot, "strike", radius + 18.0, SIG_WARN + i * 0.5, damage * 0.7)
				Audio.play("roar", -8.0, 0.1)
			if t < SIG_WARN - 0.3:
				return Vector2.ZERO
			var leg := clampi(int((t - SIG_WARN + 0.3) / 0.5), 0, 2)
			if t > SIG_WARN + 1.3:
				for i in 10:
					manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 10.0), shot, "hair")
				return _end_special()
			var left := maxf(SIG_WARN + leg * 0.5 - t, delta_guess())
			return (_sig_spots[leg] - position) / left
		"droppings":
			if _special_step == 0:
				_special_step = 1
				var a := randf() * TAU
				for i in 14:
					var at := target + Vector2.from_angle(a + i * 0.9) * (20.0 + i * 20.0)
					manager.spawn_hazard(at, "strike", 30.0, 0.7 + i * 0.09, hurt)
				Audio.play("roar", -10.0, 0.2)
			if t > 2.1:
				return _end_special()
			return Vector2.ZERO
		"bloodmoon":
			for ring in 3:
				if _special_step == ring and t >= ring * 0.7:
					_special_step += 1
					var r := 230.0 - ring * 80.0
					var count := 14 - ring * 3
					var gap := randi() % count
					for i in count:
						if i == gap:
							continue
						manager.spawn_hazard(_special_at + Vector2.from_angle(TAU * i / count) * r, "strike", 30.0, 1.0, hurt, "portal" if ring == 0 else "")
			if t > 2.6:
				return _end_special()
			return Vector2.ZERO
		"pincers":
			if _special_step == 0:
				_special_dir = (target - position).normalized()
			for wave in 3:
				if _special_step == wave and t >= wave * 0.45:
					_special_step += 1
					var off := 170.0 - wave * 85.0
					var along := _special_dir
					for side: float in [-1.0, 1.0]:
						if wave == 2 and side > 0.0:
							continue
						var mid := _special_at + along.orthogonal() * off * side
						manager.spawn_beam(mid - along * 260.0, mid + along * 260.0, 36.0, 1.0, hurt, "tentacle")
			if t > 2.2:
				return _end_special()
			return Vector2.ZERO
		"express":
			if _special_step == 0:
				_special_step = 1
				_special_dir = (target - position).normalized()
				manager.spawn_beam(position, position + _special_dir * 640.0, 64.0, 1.1, 0.0, "rats")
				Audio.play("bell", -4.0, 0.0)
			if t < 1.1:
				_flash = 0.05 if int(t * 10.0) % 2 == 0 else 0.0
				return Vector2.ZERO
			if _special_step == 1:
				_special_step = 2
				var gang := _minion if _minion != "" else "RACCOON"
				for i in 5:
					var e := manager.spawn(gang, position - _special_dir * (30.0 + i * 26.0), hp_mult)
					if e != null:
						e.spawn_in = 0.0
						e.charge(_special_dir, 640.0 / maxf(e.speed * 2.2, 1.0))
			if t > 1.1 + 640.0 / (speed * 7.0):
				return _end_special()
			return _special_dir * speed * 7.0
		"deathroll":
			if _special_step == 0:
				_special_step = 1
				manager.spawn_hazard(_special_at, "strike", radius + 20.0, SIG_WARN, damage * 0.8)
				Audio.play("roar", -6.0, 0.1)
			if t < SIG_WARN - 0.3:
				return Vector2.ZERO
			if t < SIG_WARN:
				return (_special_at - position) / maxf(SIG_WARN - t, delta_guess())
			if t < SIG_WARN + 1.4:
				if t >= SIG_WARN + (_special_step - 1) * 0.1:
					_special_step += 1
					for arm in 4:
						manager.spawn_bullet(position, Vector2.from_angle(_special_step * 0.4 + arm * PI * 0.5), shot, "hair")
				return Vector2.ZERO
			for i in 5:
				manager.spawn_hazard(position + Vector2.from_angle(TAU * i / 5.0) * 70.0, "steam", 24.0, 4.0, damage * 0.3)
			return _end_special()
		"feathers":
			for wave in 3:
				if _special_step == wave and t >= wave * 0.55:
					_special_step += 1
					var gap := randi() % 16
					for i in 16:
						if i == gap or i == (gap + 1) % 16:
							continue
						var from := target + Vector2.from_angle(TAU * i / 16.0 + wave * 0.2) * 300.0
						manager.spawn_bullet(from, (target - from).normalized(), shot, "hair", 120.0)
			if t > 2.2:
				return _end_special()
			return Vector2.ZERO
		"dig":
			if _special_step == 0:
				_special_step = 1
				var aim := (target - position).normalized()
				for fan in 3:
					var d := aim.rotated((fan - 1) * 0.45)
					for i in 7:
						manager.spawn_hazard(position + d * (radius + 30.0 + i * 42.0), "strike", 28.0 + i * 2.0, 0.6 + i * 0.12, hurt)
				Audio.play("roar", -8.0, 0.1)
			if t > 1.6:
				for i in 8:
					manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 8.0 + 0.2), shot, "hair")
				return _end_special()
			return Vector2.ZERO
		"squad":
			if _special_step == 0:
				_special_step = 1
				for side in 4:
					var from := _special_at + Vector2.from_angle(side * PI * 0.5) * 320.0
					manager.spawn_beam(from, from + (_special_at - from) * 2.0, 40.0, 1.0, 0.0, "rats")
				Audio.play("bell", -6.0, 0.2)
			if _special_step == 1 and t >= 1.0:
				_special_step = 2
				var dog := _minion if _minion != "" else "STRAY_DOG"
				for side in 4:
					var run := -Vector2.from_angle(side * PI * 0.5)
					for i in 3:
						var e := manager.spawn(dog, _special_at - run * (320.0 + i * 26.0), hp_mult)
						if e != null:
							e.spawn_in = 0.0
							e.charge(run, 640.0 / maxf(e.speed * 2.2, 1.0))
			if t > 1.5:
				return _end_special()
			return Vector2.ZERO
		"tentacles":
			if _special_step < TENTACLES and t >= _special_step * 0.35:
				_special_step += 1
				var from_dir := Vector2.from_angle(randf() * TAU)
				manager.spawn_beam(target + from_dir * 300.0, target - from_dir * 140.0, 32.0, 1.1, hurt, "tentacle")
			if t > TENTACLES * 0.35 + 1.3:
				return _end_special()
			return Vector2.ZERO
		"grid":
			# Rows, then columns, GRID_GAP apart: the safe spots are between them.
			for wave in 2:
				if _special_step == wave and t >= wave * 0.8:
					_special_step += 1
					var along := Vector2.RIGHT if wave == 0 else Vector2.DOWN
					for i in 3:
						var mid := _special_at + along.orthogonal() * (i - 1) * GRID_GAP
						manager.spawn_beam(mid - along * 360.0, mid + along * 360.0, 34.0, 1.2, hurt, "laser")
					Audio.play("hit", -6.0, 0.1)
			if t > 2.2:
				return _end_special()
			return Vector2.ZERO
		"bats":
			# Like Dracula: shadows gather in a ring round the cat, fly in all
			# at once, then a pillar of blood falls where the cat is.
			if _special_step == 0:
				_special_step = 1
				_special_dir = Vector2.from_angle(randf() * TAU)
				for i in 10:
					manager.spawn_hazard(_special_at + _special_dir.rotated(TAU * i / 10.0) * 260.0, "strike", 24.0, 0.9, 0.0, "portal")
			if _special_step == 1 and t >= 0.9:
				_special_step = 2
				for i in 10:
					var from := _special_at + _special_dir.rotated(TAU * i / 10.0) * 260.0
					manager.spawn_bullet(from, (_special_at - from).normalized(), shot, "hair", 130.0)
			if _special_step == 2 and t >= 1.7:
				_special_step = 3
				manager.spawn_hazard(target, "strike", 70.0, 1.0, damage)
			if t > 2.8:
				return _end_special()
			return Vector2.ZERO
		"portal":
			if _special_step == 0:
				_special_step = 1
				_special_at = Terrain.fix(target + Vector2.from_angle(randf() * TAU) * 170.0, radius)
				manager.spawn_hazard(_special_at, "strike", radius + 26.0, PORTAL_OPEN, 0.0, "portal")
			if t < PORTAL_OPEN:
				# It sinks into the ground where it stands, then is gone.
				self_modulate.a = clampf(1.0 - t * 3.0, 0.0, 1.0)
				vanished = t > 0.3
				return Vector2.ZERO
			position = _special_at
			for i in 8:
				manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 8.0), shot, "hair")
			_portal_t = randf_range(PORTAL_EVERY.x, PORTAL_EVERY.y)
			BotLog.event("portal")
			_end_special()
			# Out of the portal straight into its main attack.
			_special_t = 0.5
			return Vector2.INF
		"cross":
			if _special_step < 2 and t >= _special_step * 1.1:
				var turn := PI * 0.25 * _special_step + (PI * 0.25 if randf() < 0.5 and _special_step == 0 else 0.0)
				for side in 4:
					var aim := Vector2.from_angle(turn + side * PI * 0.5)
					for i in 7:
						manager.spawn_hazard(position + aim * (50.0 + i * 46.0), "strike", 26.0, 1.0, hurt)
				_special_step += 1
				Audio.play("roar", -10.0, 0.2)
			if t > 2.2:
				return _end_special()
			return Vector2.ZERO
		"blink":
			var jump := int(t / 1.0)
			if jump >= 3:
				self_modulate.a = 1.0
				return _end_special()
			var in_jump := fmod(t, 1.0)
			if _special_step == jump * 2:
				_special_step += 1
				_special_at = Terrain.fix(target, radius)
				manager.spawn_hazard(_special_at, "strike", radius + 30.0, 0.75, hurt, "portal")
			if _special_step == jump * 2 + 1 and in_jump >= 0.75:
				_special_step += 1
				position = _special_at
				for i in 10:
					manager.spawn_bullet(position, Vector2.from_angle(TAU * (i + 0.5 * jump) / 10.0), shot, "hair")
			vanished = in_jump < 0.75 and in_jump > 0.25
			self_modulate.a = clampf(1.0 - in_jump * 4.0, 0.0, 1.0) if in_jump < 0.75 else 1.0
			return Vector2.ZERO
		"sweep":
			# A clock hand: twelve bands, 30 degrees apart, each one warned
			# before it hits, turning round the boss (which stands still).
			# It starts a quarter turn before the cat, so there's time to move.
			if _special_step == 0:
				_special_dir = (target - position).normalized()
				_special_at = Vector2(1.0 if randf() < 0.5 else -1.0, 0.0)
			if _special_step < 12 and t >= _special_step * 0.22:
				var aim := _special_dir.rotated(_special_at.x * (_special_step * PI / 6.0 - PI * 0.5))
				manager.spawn_beam(position + aim * radius, position + aim * (radius + 300.0), 44.0, 0.7, hurt)
				_special_step += 1
			if t > 3.4:
				return _end_special()
			return Vector2.ZERO
		"meteor":
			if _special_step == 0:
				_special_step = 1
				var start := randf() * TAU
				for i in 6:
					manager.spawn_hazard(target + Vector2.from_angle(start + TAU * i / 6.0) * 150.0, "strike", 46.0, 0.8 + i * 0.15, hurt)
				manager.spawn_hazard(target, "strike", 80.0, 1.9, damage)
				Audio.play("roar", -8.0, 0.1)
			if t > 2.0:
				return _end_special()
			return Vector2.ZERO
		"chase":
			if _special_step < 8 and t >= _special_step * 0.3:
				manager.spawn_hazard(target, "strike", 34.0, 0.7, hurt, "lightning")
				_special_step += 1
			if t > 3.2:
				return _end_special()
			return Vector2.ZERO
		"cage":
			if _special_step == 0:
				_special_step = 1
				var gap := randi() % 16
				for i in 16:
					if posmod(i - gap, 16) < 3:
						continue
					manager.spawn_hazard(target + Vector2.from_angle(TAU * i / 16.0) * 150.0, "strike", 30.0, 1.3, hurt)
				manager.spawn_hazard(target, "strike", 110.0, 1.7, damage)
			if t > 1.8:
				return _end_special()
			return Vector2.ZERO
		"whirl":
			if t >= _special_step * 0.12:
				var a := _special_step * 0.35
				for arm in 2:
					manager.spawn_bullet(position, Vector2.from_angle(a + arm * PI), shot, "hair")
				_special_step += 1
			if t > 2.6:
				return _end_special()
			return Vector2.ZERO
	return _end_special()


## One physics step (signatures that move the boss to a spot divide by the
## time left, never by less than a step).
func delta_guess() -> float:
	return get_physics_process_delta_time()


func _end_special() -> Vector2:
	self_modulate.a = 1.0
	vanished = false
	# After the main attack the next comes soon; after a rare one a breather.
	var gap := MAIN_EVERY if not _specials.is_empty() and _special == _specials[0] else SPECIAL_EVERY
	_special = ""
	_special_t = randf_range(gap.x, gap.y)
	return Vector2.INF


## The Iron: lunges like a dashing boss and leaves scalding steam behind.
func _tick_trail(delta: float, dir: Vector2) -> Vector2:
	_trail_t -= delta
	if _trail_t <= 0.0:
		_trail_t = 0.18 if _state == "dash" else 0.6
		manager.spawn_hazard(position, "steam", 15.0, 3.5, damage * 0.35)
	return _tick_dash(delta, dir)


## The Boiler: crawls closer, then stops and sprays a two-armed bullet spiral.
func _tick_spiral(delta: float, dir: Vector2) -> Vector2:
	_state_t -= delta
	if _state_t <= 0.0:
		_state = "rest" if _state == "fire" else "fire"
		_state_t = 3.0 if _state == "fire" else 2.2
	if _state != "fire":
		return dir * speed
	_spiral += delta * 2.4
	_shoot_t -= delta
	if _shoot_t <= 0.0:
		_shoot_t = 0.2
		for k in 2:
			manager.spawn_bullet(position, Vector2.from_angle(_spiral + PI * k), damage * 0.35, "laser")
	return dir * speed * 0.2


## The Scarecrow and the Thundercloud: keep their distance and mark spots
## around the cat that get struck a second later.
func _tick_mortar(delta: float, target: Vector2, dir: Vector2) -> Vector2:
	_shoot_t -= delta
	if _shoot_t <= 0.0:
		_shoot_t = _mortar_every if hp > max_hp * 0.5 else _mortar_every * 0.7
		for i in _mortar_shots:
			var at := target if i == 0 else target + Vector2.from_angle(randf() * TAU) * randf_range(40.0, 90.0)
			manager.spawn_hazard(at, "strike", 26.0, 1.0, damage * 0.9, _mortar_style)
	var dist := position.distance_to(target)
	if dist < 120.0:
		return -dir * speed
	if dist > 210.0:
		return dir * speed
	return dir.orthogonal() * speed * 0.5


## Runs away from the cat, zig-zagging, and slips off after a while.
func _tick_flee(delta: float, dir: Vector2) -> Vector2:
	_flee_t -= delta
	if _flee_t <= 0.0:
		wants_despawn = true
		manager.escaped.emit(id, position)
	return (-dir + dir.orthogonal() * sin(_wobble * 0.5) * 0.8).normalized() * speed


## Regular ranged enemy: keeps some distance and spits a slow blob now and then.
func _tick_spit(delta: float, target: Vector2, dir: Vector2) -> Vector2:
	var dist := position.distance_to(target)
	_shoot_t -= delta
	if _shoot_t <= 0.0 and dist < 220.0:
		if manager.try_spit(position, dir, damage * 0.7):
			_shoot_t = randf_range(2.2, 3.0)
			_flash = 0.06
		else:
			_shoot_t = randf_range(0.4, 0.9)
	if dist < 110.0:
		return -dir * speed * 0.7
	if dist > 150.0:
		return dir * speed
	return dir.orthogonal() * speed * 0.4


## Regular diver: when close, stops for a moment, then swoops at the cat.
func _tick_dive(delta: float, target: Vector2, dir: Vector2) -> Vector2:
	_state_t -= delta
	match _state:
		"windup":
			if _state_t <= 0.0:
				_state = "dash"
				_state_t = 0.35
				_dash_dir = dir
			return -dir * speed * 0.2
		"dash":
			if _state_t <= 0.0:
				_state = "chase"
				_state_t = randf_range(2.5, 3.5)
			return _dash_dir * speed * 3.5
	if _state_t <= 0.0 and position.distance_to(target) < 160.0:
		_state = "windup"
		_state_t = 0.5
	return dir * speed


func _tick_shooter(delta: float, target: Vector2, dir: Vector2) -> Vector2:
	var dist := position.distance_to(target)
	_shoot_t -= delta
	_ring_t -= delta
	_blink_t -= delta
	if _shoot_t <= 0.0:
		_shoot_t = 1.2
		# Below half health it fires a fan of three.
		var spread := [0.0] if hp > max_hp * 0.5 else [-0.3, 0.0, 0.3]
		for a: float in spread:
			manager.spawn_bullet(position, dir.rotated(a), damage * 0.4)
	if _ring_t <= 0.0:
		_ring_t = 5.5
		for i in 10:
			manager.spawn_bullet(position, Vector2.from_angle(TAU * i / 10.0), damage * 0.4)
	if dist < 45.0 and _blink_t <= 0.0:
		# Too close: blink away to the other side of the cat.
		_blink_t = 2.5
		position = target - dir * 130.0
		_flash = 0.15
		return Vector2.ZERO
	if dist < 100.0:
		return -dir * speed
	if dist > 150.0:
		return dir * speed
	return dir.orthogonal() * speed * 0.6


## Takes a hit. Hits from the cats can crit (chance scales with luck);
## traps and other world damage pass can_crit = false.
func hit(amount: float, direction: Vector2, knockback: float, can_crit: bool = true) -> void:
	if dead:
		return
	if immortal:
		_flash = 0.05
		queue_redraw()
		return
	amount *= _taken
	var crit := false
	var cat: Player = manager.player
	if can_crit and cat != null and amount > 0.0:
		crit = randf() < cat.stat("crit_chance") * cat.stat("luck")
		if crit:
			amount *= cat.stat("crit_mult")
			Profile.add_stat("crits")
			if CritSpark.alive < CritSpark.MAX_ALIVE * Settings.effects_scale():
				var spark := CritSpark.new()
				spark.position = position + Vector2(randf_range(-4, 4), -radius * 0.5)
				manager.get_parent().add_child(spark)
	if is_boss and can_crit and cat != null:
		amount *= cat.stat("boss_damage")
	if manager.numbers != null and not is_prop:
		manager.numbers.add(position, amount, crit)
	hp -= amount
	if not is_prop:
		Audio.play("hit", -14.0, 0.15)
	_flash = 0.08
	queue_redraw()
	_knock = direction.normalized() * KNOCK_SPEED * knockback * (1.0 - knockback_resist)
	if hp <= 0.0:
		dead = true
		manager.on_enemy_dead(self)


func _draw() -> void:
	var r := radius / _base_scale
	# The halo, shadow, champion aura and spawn ring are drawn for all enemies
	# at once by EnemyGround (props draw their own shadow).
	var sprite := Sprites.enemy(id) if _shape != "cat" else {}
	if not sprite.is_empty():
		if is_prop:
			Blit.ellipse(self, Vector2(1, r + 2), r + 1.5, 3, Color(0, 0, 0, 0.45))
		# Regular enemies flash white; bosses (hit constantly) just brighten.
		var row := 1 if _flash > 0.0 and not is_boss else 0
		var tint := Color(1.5, 1.5, 1.5) if _flash > 0.0 and is_boss else Color.WHITE
		Sprites.draw_frame(self, sprite, _frame, row, tint)
		if _shape == "vacuum" and _state == "suck":
			for i in 8:
				var a := TAU * i / 8.0 + _wobble
				draw_line(Vector2.from_angle(a) * 30.0, Vector2.from_angle(a) * 14.0, Color(0.85, 0.9, 1.0, 0.6), 1.0)
		_draw_boss_marks(r)
		return
	var body := _color
	if _flash > 0.0:
		# Bosses get hit constantly; a lighter tint keeps them recognisable.
		body = _color.lightened(0.4) if is_boss else Color.WHITE
	if is_prop:
		Blit.ellipse(self, Vector2(1, r + 2), r + 1.5, 3, Color(0, 0, 0, 0.45))
	match _shape:
		"dust":
			_draw_dust(body)
		"box":
			_draw_box(body)
		"plant":
			_draw_plant(body)
		"bubble":
			_draw_bubble(body)
		"roomba":
			_draw_roomba(body)
		"slipper":
			_draw_slipper(body)
		"vacuum":
			_draw_vacuum(body)
			if _state == "suck":
				for i in 8:
					var a := TAU * i / 8.0 + _wobble
					draw_line(Vector2.from_angle(a) * 30.0, Vector2.from_angle(a) * 14.0, Color(0.85, 0.9, 1.0, 0.6), 1.0)
		"rat":
			_draw_rat(body)
		"spider":
			_draw_spider(body)
		"moth":
			_draw_moth(body)
		"paint_can":
			_draw_paint_can(body)
		"cat":
			if _aura.a > 0.0:
				for k in 3:
					draw_circle(Vector2(0, -2), r + 3.0 + k * 4.0 + sin(_wobble * 0.5) * 1.5, Color(_aura, 0.13))
			CatArt.draw(self, CatArt.look(_cat_id), 1, _wobble, _flash > 0.0, false, "angry")
		_:
			_draw_sock(body)
	_draw_boss_marks(r)


## Crown and health bar for bosses and elites.
func _draw_boss_marks(r: float) -> void:
	if is_boss:
		if _shape != "cat":
			_draw_crown(Vector2(0, -r - 6))
		var w := 20.0
		draw_rect(Rect2(-w * 0.5 - 0.5, r + 4, w + 1, 2.5), OUTLINE)
		draw_rect(Rect2(-w * 0.5, r + 4.5, w * maxf(hp, 0.0) / max_hp, 1.5), Color("e04646"))


func _draw_sock(body: Color) -> void:
	var pts := PackedVector2Array([
		Vector2(-5, -10), Vector2(3, -10), Vector2(3, 2), Vector2(9, 3),
		Vector2(10, 6), Vector2(8, 9), Vector2(-3, 9), Vector2(-5, 6),
	])
	draw_colored_polygon(pts, body)
	draw_rect(Rect2(-5, -10, 8, 3), _accent)
	if _stripes:
		draw_rect(Rect2(-5, -4, 8, 2), _accent)
		draw_rect(Rect2(-5, 1, 8, 2), _accent)
	draw_colored_polygon(Shapes.ellipse(Vector2(7, 6), 2, 2, 8), _accent)
	draw_polyline(Shapes.closed(pts), OUTLINE, 1.0)
	# Grumpy face
	draw_rect(Rect2(-3, -6, 1, 2), OUTLINE)
	draw_rect(Rect2(0, -6, 1, 2), OUTLINE)
	draw_line(Vector2(-4, -8), Vector2(-2, -7), OUTLINE, 1.0)
	draw_line(Vector2(2, -8), Vector2(0, -7), OUTLINE, 1.0)


func _draw_dust(body: Color) -> void:
	var pts := PackedVector2Array()
	for i in 14:
		var a := TAU * i / 14.0
		var r := radius + (1.5 if i % 2 == 0 else -0.5)
		pts.append(Vector2(cos(a) * r, sin(a) * r))
	draw_colored_polygon(pts, body)
	draw_polyline(Shapes.closed(pts), _accent, 1.0)
	for e: Vector2 in [Vector2(-2, -1), Vector2(2, -1)]:
		draw_circle(e, 1.8, Color.WHITE)
		draw_rect(Rect2(e + Vector2(0, -0.5), Vector2(1, 1)), OUTLINE)


func _draw_box(body: Color) -> void:
	var r := Rect2(-8, -9, 16, 15)
	draw_rect(r, body)
	draw_rect(Rect2(-8, -9, 16, 4), body.darkened(0.15))
	draw_rect(Rect2(-1.5, -9, 3, 15), _accent)
	draw_rect(r, OUTLINE, false, 1.0)
	draw_line(Vector2(-8, -5), Vector2(8, -5), OUTLINE, 1.0)


func _draw_plant(body: Color) -> void:
	for leaf: Vector2 in [Vector2(-6, -12), Vector2(0, -15), Vector2(6, -12), Vector2(-3, -9), Vector2(3, -9)]:
		var pts := PackedVector2Array([Vector2(0, -4), leaf + Vector2(-2, 1), leaf, leaf + Vector2(2, 1)])
		draw_colored_polygon(pts, _accent)
		draw_polyline(Shapes.closed(pts), OUTLINE, 1.0)
	var pot := PackedVector2Array([Vector2(-6, -5), Vector2(6, -5), Vector2(4, 6), Vector2(-4, 6)])
	draw_colored_polygon(pot, body)
	draw_rect(Rect2(-7, -6, 14, 3), body.lightened(0.15))
	draw_polyline(Shapes.closed(pot), OUTLINE, 1.0)


func _draw_crown(at: Vector2) -> void:
	var pts := PackedVector2Array([
		at + Vector2(-5, 3), at + Vector2(-5, -2), at + Vector2(-2.5, 0), at + Vector2(0, -3),
		at + Vector2(2.5, 0), at + Vector2(5, -2), at + Vector2(5, 3),
	])
	draw_colored_polygon(pts, Color("f2c14e"))
	draw_polyline(Shapes.closed(pts), OUTLINE, 0.6)
	draw_rect(Rect2(at + Vector2(-0.5, 0.5), Vector2(1, 1)), Color("e04646"))


func _draw_bubble(body: Color) -> void:
	draw_circle(Vector2.ZERO, radius, Color(body, 0.45))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 20, Color(1, 1, 1, 0.8), 1.0)
	draw_arc(Vector2.ZERO, radius - 2, PI * 1.1, PI * 1.5, 6, Color(1, 1, 1, 0.9), 1.0)
	draw_rect(Rect2(-2, -1, 1, 1), OUTLINE)
	draw_rect(Rect2(1, -1, 1, 1), OUTLINE)


func _draw_roomba(body: Color) -> void:
	var r := 9.0
	draw_circle(Vector2(0, 1), r + 1, OUTLINE)
	draw_circle(Vector2(0, 1), r, body.darkened(0.2))
	draw_circle(Vector2(0, 0), r - 1, body)
	draw_arc(Vector2(0, 0), r - 3, -PI * 0.35, PI * 0.35, 8, body.lightened(0.3), 1.0)
	# Angry LED eyes
	draw_line(Vector2(1, -3), Vector2(4, -2), _accent, 1.0)
	draw_line(Vector2(1, 1), Vector2(4, 0), _accent, 1.0)
	draw_circle(Vector2(-3, 0), 1.5, _accent)


func _draw_slipper(body: Color) -> void:
	var sole := Shapes.ellipse(Vector2(0, 3), 10, 5)
	draw_colored_polygon(sole, _accent)
	draw_polyline(Shapes.closed(sole), OUTLINE, 1.0)
	var strap := PackedVector2Array([Vector2(-1, -2), Vector2(8, -2), Vector2(9, 5), Vector2(-2, 5)])
	draw_colored_polygon(strap, body)
	draw_polyline(Shapes.closed(strap), OUTLINE, 1.0)
	draw_circle(Vector2(9, -2), 3.0, Color.WHITE)
	draw_rect(Rect2(2, 0, 1, 2), OUTLINE)
	draw_rect(Rect2(5, 0, 1, 2), OUTLINE)
	draw_line(Vector2(1, -1), Vector2(3, 0), OUTLINE, 1.0)
	draw_line(Vector2(7, -1), Vector2(5, 0), OUTLINE, 1.0)


func _draw_vacuum(body: Color) -> void:
	# Upright vacuum cleaner with a grumpy face on the bag.
	draw_line(Vector2(-2, -14), Vector2(-2, -4), OUTLINE, 3.0)
	draw_line(Vector2(-2, -14), Vector2(-2, -4), _accent, 1.0)
	draw_line(Vector2(-4, -14), Vector2(0, -14), OUTLINE, 2.0)
	var bag := PackedVector2Array([Vector2(-6, -8), Vector2(4, -8), Vector2(6, 4), Vector2(-7, 4)])
	draw_colored_polygon(bag, body)
	draw_polyline(Shapes.closed(bag), OUTLINE, 1.0)
	draw_rect(Rect2(-9, 4, 18, 4), _accent)
	draw_rect(Rect2(-9, 4, 18, 4), OUTLINE, false, 1.0)
	draw_circle(Vector2(-6, 9), 1.5, OUTLINE)
	draw_circle(Vector2(6, 9), 1.5, OUTLINE)
	draw_rect(Rect2(-3, -4, 1, 2), OUTLINE)
	draw_rect(Rect2(1, -4, 1, 2), OUTLINE)
	draw_line(Vector2(-4, -6), Vector2(-2, -5), OUTLINE, 1.0)
	draw_line(Vector2(3, -6), Vector2(1, -5), OUTLINE, 1.0)
	draw_line(Vector2(-2, 1), Vector2(2, 1), OUTLINE, 1.0)


func _draw_rat(body: Color) -> void:
	var sway := sin(_wobble * 2.0) * 2.0
	draw_polyline(PackedVector2Array([Vector2(-7, 1), Vector2(-11, -1 + sway), Vector2(-14, 2 + sway)]), _accent, 1.0)
	var b := Shapes.ellipse(Vector2(-1, 1), 7, 4.5)
	draw_colored_polygon(b, body)
	draw_polyline(Shapes.closed(b), OUTLINE, 1.0)
	var head := PackedVector2Array([Vector2(3, -3), Vector2(9, 1), Vector2(3, 4)])
	draw_colored_polygon(head, body)
	draw_polyline(Shapes.closed(head), OUTLINE, 1.0)
	draw_circle(Vector2(3, -3), 2.2, OUTLINE)
	draw_circle(Vector2(3, -3), 1.5, _accent)
	draw_rect(Rect2(5, -1, 1, 1), Color("e04646"))
	draw_rect(Rect2(9, 0, 1, 1), _accent)


func _draw_spider(body: Color) -> void:
	var step := sin(_wobble * 3.0) * 1.5
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var root := Vector2(-3 + i * 2.0, 0)
			var knee := root + Vector2((i - 1.5) * 3.0, side * 5.0 + (step if i % 2 == 0 else -step))
			var foot := knee + Vector2((i - 1.5) * 2.0, side * 3.0)
			draw_polyline(PackedVector2Array([root, knee, foot]), OUTLINE, 1.0)
	draw_circle(Vector2(-2, 0), 4.5, OUTLINE)
	draw_circle(Vector2(-2, 0), 3.7, body)
	draw_circle(Vector2(3, 0), 3.0, OUTLINE)
	draw_circle(Vector2(3, 0), 2.3, body.lightened(0.1))
	draw_rect(Rect2(-3, -1, 2, 2), _accent)
	for e: Vector2 in [Vector2(4, -1), Vector2(4, 1), Vector2(5, 0)]:
		draw_rect(Rect2(e, Vector2(1, 1)), Color("e04646"))


func _draw_moth(body: Color) -> void:
	var flap := absf(sin(_wobble * 4.0))
	for side: float in [-1.0, 1.0]:
		var wing := Shapes.ellipse(Vector2(0, side * (3.0 + flap * 2.0)), 5.0, 2.0 + flap * 2.0, 10)
		draw_colored_polygon(wing, body)
		draw_polyline(Shapes.closed(wing), _accent, 1.0)
	draw_line(Vector2(-4, 0), Vector2(4, 0), OUTLINE, 2.0)
	draw_line(Vector2(4, 0), Vector2(7, -2), OUTLINE, 1.0)
	draw_line(Vector2(4, 0), Vector2(7, 2), OUTLINE, 1.0)


func _draw_paint_can(body: Color) -> void:
	draw_rect(Rect2(-6, -6, 12, 12), body)
	draw_rect(Rect2(-6, -2, 12, 5), _accent)
	draw_rect(Rect2(-6, -6, 12, 12), OUTLINE, false, 1.0)
	draw_arc(Vector2(0, -6), 5.0, PI, TAU, 8, OUTLINE, 1.0)
	draw_rect(Rect2(2, 6, 3, 2), _accent)
