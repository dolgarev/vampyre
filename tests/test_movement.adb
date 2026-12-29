with Engine; use Engine;
with Settings;
with Test_Helpers; use Test_Helpers;
with Test_Support;

procedure Test_Movement is

   procedure Test_Blocked_By_Wall is
      State : Game_State;
   begin
      State := Empty_State (2, 2);
      Add_Vampire (State, 18, 70);

      Move_Player (State, -1, 0);

      Test_Support.Assert
        (State.Player_Row = 2 and then State.Player_Col = 2,
         "wall: player cannot enter border wall");
      Test_Support.Assert
        (State.Map (2, 2) = Player and then State.Map (1, 2) = Wall,
         "wall: map is unchanged after blocked move");
      Test_Support.Assert_Equal
        (State.Steps, 0, "wall: blocked move does not count as a step");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 0,
         "wall: blocked move does not advance vampire ticker");
   end Test_Blocked_By_Wall;

   procedure Test_Normal_Movement_And_Steps is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 18, 70);

      Move_Player (State, -1, 0);
      Test_Support.Assert
        (State.Player_Row = 9 and then State.Player_Col = 10,
         "movement: up moves the player row");
      Test_Support.Assert
        (State.Map (10, 10) = Space and then State.Map (9, 10) = Player,
         "movement: up updates map cells");
      Test_Support.Assert_Equal
        (State.Steps, 1, "movement: up increments step counter");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 1,
         "movement: up advances vampire ticker");

      Move_Player (State, 1, 0);
      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 10,
         "movement: down moves the player row");
      Test_Support.Assert
        (State.Map (9, 10) = Space and then State.Map (10, 10) = Player,
         "movement: down updates map cells");
      Test_Support.Assert_Equal
        (State.Steps, 2, "movement: down increments step counter");

      Move_Player (State, 0, -1);
      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 9,
         "movement: left moves the player column");
      Test_Support.Assert
        (State.Map (10, 10) = Space and then State.Map (10, 9) = Player,
         "movement: left updates map cells");
      Test_Support.Assert_Equal
        (State.Steps, 3, "movement: left increments step counter");

      Move_Player (State, 0, 1);
      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 10,
         "movement: right moves the player column");
      Test_Support.Assert
        (State.Map (10, 9) = Space and then State.Map (10, 10) = Player,
         "movement: right updates map cells");
      Test_Support.Assert_Equal
        (State.Steps, 4, "movement: right increments step counter");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 4,
         "movement: successful moves accumulate vampire ticker");
   end Test_Normal_Movement_And_Steps;

   procedure Test_Push_Single_Block is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 18, 70);
      Set_Block (State, 10, 11);

      Move_Player (State, 0, 1);

      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 11,
         "push: player enters the block's old cell");
      Test_Support.Assert
        (State.Map (10, 10) = Space
         and then State.Map (10, 11) = Player
         and then State.Map (10, 12) = Block,
         "push: single block moves one cell forward");
      Test_Support.Assert_Equal
        (State.Steps, 1, "push: successful single push counts as a step");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 1,
         "push: successful single push advances vampire ticker");
   end Test_Push_Single_Block;

   procedure Test_Push_Block_Chain is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 18, 70);
      Set_Block (State, 10, 11);
      Set_Block (State, 10, 12);
      Set_Block (State, 10, 13);

      Move_Player (State, 0, 1);

      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 11,
         "push chain: player moves into first block cell");
      Test_Support.Assert
        (State.Map (10, 10) = Space
         and then State.Map (10, 11) = Player
         and then State.Map (10, 12) = Block
         and then State.Map (10, 13) = Block
         and then State.Map (10, 14) = Block,
         "push chain: all blocks shift one cell");
      Test_Support.Assert_Equal
        (State.Steps, 1, "push chain: counts as one player step");
   end Test_Push_Block_Chain;

   procedure Test_Push_Blocked_By_Wall is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 18, 70);
      Set_Block (State, 10, 11);
      State.Map (10, 12) := Wall;

      Move_Player (State, 0, 1);

      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 10,
         "push wall: player stays put when block cannot move");
      Test_Support.Assert
        (State.Map (10, 10) = Player
         and then State.Map (10, 11) = Block
         and then State.Map (10, 12) = Wall,
         "push wall: block and wall stay unchanged");
      Test_Support.Assert_Equal
        (State.Steps, 0, "push wall: failed push does not count as a step");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 0,
         "push wall: failed push does not advance vampire ticker");
   end Test_Push_Blocked_By_Wall;

   procedure Test_Push_Blocked_By_Vampire is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Set_Block (State, 10, 11);
      Add_Vampire (State, 10, 12);

      Move_Player (State, 0, 1);

      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 10,
         "push vampire: player cannot push a block into a vampire");
      Test_Support.Assert
        (State.Map (10, 10) = Player
         and then State.Map (10, 11) = Block
         and then State.Map (10, 12) = Vampire,
         "push vampire: block and vampire stay unchanged");
      Test_Support.Assert
        (not State.Player_Dead,
         "push vampire: blocked push does not kill the player");
      Test_Support.Assert_Equal
        (State.Steps, 0,
         "push vampire: blocked push does not count as a step");
   end Test_Push_Blocked_By_Vampire;

   procedure Test_Push_Chain_Blocked is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 18, 70);
      Set_Block (State, 10, 11);
      Set_Block (State, 10, 12);
      State.Map (10, 13) := Wall;

      Move_Player (State, 0, 1);

      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 10
         and then State.Map (10, 10) = Player
         and then State.Map (10, 11) = Block
         and then State.Map (10, 12) = Block
         and then State.Map (10, 13) = Wall,
         "chain wall: blocked chain leaves all cells unchanged");
      Test_Support.Assert_Equal
        (State.Steps, 0,
         "chain wall: blocked chain does not count as a step");

      State := Empty_State (10, 10);
      Set_Block (State, 10, 11);
      Set_Block (State, 10, 12);
      Add_Vampire (State, 10, 13);

      Move_Player (State, 0, 1);

      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 10
         and then State.Map (10, 10) = Player
         and then State.Map (10, 11) = Block
         and then State.Map (10, 12) = Block
         and then State.Map (10, 13) = Vampire,
         "chain vampire: blocked chain leaves all cells unchanged");
      Test_Support.Assert_Equal
        (State.Steps, 0,
         "chain vampire: blocked chain does not count as a step");
   end Test_Push_Chain_Blocked;

   procedure Test_Walk_Into_Vampire is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 10, 11);

      Move_Player (State, 0, 1);

      Test_Support.Assert
        (State.Player_Dead,
         "vampire contact: walking into a vampire starts death");
      Test_Support.Assert_Equal
        (State.Death_Timer, Settings.Death_Animation_Ticks,
         "vampire contact: death timer starts at full animation length");
      Test_Support.Assert
        (State.Player_Row = 10 and then State.Player_Col = 10
         and then State.Map (10, 10) = Player
         and then State.Map (10, 11) = Vampire,
         "vampire contact: player does not enter the vampire cell");
      Test_Support.Assert_Equal
        (State.Steps, 0,
         "vampire contact: fatal contact does not count as a step");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 0,
         "vampire contact: fatal contact does not advance vampire ticker");
   end Test_Walk_Into_Vampire;

   procedure Test_Day_Night_Cycle is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 18, 75);

      Test_Support.Assert
        (not State.Is_Night, "cycle: starts during the day");

      for I in 1 .. 11 loop
         Move_Player (State, 0, 1);
      end loop;

      Test_Support.Assert_Equal
        (State.Steps, 11, "cycle: step count before night");
      Test_Support.Assert
        (not State.Is_Night, "cycle: remains day through step 11");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 5, "cycle: ticker progress before night");

      Move_Player (State, 0, 1);
      Test_Support.Assert_Equal
        (State.Steps, 12, "cycle: step 12 completes day phase");
      Test_Support.Assert
        (State.Is_Night, "cycle: night starts at step 12");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 0,
         "cycle: night-start update resets vampire ticker");

      for I in 13 .. 23 loop
         Move_Player (State, 0, 1);
      end loop;

      Test_Support.Assert_Equal
        (State.Steps, 23, "cycle: step count near end of night");
      Test_Support.Assert
        (State.Is_Night, "cycle: remains night through step 23");

      Move_Player (State, 0, 1);
      Test_Support.Assert_Equal
        (State.Steps, 24, "cycle: step 24 completes night phase");
      Test_Support.Assert
        (not State.Is_Night, "cycle: day returns at step 24");
   end Test_Day_Night_Cycle;

   procedure Test_Day_Vampire_Frequency is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 18, 70);

      for I in 1 .. 5 loop
         Move_Player (State, 0, 1);
         Test_Support.Assert_Equal
           (State.Steps, I, "day frequency: steps accumulate");
         Test_Support.Assert_Equal
           (State.Vampire_Ticker, I,
            "day frequency: ticker accumulates before sixth step");
         Test_Support.Assert
           (State.Vampires (1).Row = 18
            and then State.Vampires (1).Col = 70,
            "day frequency: vampire waits until sixth step");
      end loop;

      Move_Player (State, 0, 1);

      Test_Support.Assert_Equal
        (State.Steps, 6, "day frequency: sixth step completes interval");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 0,
         "day frequency: update resets ticker");
      Test_Support.Assert
        (State.Vampires (1).Row = 17
         and then State.Vampires (1).Col = 69,
         "day frequency: vampire moves on sixth successful step");
   end Test_Day_Vampire_Frequency;

   procedure Test_Night_Vampire_Frequency is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      Add_Vampire (State, 18, 70);
      State.Steps := 11;
      State.Is_Night := False;
      State.Vampire_Ticker := 5;

      --  Step 12 enters night and triggers an update immediately.
      Move_Player (State, 0, 1);
      Test_Support.Assert_Equal
        (State.Steps, 12, "night frequency: enters night on step 12");
      Test_Support.Assert
        (State.Is_Night, "night frequency: night flag is set");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 0,
         "night frequency: transition update resets ticker");
      Test_Support.Assert
        (State.Vampires (1).Row = 17
         and then State.Vampires (1).Col = 69,
         "night frequency: transition step updates vampire");

      Move_Player (State, 0, 1);
      Test_Support.Assert_Equal
        (State.Steps, 13, "night frequency: first night step");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 1,
         "night frequency: ticker reaches one after first step");
      Test_Support.Assert
        (State.Vampires (1).Row = 17
         and then State.Vampires (1).Col = 69,
         "night frequency: vampire waits after first night step");

      Move_Player (State, 0, 1);
      Test_Support.Assert_Equal
        (State.Steps, 14, "night frequency: second night step");
      Test_Support.Assert_Equal
        (State.Vampire_Ticker, 0,
         "night frequency: second night step resets ticker");
      Test_Support.Assert
        (State.Vampires (1).Row = 16
         and then State.Vampires (1).Col = 68,
         "night frequency: vampire moves every two steps at night");
   end Test_Night_Vampire_Frequency;

begin
   Test_Support.Start;

   Test_Blocked_By_Wall;
   Test_Normal_Movement_And_Steps;
   Test_Push_Single_Block;
   Test_Push_Block_Chain;
   Test_Push_Blocked_By_Wall;
   Test_Push_Blocked_By_Vampire;
   Test_Push_Chain_Blocked;
   Test_Walk_Into_Vampire;
   Test_Day_Night_Cycle;
   Test_Day_Vampire_Frequency;
   Test_Night_Vampire_Frequency;

   Test_Support.Finish ("movement");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Movement;
