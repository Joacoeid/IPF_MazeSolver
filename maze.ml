(* Programme principal de gestion du labyrinthe :
   affichage, résolution et génération aléatoire via la ligne de commande *)

(* Affiche le menu d'aide décrivant les commandes disponibles du programme *)
let print_help () =
  (* Impression formatée du menu d'aide en ASCII *)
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

(* Point d'entrée principal du programme :
   analyse des arguments de la ligne de commande *)
let () = 
  try
    match Array.to_list Sys.argv with
    | [_; "--help"] | [_; "-h"] -> print_help ()
    | [_; "print"; fichier] -> 
        (* Chargement du labyrinthe depuis un fichier et affichage *)
        let world = Grid.load fichier in
        Grid.print world
    | [_; "solve"; fichier] -> 
        (* Chargement du labyrinthe puis résolution via DFS *)
        let world = Grid.load fichier in
        (* Analyse du résultat de la résolution *)
        (match Dfs.solve_dfs world with
         | None -> Printf.printf "No solution found.\n"
         | Some path -> 
            Printf.printf "Solution found with %d steps:\n" (List.length path);
            Dfs.show_solution world path)
  | [_; "random"; n_str; m_str] -> 
      (* Génération d'un labyrinthe aléatoire de taille n x m avec graine par défaut *)
      let n = int_of_string n_str in 
      let m = int_of_string m_str in 
      let world = Grid.random n m 10 in 
      Grid.print world
  | [_; "random"; n_str; m_str; r_str] -> 
      (* Génération d'un labyrinthe aléatoire de taille n x m avec graine personnalisée *)
      let n = int_of_string n_str in 
      let m = int_of_string m_str in 
      let r = int_of_string r_str in
      let world = Grid.random n m r in 
      Grid.print world
    | [] -> print_help ()
    | [_] -> print_help ()
    | _ -> 
        (* Ligne de commande invalide *)
        Printf.eprintf "Erreur : ligne de commande invalide.\n";
        Printf.eprintf "Utilisez --help pour voir les commandes disponibles.\n";
        exit 1
  with
  | Failure msg ->
      Printf.eprintf "%s\n" msg;
      exit 1
