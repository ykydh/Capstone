class_name MaintainDistanceAction
extends ActionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.maintain_distance()
	return RUNNING
