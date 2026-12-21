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
