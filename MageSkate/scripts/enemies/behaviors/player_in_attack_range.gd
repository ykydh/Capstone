class_name PlayerInAttackRange
extends ConditionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	if actor.is_player_in_attack_range():
		return SUCCESS
	return FAILURE
