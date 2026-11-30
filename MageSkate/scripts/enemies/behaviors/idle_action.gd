class_name IdleAction
extends ActionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
    actor.stop_moving()
    return RUNNING
