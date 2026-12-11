class_name AnimatedVault
extends State

@export var controllers: Controllers

@export var idle_state: Node

var starting_position: Vector3;
var ending_position: Vector3;
@export var parameter: float = 0.0;

var returned_state: State = null;

func enter() -> void:
	actor.climb_casts.is_hopping = false;
	returned_state = null;
	parameter = 0.0;
	controllers.is_walking_bc_input = false;
	super();
	starting_position = actor.position;
	ending_position = actor.climb_casts.ending_position;
	controllers.play_vault();

func process_physics(delta: float) -> State:
	actor.velocity = Vector3(0.0, 0.0, 0.0);
	actor.position = lerp(starting_position, ending_position, parameter);
	return returned_state;

func start_returning_idle() -> void:
	returned_state = idle_state;
	actor.character_audio.play_next_fast_step();
