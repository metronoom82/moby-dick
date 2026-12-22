extends Node
class_name WhaleboatHuntFlow

## Hunt-phase controller with an autonomous, fully telegraphed whale timing loop.
## Exported timing values are reviewable graybox tuning defaults, not canon values.

signal phase_changed(previous_phase: Phase, current_phase: Phase)
signal active_call_issued(call: ActiveCall)
signal whale_behavior_changed(behavior: WhaleBehavior)
signal whale_telegraph_changed(telegraph: StringName)
signal player_action_requested(action: StringName, value: Variant)
signal harpoon_result(hit: bool)
signal crew_station_changed(role: StringName, station: CrewStation)
signal outcome_requested(outcome: HuntOutcome)
signal process_tick(delta: float)


enum Phase {
	OBSERVING,
	APPROACH,
	SOUNDING,
	HARPOON_WINDOW,
	TOW,
	EXHAUSTED,
	RESOLUTION,
}

enum ActiveCall { SPOUT, SOUND, TOW, EXHAUSTED }
enum WhaleBehavior { NONE, TURN }
enum CrewStation { AFT_STEERING, FOREMOST_OAR, BOW }
enum HuntOutcome { CATCH, CUT, SNAPPED, TOWED, CAPSIZED, ESCAPED }

@export_group("Whale AI — graybox tuning defaults")
@export var automatic_whale_ai := true
@export_range(0.1, 60.0, 0.1) var spout_to_turn_seconds := 6.0
@export_range(0.1, 15.0, 0.1) var turn_to_sound_seconds := 2.0
@export_range(1.0, 30.0, 0.1) var sounding_seconds := 5.0
@export_range(0.1, 5.0, 0.1) var surface_warning_seconds := 1.25
@export_range(1.0, 30.0, 0.1) var harpoon_window_seconds := 7.0
@export_range(0.1, 5.0, 0.1) var dive_warning_seconds := 1.25
@export_range(2.0, 90.0, 0.1) var tow_until_exhausted_seconds := 24.0
@export_range(0.1, 15.0, 0.1) var exhaustion_warning_seconds := 4.0
@export_range(0.1, 15.0, 0.1) var exhausted_resolution_delay_seconds := 2.0
@export_range(0.1, 8.0, 0.1) var whale_tow_speed_mps := 2.0

var phase: Phase = Phase.OBSERVING
var whale_behavior: WhaleBehavior = WhaleBehavior.NONE
## Book-backed role/station state only; exact actor anchors and visuals remain OPEN.
var headsman_station: CrewStation = CrewStation.AFT_STEERING
var harpooneer_station: CrewStation = CrewStation.FOREMOST_OAR
var successful_dart_place_change_completed := false
var brace_held := false
var paused := false
var help_open := false
var binoculars_active := false
var selected_crew := 0
var hold_on_held := false
var last_outcome: int = -1
var _held_keys: Dictionary = {}
var _phase_elapsed_seconds := 0.0
var _surface_warning_sent := false
var _dive_warning_sent := false
var _exhaustion_warning_sent := false


func _process(delta: float) -> void:
	if automatic_whale_ai:
		advance_whale_ai(delta)
	process_tick.emit(delta)


## Public deterministic step also lets headless tests advance the same AI clock.
func advance_whale_ai(delta: float) -> void:
	if paused or delta <= 0.0:
		return
	if phase in [Phase.OBSERVING, Phase.RESOLUTION]:
		return
	_phase_elapsed_seconds += delta
	match phase:
		Phase.APPROACH:
			if whale_behavior == WhaleBehavior.NONE and _phase_elapsed_seconds >= spout_to_turn_seconds:
				whale_turn()
			elif whale_behavior == WhaleBehavior.TURN and _phase_elapsed_seconds >= turn_to_sound_seconds:
				whale_sounds()
		Phase.SOUNDING:
			var cue_at := maxf(0.0, sounding_seconds - surface_warning_seconds)
			if not _surface_warning_sent and _phase_elapsed_seconds >= cue_at:
				_surface_warning_sent = true
				whale_telegraph_changed.emit(&"surface_warning")
			if _phase_elapsed_seconds >= sounding_seconds:
				whale_surfaces()
		Phase.HARPOON_WINDOW:
			var dive_cue_at := maxf(0.0, harpoon_window_seconds - dive_warning_seconds)
			if not _dive_warning_sent and _phase_elapsed_seconds >= dive_cue_at:
				_dive_warning_sent = true
				whale_telegraph_changed.emit(&"dive_warning")
			if _phase_elapsed_seconds >= harpoon_window_seconds:
				# Missed windows cycle back under; they do not invent a fail state
				# or attempt limit. The next surfacing is another observable chance.
				whale_sounds()
		Phase.TOW:
			var exhausted_cue_at := maxf(0.0, tow_until_exhausted_seconds - exhaustion_warning_seconds)
			if not _exhaustion_warning_sent and _phase_elapsed_seconds >= exhausted_cue_at:
				_exhaustion_warning_sent = true
				whale_telegraph_changed.emit(&"exhaustion_warning")
			if _phase_elapsed_seconds >= tow_until_exhausted_seconds:
				whale_exhausted()
		Phase.EXHAUSTED:
			if _phase_elapsed_seconds >= exhausted_resolution_delay_seconds:
				request_outcome(HuntOutcome.CATCH)


func get_whale_tow_speed_mps() -> float:
	if phase != Phase.TOW:
		return 0.0
	var progress := clampf(_phase_elapsed_seconds / tow_until_exhausted_seconds, 0.0, 1.0)
	return whale_tow_speed_mps * (1.0 - progress)


func get_phase_elapsed_seconds() -> float:
	return _phase_elapsed_seconds


## World-space warning requested by the scene's distance/risk resolver; not a call.
func announce_world_telegraph(telegraph: StringName) -> void:
	if telegraph == &"escape_warning":
		whale_telegraph_changed.emit(telegraph)


func confirm_sighting() -> bool:
	if not _transition_from([Phase.OBSERVING], Phase.APPROACH):
		return false
	active_call_issued.emit(ActiveCall.SPOUT)
	return true


## Turn is behavior only; it deliberately does not emit an active call.
func whale_turn() -> bool:
	if phase != Phase.APPROACH:
		return false
	whale_behavior = WhaleBehavior.TURN
	_phase_elapsed_seconds = 0.0
	whale_behavior_changed.emit(whale_behavior)
	return true


func whale_sounds() -> bool:
	if not _transition_from([Phase.APPROACH, Phase.HARPOON_WINDOW], Phase.SOUNDING):
		return false
	active_call_issued.emit(ActiveCall.SOUND)
	return true


func whale_surfaces() -> bool:
	return _transition_from([Phase.SOUNDING], Phase.HARPOON_WINDOW)


func request_harpoon() -> bool:
	if phase != Phase.HARPOON_WINDOW or not brace_held or paused:
		return false
	player_action_requested.emit(&"harpoon_attempt", selected_crew)
	return true


## Hit/miss and attempt limits are supplied by the gameplay resolver; no limit is guessed here.
func resolve_harpoon_attempt(hit: bool) -> bool:
	if phase != Phase.HARPOON_WINDOW:
		return false
	harpoon_result.emit(hit)
	if not hit:
		return true
	if not _transition_from([Phase.HARPOON_WINDOW], Phase.TOW):
		return false
	# Chapter LIX: only after a successful dart and the whale's run do
	# headsman and harpooneer change places. These are semantic stations;
	# no image/world coordinates are asserted here.
	headsman_station = CrewStation.BOW
	harpooneer_station = CrewStation.AFT_STEERING
	successful_dart_place_change_completed = true
	crew_station_changed.emit(&"headsman", headsman_station)
	crew_station_changed.emit(&"harpooneer", harpooneer_station)
	active_call_issued.emit(ActiveCall.TOW)
	return true


func whale_exhausted() -> bool:
	if not _transition_from([Phase.TOW], Phase.EXHAUSTED):
		return false
	active_call_issued.emit(ActiveCall.EXHAUSTED)
	return true


## Phase/outcome compatibility gate for the resolver. Numeric rule conditions stay
## in the approved gameplay spec; this gate cannot be bypassed with unknown enum IDs.
func can_resolve_outcome(outcome: int) -> bool:
	match outcome:
		HuntOutcome.CATCH:
			return phase == Phase.EXHAUSTED
		HuntOutcome.CUT, HuntOutcome.SNAPPED, HuntOutcome.TOWED, HuntOutcome.CAPSIZED:
			return phase == Phase.TOW
		HuntOutcome.ESCAPED:
			return phase in [Phase.APPROACH, Phase.SOUNDING, Phase.HARPOON_WINDOW, Phase.TOW]
	return false


func request_outcome(outcome: HuntOutcome) -> bool:
	if not can_resolve_outcome(int(outcome)):
		return false
	var resolving_phase := phase
	last_outcome = outcome
	if not _transition_from([resolving_phase], Phase.RESOLUTION):
		last_outcome = -1
		return false
	outcome_requested.emit(outcome)
	return true


func retry() -> bool:
	if phase != Phase.RESOLUTION:
		return false
	brace_held = false
	paused = false
	help_open = false
	binoculars_active = false
	selected_crew = 0
	hold_on_held = false
	last_outcome = -1
	_held_keys.clear()
	whale_behavior = WhaleBehavior.NONE
	headsman_station = CrewStation.AFT_STEERING
	harpooneer_station = CrewStation.FOREMOST_OAR
	successful_dart_place_change_completed = false
	return _transition_from([Phase.RESOLUTION], Phase.OBSERVING)


func get_row_axis() -> float:
	if phase != Phase.APPROACH or paused:
		return 0.0
	return float(_held_keys.has(KEY_W)) - float(_held_keys.has(KEY_S))


func get_line_axis() -> float:
	if phase != Phase.TOW or paused:
		return 0.0
	return float(_held_keys.has(KEY_W)) - float(_held_keys.has(KEY_S))


## Contextual W/S actions. The consumer supplies motion/tuning; this node invents no speed.
func request_context_action(action: StringName, value: Variant = null) -> bool:
	if paused:
		return false
	match phase:
		Phase.APPROACH:
			if action != &"row_forward" and action != &"row_reverse":
				return false
		Phase.TOW:
			if action != &"line_in" and action != &"line_out" and action != &"cut_line" and action != &"hold_on":
				return false
		_:
			return false
	player_action_requested.emit(action, value)
	if action == &"cut_line":
		return request_outcome(HuntOutcome.CUT)
	return true


func _contextual_action_for_key(keycode: Key) -> StringName:
	match phase:
		Phase.APPROACH:
			if keycode == KEY_W:
				return &"row_forward"
			if keycode == KEY_S:
				return &"row_reverse"
		Phase.TOW:
			if keycode == KEY_W:
				return &"line_in"
			if keycode == KEY_S:
				return &"line_out"
			if keycode == KEY_E:
				return &"hold_on"
	return &""


func handle_input(event: InputEvent) -> bool:
	if event is InputEventKey and not event.echo:
		if event.keycode == KEY_W or event.keycode == KEY_S or event.keycode == KEY_E:
			if event.pressed:
				_held_keys[event.keycode] = true
			else:
				_held_keys.erase(event.keycode)
			if event.keycode == KEY_E:
				hold_on_held = event.pressed and phase == Phase.TOW and not paused
			var contextual_action := _contextual_action_for_key(event.keycode)
			if contextual_action.is_empty():
				return false
			return request_context_action(contextual_action, event.pressed)
		if not event.pressed:
			return false
		match event.keycode:
			KEY_ESCAPE:
				paused = not paused
				_held_keys.clear()
				hold_on_held = false
				return true
			KEY_H:
				help_open = not help_open
				return true
			KEY_1, KEY_2:
				if phase == Phase.APPROACH or phase == Phase.HARPOON_WINDOW or phase == Phase.TOW:
					selected_crew = 1 if event.keycode == KEY_1 else 2
					player_action_requested.emit(&"select_crew", selected_crew)
					return true
			KEY_Q:
				return request_context_action(&"cut_line")
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			brace_held = event.pressed and not paused
			return true
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			return request_harpoon()
		if event.button_index == MOUSE_BUTTON_MIDDLE and event.pressed and not paused:
			binoculars_active = not binoculars_active
			player_action_requested.emit(&"toggle_binoculars", binoculars_active)
			return true
	return false


func _transition_from(allowed: Array[Phase], next_phase: Phase) -> bool:
	if phase not in allowed:
		return false
	var previous := phase
	phase = next_phase
	_phase_elapsed_seconds = 0.0
	_surface_warning_sent = false
	_dive_warning_sent = false
	_exhaustion_warning_sent = false
	phase_changed.emit(previous, phase)
	return true
