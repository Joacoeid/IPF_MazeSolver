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

let rec load (str : string) : world = 
  let ic =
    try 
      open_in str
    with Sys_error msg -> 
      prerr_endline ("Erreur : " ^ msg) ;
      exit 1
  in
  let rec loadFileContent acc =
    try
      let line = input_line ic in
      loadFileContent (line :: acc)
    with End_of_file ->
      List.rev acc
  in
  let lines = loadFileContent [] in
  close_in ic;
  
  (* Separate border rows and cell rows *)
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
  
  let height = List.length cell_rows in
  let width = (String.length (List.hd cell_rows) - 1) / 2 in
  
  let s_ref = ref None in
  let e_ref = ref None in
  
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
  
  (* Process rows to create the grid *)
  let rec process_rows y rows_data acc_grid =
    match rows_data with
    | [] -> List.rev acc_grid
    | (border_above, cell_row, border_below) :: rest ->
      let rec process_cols x acc_row =
        (* For debug : Printf.printf "width: %d, height: %d\n" width height; *)
        if x >= 2*width + 1 then List.rev acc_row
        else
          let ch = cell_row.[x] in
          (* For debug : Printf.printf "Processing cell at (%d, %d): '%c'\n" x y ch; *)

          (* Only process spaces, S, or E *)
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

            let canUp = chAbove = ' ' in
            let canDown = chBelow = ' ' in
            let canLeft = chLeft = ' ' in
            let canRight = chRight = ' ' in
            
            let pos = { x = (x - 1) / 2; y = y } in
            let cell = createCell pos canUp canDown canLeft canRight ch in
            process_cols (x + 2) (cell :: acc_row)
          else
            failwith "Malformed grid structure : unexpected character in cell row.";
      in
      let row_cells = process_cols 1 [] in
      process_rows (y + 1) rest (row_cells :: acc_grid)
  in
  
  (* Build triples: (border_above, cell_row, border_below) *)
  let rec build_triples borders cells acc =
    match (borders, cells) with
    | ([], []) | (_, []) -> List.rev acc
    | (b1 :: b2 :: rest_borders, cell_row :: rest_cells) ->
      build_triples (b2 :: rest_borders) rest_cells ((b1, cell_row, b2) :: acc)
    | _ -> failwith "Malformed grid structure"
  in
  let triples = build_triples border_rows cell_rows [] in
  
  let grid = process_rows 0 triples [] in
  
  let start_pos = 
    match !e_ref with 
      Some p -> p 
      | None -> failwith "Start 'S' not found" in
  let end_pos = 
    match !s_ref with 
      Some p -> p 
      | None -> failwith "End 'E' not found" in
  
  { width; height; startCell = start_pos; endCell = end_pos; grid }
;;

let rec print (w : world) : unit =
  (* Print top border *)
  print_string "+";
  let rec print_top_border n =
    if n <= 0 then print_newline ()
    else (print_string "-+"; print_top_border (n - 1))
  in
  print_top_border w.width;
  
  (* Print each row *)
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

let get (w : world) (x : int) (y : int) : cell =
  List.nth (List.nth w.grid y) x

let random (n : int) (m : int) (r : int) : world =
  Random.init r;

  (* Funcion auxiliar para crear una celda aleatoria *)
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

  (* Construimos matriz de celdas m x n *)
  let grid =
    List.init n (fun y ->
      List.init m (fun x ->
        random_cell x y
      )
    )
  in

  (* Elegimos aleatoriamente S y E *)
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