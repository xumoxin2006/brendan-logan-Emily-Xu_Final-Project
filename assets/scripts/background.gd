extends Node2D

@onready var sprite = $ParallaxBackground/ParallaxLayer/Sprite2D;

func _ready() -> void:
	# set background sprite based on y coordinate of level
	sprite.texture = load("res://assets/sprites/backgrounds/background"+str(int(Globals.level/10))+".png");
	
