extends Path3D

@export var speed: float = 3.0              
@export var distance_between_cars: float = 1.15

@onready var engine_follow = $enginepath
@onready var car1_follow = $part1path
@onready var car2_follow = $part2path

var distance_traveled := 0.0
var path_length := 0.0

func _ready():
	path_length = curve.get_baked_length()
	curve.bake_interval = 0.1

func _process(delta: float) -> void:
	distance_traveled = wrapf(distance_traveled + speed * delta, 0, path_length)

	engine_follow.progress = distance_traveled
	car1_follow.progress = wrapf(distance_traveled - distance_between_cars, 0, path_length)
	car2_follow.progress = wrapf(distance_traveled - distance_between_cars * 2, 0, path_length)

func _set_progress(follower: PathFollow3D, dist: float) -> void:
	follower.progress = wrapf(dist, 0.0, path_length)
