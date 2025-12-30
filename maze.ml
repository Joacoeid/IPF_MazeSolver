(* Programme principal de gestion du labyrinthe :
   affichage, résolution et génération aléatoire via la ligne de commande *)
open Grid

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

(* Affiche récursivement le contenu d'un fichier ligne par ligne *)
let rec dump_file (ic : in_channel) = 
  (* Lecture jusqu'à la fin du fichier *)
  try
    let line = input_line ic in 
    print_endline line ;
    dump_file ic
  with End_of_file ->
    ()

(* Ouvre un fichier en lecture et gère les erreurs éventuelles *)
let open_file fileName =
  (* Tentative d'ouverture du fichier *)
  try open_in fileName
  with Sys_error msg -> 
    prerr_endline ("Erreur : " ^ msg) ;
    exit 1

(* Ouvre puis affiche le contenu d'un fichier *)
let print_file fileName =
  let ic = open_file fileName in
  dump_file ic;
  close_in ic

(* Point d'entrée principal du programme :
   analyse des arguments de la ligne de commande *)
let () = 
  (* Cas selon le nombre d'arguments fournis *)
  match Array.length Sys.argv with
  | 1 -> print_help ();
  | 2 -> (match Sys.argv.(1) with
         | "--help" | "-h" -> print_help ();
         | _ -> Printf.printf "Unknown command. Use --help to see available commands.\n"
        );
  | 3 -> (match Sys.argv.(1) with
         | "print" -> 
            (* Chargement du labyrinthe depuis un fichier et affichage *)
            let world = Grid.load Sys.argv.(2) in
            Grid.print world;
         | "solve" -> 
            (* Chargement du labyrinthe puis résolution via DFS *)
            let world = Grid.load Sys.argv.(2) in
            (* Analyse du résultat de la résolution *)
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
          (* Génération d'un labyrinthe aléatoire de taille n x m *)
          let n = int_of_string(Sys.argv.(2)) in 
          let m = int_of_string(Sys.argv.(3)) in 
          (*let r = int_of_string(Sys.argv.(2)) in *)
          let world = Grid.random n m 10 in Grid.print world
         | _ -> Printf.printf "Unknown command. Use --help to see available commands.\n"
        );
  (* Gestion des cas d'erreur : commandes inconnues ou trop d'arguments *)
  | _ -> Printf.printf "Too many arguments. Use --help to see available commands.\n"
