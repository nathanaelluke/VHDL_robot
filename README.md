# VHDL Autonomous Robot

This was an autonomous robot I built in VHDL and Altera Quartus II for my Advanced Digital Logic Design class (EGCP 3010). The goal was to drive a small car through an obstacle course without touching any obstacles or being moved by a person. The whole design had to fit in the 240 logic cells on an Altera MAX II CPLD.

The car started in a garage and drove through a friend's house and a T-tunnel. It then had to stop at a charging wall and follow it. At the end it backed into a church, where a CdS cell detected the dark and the car played music. Each run had a 120-second limit, and we were graded on a video of our best run recorded before the live competition. My recorded run scored 81 out of 100 in 49 seconds. The garage, friend's house, T-tunnel, and charging wall all worked, but I ran out of time to finish the wall following into the church because of mechanical issues the night before the competition.

![Robot competition run (2.5x speed)](media/images/robot_run.webp)

[Full run video with audio (MP4)](media/robot_run.mp4)

## Hardware and Top-Level Design

The robot ran on an Altera MAX II CPLD (`EPM240T100C5`) with a 50 MHz clock. The final design used 233 of the 240 logic elements and 37 of the 80 pins. The 7-segment display blocks are still in the schematic. I left their outputs disconnected so Quartus would remove them and I could stay under 240 L-cells.

[quartus/Main.bdf](quartus/Main.bdf) is the top-level schematic connecting the main modules:

- [quartus/MasterStateMachine.vhd](quartus/MasterStateMachine.vhd): The main state machine. It has 18 states and runs off `Clk[18]`, which is about 95 Hz. It uses the three IR sensors, the light sensor, and an 8-bit counter to move through the course.
- [quartus/WallFollowing.vhd](quartus/WallFollowing.vhd): A 5-state machine that follows the left or right wall depending on `lr_wf`. It controls the steering when `wf` is high.
- [quartus/IR_Sensor.bdf](quartus/IR_Sensor.bdf): Three instances that read the front, left, and right IR sensors into 8-bit values.
- [quartus/Servo_Control.bdf](quartus/Servo_Control.bdf) and [quartus/Servo_ROM.vhd](quartus/Servo_ROM.vhd): Maps 3-bit steering codes to servo PWM pulse widths.
- [quartus/Motor_Control.bdf](quartus/Motor_Control.bdf): Two instances that drive the motors from the 2-bit speed and forward/reverse signals.
- [quartus/CDSFILTTHINGY.bdf](quartus/CDSFILTTHINGY.bdf), [quartus/MusicSynth.bdf](quartus/MusicSynth.bdf), and [quartus/Song_ROM.vhd](quartus/Song_ROM.vhd): Filters the CdS cell and plays the Doxology with [quartus/Notes.vhd](quartus/Notes.vhd) and [quartus/Duration_ROM.vhd](quartus/Duration_ROM.vhd) whenever the car is in the dark.

![Top-level Quartus schematic](media/images/top_level_schematic.png)

![Quartus L-cell utilization breakdown](media/images/lcell_count.png)

## Course and State Machines

![Hallway obstacle course layout](media/images/course_layout.png)

The competition was scored out of 100 points:

| Activity | Points |
| --- | ---: |
| Back out of the garage and begin wall following | 5 |
| Drive through the friend's house | 7 |
| Completely enter T-tunnel | 5 |
| Exit opposite wall of T-tunnel | 15 |
| Wall follow at least 2 car lengths on the charging station | 20 |
| Stop for at least 1 second on the charging station | 13 |
| Enter the church (no part visible from above) | 15 |
| Back into the church | 10 |
| Stop in the church | 3 |
| Play at least 10 notes of a hymn while stopped in church | 7 |
| Total | 100 |

Penalties were -2 points for each noticeable contact with a field object and -15 points for touching the robot.

I used a Moore machine for the main logic of the car. It interacted with a separate Moore machine that controlled the wall following. The original route was:

1. `s0` to `s1`: The car waits for `go_stop` and the front IR sensor. It then backs out of the garage with its wheels turned hard right. The 8-bit counter times this.
2. `s2` to `s4`: The car heads toward the friend's house, turns hard left, and follows the right wall through the house. It knows it is out when the light sensor sees dark and then light again.
3. `s5` to `s8`: The car heads to the T-tunnel and follows the left wall in. Once it is fully inside, it switches to the right wall so it exits perpendicular to the wall.
4. `s9` to `s15`: The car heads to the far wall and follows the right wall until the left IR sensor sees the charging wall. It moves left, stops for about one second, and follows the charging wall for about two car lengths.
5. `s16` to `s17`: The car veers right to the far wall and follows it to the church. It drives slightly past the opening and backs in. The music plays once it is dark.

My final design did not have the right wall following after the charging wall because I ran out of time. Instead, the car started backing up once it got close enough to the right wall. I then picked it up and set it in front of the church. This cost 15 points for touching the robot, but the church was worth 35. I also lost 4 points for touching walls twice, so that run scored 81.

![Master FSM flowchart](media/images/master_fsm_flowchart.png)

![Wall following FSM flowchart](media/images/wall_following_fsm_flowchart.png)

| Master FSM (Netlist Viewer) | Wall Following FSM (Netlist Viewer) |
| --- | --- |
| ![Master FSM netlist viewer](media/images/master_fsm_netlist.png) | ![Wall following FSM netlist viewer](media/images/wall_following_fsm_netlist.png) |

## Design Challenges

Backing out of the garage was one of the hardest parts because of the delay on my steering servo. I first used IR sensors to tell if the car had backed up fully. This didn't work because the servo updated much slower than the motors changed direction. I needed to back up further than the IR sensors could see, so I used an 8-bit timer instead.

This still didn't work well because the steering was inconsistent. The car would never go in a straight line. It would drift left on some runs and right on others with the same servo angle. I tightened one of the wheels to force it to always drift slightly left. This didn't affect the wall following, and I could better account for where the car would go.

The biggest problem was mechanical failure. The night before the competition, the car started resetting to `s0` when the motors ran at full speed, and the motors would smoke. I swapped out the motors and managed to track down a new CPLD board. This fixed it, but the new motors were somewhat slower. I had to redo the timing on many of my turns and ran out of time to finish the end of the course.

## What I Would Do Differently

I had 7 logic elements left at the end. `MasterStateMachine` used the most at 98 L-cells, or 42% of the design. The three `IR_Sensor` blocks used 37, the music and CdS filter used 36, and `Big_Count` used 20.

- I compared the full 8-bit IR values everywhere. Ten of the 18 states check an IR sensor, and most use a different number. Each comparison takes multiple LUTs. If I only kept the upper 4 bits, each one would fit in a single 4-input LUT. It would also save 12 flip-flops across the three `IR_Sensor` blocks. I would have to pick new thresholds, since values like `x"13"` and `x"15"` would look the same.
- I didn't assign `wf`, `lr_wf`, and `steering` in every state, so Quartus made 5 latches. It also flagged `lr_wf` as unsafe. I would set all three in every state. `s8` depends on `wf` staying high from `s7`, so it would need its own `wf <= '1'`.
- Quartus used one-hot encoding for the main state machine, which took 18 flip-flops. Binary would take 5, though it needs more decode logic. I also used one 8-bit `counter` for every timer and as a flag in `s4`. This made Quartus build a 14:1 mux that took 14 logic elements. I would use a separate 1-bit flag for `s4` and run the timer off `Clk[19]`, which is already in `Big_Count` and would cut the counter to 7 bits.

I also found a few bugs:

- In [quartus/WallFollowing.vhd](quartus/WallFollowing.vhd), `s2` checks for `> x"25"` before `> x"40"`, so it can never go to `s4`. `L_R` is also missing from the sensitivity list.
- Resetting the car doesn't clear `counter`, and neither does going from `s17` back to `s0`. In `s5` and `s9` I compared the 8-bit counter to 7-bit numbers.
- Quartus reported 33 hold violations because I clocked flip-flops off `Big_Count` bits. I should have used `Clk_50MHZ` with clock enables.

## Opening the Project

Built in Altera Quartus II 8.1 Web Edition for the MAX II `EPM240T100C5`. Open [quartus/Main_Robot.qpf](quartus/Main_Robot.qpf) in Quartus II to view or compile the design.
