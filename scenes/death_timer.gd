extends Label

var timer: Timer = Timer.new()


func _ready():
	timer.timeout.connect(Events.game_over.emit)
	Events.game_over.connect(timer.stop)
	Events.victory.connect(timer.stop)
	add_child(timer)

func _process(_delta: float):
	if timer.is_stopped():
		$AnimationPlayer.stop()
		return
	var minutes = (timer.time_left / 60) as int % 60
	var seconds = timer.time_left as int % 60
	text = "%02d:%02d" % [minutes, seconds]
	if timer.time_left < 10:
		$AnimationPlayer.play("blink")


func start(time):
	timer.start(time)
	$AnimationPlayer.play("pulse")

func pause():
	timer.paused = true

func resume():
	timer.paused = false
