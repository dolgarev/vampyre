with Random;

package body Engine is

   --  Directions array for 8-directional vampire movement
   type Dir_Offset is record DR, DC : Integer; end record;
   Dirs_8 : constant array (1 .. 8) of Dir_Offset :=
     [(-1, -1), (-1, 0), (-1, 1),
      ( 0, -1),          ( 0, 1),
      ( 1, -1), ( 1, 0), ( 1, 1)];

   --  Orthogonal directions for reachability checks.
   Dirs_4 : constant array (1 .. 4) of Dir_Offset :=
     [(-1, 0), (1, 0), (0, -1), (0, 1)];

   --  A walkable cell is inside the map and free for a moving vampire.
   function Is_Walkable
     (State : Game_State; Row, Col : Integer) return Boolean
   is
   begin
      return Row in 1 .. Max_Rows
        and then Col in 1 .. Max_Cols
        and then (State.Map (Row, Col) = Space
                  or else State.Map (Row, Col) = Player);
   end Is_Walkable;

   --  True when level progression is halted regardless of the player state.
   function Level_Inactive (State : Game_State) return Boolean is
     (State.Game_Over or else State.Level_Complete);

   --  True when no player or vampire updates may be processed.
   function Game_Paused (State : Game_State) return Boolean is
     (State.Player_Dead or else Level_Inactive (State));

   procedure Start_Death (State : in out Game_State) is
   begin
      State.Player_Dead := True;
      State.Death_Timer := Settings.Death_Animation_Ticks;
   end Start_Death;

   procedure Recalc_Alive (State : in out Game_State) is
      Count : Integer := 0;
   begin
      for I in 1 .. State.Num_Vampires loop
         if not State.Vampires (I).Trapped then
            Count := Count + 1;
         end if;
      end loop;
      State.Alive_Vampires := Count;
   end Recalc_Alive;

   procedure Check_Level_Complete (State : in out Game_State) is
   begin
      if State.Alive_Vampires = 0 then
         State.Level_Complete := True;
      end if;
   end Check_Level_Complete;

   ---------------------------------------------------------------------------
   --  Is_Trapped
   ---------------------------------------------------------------------------
   function Is_Trapped
     (State : Game_State; VR, VC : Integer) return Boolean
   is
   begin
      for D of Dirs_8 loop
         if Is_Walkable (State, VR + D.DR, VC + D.DC) then
            return False;  --  at least one escape route exists
         end if;
      end loop;
      return True;  --  no escape routes
   end Is_Trapped;

   ---------------------------------------------------------------------------
   --  Push_Chain
   ---------------------------------------------------------------------------
   function Push_Chain
     (State : in out Game_State; Row, Col, DR, DC : Integer) return Boolean
   is
      NR : constant Integer := Row + DR;
      NC : constant Integer := Col + DC;
   begin
      --  Out of bounds → cannot push
      if NR not in 1 .. Max_Rows or else NC not in 1 .. Max_Cols then
         return False;
      end if;

      case State.Map (NR, NC) is
         when Space =>
            --  Target cell is free — move the block there
            State.Map (NR, NC) := Block;
            State.Map (Row, Col) := Space;
            return True;

         when Block =>
            --  Recursively try to push the next block in the chain
            if Push_Chain (State, NR, NC, DR, DC) then
               State.Map (NR, NC) := Block;
               State.Map (Row, Col) := Space;
               return True;
            else
               return False;
            end if;

         when Vampire =>
            return False;

         when Wall | Player =>
            return False;
      end case;
   end Push_Chain;

   ---------------------------------------------------------------------------
   --  Init_Level helpers
   ---------------------------------------------------------------------------
   procedure Draw_Border (State : in out Game_State) is
   begin
      for R in 1 .. Max_Rows loop
         State.Map (R, 1)        := Wall;
         State.Map (R, Max_Cols) := Wall;
      end loop;
      for C in 1 .. Max_Cols loop
         State.Map (1, C)        := Wall;
         State.Map (Max_Rows, C) := Wall;
      end loop;
   end Draw_Border;

   procedure Place_Player (State : in out Game_State) is
   begin
      State.Map (State.Player_Row, State.Player_Col) := Player;
   end Place_Player;

   procedure Place_Vampires (State : in out Game_State) is
      type Corner_Range is range 1 .. 4;
      Corner_Origin : constant array (Corner_Range) of Dir_Offset :=
        [(2, 2), (2, Max_Cols - 1), (Max_Rows - 1, 2),
         (Max_Rows - 1, Max_Cols - 1)];
      Corner_Sign  : constant array (Corner_Range) of Dir_Offset :=
        [(1, 1), (1, -1), (-1, 1), (-1, -1)];
   begin
      --  Place vampires in concentric rings from corners, avoiding overlaps
      for I in 1 .. State.Num_Vampires loop
         declare
            Idx  : constant Corner_Range :=
              Corner_Range (((I - 1) mod 4) + 1);
            Ring : constant Integer := (I - 1) / 4;
            VR   : Integer :=
              Corner_Origin (Idx).DR
              + Ring * 2 * Corner_Sign (Idx).DR;
            VC   : Integer :=
              Corner_Origin (Idx).DC
              + Ring * 2 * Corner_Sign (Idx).DC;
         begin
            --  Clamp to valid inner area
            VR := Integer'Max (2, Integer'Min (VR, Max_Rows - 1));
            VC := Integer'Max (2, Integer'Min (VC, Max_Cols - 1));

            --  If occupied, scan forward to nearest free cell
            while State.Map (VR, VC) /= Space loop
               VC := VC + 1;
               if VC > Max_Cols - 1 then
                  VC := 2;
                  VR := VR + 1;
                  if VR > Max_Rows - 1 then
                     VR := 2;
                  end if;
               end if;
            end loop;

            State.Vampires (I) :=
              (Row => VR, Col => VC, Trapped => False);
            State.Map (VR, VC) := Vampire;
         end;
      end loop;
   end Place_Vampires;

   function All_Vampires_Reachable (State : Game_State) return Boolean is
      type Cell is record R, C : Integer; end record;
      Stack           : array (1 .. Max_Rows * Max_Cols) of Cell;
      SP              : Integer := 1;
      Vis             : array (1 .. Max_Rows, 1 .. Max_Cols) of Boolean :=
        [others => [others => False]];
      CR, CC, NR, NC  : Integer;
   begin
      Stack (1) := (State.Player_Row, State.Player_Col);
      Vis (State.Player_Row, State.Player_Col) := True;

      while SP > 0 loop
         CR := Stack (SP).R;
         CC := Stack (SP).C;
         SP := SP - 1;

         for D of Dirs_4 loop
            NR := CR + D.DR;
            NC := CC + D.DC;
            if NR in 1 .. Max_Rows and then NC in 1 .. Max_Cols
              and then not Vis (NR, NC)
              and then State.Map (NR, NC) /= Wall
              and then State.Map (NR, NC) /= Block
            then
               Vis (NR, NC) := True;
               SP := SP + 1;
               Stack (SP) := (NR, NC);
            end if;
         end loop;
      end loop;

      for I in 1 .. State.Num_Vampires loop
         if not Vis (State.Vampires (I).Row, State.Vampires (I).Col) then
            return False;
         end if;
      end loop;
      return True;
   end All_Vampires_Reachable;

   procedure Clear_Blocks (State : in out Game_State) is
   begin
      for R in 2 .. Max_Rows - 1 loop
         for C in 2 .. Max_Cols - 1 loop
            if State.Map (R, C) = Block then
               State.Map (R, C) := Space;
            end if;
         end loop;
      end loop;
   end Clear_Blocks;

   procedure Place_Random_Blocks
     (State : in out Game_State; Num_Blocks : Integer)
   is
      Placed : Integer := 0;
      R, C   : Integer;
   begin
      while Placed < Num_Blocks loop
         R := Random.Random_Int (3, Max_Rows - 2);
         C := Random.Random_Int (3, Max_Cols - 2);
         if State.Map (R, C) = Space
           and then (abs (R - State.Player_Row) > 1
                     or else abs (C - State.Player_Col) > 1)
         then
            State.Map (R, C) := Block;
            Placed := Placed + 1;
         end if;
      end loop;
   end Place_Random_Blocks;

   --  Deterministic last resort after random retries are exhausted. Blocks
   --  are placed one by one only on cells that keep every vampire reachable
   --  from the player, so the level invariant is preserved by construction.
   procedure Place_Blocks_Safely
     (State : in out Game_State; Num_Blocks : Integer)
   is
      Placed : Integer := 0;
   begin
      for R in 3 .. Max_Rows - 2 loop
         exit when Placed = Num_Blocks;
         for C in 3 .. Max_Cols - 2 loop
            exit when Placed = Num_Blocks;
            if State.Map (R, C) = Space
              and then (abs (R - State.Player_Row) > 1
                        or else abs (C - State.Player_Col) > 1)
            then
               State.Map (R, C) := Block;
               if All_Vampires_Reachable (State) then
                  Placed := Placed + 1;
               else
                  State.Map (R, C) := Space;
               end if;
            end if;
         end loop;
      end loop;

      if Placed < Num_Blocks then
         raise Program_Error with
           "Scatter_Blocks: cannot place blocks without isolating vampires";
      end if;
   end Place_Blocks_Safely;

   procedure Scatter_Blocks
     (State : in out Game_State; Num_Blocks : Integer)
   is
      Max_Retries : constant Integer := 20;
   begin
      for Attempt in 1 .. Max_Retries loop
         Clear_Blocks (State);
         Place_Random_Blocks (State, Num_Blocks);
         if All_Vampires_Reachable (State) then
            return;
         end if;
      end loop;

      --  Random attempts failed: rebuild deterministically while checking
      --  the reachability invariant after every block placement.
      Clear_Blocks (State);
      Place_Blocks_Safely (State, Num_Blocks);
   end Scatter_Blocks;

   ---------------------------------------------------------------------------
   --  Init_Level
   ---------------------------------------------------------------------------
   procedure Init_Level (State : out Game_State; Level : Integer) is
   begin
      Init_Level (State, Level, 0);
   end Init_Level;

   procedure Init_Level
     (State : out Game_State; Level : Integer; Seed : Integer)
   is
      Num_Vamps  : constant Integer :=
        Settings.Vampires_Start + Level - 1;
      Num_Blocks : constant Integer :=
        Settings.Blocks_Start - (Level - 1) * Settings.Blocks_Step;
   begin
      Random.Reset (Seed);

      --  Default-initialise
      State := (Map             => [others => [others => Space]],
                Player_Row      => (Max_Rows + 1) / 2,
                Player_Col      => (Max_Cols + 1) / 2,
                Vampires        => [others => (Row => 0, Col => 0, Trapped => False)],
                Num_Vampires    => Num_Vamps,
                Alive_Vampires  => Num_Vamps,
                Steps           => 0,
                Vampire_Ticker  => 0,
                Lives           => Settings.Start_Lives,
                Level           => Level,
                Ticks_Remaining =>
                  Settings.Level_Time_Sec *
                  (1000 / Settings.Game_Tick_Ms),
                Player_Dead     => False,
                Death_Timer     => 0,
                Game_Over       => False,
                Level_Complete  => False,
                Is_Night        => False);

      Draw_Border (State);
      Place_Player (State);
      Place_Vampires (State);
      Scatter_Blocks (State, Num_Blocks);
   end Init_Level;

   ---------------------------------------------------------------------------
   --  Move_Player helpers
   ---------------------------------------------------------------------------
   function Current_Vampire_Speed (State : Game_State) return Integer is
     (if State.Is_Night
      then Settings.Vampire_Speed_Night
      else Settings.Vampire_Speed_Day);

   procedure Advance_Player
     (State : in out Game_State; Row, Col : Integer)
   is
   begin
      State.Map (State.Player_Row, State.Player_Col) := Space;
      State.Player_Row := Row;
      State.Player_Col := Col;
      State.Map (Row, Col) := Player;
      State.Steps := State.Steps + 1;
      State.Vampire_Ticker := State.Vampire_Ticker + 1;
      State.Is_Night := (State.Steps / Settings.Cycle_Length) mod 2 = 1;

      if State.Vampire_Ticker >= Current_Vampire_Speed (State) then
         State.Vampire_Ticker := 0;
         Update_Vampires (State);
      end if;
   end Advance_Player;

   ---------------------------------------------------------------------------
   --  Move_Player
   ---------------------------------------------------------------------------
   procedure Move_Player (State : in out Game_State; DR, DC : Integer) is
      NR : constant Integer := State.Player_Row + DR;
      NC : constant Integer := State.Player_Col + DC;
   begin
      if Game_Paused (State) then
         return;
      end if;

      if NR not in 1 .. Max_Rows or else NC not in 1 .. Max_Cols then
         return;
      end if;

      case State.Map (NR, NC) is
         when Wall =>
            null;  --  cannot enter wall

         when Block =>
            if Push_Chain (State, NR, NC, DR, DC) then
               Advance_Player (State, NR, NC);
            end if;

         when Space =>
            Advance_Player (State, NR, NC);

         when Vampire =>
            Start_Death (State);

         when Player =>
            null;  --  should never happen
      end case;

      Check_Level_Complete (State);
   end Move_Player;

   ---------------------------------------------------------------------------
   --  Update_Vampires helpers
   ---------------------------------------------------------------------------
   type Move_Target is record
      Should_Move : Boolean;
      Row, Col    : Integer;
   end record;

   type Target_Array is
     array (1 .. Settings.Max_Vampires) of Move_Target;

   No_Move : constant Move_Target :=
     (Should_Move => False, Row => 0, Col => 0);

   --  Chebyshev-minimising step toward the player from (VR, VC).
   --  Ties are resolved in Dirs_8 iteration order.
   function Best_Step
     (State : Game_State; VR, VC : Integer) return Dir_Offset
   is
      Best      : Dir_Offset := (0, 0);
      Best_Dist : Integer := Integer'Last;
      Dist      : Integer;
      NR, NC    : Integer;
   begin
      for D of Dirs_8 loop
         NR := VR + D.DR;
         NC := VC + D.DC;
         if Is_Walkable (State, NR, NC) then
            Dist := Integer'Max
              (abs (NR - State.Player_Row),
               abs (NC - State.Player_Col));
            if Dist < Best_Dist then
               Best_Dist := Dist;
               Best      := D;
            end if;
         end if;
      end loop;
      return Best;
   end Best_Step;

   procedure Move_Vampire_To
     (State : in out Game_State; I, Row, Col : Integer)
   is
      VR : Integer renames State.Vampires (I).Row;
      VC : Integer renames State.Vampires (I).Col;
   begin
      State.Map (VR, VC) := Space;
      VR := Row;
      VC := Col;
      State.Map (Row, Col) := Vampire;
   end Move_Vampire_To;

   --  First pass: evaluate traps and choose a target cell for one vampire.
   procedure Plan_Vampire_Move
     (State  : in out Game_State;
      I      : Integer;
      Target : out Move_Target)
   is
      VR : constant Integer := State.Vampires (I).Row;
      VC : constant Integer := State.Vampires (I).Col;
   begin
      if Is_Trapped (State, VR, VC) then
         State.Vampires (I).Trapped := True;
         Target := No_Move;
         return;
      end if;

      State.Vampires (I).Trapped := False;
      declare
         Step : constant Dir_Offset := Best_Step (State, VR, VC);
      begin
         if Step.DR = 0 and then Step.DC = 0 then
            Target := No_Move;
         else
            Target :=
              (Should_Move => True,
               Row         => VR + Step.DR,
               Col         => VC + Step.DC);
         end if;
      end;
   end Plan_Vampire_Move;

   --  Second pass: apply one vampire move against the current map.
   procedure Apply_Vampire_Move
     (State : in out Game_State; I : Integer; Target : Move_Target)
   is
   begin
      if not Target.Should_Move then
         return;
      end if;

      case State.Map (Target.Row, Target.Col) is
         when Space =>
            Move_Vampire_To (State, I, Target.Row, Target.Col);
            if Is_Trapped
              (State, State.Vampires (I).Row, State.Vampires (I).Col)
            then
               State.Vampires (I).Trapped := True;
            end if;

         when Player =>
            Move_Vampire_To (State, I, Target.Row, Target.Col);
            Start_Death (State);

         when others =>
            null;  --  target no longer free
      end case;
   end Apply_Vampire_Move;

   ---------------------------------------------------------------------------
   --  Update_Vampires
   ---------------------------------------------------------------------------
   procedure Update_Vampires (State : in out Game_State) is
      Targets : Target_Array;
   begin
      if Game_Paused (State) then
         return;
      end if;

      --  Pass 1: plan every move against the same starting map.
      for I in 1 .. State.Num_Vampires loop
         Plan_Vampire_Move (State, I, Targets (I));
      end loop;

      --  Pass 2: apply moves sequentially in vampire index order.
      --  A vampire that reaches a shared cell first claims it; later
      --  vampires see the updated map and stay put if the cell is gone.
      for I in 1 .. State.Num_Vampires loop
         Apply_Vampire_Move (State, I, Targets (I));
      end loop;

      Recalc_Alive (State);
      Check_Level_Complete (State);
   end Update_Vampires;

   ---------------------------------------------------------------------------
   --  Tick
   ---------------------------------------------------------------------------
   procedure Tick
     (State         : in out Game_State;
      Timer_Enabled : Boolean := Settings.Timer_Enabled)
   is
   begin
      --  Death animation countdown
      if State.Player_Dead then
         State.Death_Timer := State.Death_Timer - 1;
         if State.Death_Timer <= 0 then
            State.Player_Dead := False;
            State.Lives := State.Lives - 1;
            if State.Lives <= 0 then
               State.Game_Over := True;
            end if;
         end if;
         return;
      end if;

      if Level_Inactive (State) then
         return;
      end if;

      --  Level timer countdown (only when enabled)
      if Timer_Enabled then
         State.Ticks_Remaining := State.Ticks_Remaining - 1;
         if State.Ticks_Remaining <= 0 then
            --  Time's up — start death animation; main restarts the level
            Start_Death (State);
         end if;
      end if;


   end Tick;

end Engine;
