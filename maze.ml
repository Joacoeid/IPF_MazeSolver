open Grid

let print_help () =
  Printf.printf "╔══════════════════════════════════════════════════╗\n";
  Printf.printf "║  Programme Maze - Labyrinthe                     ║\n";
  Printf.printf "╠══════════════════════════════════════════════════╣\n";
  Printf.printf "║ Voici la liste de commandes du programme.        ║\n";
  Printf.printf "║                                                  ║\n";
  Printf.printf "║ Usage: ./maze.exe --help                         ║\n";
  Printf.printf "║  Affiche ce menu d'aide avec toutes les          ║\n";
  Printf.printf "║  commandes disponibles.                          ║\n";
  Printf.printf "║                                                  ║\n";
  Printf.printf "║ Usage: ./maze.exe print <nom du fichier>         ║\n";
  Printf.printf "║  Affiche le labyrinthe contenu dans le fichier.  ║\n";
  Printf.printf "║                                                  ║\n";
  Printf.printf "║ Usage: ./maze.exe solve <nom du fichier>         ║\n";
  Printf.printf "║  Résout le labyrinthe contenu dans le fichier.   ║\n";
  Printf.printf "║                                                  ║\n";
  Printf.printf "║ Usage: ./maze.exe random <n> <m> [r]             ║\n";
  Printf.printf "║  Génère un labyrinthe aléatoire de taille n x m. ║\n";
  Printf.printf "║  Optionnellement, utilise r comme graine pour la ║\n";
  Printf.printf "║  génération aléatoire.                           ║\n";
  Printf.printf "║                                                  ║\n";
  Printf.printf "╚══════════════════════════════════════════════════╝\n"

let rec dump_file (ic : in_channel) = 
  try
    let line = input_line ic in 
    print_endline line ;
    dump_file ic
  with End_of_file ->
    ()

let open_file fileName =
  try open_in fileName
  with Sys_error msg -> 
    prerr_endline ("Erreur : " ^ msg) ;
    exit 1

let print_file fileName =
  let ic = open_file fileName in
  dump_file ic;
  close_in ic

let () = 
  match Array.length Sys.argv with
  | 1 -> print_help ();
  | 2 -> (match Sys.argv.(1) with
         | "--help" | "-h" -> print_help ();
         | _ -> Printf.printf "Unknown command. Use --help to see available commands.\n"
        );
  | 3 -> (match Sys.argv.(1) with
         | "print" -> 
            let world = Grid.load Sys.argv.(2) in
            Grid.print world;
         | "solve" -> 
            let world = Grid.load Sys.argv.(2) in
            (match Dfs.solve_dfs world with
             | None -> Printf.printf "No solution found.\n"
             | Some path -> 
                Printf.printf "Solution found with %d steps:\n" (List.length path);
                Dfs.show_solution world path
            );
          | _ -> Printf.printf "Unknown command. Use --help to see available commands.\n"
          )
  | 4 ->  ( match Sys.argv.(1) with 
          | "random" -> 
          let n = int_of_string(Sys.argv.(2)) in 
          let m = int_of_string(Sys.argv.(2)) in 
          (*let r = int_of_string(Sys.argv.(2)) in *)
          let world = Grid.random n m 10 in Grid.print world
         | _ -> Printf.printf "Unknown command. Use --help to see available commands.\n"
        );
  | _ -> Printf.printf "Too many arguments. Use --help to see available commands.\n"

