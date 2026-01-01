(* Module Grid :
   définition des structures de données du labyrinthe,
   chargement depuis un fichier texte, affichage et génération aléatoire *)

(* Coordonnées entières d'une cellule dans la grille *)
type coord = {
  x : int;
  y : int;
}

(* Décrit les déplacements possibles depuis une cellule *)
type movements = {
  canLeft  : bool;
  canRight : bool;
  canUp    : bool;
  canDown  : bool;
}

(* Représentation d'une cellule du labyrinthe *)
type cell = {
  position    : coord;
  moveOptions : movements;
}

(* Représentation complète du labyrinthe *)
type world = {
  width      : int;
  height     : int;
  startCell  : coord;
  endCell    : coord;
  grid       : cell list list;
}

(* Charge un labyrinthe depuis un fichier ASCII
   et construit la structure interne du monde *)
let rec load (str : string) : world = 
  (* Ouverture sécurisée du fichier *)
  let ic =
    try 
      open_in str
    with Sys_error msg -> 
      prerr_endline ("Erreur : " ^ msg) ;
      exit 1
  in
  (* Lecture complète du fichier ligne par ligne *)
  let rec loadFileContent acc =
    try
      let line = input_line ic in
      loadFileContent (line :: acc)
    with End_of_file ->
      List.rev acc
  in
  let lines = loadFileContent [] in
  close_in ic;
  
  (* Séparation des lignes de bordures et des lignes de cellules *)
  let rec separate_rows idx all_lines borders cells =
    match all_lines with
    | [] -> (List.rev borders, List.rev cells)
    | row :: rest ->
      if idx mod 2 = 0 then
        separate_rows (idx + 1) rest (row :: borders) cells
      else
        separate_rows (idx + 1) rest borders (row :: cells)
  in
  let (border_rows, cell_rows) = separate_rows 0 lines [] [] in
  
  (* Calcul des dimensions du labyrinthe *)
  let height = List.length cell_rows in
  let width = (String.length (List.hd cell_rows) - 1) / 2 in
  
  (* Références pour mémoriser les positions de départ et d'arrivée *)
  let s_ref = ref None in
  let e_ref = ref None in
  
  (* Création d'une cellule et détection des cellules S (départ) et E (arrivée) *)
  let createCell pos canUp canDown canLeft canRight ch =
    let cell = {
      position = pos;
      moveOptions = {
        canLeft;
        canRight;
        canUp;
        canDown;
      }
    } in
    if ch = 'S' then s_ref := Some pos;
    if ch = 'E' then e_ref := Some pos;
    cell
  in
  
  (* Parcours des lignes pour construire la grille de cellules *)
  let rec process_rows y rows_data acc_grid =
    match rows_data with
    | [] -> List.rev acc_grid
    | (border_above, cell_row, border_below) :: rest ->
      (* Traitement des colonnes d'une ligne donnée *)
      let rec process_cols x acc_row =
        (* Pour debug : Printf.printf "width: %d, height: %d\n" width height; *)
        if x >= 2*width + 1 then List.rev acc_row
        else
          let ch = cell_row.[x] in
          (* Pour debug : Printf.printf "Processing cell at (%d, %d): '%c'\n" x y ch; *)

          (* Vérification de la cohérence de la structure ASCII du labyrinthe *)
          if ch = ' ' || ch = 'S' || ch = 'E' then
            let chAbove = border_above.[x] in
            let chBelow = border_below.[x] in
            let chLeft = cell_row.[x - 1] in
            let chRight = cell_row.[x + 1] in
            
            (* Check characters structure for borders. *)
            if not (chAbove = '-' || chAbove = ' ') then
              failwith "Malformed grid structure : unexpected character in border row above.";
            if not (chBelow = '-' || chBelow = ' ') then
              failwith "Malformed grid structure : unexpected character in border row below.";
            if not (chRight = '|' || chRight = ' ') then
              failwith "Malformed grid structure : unexpected character in cell row right.";
            if not (chLeft = '|' || chLeft = ' ') then
              failwith "Malformed grid structure : unexpected character in cell row left.";

            (* Détermination des déplacements autorisés à partir des bordures *)
            let canUp = chAbove = ' ' in
            let canDown = chBelow = ' ' in
            let canLeft = chLeft = ' ' in
            let canRight = chRight = ' ' in
            
            (* Calcul des coordonnées de la cellule dans la grille *)
            let pos = { x = (x - 1) / 2; y = y } in
            let cell = createCell pos canUp canDown canLeft canRight ch in
            process_cols (x + 2) (cell :: acc_row)
          else
            failwith "Malformed grid structure : unexpected character in cell row.";
      in
      let row_cells = process_cols 1 [] in
      process_rows (y + 1) rest (row_cells :: acc_grid)
  in
  
  (* Construction des triplets (bordure haute, ligne de cellules, bordure basse) *)
  let rec build_triples borders cells acc =
    match (borders, cells) with
    | ([], []) | (_, []) -> List.rev acc
    | (b1 :: b2 :: rest_borders, cell_row :: rest_cells) ->
      build_triples (b2 :: rest_borders) rest_cells ((b1, cell_row, b2) :: acc)
    | _ -> failwith "Malformed grid structure"
  in
  let triples = build_triples border_rows cell_rows [] in
  
  (* Construction finale de la grille de cellules *)
  let grid = process_rows 0 triples [] in
  
  (* Récupération des positions de départ et d'arrivée *)
  let start_pos = 
    match !s_ref with 
      Some p -> p 
      | None -> failwith "Start 'S' not found" in
  let end_pos = 
    match !e_ref with 
      Some p -> p 
      | None -> failwith "End 'E' not found" in
  
  { width; height; startCell = start_pos; endCell = end_pos; grid }
;;

(* Affiche le labyrinthe en ASCII *)
let rec print (w : world) : unit =
  (* Impression de la bordure supérieure *)
  print_string "+";
  let rec print_top_border n =
    if n <= 0 then print_newline ()
    else (print_string "-+"; print_top_border (n - 1))
  in
  print_top_border w.width;
  
  (* Impression ligne par ligne du labyrinthe *)
  List.iter (fun row ->
    (* Print cell row with left/right walls *)
    List.iter (fun cell ->
      (* Print left wall *)
      if cell.moveOptions.canLeft then
        print_string " "
      else
        print_string "|";
      (* Print cell content *)
      if cell.position.x = w.startCell.x && cell.position.y = w.startCell.y then
        print_string "E"
      else if cell.position.x = w.endCell.x && cell.position.y = w.endCell.y then
        print_string "S"
      else
        print_string " "
    ) row;
    (* Print rightmost wall *)
    print_string "|\n";
    
    (* Print bottom border row *)
    print_string "+";
    List.iter (fun cell ->
      (* Print bottom wall *)
      if cell.moveOptions.canDown then
        print_string " "
      else
        print_string "-";
      print_string "+"
    ) row;
    print_newline ()
  ) w.grid
;;

(* Accès à une cellule donnée par ses coordonnées *)
let get (w : world) (x : int) (y : int) : cell =
  List.nth (List.nth w.grid y) x

(* Génère un labyrinthe aléatoire de taille n x m *)
let random (n : int) (m : int) (r : int) : world =
  Random.init r;

  (* Génération aléatoire d'une cellule *)
  let random_cell x y =
    {
      position = { x; y };
      moveOptions = {
        canUp    = if y = 0 then false else Random.bool ();
        canDown  = if y = n-1 then false else Random.bool ();
        canLeft  = if x = 0 then false else Random.bool ();
        canRight = if x = m-1 then false else Random.bool ();
      };
    }
  in

  let grid =
    List.init n (fun y ->
      List.init m (fun x ->
        random_cell x y
      )
    )
  in

  (* Choix aléatoire des cellules de départ et d'arrivée *)
  let sx = Random.int m
  and sy = Random.int n
  and ex = Random.int m
  and ey = Random.int n in

  {
    width = m;
    height = n;
    startCell = { x = sx; y = sy };
    endCell = { x = ex; y = ey };
    grid;
  }