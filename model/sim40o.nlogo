; Pedestrian model v 1.0
; Daily fluctuations of pedestrian traffic in the city center


extensions [gis time]

breed [targets target]
breed [exits exit]
breed [walkers walker]
globals [
         build            ;; GIS dataset
         foot
         inter
         patch_size
  tick-datetime
  hum-dens
  creation-number
  creation-rate
  new-turtles
  new
  a
  sunday
  cumulative-walkers
  cum-walk-hourly
  inflow
  outflow
         ]

patches-own
[
  walkers-num   ;; number of walkers on the patch
  counter
  goats?
]

walkers-own
[
  destination?                ;; true on destination patches, false elsewhere
  destination-scent           ;; number that is higher closer to the destination
  future-destination-scent
  reached-target?
  stop?
  old-px
  old-py
  px
  py
  cnt
  dpahead
  speed
  speed-limit
  memoryxy
  head.mem
  scent-ahead
  magnit
  tick-counter
]


to setup

  __clear-all-and-reset-ticks
  ask patches [set pcolor black]
  set patch_size 5
  set-patch-size patch_size
  set inflow 0


  set build gis:load-dataset "data/bui2.shp"


  gis:set-drawing-color gray  gis:draw build 1
  gis:set-world-envelope-ds (gis:envelope-union-of (gis:envelope-of build))

  create-walkers num-agen
  create-exits 8
  ask exit (num-agen + 1) [move-to patch 13 98]
  ask exit (num-agen + 2) [move-to patch 97 19]
  ask exit (num-agen + 3) [move-to patch -97 -28]
  ask exit (num-agen + 4) [move-to patch -26 -96]
  ask exit (num-agen + 5) [move-to patch 89 -89]
  ask exit (num-agen + 6) [move-to patch -56 94]
  ask exit (num-agen + 7) [move-to patch 75 94]
  ask exit (num-agen) [move-to patch -86 -87]
  ask patches with [ pcolor = black ] [set counter 0]
  ask patches [ ifelse pxcor > 9 and pxcor < 18 and pycor > -12 and pycor < 26
    [set goats? true]
    [set goats? false]]

  ask exits [set color blue set size 3 set shape "circle" ]

  set cumulative-walkers count walkers
;  set cum-walk-hourly count walkers
  display-streets-in-patches
  set-time
  setup-agents

end



to display-streets-in-patches
  ask patches gis:intersecting build
  [ set pcolor red]

  ask patch 45 -38 [set pcolor red]

end

to set-time
  set tick-datetime time:anchor-to-ticks (time:create "2022-02-01 04:00:00") 1.6 "second"
 ; set hum-dens (list 250 800 1000 500)
 ; set sunday (list 25 25 25 25 50 75 250 800 1000 675 600 675 675 600 450 300 175 125 75 50 25 25 25)
end



to setup-agents
set outflow 0
  ask walkers [
    set speed 1
    set memoryxy []
    set head.mem []
    set tick-counter 0
    set cnt 0
    set magnit 1
    set shape "default"]

  setup-patches-destination
  put-on-street


end

to setup-patches-destination
  ask walkers  [setup-destination] ;;

end
to setup-destination  ;; patch procedure

  set stop? false

end

to put-on-street

  let sandbox patches with [pcolor = black and pxcor > -97 and pxcor < 97 and pycor > -97 and pycor < 97]
  let walkable_sandbox sandbox with [ not any? (patches in-radius 4 with [pcolor = red]) ]

  ask n-of 100 patches with [pcolor = black and pxcor > -65 and pxcor < 65 and pycor > -65 and pycor < 65 and not any? (patches in-radius 3 with [pcolor = red]) ]
  [set pcolor green]

 ; ask walkers move-to one-of sandbox

    ask walkers [set heading random 360
                 move-to one-of walkable_sandbox
                 set speed-limit 1
                 set reached-target? false
                 set destination? one-of patches with [ distance myself > 20 and pcolor = green]
  ]
       ;          ask (patch-set destination?) [set pcolor green]]


end


to go

  set new-turtles 0
  set new 0
  set outflow 0

control-number-of-turtles


  ;; dying rules

    ask walkers with [reached-target? = true ] [
    if (any? exits in-radius 1) [  set outflow outflow + 1 die] ]

    ask walkers [
    set tick-counter tick-counter + 1
    if tick-counter > 3000 [ set outflow outflow + 1 die ] ]


  ask walkers with [ ycor < -97 or ycor > 97 or xcor > 97 or xcor < -97 ] [ set outflow outflow + 1 die ]

   ask walkers [

    set old-px pxcor
    set old-py pycor

                set memoryxy lput gis:envelope-of self memoryxy

    ]

    ask walkers with [ reached-target? = false ]

  [
    if (any? patches in-radius 1 with [ pcolor = green ]) [ set stop? true set reached-target? true]
  ]

 ask walkers [

    if (([pcolor] of patch-ahead 1 = black) or ([pcolor] of patch-ahead 2 = black) or ([pcolor] of patch-ahead 1 = green) or ([pcolor] of patch-ahead 2 = green))
    [fd speed]

    if ([pcolor] of patch-ahead 2 != black ) or ([pcolor] of patch-ahead 2 != green)
    [rt random 15  ]

    if ([pcolor] of patch-ahead 1 != black ) or ([pcolor] of patch-ahead 1 != green)

       [rt random 15  ]

   if (any? walkers-on patch-ahead 1) ; or (any? walkers-on patch-ahead 2)

    ;; let turtle to choose one of empty patches and move (if possible)
    [ let empty-patch one-of patches in-cone 1 180 with [ not any? walkers-here]
      if empty-patch != nobody [
        move-to empty-patch ] ]
    ;; move-to one-of neigbors
    if (any? walkers-on patch-ahead 2)
      [rt random 15]

    set px pxcor
    set py pycor


    if (old-px = px) and (old-py = py)
    [set cnt cnt + 1]
    if cnt > 3
    [rt 180

    set cnt 0]

    exit-simulation?
    control-speed
    go-to-destination

 ]
ask patches [count-visits]

tick
end


to control-number-of-turtles

  ;; time control and turtles creation SUNDAY - probably could be done better ;)
  set creation-number 1

  let hour time:get "hour" tick-datetime
  let minute time:get "minute" tick-datetime
  let second time:get "second" tick-datetime
  let walk count walkers


 ; for 25
  if hour = 4 and walk < 22  [set creation-number random-float 1 set new-turtles random 4 set a -0.0023]
  if hour = 4 and walk > 25  [set a (a / 2) ]
  if hour = 4 and minute = 00 [set cum-walk-hourly walk]

 ; for 25
  if hour = 5 and walk < 22  [set creation-number random-float 1 set new-turtles random 4 set a -0.0023]
  if hour = 5 and walk > 25  [set a (a / 2)]
  if hour = 5 and minute = 00 [set cum-walk-hourly walk set inflow 0]

   ; for 25
  if hour = 6 and walk < 22  [set creation-number random-float 1 set new-turtles random 4 set a -0.0023]
  if hour = 6 and walk > 25  [set a (a / 2) ]
  if hour = 6 and minute = 00 [set cum-walk-hourly walk set inflow 0]

   ; for 25
  if hour = 7 and walk < 22  [set creation-number random-float 1 set new-turtles random 4 set a -0.0023]
  if hour = 7 and walk > 25  [ set a (a / 2) ]
  if hour = 7 and minute = 00 [set cum-walk-hourly walk set inflow 0]

 ; for 50
  if hour = 8 and walk < 50 and walk > 25 [set creation-number random-float 1 set new-turtles random 4 set a -0.0022]
  if hour = 8  and walk > 50 [set a (a / 2) ]
  if hour = 8  and walk < 25 [set creation-number random-float 1 set new-turtles random 10 set a -0.003]

  if hour = 8 and minute = 00 [set cum-walk-hourly walk set inflow 0]

 ; for 75 0.0022
  if hour = 9 and walk < 75 and walk > 50 [set creation-number random-float 1 set new-turtles random 4 set a -0.0023]
  if hour = 9  and walk > 75 [set a (a / 2)]
  if hour = 9  and walk < 50 [set creation-number random-float 1 set new-turtles random 10 set a -0.0025]

  if hour = 9 and minute = 00 [set cum-walk-hourly walk set inflow 0]

 ; for 250
;  if hour = 10 and count walkers < item 0 hum-dens [set creation-number random-float 1 set new-turtles random 10 set a -0.00055]

  if hour = 10 and walk < 250 and walk > 150  [set creation-number random-float 1 set new-turtles random 10 set a -0.00068]
  if hour = 10  and walk > 250 [ set a (a / 2)]
  if hour = 10  and walk < 150 [set creation-number random-float 1 set new-turtles random 10 set a -0.0015]

  if hour = 10 and minute = 00 [set cum-walk-hourly walk set inflow 0]

  ; for 800
  if hour = 11 and walk < 800 and walk > 500 [set creation-number random-float 1 set new-turtles random 10 set a -0.00046]
  if hour = 11  and walk > 800 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2) ]
  if hour = 11  and walk < 550 [set creation-number random-float 1 set new-turtles random 10 set a -0.0015]

  if hour = 11 and minute = 00 [set cum-walk-hourly walk set inflow 0]

    ; for 1000
   if hour = 12 and walk < 1000 and walk > 800 [set creation-number random-float 1 set new-turtles random 10 set a -0.000325]
   if hour = 12 and walk > 1000 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2) ]
   if hour = 12 and walk < 800 [set creation-number random-float 1 set new-turtles random 10 set a -0.00053]

   if hour = 12 and minute = 00 [set cum-walk-hourly walk set inflow 0]

   ; for 675
   if hour = 13 and walk < 670 and walk > 600 [set creation-number random-float 1 set new-turtles random 10 set a -0.00043]
   if hour = 13  and walk > 670 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2) ]
   if hour = 13  and walk < 600 [set creation-number random-float 1 set new-turtles random 10 set a -0.0006]

   if hour = 13 and minute = 00 [set cum-walk-hourly walk set inflow 0]

  ; for 600
   if hour = 14 and walk < 600 and walk > 450 [set creation-number random-float 1 set new-turtles random 10 set a -0.00044]
   if hour = 14  and walk > 600 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2) ]
   if hour = 14  and walk < 550 [set creation-number random-float 1 set new-turtles random 10 set a -0.0007]

 if hour = 14 and minute = 00 [set cum-walk-hourly walk set inflow 0]

     ; for 675
   if hour = 15 and walk < 670 and walk > 600 [set creation-number random-float 1 set new-turtles random 10 set a -0.00043]
   if hour = 15  and walk > 670 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2) ]
   if hour = 15  and walk < 600 [set creation-number random-float 1 set new-turtles random 10 set a -0.0006]

   if hour = 15 and minute = 00 [set cum-walk-hourly walk set inflow 0]

     ; for 675
   if hour = 16 and walk < 670 and walk > 600 [set creation-number random-float 1 set new-turtles random 10 set a -0.00043]
   if hour = 16  and walk > 670 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2) ]
   if hour = 16  and walk < 600 [set creation-number random-float 1 set new-turtles random 10 set a -0.0006]

   if hour = 16 and minute = 00 [set cum-walk-hourly walk set inflow 0]

  ; for 600
   if hour = 17 and walk < 600 and walk > 450 [set creation-number random-float 1 set new-turtles random 10 set a -0.00048]
   if hour = 17  and walk > 600 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2) ]
   if hour = 17  and walk < 450 [set creation-number random-float 1 set new-turtles random 10 set a -0.0007]

   if hour = 17 and minute = 00 [set cum-walk-hourly walk set inflow 0]

    ; for 450
   if hour = 18 and walk < 450 and walk > 300 [set creation-number random-float 1 set new-turtles random 10 set a -0.00045]
   if hour = 18 and walk > 450 [set creation-number random-float 1 set new-turtles random 10 set a (a / 4) ]
   if hour = 18  and walk < 300 [set creation-number random-float 1 set new-turtles random 10 set a -0.0007]

   if hour = 18 and minute = 00 [set cum-walk-hourly walk set inflow 0]

  ; for 300
 if hour = 19 and walk < 300 and walk > 175  [set creation-number random-float 1 set new-turtles random 10 set a -0.00065]
 if hour = 19  and walk > 300 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2)]
 if hour = 19  and walk < 175 [set creation-number random-float 1 set new-turtles random 10 set a -0.002]

   if hour = 19 and minute = 00 [set cum-walk-hourly walk set inflow 0]

   ; for 175

  if hour = 20 and walk < 175 and walk > 125  [set creation-number random-float 1 set new-turtles random 10 set a -0.0007]
  if hour = 20  and walk > 175 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2)]
  if hour = 20  and walk < 125 [set creation-number random-float 1 set new-turtles random 10 set a -0.002]
  if hour = 20 and minute = 00 [set cum-walk-hourly walk]

   if hour = 20 and minute = 00 [set cum-walk-hourly walk set inflow 0]

 ; for 125
 if hour = 21 and walk < 125 and walk > 75  [set creation-number random-float 1 set new-turtles random 5 set a -0.002]
 if hour = 21  and walk > 125 [set creation-number random-float 1 set new-turtles random 5 set a (a / 2)]
 if hour = 21  and walk < 75 [set creation-number random-float 1 set new-turtles random 5 set a -0.003]
 if hour = 21 and minute = 00 [set cum-walk-hourly walk]

 if hour = 21 and minute = 00 [set cum-walk-hourly walk set inflow 0]

 ; for 75 0.0022
 if hour = 22 and walk < 75 and walk > 50 [set creation-number random-float 1 set new-turtles random 4 set a -0.0023]
 if hour = 22  and walk > 75 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2)]
 if hour = 22  and walk < 50 [set creation-number random-float 1 set new-turtles random 10 set a -0.0025]
 if hour = 22 and minute = 00 [set cum-walk-hourly walk]

if hour = 22 and minute = 00 [set cum-walk-hourly walk set inflow 0]

 ; for 50
 if hour = 23 and walk < 50 and walk > 25 [set creation-number random-float 1 set new-turtles random 4 set a -0.0022]
 if hour = 23  and walk > 50 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2) ]
 if hour = 23  and walk < 25 [set creation-number random-float 1 set new-turtles random 10 set a -0.003]
 if hour = 23 and minute = 00 [set cum-walk-hourly walk]

if hour = 23 and minute = 00 [set cum-walk-hourly walk set inflow 0]

   ; for 50
 if hour = 0 and walk < 50 and walk > 25 [set creation-number random-float 1 set new-turtles random 4 set a -0.0022]
 if hour = 0  and walk > 50 [set creation-number random-float 1 set new-turtles random 10 set a (a / 2) ]
 if hour = 0  and walk < 25 [set creation-number random-float 1 set new-turtles random 10 set a -0.003]
 if hour = 0 and minute = 00 [set cum-walk-hourly walk]

if hour = 0 and minute = 00 [set cum-walk-hourly walk set inflow 0]


 ; for 25
  if hour = 1 and walk < 22  [set creation-number random-float 1 set new-turtles random 4 set a -0.0023]
  if hour = 1 and walk > 25  [set a (a / 2) ]
  if hour = 1 and minute = 00 [set cum-walk-hourly walk]

  if hour = 1 and minute = 00 [set cum-walk-hourly walk set inflow 0]

 ; for 25
  if hour = 2 and walk < 22  [set creation-number random-float 1 set new-turtles random 4 set a -0.0023]
  if hour = 2 and walk > 25  [set a (a / 2) ]
  if hour = 2 and minute = 00 [set cum-walk-hourly walk set inflow 0]

if hour = 2 and minute = 00 [set cum-walk-hourly walk set inflow 0]

   ; for 25
  if hour = 3 and walk < 22  [set creation-number random-float 1 set new-turtles random 4 set a -0.0023]
  if hour = 3 and walk > 25  [set a (a / 2) ]
  if hour = 3 and minute = 00 [set cum-walk-hourly walk set inflow 0]

 if hour = 3 and minute = 00 [set cum-walk-hourly walk set inflow 0]

  set creation-rate ( 1 - e ^ ( a * count turtles) )

  if creation-number < creation-rate [

  ask one-of exits [ hatch-walkers new-turtles ]

    set new new-turtles

    if hour = 4 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 5 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 6 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 7 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 8 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 9 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 10 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 11 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]

    if hour = 12 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 13 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 14 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 15 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 16 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 17 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 18 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 19 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]

    if hour = 20 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 21 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 22 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 23 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 0 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 1 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 2 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]
    if hour = 3 [set cum-walk-hourly cum-walk-hourly + new-turtles set inflow inflow + new-turtles]



  set cumulative-walkers cumulative-walkers + new-turtles


  ask walkers with [destination? = 0] [
  set shape "arrow"
  set color random color
  set speed 0.7
  set memoryxy []
  set cnt 0
  set size 1
  set magnit 1
  set speed-limit 1
  set reached-target? false
  set stop? false
  set destination? one-of patches with [ distance myself > 20 and pcolor = green]
    ]

    ]


end

to count-visits  ;; patch proc
  if (pcolor = black) [
    if count walkers-here > 0 [
      set counter (counter + 1)
    ]

  ]
end

to exit-simulation?

    ask walkers with [ stop? = true ] [set destination? one-of exits set stop? false ]

;  let dying1 walkers with [reached-target? = true and any? exits in-radius 1]
;  ask dying1 [ die ]


    control-speed

end

;; little bit messy below

to control-speed
   let people-per-patch count walkers in-cone vision-distance 100
   if people-per-patch = 1 and speed < speed-limit [speed-up-people]

   if people-per-patch > 1 [
   let people-ahead-x other walkers in-cone 3 100
   let person-ahead-x min-one-of people-ahead-x [distance myself]

  ;  let speed-x [speed] of person-ahead-x

   if person-ahead-x != nobody [
      set speed [speed] of person-ahead-x - 0.2

        slow-down-people

     ]
   ]

  go-to-destination


end

to speed-up-people
  set speed (speed + abs(random-normal 0.1 0.1))
  if speed > speed-limit [set speed speed-limit ]
   go-to-destination
end

to slow-down-people
  set speed (speed - abs(random-normal 0.1 0.1))
  if speed <= 0 [ set speed 0.2 ]
   go-to-destination
end


to go-to-destination  ;; turtle procedure

  let scent2-yellow discount * scent-val
  let scent2-red discount2 * scent-val

  if ticks mod 10 = 0 [

    set magnit ( random-normal 0.1 sd-mag)

    if magnit < 0 [ set magnit 0.000 ]

]

  ;;;;;;;; GO AHEAD
  let pahead patch-ahead 1
  let pahead2 patch-ahead 2

  set scent-ahead scent-val - [ distance pahead ] of destination? * magnit

  ifelse ([pcolor] of pahead = black)
  [

   if ([pcolor] of pahead2 = yellow)
     [set scent-ahead scent-ahead - scent2-yellow ]
     if ([pcolor] of pahead2 = red)
     [set scent-ahead scent-ahead - scent2-red ]
    ]
  [set scent-ahead scent-ahead - scent-val]

  ;;;;;;;;;;; GO RIGHT
  let prahead patch-right-and-ahead 30 1
  let prahead2 patch-right-and-ahead 30 2


  let scent-right-ahead  scent-val - [ distance prahead ] of destination? * magnit
   ifelse ([pcolor] of prahead = black)
  [
;  if ([pcolor] of prahead2 = yellow)
;     [set scent-right-ahead scent-right-ahead - scent2-yellow ]
  if ([pcolor] of prahead2 = red)
     [set scent-right-ahead scent-right-ahead - scent2-red ]
  ]
  [set scent-right-ahead scent-right-ahead - aversion]

  ;;;;;;;;;;; GO LEFT
  let plahead patch-left-and-ahead 30 1
  let plahead2 patch-left-and-ahead 30 2


  let scent-left-ahead   scent-val - [ distance plahead ] of destination? * magnit
  ifelse ([pcolor] of plahead = black)
  [
  ;    if ([pcolor] of plahead2 = yellow)
  ;   [set scent-left-ahead scent-left-ahead - scent2-yellow ]
   if ([pcolor] of plahead2 = red)
     [set scent-left-ahead scent-left-ahead - scent2-red ]
  ]
  [set scent-left-ahead scent-left-ahead  - aversion]


  ;;;;; GO LEFT 90
  let pl patch-left-and-ahead 90 1
  let pl2 patch-left-and-ahead 90 2
  let scent-left   scent-val - [ distance pl ] of destination? * magnit
   ifelse ([pcolor] of pl = black)
   [
  ;    if ([pcolor] of pl2 = yellow)
  ;   [set scent-left scent-left - scent2-yellow ]
  if ([pcolor] of pl2 = red)
     [set scent-left scent-left - scent2-red ]
  ]
   [set scent-left scent-left - aversion]

;;;;;; GO RIGHT 90
  let pr patch-right-and-ahead 90 1
  let pr2 patch-right-and-ahead 90 2

  let scent-right  scent-val - [ distance pr ] of destination? * magnit
   ifelse ([pcolor] of pr = black)
   [
     if ([pcolor] of pr2 = yellow)
     [set scent-right scent-right - scent2-yellow ]
   if ([pcolor] of pr2 = red)
     [set scent-right scent-right - scent2-red ]

  ]
   [set scent-right scent-right - aversion]
; [set scent-right 0]
;;;;;;;;;;; FINAL CALCULATION
  if (scent-right-ahead > scent-ahead) and (scent-right-ahead > scent-left-ahead) and (scent-right-ahead > scent-left) and (scent-right-ahead > scent-right)
  [rt 30]
   if (scent-left-ahead > scent-ahead) and (scent-left-ahead > scent-right-ahead) and (scent-left-ahead > scent-left) and (scent-left-ahead > scent-right)
  [lt 30]
   if (scent-left > scent-ahead) and (scent-left > scent-left-ahead) and (scent-left > scent-right-ahead)  and (scent-left > scent-right)
  [lt 90 ]
   if (scent-right > scent-ahead) and (scent-right > scent-left-ahead) and (scent-right > scent-left) and (scent-right > scent-right-ahead)
  [rt 90 ]


end




to-report coordxy

  report [memoryxy] of walkers

end

to-report mean-speed
  let walk walkers with [ stop? = FALSE ]
  (ifelse any? walk
    [ report mean [speed] of walk ]
    [ report "none" ])

end

to-report q1-speed

  let q1-walkers walkers with [ stop? = FALSE and xcor < 0 and ycor > 0 ]

  (ifelse any? q1-walkers
  [ report mean [speed] of q1-walkers ]
  [ report "none" ]  )

end

to-report q2-speed

  let q2-walkers walkers with [ stop? = FALSE and xcor > 0 and ycor > 0 ]

  (ifelse any? q2-walkers
  [ report mean [speed] of q2-walkers ]
  [ report "none" ]  )

end

to-report q3-speed

  let q3-walkers walkers with [ stop? = FALSE and xcor < 0 and ycor < 0 ]

  (ifelse any? q3-walkers
  [ report mean [speed] of q3-walkers ]
  [ report "none" ]  )

end

to-report q4-speed

  let q4-walkers walkers with [ stop? = FALSE and xcor > 0 and ycor < 0 ]

  (ifelse any? q4-walkers
  [ report mean [speed] of q4-walkers ]
  [ report "none" ]  )

end

to-report q1-walk
    let q1-walkers walkers with [ stop? = FALSE and xcor < -50 and ycor > 43 ]
    (ifelse any? q1-walkers
    [ report count q1-walkers ]
    [ report "none" ])
end


to-report q2-walk
    let q2-walkers walkers with [ stop? = FALSE and xcor > 0 and ycor > 0 ]
    (ifelse any? q2-walkers
    [ report count q2-walkers ]
    [ report "none" ])
end


to-report q3-walk
    let q3-walkers walkers with [ stop? = FALSE and xcor < 0 and ycor < 0 ]
    (ifelse any? q3-walkers
    [ report count q3-walkers ]
    [ report "none" ])
end


to-report q4-walk
    let q4-walkers walkers with [ stop? = FALSE and xcor > 0 and ycor < 0 ]
    (ifelse any? q4-walkers
    [ report count q4-walkers ]
    [ report "none" ])
end

to-report agent-num
  let all-of-them count walkers
  (ifelse all-of-them > 0
    [ report all-of-them ]
    [ report 0 ])

end

to-report cum-hourly
  report cum-walk-hourly
end

to-report cum-total
  report cumulative-walkers
end

to-report h
  report time:get "hour" tick-datetime
end

to-report m
  report time:get "minute" tick-datetime
end

to-report cr
  report creation-rate
end

to-report mean-time
   let all-of-them count walkers
  (ifelse all-of-them > 0
    [ report ((mean [tick-counter] of walkers) * 1.6) / 60 ]
    [ report "none" ])
end


to-report inf
  report inflow
end

to-report n
  report new
end

to-report deaths
  report outflow
end
@#$#@#$#@
GRAPHICS-WINDOW
400
10
1413
1024
-1
-1
5.0
1
10
1
1
1
0
0
0
1
-100
100
-100
100
1
1
1
ticks
30.0

BUTTON
167
65
279
98
NIL
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
285
64
375
99
NIL
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
197
295
370
328
scent-val
scent-val
0
100
100.0
1
1
NIL
HORIZONTAL

SLIDER
19
333
165
366
discount
discount
0
1
0.58
0.01
1
NIL
HORIZONTAL

SLIDER
18
297
162
330
discount2
discount2
0
1
0.59
0.01
1
NIL
HORIZONTAL

SLIDER
18
261
160
294
aversion
aversion
0
100
57.0
1
1
NIL
HORIZONTAL

SLIDER
197
217
369
250
num-agen
num-agen
0
1000
6.0
1
1
NIL
HORIZONTAL

SLIDER
196
253
368
286
sd-mag
sd-mag
0
1
0.1
0.1
1
NIL
HORIZONTAL

SLIDER
23
222
159
255
vision-distance
vision-distance
0
10
3.0
1
1
NIL
HORIZONTAL

MONITOR
141
10
351
55
NIL
tick-datetime
17
1
11

MONITOR
275
114
361
159
NIL
creation-rate
17
1
11

MONITOR
290
162
361
207
a
a
17
1
11

MONITOR
31
113
104
158
NIL
agent-num
17
1
11

MONITOR
196
113
265
158
NIL
cum-total
17
1
11

MONITOR
116
113
190
158
NIL
cum-hourly
17
1
11

MONITOR
72
10
129
55
NIL
h
17
1
11

MONITOR
201
161
280
206
NIL
mean-time
17
1
11

PLOT
30
534
391
684
Number of turtles
NIL
NIL
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot count walkers"

MONITOR
139
161
196
206
NIL
inflow
17
1
11

MONITOR
24
162
74
207
NIL
new
17
1
11

MONITOR
77
162
134
207
NIL
outflow
17
1
11

PLOT
31
689
390
839
SD of turtles heading (uncertainity?)
NIL
NIL
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot standard-deviation [ heading ] of turtles"

PLOT
31
379
390
529
Mean speed of turtles
NIL
NIL
0.0
10.0
0.0
1.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot mean-speed"

@#$#@#$#@
## WHAT IS IT?

This model uses GIS extension in order to simulate traffic in the city of Torino (Italy) and it shows how traffic conditions influence pollution in the city; in addition it is possible to approximate the amount of money lost due to traffic delays.

## HOW IT WORKS

Patches not intersecting the GIS represent streets and, of course, turtles (cars) can only move on these patches. Turtles are expected to "drive" on the right, speed is represented by the number of patches they go forward and it decreases if there are any other turtles ahead.
Each patch has an indicator of its pollution levels depending on the number of cars on it and pollution diffuses to other patches as time passes.
Each turtle shows speed, waiting time and motion time.

## HOW TO USE IT

First of all setup allows to import the GIS, then it is possible to move on the map and choose different areas of the city of Torino; there is a zoom utility but it is recommended to set zoom between 0.05 and 0.08 before going on.
Display-streets-in-patches (a bit slow) makes the distinction between streets and buildings, while draw-streets draws roadways. Notice that it is possible to open or close parts of a street using close-street-here and open-street-here.
Setup-cars creates the selected number of turtles and Go makes them move.
Two buttons allow to follow one of the turtles and to change color to its path.
Two switches allow to consider pollution and to show its concentration on the map; notice that original colors can be brought back using cancel-colors.
Change-street-color makes streets fade at car passage.

## THINGS TO NOTICE

It is advisable to follow this order in pressing buttons:
setup / display-streets-in-patches / draw-streets / setup-cars / go.

## THINGS TO TRY

Sliders:

cost-of-working represents the average cost of an hour of work (in euros or dollars)

poll-dispersion, if positioned at 1.00 no pollution is dissipated, if positioned at 2.00 50% of pollution disappears

The pollution growth caused by cars is represented by a normal probability distribution with parameters pollution-mean and deviation-mean

## CREDITS AND REFERENCES

SantaFeStreets model -- http://backspaces.net/wiki/NetLogo_Bag_of_Tricks#NetLogo_GIS
Traffic Grid model -- Netlogo Library
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
0
Rectangle -7500403 true true 151 225 180 285
Rectangle -7500403 true true 47 225 75 285
Rectangle -7500403 true true 15 75 210 225
Circle -7500403 true true 135 75 150
Circle -16777216 true false 165 76 116

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.0.4
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
1.0
-0.2 1 1.0 0.0
0.0 1 1.0 0.0
0.2 1 1.0 0.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
