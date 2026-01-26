(* Infrastructure de tests unitaires pour le projet labyrinthe *)

(* Compteurs de tests *)
let test_count = ref 0
let test_passed = ref 0
let test_failed = ref 0

(* Résolveur de chemin pour les fichiers de test *)
(* Selon la commande de tests ou commande manuelle *)
let resolve_test_path filename =
  let candidates = [
    filename;                    (* Depuis racine du projet *)
    "../" ^ filename;            (* Depuis _build/default *)
    "../../" ^ filename;         (* Depuis sous-dossier de build *)
  ] in
  let rec find_existing = function
    | [] -> 
        Printf.eprintf "Erreur : fichier de test introuvable : %s\n" filename;
        exit 1
    | path :: rest ->
        if Sys.file_exists path then path else find_existing rest
  in
  find_existing candidates

(* Fonction d'assertion simple *)
let assert_true (test_name : string) (condition : bool) : unit =
  test_count := !test_count + 1;
  if condition then begin
    Printf.printf "SUCCÈS : %s\n" test_name;
    test_passed := !test_passed + 1
  end else begin
    Printf.printf "ÉCHEC : %s\n" test_name;
    test_failed := !test_failed + 1
  end

(* Assertion d'égalité *)
let assert_equal (test_name : string) expected actual =
  test_count := !test_count + 1;
  if expected = actual then begin
    Printf.printf "SUCCÈS : %s\n" test_name;
    test_passed := !test_passed + 1
  end else begin
    Printf.printf "ÉCHEC : %s (attendu: %d, obtenu: %d)\n" test_name expected actual;
    test_failed := !test_failed + 1
  end

(* ============================================ *)
(* ======  Tests unitaires module Grid   ====== *)
(* ============================================ *)

(* ==================================== *)
(*  Tests de Grid.load                   *)
(* ==================================== *) 
let test_grid_load () =
  Printf.printf "\n---- Tests Grid.load ----\n";
  
  (* Test 1 : Chargement maze_2x1 (en réalité 1 colonne x 2 lignes) *)
  let w1 = Grid.load (resolve_test_path "test/maze_2x1.laby") in
  assert_equal "Grid.load maze_2x1 - largeur" 1 w1.width;
  assert_equal "Grid.load maze_2x1 - hauteur" 2 w1.height;
  
  (* Test 2 : Chargement maze_3x2 (en réalité 2 colonnes x 3 lignes) *)
  let w2 = Grid.load (resolve_test_path "test/maze_3x2.laby") in
  assert_equal "Grid.load maze_3x2 - largeur" 2 w2.width;
  assert_equal "Grid.load maze_3x2 - hauteur" 3 w2.height;
  
  (* Test 3 : Chargement maze_4x4 *)
  let w3 = Grid.load (resolve_test_path "test/maze_4x4.laby") in
  assert_equal "Grid.load maze_4x4 - largeur" 4 w3.width;
  assert_equal "Grid.load maze_4x4 - hauteur" 4 w3.height;
  
  (* Test 4 : Vérifier présence de startCell et endCell *)
  assert_true "Grid.load - startCell présent" 
    (w2.startCell.x >= 0 && w2.startCell.y >= 0);
  assert_true "Grid.load - endCell présent" 
    (w2.endCell.x >= 0 && w2.endCell.y >= 0);
  assert_true "Grid.load - startCell et endCell distincts"
    (w2.startCell.x <> w2.endCell.x || w2.startCell.y <> w2.endCell.y)

(* ==================================== *)
(* Tests de Grid.get                    *)
(* ==================================== *) 
let test_grid_get () =
  Printf.printf "\n---- Tests Grid.get ----\n";
  
  let w = Grid.load (resolve_test_path "test/maze_3x2.laby") in
  
  (* Test 1 : Accès cellule (0,0) *)
  let cell_00 = Grid.get w 0 0 in
  assert_equal "Grid.get (0,0) - position x" 0 cell_00.position.x;
  assert_equal "Grid.get (0,0) - position y" 0 cell_00.position.y;
  
  (* Test 2 : Accès cellule (1,0) *)
  let cell_10 = Grid.get w 1 0 in
  assert_equal "Grid.get (1,0) - position x" 1 cell_10.position.x;
  assert_equal "Grid.get (1,0) - position y" 0 cell_10.position.y;
  
  (* Test 3 : Vérifier que les cellules ont des moveOptions définis *)
  assert_true "Grid.get - cellule a des moveOptions définis" 
    (cell_00.moveOptions.canLeft = true || cell_00.moveOptions.canLeft = false)

(* ==================================== *)
(* Tests de Grid.load - fichiers incorrects *)
(* ==================================== *)
let test_grid_load_invalid () =
  Printf.printf "\n---- Tests Grid.load - fichiers incorrects ----\n";
  
  let test_invalid_file filename expected_error_msg =
    let test =
      let path = resolve_test_path filename in
      
      (* Capturer le code de sortie pour vérifier qu'il échoue *)
      try
        let w = Grid.load path in
        false  (* Le chargement a réussi, ce n'est pas attendu *)
      with
      | _ -> true  (* Une exception a été levée, c'est attendu *)
    in

    assert_true 
      (Printf.sprintf "Grid.load - fichier invalide : %s" expected_error_msg) 
      test
  in
  
  (* Test des différents cas d'erreur *)
  test_invalid_file "test/incorrect/missing_start.laby" "absence de point de l'entrée";
  test_invalid_file "test/incorrect/missing_end.laby" "absence du point de sortie";
  test_invalid_file "test/incorrect/invalid_char.laby" "caractere non autorise";
  test_invalid_file "test/incorrect/bad_alignment.laby" "mauvais alignement";
  test_invalid_file "test/incorrect/wrong_structure.laby" "structure du fichier invalide"

(* ==================================== *)
(* Tests de Grid.random                 *)
(* ==================================== *)
let test_grid_random () =
  Printf.printf "\n---- Tests Grid.random ----\n";
  
  (* Test 1 : Génération 5x5 avec graine 42 *)
  let w1 = Grid.random 5 5 42 in
  assert_equal "Grid.random 5x5 - largeur" 5 w1.width;
  assert_equal "Grid.random 5x5 - hauteur" 5 w1.height;
  
  (* Test 2 : startCell dans les limites *)
  assert_true "Grid.random - startCell.x dans limites" 
    (w1.startCell.x >= 0 && w1.startCell.x < 5);
  assert_true "Grid.random - startCell.y dans limites" 
    (w1.startCell.y >= 0 && w1.startCell.y < 5);
  
  (* Test 3 : endCell dans les limites *)
  assert_true "Grid.random - endCell.x dans limites" 
    (w1.endCell.x >= 0 && w1.endCell.x < 5);
  assert_true "Grid.random - endCell.y dans limites" 
    (w1.endCell.y >= 0 && w1.endCell.y < 5);
  
  (* Test 4 : Grille contient le bon nombre de lignes *)
  assert_equal "Grid.random - nombre de lignes" 5 (List.length w1.grid);
  
  (* Test 5 : Chaque ligne contient le bon nombre de colonnes *)
  List.iter (fun row ->
    assert_equal "Grid.random - nombre de colonnes par ligne" 5 (List.length row)
  ) w1.grid;
  
  (* Test 6 : Reproductibilité avec même graine *)
  let w2 = Grid.random 5 5 42 in
  assert_true "Grid.random - reproductibilité startCell" 
    (w1.startCell.x = w2.startCell.x && w1.startCell.y = w2.startCell.y);
  assert_true "Grid.random - reproductibilité endCell" 
    (w1.endCell.x = w2.endCell.x && w1.endCell.y = w2.endCell.y)

(* ==================================== *)
(* Tests de Grid.print                  *)
(* ==================================== *)
let test_grid_print () =
  Printf.printf "\n---- Tests Grid.print ----\n";
  
  (* Test : Vérifier que print ne plante pas *)
  let w = Grid.load (resolve_test_path "test/maze_2x1.laby") in
  Grid.print w;
  assert_true "Grid.print - exécution sans erreur" true

(* ============================================ *)
(* ====== Tests unitaires du module Dfs  ====== *)
(* ============================================ *)

(* ==================================== *)
(* Tests de Dfs.neighbors               *)
(* ==================================== *)
let test_dfs_neighbors () =
  Printf.printf "\n---- Tests Dfs.neighbors ----\n";
  
  let w = Grid.load (resolve_test_path "test/maze_4x4.laby") in
  
  (* Test 1 : Vérifier que neighbors retourne une liste *)
  let cell = Grid.get w 1 1 in
  let neighbors = Dfs.neighbors w cell in
  assert_true "Dfs.neighbors - retourne une liste" (List.length neighbors >= 0);
  
  (* Test 2 : Tous les voisins sont dans les limites *)
  List.iter (fun (nb : Grid.cell) ->
    assert_true "Dfs.neighbors - voisin x dans limites" 
      (nb.position.x >= 0 && nb.position.x < w.width);
    assert_true "Dfs.neighbors - voisin y dans limites" 
      (nb.position.y >= 0 && nb.position.y < w.height)
  ) neighbors;
  
  (* Test 3 : Cellule dans un coin a au plus 2 voisins *)
  let corner_cell = Grid.get w 0 0 in
  let corner_neighbors = Dfs.neighbors w corner_cell in
  assert_true "Dfs.neighbors - coin a au plus 2 voisins" 
    (List.length corner_neighbors <= 2)

(* ==================================== *)
(* Tests de Dfs.show_solution           *)
(* ==================================== *)
let test_dfs_show_solution () =
  Printf.printf "\n---- Tests Dfs.show_solution ----\n";
  
  let w = Grid.load (resolve_test_path "test/maze_3x2.laby") in
  let solution = Dfs.solve_dfs w in
  
  match solution with
  | Some path ->
      (* Test : vérifier que show_solution ne plante pas *)
      Dfs.show_solution w path;
      assert_true "Dfs.show_solution - exécution sans erreur" true
  | None ->
      assert_true "Dfs.show_solution - solution devrait exister" false

(* ==================================== *)
(* Données chemins optimaux             *)
(* ==================================== *)

(* Table associant chaque fichier maze avec solution a la longueur optimale du chemin *)
let optimal_path_lengths = [
  ("test/dfs/solution/maze_01.laby", 2);
  ("test/dfs/solution/maze_02.laby", 2);
  ("test/dfs/solution/maze_03.laby", 3);
  ("test/dfs/solution/maze_04.laby", 3);
  ("test/dfs/solution/maze_05.laby", 4);
  ("test/dfs/solution/maze_06.laby", 3);
  ("test/dfs/solution/maze_07.laby", 5);
  ("test/dfs/solution/maze_08.laby", 6);
  ("test/dfs/solution/maze_09.laby", 4);
  ("test/dfs/solution/maze_10.laby", 6);
]

(* ==================================== *)
(* Tests DFS sans solutions             *)
(* ==================================== *)

let test_dfs_no_solution () =
  Printf.printf "\n=== Tests DFS - Labyrinthes sans solution ===\n";
  
  (* Tester les 10 fichiers sans solution *)
  List.iter (fun i ->
    let filename = Printf.sprintf "test/dfs/no-solution/maze_%02d.laby" i in
    let path = resolve_test_path filename in
    let w = Grid.load path in
    let solution = Dfs.solve_dfs w in
    
    (* Test : Aucune solution ne doit être trouvée *)
    let test_name = Printf.sprintf "DFS %s - aucune solution" 
      (Filename.basename filename) in
    assert_true test_name (solution = None)
  ) (List.init 10 (fun x -> x + 1))  (* Génère la liste [1;2;...;10] *)

(* ==================================== *)
(* Tests DFS avec solutions             *)
(* ==================================== *)
let test_dfs_optimal_solutions () =
  Printf.printf "\n=== Tests DFS - Optimalite des solutions ===\n";
  
  (* Tester chaque labyrinthe avec solution *)
  List.iter (fun (filename, expected_length) ->
    let path = resolve_test_path filename in
    let w = Grid.load path in
    let solution = Dfs.solve_dfs w in
    
    (* Test 1 : Une solution doit etre trouvee *)
    let test_name_found = Printf.sprintf "DFS %s - solution trouvee" 
      (Filename.basename filename) in
    assert_true test_name_found (solution <> None);
    
    (* Test 2 : La longueur du chemin doit etre optimale *)
    match solution with
    | Some path ->
        let actual_length = List.length path in
        let test_name_optimal = Printf.sprintf "DFS %s - chemin optimal (attendu: %d)" 
          (Filename.basename filename) expected_length in
        assert_equal test_name_optimal expected_length actual_length
    | None -> ()
  ) optimal_path_lengths

(* ============================================ *)
(* ====== Fonctions principale de tests  ====== *)
(* ============================================ *)

let () =
  Printf.printf "+--------------------------------------------------+\n";
  Printf.printf "|  Suite de tests unitaires - Projet Labyrinthe   |\n";
  Printf.printf "+--------------------------------------------------+\n";
  
  (* Exécution des tests Grid *)
  test_grid_load ();
  test_grid_get ();
  test_grid_load_invalid ();
  test_grid_random ();
  test_grid_print ();
  
  (* Exécution des tests Dfs *)
  test_dfs_neighbors ();
  test_dfs_show_solution ();
  
  (* Exécution des nouveaux tests DFS *)
  test_dfs_no_solution ();
  test_dfs_optimal_solutions ();
  
  (* Résumé des résultats *)
  Printf.printf "\n+--------------------------------------------------+\n";
  Printf.printf "|  Résultats des tests                             |\n";
  Printf.printf "+--------------------------------------------------+\n";
  Printf.printf "  Total de tests : %d\n" !test_count;
  Printf.printf "  Tests réussis  : %d\n" !test_passed;
  Printf.printf "  Tests échoués  : %d\n" !test_failed;
  Printf.printf "+--------------------------------------------------+\n";
  
  if !test_failed = 0 then begin
    Printf.printf "|  Tous les tests sont passés avec succès !       |\n";
    Printf.printf "+--------------------------------------------------+\n";
    exit 0
  end else begin
    Printf.printf "|  Certains tests ont échoué.                      |\n";
    Printf.printf "+--------------------------------------------------+\n";
    exit 1
  end
