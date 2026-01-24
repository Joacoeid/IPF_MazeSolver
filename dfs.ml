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

(* Résout le labyrinthe en utilisant une recherche DFS
   et retourne le plus court chemin trouvé (s'il existe) *)
let solve_dfs (w : Grid.world) : Grid.cell list option =
  (* Tableau pour marquer les cellules déjà visités *)
  let visited = Array.make_matrix w.width w.height false in
  (* Meilleur chemin trouvé jusqu'à présent *)
  let best : Grid.cell list option ref = ref None in

  (* Fonction récursive de parcours en profondeur *)
  let rec dfs (c : Grid.cell) path =
    let x = c.position.x and y = c.position.y in
    (* Si la cellule a déjà été visitée, on arrête l'exploration *)
    if visited.(x).(y) then ()
    else begin
      visited.(x).(y) <- true;
      (* Chemin courant incluant la cellule actuelle *)
      let current_path = c :: path in
      
      (* Si on atteint la cellule de sortie, on met à jour le meilleur chemin *)
      if c.position.x = w.endCell.x && c.position.y = w.endCell.y then begin
        let found = List.rev current_path in
        match !best with
        | None -> best := Some found
        | Some existing ->
          if List.length found < List.length existing then
            best := Some found
      end
      else begin
        (* Exploration récursive de toutes les cellules voisines *)
        List.iter (fun nb -> dfs nb current_path) (neighbors w c)
      end;
      
      (* Backtracking : on démarque la cellule pour permettre d'autres chemins *)
      visited.(x).(y) <- false
    end
  in

  (* Démarrage de la recherche depuis la cellule de départ *)
  let start = Grid.get w w.startCell.x w.startCell.y in
  dfs start [];
  !best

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