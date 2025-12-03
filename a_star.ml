type coord = {
    x : int;
    y : int;
}

type node = {
    position : coord;
    parent : coord;
    g_cost : int;
    h_cost : int;
    f_cost : int;
}

let hasSamePos (n : node) (c : coord) : bool =
    n.position.x = c.x && n.position.y = c.y

let hasLessFCost (n1 : node) (n2 : node) : bool =
    n1.f_cost < n2.f_cost

let isValidCoord (grid : Grid.grid) (c : coord) : bool =
    c.x >= 0 && c.y >= 0 
    && c.y < Array.length grid 
    && c.x < Array.length grid.(c.y)
    && (match Grid.get grid c.x c.y with
        | Empty | End -> true
        | _ -> false)

let calculateHCost (target : coord) (dest : node) : float =
    let dCoord = dest.position in
    let x = target.x - dCoord.y in
    let y = target.y - dCoord.y in
    sqrt(float_of_int(x*x + y*y))

let a_star (grid : Grid.grid) (player : node) (dest : node) : node array =
    let empty : node array = [||] in
    if not (isValidCoord grid dest.position) then
        (Printf.printf "Destination is an obstacle.\n"; empty)
    else if hasSamePos player dest.position then
        (Printf.printf "You are the destination.\n"; empty)
    else
        let allMap : node array array = [||] in
        let closedList : bool array array = [||] in

        