let rec dump_file (ic : in_channel) = 
  try
    let line = input_line ic in 
    print_endline line ;
    dump_file ic
  with End_of_file ->
    ()

let () = 
    if Array.length Sys.argv <> 2 then begin
      prerr_endline "Usage : ./maze <nom du fichier>" ;
      exit 1
    end ;

    let filename = Sys.argv.(1) in
    let ic = 
      try open_in filename
      with Sys_error msg -> 
        prerr_endline ("Erreur : " ^ msg) ;
        exit 1
    in  

    dump_file ic;
    close_in ic;