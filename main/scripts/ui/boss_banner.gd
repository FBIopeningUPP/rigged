class_name BossBanner
extends PanelContainer

@onready var title_label: Label = $VBoxContainer/BossTitle
@onready var desc_label: Label = $VBoxContainer/BossDesc

func _ready() -> void:
	visible = false
	
func play_intro(boss_title: String, boss_desc: String ) -> void:
	title_label.text = "BOSS: " + boss_title.to_upper()
	desc_label.text = boss_desc
	title_label.modulate = Color(1, 0.22, 0.28)
	
	visible = true
	modulate.a = 0
	scale = Vector2(1.25, 1.25)
	
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 1, 0.22)
	tween.tween_property(self, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	await get_tree().create_timer(1.8).timeout
	
	var out := create_tween()
	out.tween_property(self, "modulate:a", 0, 0.35)
	await out.finished
	visible = false
