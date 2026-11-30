class_name AttackAction
extends ActionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.perform_attack()
	return RUNNING
