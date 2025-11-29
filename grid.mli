type symbol
val symbol_of_string : string -> symbol
val char_of_symbol : symbol -> char

type t
val load : string -> t
val print : t -> unit
val get : t -> int -> int -> symbol