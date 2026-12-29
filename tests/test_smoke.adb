with Engine; use Engine;
with Settings;
with Test_Support;

procedure Test_Smoke is

   procedure Test_Settings is
   begin
      Test_Support.Assert_Equal
        (Settings.Map_Rows, 20, "map has 20 inner rows");
      Test_Support.Assert_Equal
        (Settings.Map_Cols, 78, "map has 78 inner columns");
      Test_Support.Assert_Equal
        (Settings.Max_Levels, 10, "campaign has 10 levels");
      Test_Support.Assert_Equal
        (Settings.Start_Lives, 3, "player starts with 3 lives");
   end Test_Settings;

   procedure Test_Initial_State is
      State : Game_State;
   begin
      Init_Level (State, 1);

      Test_Support.Assert_Equal
        (State.Level, 1, "level 1 is initialised");
      Test_Support.Assert_Equal
        (State.Lives, Settings.Start_Lives,
         "initial lives match settings");
      Test_Support.Assert_Equal
        (State.Num_Vampires, Settings.Vampires_Start,
         "level 1 has the starting vampire count");
      Test_Support.Assert_Equal
        (State.Alive_Vampires, State.Num_Vampires,
         "all initial vampires are alive");
      Test_Support.Assert
        (State.Map (State.Player_Row, State.Player_Col) = Player,
         "player is placed on the map");
      Test_Support.Assert
        (State.Map (1, 1) = Wall
         and then State.Map (1, Max_Cols) = Wall
         and then State.Map (Max_Rows, 1) = Wall
         and then State.Map (Max_Rows, Max_Cols) = Wall,
         "map border consists of walls");
      Test_Support.Assert
        (not State.Player_Dead and then not State.Game_Over
         and then not State.Level_Complete,
         "new level starts without terminal flags");
   end Test_Initial_State;

begin
   Test_Support.Start;

   Test_Settings;
   Test_Initial_State;

   Test_Support.Finish ("smoke");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Smoke;
