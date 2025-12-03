type visited = bool array array 
type pair = int * int
type parent = pair array array
type directions = pair array
type queue = pair list 

let (direction: directions) = [|(1,0);(0,1);(-1,0);(0,-1)|]

let isValid (i: int) (j: int) (n:int) (m:int) (grid: string array array) (visited: visited) = 
  (i >= 0 && i < n && j >= 0 && j<m && grid.(i).(j) != "|" && not visited.(i).(j))

let bfs (startX: int) (startY: int) (destX: int) (destY : int) (q: queue) (visited: visited) (parent: parent) = 
  let q = (startX, startY) :: q in
  visited.(startX).(startY) <- true 
  parent.(startX).(startY) <- (-1,-1) 
  let rec aux = 
    if q.length = 0 then null 
    else 
      let current = List.head q in 
      List.pop q
      let ci = fst current
      let cj = snd current 
      if (ci = destX && cj = destY) then begin
        let temp = {ci, cj} in 
        let rec aux2 = 
          if (temp = make_pair(-1,-1)) then null
          else 
            if (grid.(fst temp)>(snd temp) != "E" && grid.(fst temp).(snd temp) != "D") then begin 
              grid.(fst temp).(snd temp) <- "X"
            else 
              ?

  

