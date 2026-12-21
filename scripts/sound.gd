extends Node
## Âm thanh tự tổng hợp: nền ngày/đêm, mưa, nhạc ngũ cung và tiếng động khi làm việc.

const RATE := 22050
## Thang ngũ cung quanh Đô.
const NOTES := [261.6, 293.7, 349.2, 392.0, 440.0, 523.3, 587.3]

var day := AudioStreamPlayer.new()
var night := AudioStreamPlayer.new()
var rain := AudioStreamPlayer.new()
var wind := AudioStreamPlayer.new()
var tune_day := AudioStreamPlayer.new()
var tune_night := AudioStreamPlayer.new()
var water := AudioStreamPlayer.new()
var frogs := AudioStreamPlayer.new()
var step_t := 0.0
var flip := false
var effects := {}
var music_on := true
var sound_on := true
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.seed = 3
	var birds := _buffer(6.0)
	for n in 14:
		var at := rng.randf() * 5.5
		var f := rng.randf_range(2200.0, 3600.0)
		for k in rng.randi_range(2, 4):
			_tone(birds, at + k * 0.11, 0.07, f, f * 1.25, 0.10)
	var bugs := _buffer(6.0)
	for n in 30:
		for k in 3:
			_tone(bugs, n * 0.2 + k * 0.035, 0.02, 4200.0, 4200.0, 0.05)
	# tiếng ù trầm lệch nhau cho rờn rợn; tần số tròn chu kỳ 6 giây nên lặp không vấp
	for i in bugs.size():
		var t := float(i) / RATE
		bugs[i] += (sin(TAU * 55.0 * t) + sin(TAU * 58.5 * t)) * 0.07
	var drops := _buffer(3.0)
	_noise(drops, 0.0, 3.0, 0.10, 0.5, false)
	var gusts := _buffer(4.0)
	_noise(gusts, 0.0, 4.0, 0.5, 0.04, false)
	# mạnh yếu theo đúng một chu kỳ để lặp không vấp
	for i in gusts.size():
		gusts[i] *= 0.55 + 0.45 * sin(TAU * i / gusts.size())
	_setup(wind, gusts, true, -5.0)
	var boom := _buffer(2.4)
	_noise(boom, 0.0, 2.4, 1.0, 0.03)
	_tone(boom, 0.0, 1.8, 70.0, 35.0, 0.6)
	_effect("sam", boom)
	_setup(day, birds, true, -6.0)
	_setup(night, bugs, true, -6.0)
	_setup(rain, drops, true, -8.0)

	# đàn gảy ban ngày, tiếng ngân chậm ban đêm
	var bright := _buffer(16.0)
	var at := 0.0
	var note := 2
	while at < 15.0:
		note = clampi(note + rng.randi_range(-2, 2), 0, NOTES.size() - 1)
		_pluck(bright, at, NOTES[note], 0.20)
		at += [0.25, 0.5, 0.5, 1.0][rng.randi() % 4]
	_setup(tune_day, bright, true, -14.0)
	var dim := _buffer(20.0)
	for n in 7:
		var f: float = NOTES[[4, 3, 1, 2, 0, 1, 0][n]] * 0.5
		_tone(dim, n * 2.8, 2.6, f, f * 0.985, 0.18)
	_setup(tune_night, dim, true, -12.0)
	# nước chảy róc rách: ồn dải giữa, nhấp nhô theo đúng một chu kỳ
	var brook := _buffer(4.0)
	_noise(brook, 0.0, 4.0, 0.22, 0.18, false)
	for n in 40:
		_tone(brook, rng.randf() * 3.8, 0.06, rng.randf_range(500.0, 900.0), rng.randf_range(1200.0, 1800.0), 0.05)
	for i in brook.size():
		brook[i] *= 0.7 + 0.3 * sin(TAU * i / brook.size() * 2.0)
	_setup(water, brook, true, -9.0)
	# ếch nhái, ễnh ương ban đêm
	var ech := _buffer(6.0)
	for n in 9:
		var at2 := rng.randf() * 5.4
		var f2 := rng.randf_range(180.0, 300.0)
		for k in rng.randi_range(2, 5):
			_tone(ech, at2 + k * 0.09, 0.06, f2, f2 * 0.8, 0.12)
	for n in 5:
		var at3 := rng.randf() * 5.5
		for k in 3:
			_tone(ech, at3 + k * 0.05, 0.03, 1800.0, 1500.0, 0.05)
	_setup(frogs, ech, true, -10.0)
	# tiếng gà gáy
	var ga := _buffer(1.6)
	_tone(ga, 0.0, 0.25, 500.0, 900.0, 0.3)
	_tone(ga, 0.28, 0.2, 900.0, 650.0, 0.3)
	_tone(ga, 0.5, 0.3, 650.0, 1000.0, 0.3)
	_tone(ga, 0.85, 0.5, 1000.0, 450.0, 0.28)
	_effect("ga", ga)
	var bc := _buffer(0.12)
	_noise(bc, 0.0, 0.08, 0.35, 0.25)
	_effect("buoc", bc)
	var bc2 := _buffer(0.12)
	_noise(bc2, 0.0, 0.08, 0.30, 0.4)
	_effect("buoc2", bc2)
	# đàn bầu: nốt luyến lên xuống, ngân dài (ban ngày xen kẽ với tiếng đàn gảy)
	var bau := _buffer(18.0)
	var seq := [[0, 2, 3.0], [2, 3, 2.0], [3, 2, 2.5], [2, 1, 3.0], [1, 0, 3.5]]
	var tt := 0.5
	for sg in seq:
		var f0: float = NOTES[sg[0]] * 0.5
		var f1: float = NOTES[sg[1]] * 0.5
		var len: float = sg[2]
		var ph := 0.0
		var first2 := int(tt * RATE)
		for i in int(len * RATE):
			if first2 + i >= bau.size():
				break
			var k2 := float(i) / (len * RATE)
			var fr := lerpf(f0, f1, smoothstep(0.0, 0.5, k2)) * (1.0 + 0.012 * sin(TAU * 5.5 * k2 * len))
			ph += TAU * fr / RATE
			bau[first2 + i] += (sin(ph) + 0.35 * sin(ph * 2.0) + 0.15 * sin(ph * 3.0)) * 0.13 * minf(k2 * 12.0, 1.0) * (1.0 - k2 * k2)
		tt += len
	var tune_bau := AudioStreamPlayer.new()
	_setup(tune_bau, bau, true, -13.0)
	tune_day.set_meta("bau", tune_bau)

	var b := _buffer(1.6)
	for n in 3:
		_tone(b, n * 0.45, 0.18, 420.0, 300.0, 0.6)
	_effect("mo", b)
	b = _buffer(0.18)
	_tone(b, 0.0, 0.12, 160.0, 60.0, 0.7)
	_noise(b, 0.0, 0.12, 0.3, 0.2)
	_effect("cuoc", b)
	b = _buffer(0.35)
	_noise(b, 0.0, 0.35, 0.3, 0.6)
	_effect("nuoc", b)
	b = _buffer(0.2)
	_noise(b, 0.0, 0.18, 0.4, 0.95)
	_effect("liem", b)
	b = _buffer(0.25)
	for n in 5:
		_noise(b, n * 0.035, 0.02, 0.4, 0.9)
	_effect("hat", b)
	b = _buffer(0.3)
	_tone(b, 0.0, 0.2, 300.0, 900.0, 0.3)
	_effect("quang", b)
	b = _buffer(0.3)
	_tone(b, 0.0, 0.08, 900.0, 1400.0, 0.5)
	_tone(b, 0.12, 0.08, 900.0, 1400.0, 0.5)
	_effect("can", b)
	b = _buffer(0.6)
	_pluck(b, 0.0, 523.3, 0.4)
	_pluck(b, 0.1, 784.0, 0.4)
	_effect("duoc", b)
	b = _buffer(0.08)
	_tone(b, 0.0, 0.07, 660.0, 660.0, 0.25)
	_effect("chon", b)


func play(name: String) -> void:
	if sound_on:
		effects[name].play()


func set_state(is_night: bool, raining: bool, windy := false) -> void:
	_toggle(wind, sound_on and windy)
	_toggle(day, sound_on and not is_night and not raining)
	_toggle(night, sound_on and is_night)
	_toggle(rain, sound_on and raining)
	_toggle(tune_day, music_on and not is_night)
	_toggle(tune_day.get_meta("bau"), music_on and not is_night and not raining)
	_toggle(frogs, sound_on and is_night and not raining)
	_toggle(tune_night, music_on and is_night)


func _toggle(player: AudioStreamPlayer, on: bool) -> void:
	if on and not player.playing:
		player.play()
	elif not on and player.playing:
		player.stop()


func _buffer(seconds: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(seconds * RATE))
	return b


func _tone(b: PackedFloat32Array, start: float, length: float, from: float, to: float, volume: float) -> void:
	var first := int(start * RATE)
	var count := int(length * RATE)
	var phase := 0.0
	for i in count:
		if first + i >= b.size():
			return
		var k := float(i) / count
		phase += TAU * lerpf(from, to, k) / RATE
		b[first + i] += sin(phase) * volume * sin(PI * minf(k * 4.0, 1.0) * 0.5) * (1.0 - k)


## Dây gảy: âm chính và hoạ âm, tắt nhanh.
func _pluck(b: PackedFloat32Array, start: float, freq: float, volume: float) -> void:
	var first := int(start * RATE)
	for i in int(0.9 * RATE):
		if first + i >= b.size():
			return
		var t := float(i) / RATE
		b[first + i] += (sin(TAU * freq * t) + 0.4 * sin(TAU * freq * 2.0 * t)) * volume * exp(-t * 6.0)


## Tiếng xào xạc; bright càng lớn càng sắc. fade=false cho tiếng nền lặp.
func _noise(b: PackedFloat32Array, start: float, length: float, volume: float, bright: float, fade := true) -> void:
	var first := int(start * RATE)
	var count := int(length * RATE)
	var last := 0.0
	for i in count:
		if first + i >= b.size():
			return
		last = lerpf(last, rng.randf_range(-1.0, 1.0), bright)
		b[first + i] += last * volume * (1.0 - float(i) / count if fade else 1.0)


func _effect(name: String, samples: PackedFloat32Array) -> void:
	var p := AudioStreamPlayer.new()
	_setup(p, samples, false, -4.0)
	effects[name] = p


func _setup(player: AudioStreamPlayer, samples: PackedFloat32Array, loop: bool, volume: float) -> void:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = samples.size()
	player.stream = wav
	player.volume_db = volume
	add_child(player)


## Gọi mỗi khung hình: tiếng nước khi đứng gần nước, bước chân khi đi.
func tick(delta: float, near_water: bool, moving: bool, on_dirt: bool) -> void:
	var want := sound_on and near_water
	_toggle(water, want)
	if moving and sound_on:
		step_t -= delta
		if step_t <= 0.0:
			step_t = 0.36
			flip = not flip
			effects["buoc" if flip else "buoc2"].volume_db = -14.0 if not on_dirt else -11.0
			effects["buoc" if flip else "buoc2"].play()
	else:
		step_t = 0.0
