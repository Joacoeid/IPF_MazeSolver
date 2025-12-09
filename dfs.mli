open Grid

val solve_dfs : world -> cell list option
val print_path : cell list -> unit
val neighbors : world -> cell -> cell list