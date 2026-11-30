class_name BroomstickFlightAction
extends ActionLeaf


func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.update_broomstick_flight(
		actor.get_physics_process_delta_time()
	)

	return RUNNING
