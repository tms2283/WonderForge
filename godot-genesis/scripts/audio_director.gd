extends Node
class_name GenesisAudioDirector

signal caption_emitted(caption_text: String)

const CUE_SPECS := {
	"socket_click": {
		"path": "res://assets/audio/socket_click.wav",
		"caption": "♪ SOCKET CLICK — Part snapped",
		"db": -4.0,
	},
	"part_reject": {
		"path": "res://assets/audio/part_reject.wav",
		"caption": "♪ DULL THUD — Placement blocked",
		"db": -4.0,
	},
	"bridge_creak": {
		"path": "res://assets/audio/bridge_creak.wav",
		"caption": "♪ TIMBER CREAK — Span under-supported",
		"db": -2.0,
	},
	"load_pass": {
		"path": "res://assets/audio/load_pass.wav",
		"caption": "♪ HARMONIC CHORD — Bridge load test passed!",
		"db": -2.0,
	},
	"quest_chime": {
		"path": "res://assets/audio/quest_chime.wav",
		"caption": "♪ GUILD CHIME — Discovery & route milestone",
		"db": -3.0,
	},
	"ui_confirm": {
		"path": "res://assets/audio/ui_confirm.wav",
		"caption": "♪ SOFT CHIME — Log updated",
		"db": -6.0,
	},
}

var audio_enabled: bool = true
var captions_enabled: bool = true
var _streams: Dictionary = {}
var _player: AudioStreamPlayer
var last_caption: String = ""

func _ready() -> void:
	name = "AudioDirector"
	_player = AudioStreamPlayer.new()
	_player.name = "CuePlayer"
	add_child(_player)
	_load_cues()

func _load_cues() -> void:
	for key in CUE_SPECS.keys():
		var path: String = str(CUE_SPECS[key]["path"])
		var stream := _load_wav_safe(path)
		if stream != null:
			_streams[key] = stream

func _load_wav_safe(res_path: String) -> AudioStream:
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded is AudioStream:
			return loaded
	if not FileAccess.file_exists(res_path):
		return null
	var bytes := FileAccess.get_file_as_bytes(res_path)
	if bytes.size() <= 44:
		return null
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = bytes.slice(44)
	return stream

func play_cue(cue_id: String, custom_caption: String = "", pitch: float = 1.0) -> void:
	var spec: Dictionary = CUE_SPECS.get(cue_id, {})
	if spec.is_empty():
		return
	var cap: String = custom_caption if not custom_caption.is_empty() else str(spec.get("caption", ""))
	if captions_enabled and not cap.is_empty():
		last_caption = cap
		caption_emitted.emit(cap)
	if not audio_enabled or _player == null:
		return
	var stream: AudioStream = _streams.get(cue_id, null)
	if stream == null:
		return
	_player.stream = stream
	_player.pitch_scale = clampf(pitch, 0.5, 2.5)
	_player.volume_db = float(spec.get("db", -3.0))
	if not DisplayServer.get_name().to_lower().contains("headless"):
		_player.play()
