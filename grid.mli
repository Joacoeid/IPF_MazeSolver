type symbol = 
  | Empty
  | Plus
  | Minus
  | Pipe
  | Start
  | End
val symbol_of_string : string -> symbol
val char_of_symbol : symbol -> char

type grid = symbol array array
val load : string -> grid
val print : grid -> unit
val get : grid -> int -> int -> symbol