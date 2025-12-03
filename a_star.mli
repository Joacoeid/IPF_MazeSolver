type coord

type node
val hasSamePos : node -> coord -> bool
val hasLessFCost : node -> node -> bool

val isValidCoord : Grid.grid -> coord -> bool
val calculateHCost : coord -> node -> float

val a_star : Grid.grid -> node -> node -> node array