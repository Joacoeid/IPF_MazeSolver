(* Implémentation d'un solveur de labyrinthe par parcours en profondeur (DFS) *)

(* Retourne la liste des cellules voisines accessibles depuis une cellule donnée *)
let neighbors (w : Grid.world) (c : Grid.cell) : Grid.cell list =
  let x = c.position.x and y = c.position.y in
  let o = c.moveOptions in
  (* On associe chaque direction possible à la position correspondante *)
  let movements = [
    (o.canUp   , x    , y-1);
    (o.canDown , x    , y+1);
    (o.canLeft , x-1  , y);
    (o.canRight, x+1  , y);
  ] in
  (* On filtre les mouvements autorisés et restant dans les limites de la grille *)
  List.filter_map (fun (ok, nx, ny) ->
      if ok && nx >= 0 && nx < w.width && ny >= 0 && ny < w.height
      then Some (Grid.get w nx ny)
      else None
    ) movements
;;

(* Résout le labyrinthe en utilisant l'algorithme DFS *)
let solve_dfs (w : Grid.world) : Grid.cell list option =

  (* Test si une cellule est déjà visitée *)
  let rec mem_cell (c : Grid.cell) (visited : Grid.cell list) : bool =
    match visited with
    | [] -> false
    | v :: (rest : Grid.cell list) ->
        v.position.x = c.position.x &&
        v.position.y = c.position.y
        || mem_cell c rest
  in

  (* Garde le chemin le plus court *)
  let best_path (p1 : Grid.cell list option) (p2 : Grid.cell list option) : Grid.cell list option =
    match p1, p2 with
    | None, x -> x
    | x, None -> x
    | Some a, Some b ->
        if List.length a < List.length b then Some a else Some b
  in

  let rec dfs (c : Grid.cell)
              (visited : Grid.cell list)
              (path : Grid.cell list)
            : Grid.cell list option =
    (* Si déjà visitée, on abandonne *)
    if mem_cell c visited then
      None
    else
      let visited' = c :: visited in
      let path' = c :: path in

      (* Si on est à la sortie *)
      if c.position.x = w.endCell.x
         && c.position.y = w.endCell.y
      then
        Some (List.rev path')
      else
        let neighbors_list = neighbors w c in

        let rec explore lst best =
          match lst with
          | [] -> best
          | nb :: rest ->
              let result = dfs nb visited' path' in
              let best' = best_path best result in
              explore rest best'
        in
        explore neighbors_list None
  in

  let start = Grid.get w w.startCell.x w.startCell.y in
  dfs start [] []
;;

(* Affiche le labyrinthe en ASCII avec le chemin solution *)
let print_solution (w : Grid.world) (path : Grid.cell list) : unit =
  (* Teste si une cellule donnée appartient au chemin solution *)
  let in_path x y =
    List.exists (fun (c : Grid.cell) -> c.position.x = x && c.position.y = y) path
  in

  (* Impression de la bordure supérieure du labyrinthe *)
  print_string "+";
  let rec print_top n =
    if n <= 0 then print_newline () else (print_string "-+"; print_top (n - 1))
  in
  print_top w.width;

  (* Impression ligne par ligne du labyrinthe *)
  List.iter (fun row ->
    List.iter (fun (cell : Grid.cell) ->
      if cell.moveOptions.canLeft then print_string " " else print_string "|";
      let x = cell.position.x and y = cell.position.y in
      if x = w.startCell.x && y = w.startCell.y then print_string "E"
      else if x = w.endCell.x && y = w.endCell.y then print_string "S"
      else if in_path x y then print_string "*" else print_string " "
    ) row;
    print_string "|\n";

    print_string "+";
    List.iter (fun (cell : Grid.cell) ->
      if cell.moveOptions.canDown then print_string " " else print_string "-";
      print_string "+"
    ) row;
    print_newline ()
  ) w.grid
;;

(* Affiche la longueur du chemin puis le labyrinthe avec la solution *)
let show_solution (w : Grid.world) (res : Grid.cell list) : unit =
  Printf.printf "Path length: %d\n" (List.length res);
  print_solution w res
;;