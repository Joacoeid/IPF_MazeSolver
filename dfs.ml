open Grid

let neighbors (w : Grid.world) (c : Grid.cell) : Grid.cell list =
  let x = c.position.x and y = c.position.y in
  let o = c.moveOptions in
  [
    (o.canUp   , x    , y-1);
    (o.canDown , x    , y+1);
    (o.canLeft , x-1  , y);
    (o.canRight, x+1  , y);
  ]
  |> List.filter_map (fun (ok, nx, ny) ->
       if ok && nx >= 0 && nx < w.width && ny >= 0 && ny < w.height
       then Some (get w nx ny)
       else None
     )

let solve_dfs (w : Grid.world) : cell list option =
  let visited = Array.make_matrix w.width w.height false in
  let best : cell list option ref = ref None in

  let rec dfs c path =
    let x = c.position.x and y = c.position.y in
    if visited.(x).(y) then ()
    else begin
      visited.(x).(y) <- true;
      let current_path = c :: path in
      
      if c.position.x = w.endCell.x && c.position.y = w.endCell.y then begin
        let found = List.rev current_path in
        match !best with
        | None -> best := Some found
        | Some existing ->
          if List.length found < List.length existing then
            best := Some found
      end
      else begin
        (* Explore all neighbors *)
        List.iter (fun nb -> dfs nb current_path) (neighbors w c)
      end;
      
      (* Backtrack: unmark to allow other paths through this cell *)
      visited.(x).(y) <- false
    end
  in

  let start = get w w.startCell.x w.startCell.y in
  dfs start [];
  !best

let print_solution (w : Grid.world) (path : Grid.cell list) : unit =
  let in_path x y =
    List.exists (fun c -> c.position.x = x && c.position.y = y) path
  in

  print_string "+";
  let rec print_top n =
    if n <= 0 then print_newline () else (print_string "-+"; print_top (n - 1))
  in
  print_top w.width;

  List.iter (fun row ->
    List.iter (fun cell ->
      if cell.moveOptions.canLeft then print_string " " else print_string "|";
      let x = cell.position.x and y = cell.position.y in
      if x = w.startCell.x && y = w.startCell.y then print_string "E"
      else if x = w.endCell.x && y = w.endCell.y then print_string "S"
      else if in_path x y then print_string "*" else print_string " "
    ) row;
    print_string "|\n";

    print_string "+";
    List.iter (fun cell ->
      if cell.moveOptions.canDown then print_string " " else print_string "-";
      print_string "+"
    ) row;
    print_newline ()
  ) w.grid
;;

let show_solution (w : Grid.world) (res : Grid.cell list) : unit =
  Printf.printf "Path length: %d\n" (List.length res);
  print_solution w res
;;