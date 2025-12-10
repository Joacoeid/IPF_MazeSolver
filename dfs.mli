open Grid

val solve_dfs : world -> cell list option
val show_solution : world -> cell list -> unit
val neighbors : world -> cell -> cell list