open Grid

let neighbors w c =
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

let solve_dfs w =
  let visited = Array.make_matrix w.height w.width false in

  let rec dfs c =
    let x = c.position.x and y = c.position.y in
    if visited.(y).(x) then None
    else (
      visited.(y).(x) <- true;
      if c.position = w.endCell then Some [c]
      else
        neighbors w c
        |> List.find_map (fun nb ->
             match dfs nb with
             | None -> None
             | Some path -> Some (c :: path)
           )
    )
  in

  let start = get w w.startCell.x w.startCell.y in
  dfs start