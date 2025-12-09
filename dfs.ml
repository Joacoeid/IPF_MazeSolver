open Grid

let neighbors (w : world) (c : cell) : cell list =
  let x = c.position.x in
  let y = c.position.y in
  let opts = c.moveOptions in
  let res = ref [] in
  if opts.canUp    && y > 0             then res := (get w x (y-1)) :: !res;
  if opts.canDown  && y < w.height - 1  then res := (get w x (y+1)) :: !res;
  if opts.canLeft  && x > 0             then res := (get w (x-1) y) :: !res;
  if opts.canRight && x < w.width - 1   then res := (get w (x+1) y) :: !res;
  !res

let solve_dfs (w : world) : cell list option =
  let visited = Hashtbl.create 10000 in
  let parent = Hashtbl.create 10000 in

  let rec dfs (c : cell) : bool =
    let key = (c.position.x, c.position.y) in
    if Hashtbl.mem visited key then false
    else (
      Hashtbl.add visited key true;

      if c.position = w.endCell then
        true
      else
        List.exists (fun nb ->
          let nk = (nb.position.x, nb.position.y) in
          if not (Hashtbl.mem visited nk) then (
            Hashtbl.add parent nk key;
            dfs nb
          ) else false
        ) (neighbors w c)
    )
  in

  let start = get w w.startCell.x w.startCell.y in
  if dfs start then (
    (* reconstruir camino *)
    let rec rebuild acc (cx, cy) =
      if (cx, cy) = (w.startCell.x, w.startCell.y) then
        get w cx cy :: acc
      else
        let px, py = Hashtbl.find parent (cx, cy) in
        rebuild (get w cx cy :: acc) (px, py)
    in
    Some (rebuild [] (w.endCell.x, w.endCell.y))
  ) else
    None

let print_path (p : cell list) =
  List.iter (fun c ->
    Printf.printf "(%d,%d) -> " c.position.x c.position.y
  ) p;
  print_endline "FIN"