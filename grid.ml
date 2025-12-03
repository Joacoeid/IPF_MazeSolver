type symbol = 
  | Empty
  | Plus
  | Minus
  | Pipe
  | Start
  | End

let symbol_of_string (str : string) : symbol =
    match str with
    | " " -> Empty
    | "+" -> Plus
    | "-" -> Minus
    | "|" -> Pipe
    | "S" -> Start
    | "E" -> End
    | _ -> failwith ("Unknown symbol: " ^ str)

let char_of_symbol (sym : symbol) : char =
    match sym with
    | Empty -> ' '
    | Plus -> '+'
    | Minus -> '-'
    | Pipe -> '|'
    | Start -> 'S'
    | End -> 'E'

type grid = symbol array array

let symbol_list_of_symbol_line (str_line : string) : symbol array =
  let seq = String.to_seq str_line in
  let chars = Array.of_seq seq in
  Array.map (fun c -> symbol_of_string (String.make 1 c)) chars

let rec load (str : string) : grid = 
  let ic = 
    try 
      open_in str
    with Sys_error msg -> 
      prerr_endline ("Erreur : " ^ msg) ;
      exit 1
  in
  let rec aux_lines acc =
    try
      let line = input_line ic in
      let row = symbol_list_of_symbol_line line in
      aux_lines (row :: acc)
    with End_of_file ->
      List.rev acc
  in
  let rows = aux_lines [] in
  close_in ic;
  Array.of_list rows

let rec print (g : grid) : unit =
  Array.iter (fun row ->
    Array.iter (fun sym ->
      print_char (char_of_symbol sym)
    ) row;
    print_newline ()
  ) g

let get (g : grid) (x : int) (y : int) : symbol =
  g.(y).(x)