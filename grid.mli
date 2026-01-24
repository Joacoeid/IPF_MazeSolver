(**
 Objets et logique de la grille 
 *)
type coord = {
  x : int;
  y : int;
}

type movements = {
  canLeft  : bool;
  canRight : bool;
  canUp    : bool;
  canDown  : bool;
}

type cell = {
  position    : coord;
  moveOptions : movements;
}

type world = {
  width      : int;
  height     : int;
  startCell  : coord;
  endCell    : coord;
  grid       : cell list list;
}

val load : string -> world
val print : world -> unit
val get : world -> int -> int -> cell
val random : int -> int -> int -> world