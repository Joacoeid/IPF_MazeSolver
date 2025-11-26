module type Grid = sig
    type t

    val load : string -> t
    val print : t -> unit
    val get : t -> int -> int -> int
end