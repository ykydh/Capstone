class_name PlayerNotDetected
extends ConditionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
    if not actor.can_see_player():
        return SUCCESS
    return FAILURE
