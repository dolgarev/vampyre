with Engine; use Engine;
with Test_Helpers; use Test_Helpers;
with Test_Support;

procedure Test_Vampires is

   procedure Surround_Blocks
     (State : in out Game_State; Row, Col : Integer)
   is
   begin
      for DR in -1 .. 1 loop
         for DC in -1 .. 1 loop
            if DR /= 0 or else DC /= 0 then
               Set_Block (State, Row + DR, Col + DC);
            end if;
         end loop;
      end loop;
   end Surround_Blocks;

   procedure Surround_Except
     (State    : in out Game_State;
      Row, Col : Integer;
      Skip_Row : Integer;
      Skip_Col : Integer)
   is
   begin
      for DR in -1 .. 1 loop
         for DC in -1 .. 1 loop
            if (DR /= 0 or else DC /= 0)
              and then (Row + DR /= Skip_Row or else Col + DC /= Skip_Col)
            then
               Set_Block (State, Row + DR, Col + DC);
            end if;
         end loop;
      end loop;
   end Surround_Except;

   procedure Test_Chebyshev_Diagonal_Step is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 12, 13);

      Update_Vampires (State);

      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 11,
         "chebyshev: diagonal step reduces row");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 12,
         "chebyshev: diagonal step reduces col");
      Test_Support.Assert
        (State.Map (12, 13) = Space,
         "chebyshev: old vampire cell becomes space");
      Test_Support.Assert
        (State.Map (11, 12) = Vampire,
         "chebyshev: new vampire cell is marked");
      Test_Support.Assert
        (not State.Vampires (1).Trapped,
         "chebyshev: moved vampire is not trapped");
      Test_Support.Assert_Equal
        (State.Alive_Vampires, 1,
         "chebyshev: alive vampire count is preserved");
   end Test_Chebyshev_Diagonal_Step;

   procedure Test_Aligned_Column_Tie_Break is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 15, 10);

      Update_Vampires (State);

      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 14,
         "chebyshev tie: first best direction moves up");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 9,
         "chebyshev tie: first best direction moves left");
   end Test_Aligned_Column_Tie_Break;

   procedure Test_Blocked_Direct_Step is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 12, 12);
      Set_Block (State, 11, 11);

      Update_Vampires (State);

      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 11,
         "blocked step: vampire picks next best row");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 12,
         "blocked step: vampire picks next best col");
      Test_Support.Assert
        (State.Map (11, 11) = Block,
         "blocked step: obstacle stays a block");
      Test_Support.Assert
        (State.Map (11, 12) = Vampire,
         "blocked step: vampire occupies detour cell");
   end Test_Blocked_Direct_Step;

   procedure Test_Trapped_And_Alive_Count is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 5, 5);
      Surround_Blocks (State, 5, 5);
      Add_Vampire (State, 15, 15);

      Update_Vampires (State);

      Test_Support.Assert
        (State.Vampires (1).Trapped,
         "trapped: surrounded vampire is marked trapped");
      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 5,
         "trapped: surrounded vampire does not move row");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 5,
         "trapped: surrounded vampire does not move col");
      Test_Support.Assert
        (not State.Vampires (2).Trapped,
         "trapped: free vampire is not marked trapped");
      Test_Support.Assert_Equal
        (State.Vampires (2).Row, 14,
         "trapped: free vampire still moves row");
      Test_Support.Assert_Equal
        (State.Vampires (2).Col, 14,
         "trapped: free vampire still moves col");
      Test_Support.Assert_Equal
        (State.Alive_Vampires, 1,
         "trapped: alive count excludes trapped vampire");
      Test_Support.Assert
        (not State.Level_Complete,
         "trapped: level is not complete while one vampire is free");
   end Test_Trapped_And_Alive_Count;

   procedure Test_All_Trapped_Completes_Level is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 5, 5);
      Surround_Blocks (State, 5, 5);

      Update_Vampires (State);

      Test_Support.Assert
        (State.Vampires (1).Trapped,
         "all trapped: vampire is marked trapped");
      Test_Support.Assert_Equal
        (State.Alive_Vampires, 0,
         "all trapped: alive count is zero");
      Test_Support.Assert
        (State.Level_Complete,
         "all trapped: level completion is set");
      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 5,
         "all trapped: vampire stays at row");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 5,
         "all trapped: vampire stays at col");
   end Test_All_Trapped_Completes_Level;

   procedure Test_Untrap_And_Recalc is
      State : Game_State;
   begin
      State := Empty_State (5, 3);
      Add_Vampire (State, 5, 5);
      Surround_Except (State, 5, 5, 5, 4);
      State.Vampires (1).Trapped := True;
      State.Alive_Vampires := 0;

      Update_Vampires (State);

      Test_Support.Assert
        (not State.Vampires (1).Trapped,
         "untrap: freed vampire clears trapped flag");
      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 5,
         "untrap: vampire moves to freed row");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 4,
         "untrap: vampire moves to freed col");
      Test_Support.Assert
        (State.Map (5, 5) = Space,
         "untrap: old cell becomes space");
      Test_Support.Assert
        (State.Map (5, 4) = Vampire,
         "untrap: new cell is marked vampire");
      Test_Support.Assert_Equal
        (State.Alive_Vampires, 1,
         "untrap: alive count is recalculated");
      Test_Support.Assert
        (not State.Level_Complete,
         "untrap: level is not complete after freeing a vampire");
   end Test_Untrap_And_Recalc;

   procedure Test_Vampire_Kills_Player is
      State : Game_State;
   begin
      State := Empty_State (5, 4);
      Add_Vampire (State, 5, 5);
      Surround_Except (State, 5, 5, 5, 4);

      Update_Vampires (State);

      Test_Support.Assert
        (State.Player_Dead,
         "player kill: player is marked dead");
      Test_Support.Assert_Equal
        (State.Death_Timer, 20,
         "player kill: death animation timer is initialized");
      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 5,
         "player kill: vampire moves into player row");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 4,
         "player kill: vampire moves into player col");
      Test_Support.Assert
        (State.Map (5, 5) = Space,
         "player kill: vampire old cell becomes space");
      Test_Support.Assert
        (State.Map (5, 4) = Vampire,
         "player kill: vampire occupies player cell");
      Test_Support.Assert
        (not State.Vampires (1).Trapped,
         "player kill: vampire is not trapped after capture");
   end Test_Vampire_Kills_Player;

   procedure Test_Shared_Target_Order is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 5, 5);
      Set_Block (State, 4, 4);
      Set_Block (State, 4, 5);
      Set_Block (State, 4, 6);
      Set_Block (State, 5, 4);
      Set_Block (State, 6, 4);
      Set_Block (State, 6, 5);
      Set_Block (State, 6, 6);
      Add_Vampire (State, 5, 7);
      Set_Block (State, 4, 7);
      Set_Block (State, 4, 8);
      Set_Block (State, 5, 8);
      Set_Block (State, 6, 7);
      Set_Block (State, 6, 8);

      Update_Vampires (State);

      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 5,
         "move order: first vampire keeps row");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 6,
         "move order: first vampire claims shared target");
      Test_Support.Assert_Equal
        (State.Vampires (2).Row, 5,
         "move order: second vampire stays at row");
      Test_Support.Assert_Equal
        (State.Vampires (2).Col, 7,
         "move order: second vampire stays at col");
      Test_Support.Assert
        (State.Map (5, 5) = Space,
         "move order: first vampire leaves origin");
      Test_Support.Assert
        (State.Map (5, 6) = Vampire,
         "move order: shared target is occupied once");
      Test_Support.Assert
        (State.Map (5, 7) = Vampire,
         "move order: second vampire remains on map");
      Test_Support.Assert_Equal
        (State.Alive_Vampires, 2,
         "move order: both vampires remain alive");
   end Test_Shared_Target_Order;

   procedure Test_Update_Guards is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 12, 13);
      State.Player_Dead := True;
      Update_Vampires (State);
      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 12,
         "guard: dead player blocks vampire row update");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 13,
         "guard: dead player blocks vampire col update");

      State := Empty_State (10, 10);
      Add_Vampire (State, 12, 13);
      State.Game_Over := True;
      Update_Vampires (State);
      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 12,
         "guard: game over blocks vampire row update");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 13,
         "guard: game over blocks vampire col update");

      State := Empty_State (10, 10);
      Add_Vampire (State, 12, 13);
      State.Level_Complete := True;
      Update_Vampires (State);
      Test_Support.Assert_Equal
        (State.Vampires (1).Row, 12,
         "guard: completed level blocks vampire row update");
      Test_Support.Assert_Equal
        (State.Vampires (1).Col, 13,
         "guard: completed level blocks vampire col update");
   end Test_Update_Guards;

begin
   Test_Support.Start;

   Test_Chebyshev_Diagonal_Step;
   Test_Aligned_Column_Tie_Break;
   Test_Blocked_Direct_Step;
   Test_Trapped_And_Alive_Count;
   Test_All_Trapped_Completes_Level;
   Test_Untrap_And_Recalc;
   Test_Vampire_Kills_Player;
   Test_Shared_Target_Order;
   Test_Update_Guards;

   Test_Support.Finish ("vampire");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Vampires;
