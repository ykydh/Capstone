class_name AttackAction
extends ActionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	if not actor.is_player_in_attack_range():
		return FAILURE
	actor.perform_attack()
	return RUNNING
