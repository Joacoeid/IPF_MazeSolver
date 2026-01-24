(* Interface du module de résolution de labyrinthe par DFS *)
val solve_dfs : Grid.world -> Grid.cell list option
val show_solution : Grid.world -> Grid.cell list -> unit
val neighbors : Grid.world -> Grid.cell -> Grid.cell list