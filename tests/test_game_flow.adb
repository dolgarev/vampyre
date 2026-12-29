with Engine; use Engine;
with Game_Flow;
with Input;
with Settings;
with Test_Helpers; use Test_Helpers;
with Test_Support;

procedure Test_Game_Flow is
   use type Game_Flow.Flow_Phase;

   procedure Install_State
     (Flow  : in out Game_Flow.Flow_State;
      State : Game_State;
      Level : Integer)
   is
   begin
      Flow.State := State;
      Flow.State.Level := Level;
      Flow.Initial_State := Flow.State;
      Flow.Current_Level := Level;
      Flow.Phase := Game_Flow.Playing;
   end Install_State;

   procedure Test_Start_Game is
      Flow : Game_Flow.Flow_State;
   begin
      Game_Flow.Start_Game (Flow, 3);

      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing,
         "start game enters playing phase");
      Test_Support.Assert_Equal
        (Flow.Current_Level, 3, "selected level becomes current level");
      Test_Support.Assert_Equal
        (Flow.State.Level, 3, "engine state is initialised for the level");
      Test_Support.Assert_Equal
        (Flow.State.Lives, Settings.Start_Lives,
         "new game starts with fresh lives");
      Test_Support.Assert_Equal
        (Flow.Initial_State.Level, 3,
         "initial snapshot matches selected level");
      Test_Support.Assert_Equal
        (Flow.Initial_State.Lives, Settings.Start_Lives,
         "initial snapshot keeps starting lives");

      Game_Flow.Start_Game (Flow, 5);
      Test_Support.Assert_Equal
        (Flow.State.Lives, Settings.Start_Lives,
         "starting another game uses starting lives");
   end Test_Start_Game;

   procedure Test_Start_Level_Fallbacks is
      Flow : Game_Flow.Flow_State;
   begin
      Game_Flow.Start_Game (Flow, 0);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 1
         and then Flow.State.Level = 1
         and then Flow.State.Lives = Settings.Start_Lives,
         "level zero falls back to level 1 with fresh lives");

      Game_Flow.Start_Game (Flow, -4);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 1
         and then Flow.State.Level = 1,
         "negative level falls back to level 1");

      Game_Flow.Start_Game (Flow, Settings.Max_Levels + 1);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 1
         and then Flow.State.Level = 1,
         "level above maximum falls back to level 1");

      Game_Flow.Start_Game (Flow, Settings.Max_Levels);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = Settings.Max_Levels
         and then Flow.State.Level = Settings.Max_Levels,
         "maximum level is accepted");
   end Test_Start_Level_Fallbacks;

   procedure Test_Movement_And_Quit is
      Flow  : Game_Flow.Flow_State;
      State : Game_State := Empty_State (10, 10);
   begin
      Add_Vampire (State, 15, 20);
      Install_State (Flow, State, 1);
      Game_Flow.Handle_Play_Action (Flow, Input.Move_Up);

      Test_Support.Assert
        (Flow.State.Player_Row = 9 and then Flow.State.Player_Col = 10,
         "move up action moves the player");
      Test_Support.Assert
        (Flow.State.Map (10, 10) = Space
         and then Flow.State.Map (9, 10) = Player,
         "movement updates the map");

      Flow.State.Player_Dead := True;
      Flow.State.Death_Timer := 5;
      Flow.State.Steps := 12;
      Game_Flow.Handle_Play_Action (Flow, Input.Game_Quit);
      Test_Support.Assert (Flow.Phase = Game_Flow.Quit, "quit ends the flow");
      Test_Support.Assert
        (Flow.State.Player_Dead
         and then Flow.State.Death_Timer = 5
         and then Flow.State.Steps = 12,
         "quit action skips the clock tick");
   end Test_Movement_And_Quit;

   procedure Test_Death_Reset_And_Game_Over is
      Flow  : Game_Flow.Flow_State;
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Lives := 2;
      Install_State (Flow, State, 1);
      Flow.State.Player_Dead := True;
      Flow.State.Death_Timer := 1;
      Flow.State.Steps := 42;

      Game_Flow.Handle_Play_Action (Flow, Input.No_Action);

      Test_Support.Assert_Equal
        (Flow.State.Lives, 1, "finishing death animation loses a life");
      Test_Support.Assert
        (not Flow.State.Player_Dead
         and then Flow.State.Steps = 0
         and then Flow.State.Player_Row = 10
         and then Flow.State.Map (10, 10) = Player,
         "death reset restores the initial level and keeps remaining lives");
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing,
         "flow continues playing after an ordinary death");

      State := Empty_State (10, 10);
      State.Lives := 1;
      Install_State (Flow, State, 2);
      Flow.State.Player_Dead := True;
      Flow.State.Death_Timer := 1;

      Game_Flow.Handle_Play_Action (Flow, Input.No_Action);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Game_Over
         and then Flow.State.Game_Over,
         "losing the last life enters game over");
      Test_Support.Assert_Equal
        (Flow.State.Lives, 0, "game over leaves zero lives");

      Game_Flow.Handle_Result_Action (Flow, Input.Wait);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Game_Over,
         "wait action keeps game over screen");

      Game_Flow.Handle_Result_Action (Flow, Input.Restart);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 1
         and then Flow.State.Level = 1,
         "game over restart starts a new game at level 1");
      Test_Support.Assert_Equal
        (Flow.State.Lives, Settings.Start_Lives,
         "game over restart restores starting lives");
      Test_Support.Assert
        (not Flow.State.Game_Over,
         "restarted game clears game over flag");
   end Test_Death_Reset_And_Game_Over;

   procedure Test_Restart_Level is
      Flow  : Game_Flow.Flow_State;
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Lives := 2;
      Install_State (Flow, State, 4);
      Flow.State.Steps := 99;

      Game_Flow.Handle_Play_Action (Flow, Input.Restart_Level);

      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 4
         and then Flow.State.Level = 4,
         "restart stays on the same level");
      Test_Support.Assert_Equal
        (Flow.State.Lives, 2, "restart keeps remaining lives");
      Test_Support.Assert_Equal
        (Flow.State.Steps, 0, "restart reinitialises the level");
      Test_Support.Assert
        (Flow.Initial_State.Level = 4 and then Flow.Initial_State.Lives = 2,
         "restart refreshes the initial snapshot");

      Flow.State.Player_Dead := True;
      Flow.State.Death_Timer := 1;
      Flow.State.Steps := 77;

      Game_Flow.Handle_Play_Action (Flow, Input.Restart_Level);

      Test_Support.Assert
        (not Flow.State.Player_Dead
         and then Flow.State.Death_Timer = 0
         and then Flow.State.Lives = 2
         and then Flow.State.Steps = 0,
         "restart skips the clock tick and keeps lives during death");
      Test_Support.Assert
        (Flow.State = Flow.Initial_State,
         "restart stores the freshly initialised state as snapshot");
   end Test_Restart_Level;

   procedure Test_Ignored_Actions is
      Flow  : Game_Flow.Flow_State;
      State : Game_State := Empty_State (10, 10);
   begin
      State.Lives := 2;
      State.Steps := 7;
      Install_State (Flow, State, 3);

      Game_Flow.Handle_Result_Action (Flow, Input.Restart);
      Game_Flow.Handle_Result_Action (Flow, Input.Quit_Game);

      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 3
         and then Flow.State.Steps = 7
         and then Flow.State.Lives = 2,
         "result actions are ignored while playing");

      Flow.Phase := Game_Flow.Showing_Level_Complete;
      Flow.State.Player_Dead := True;
      Flow.State.Death_Timer := 3;

      Game_Flow.Handle_Play_Action (Flow, Input.Move_Down);
      Game_Flow.Handle_Play_Action (Flow, Input.Restart_Level);
      Game_Flow.Handle_Play_Action (Flow, Input.Game_Quit);

      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Level_Complete
         and then Flow.State.Player_Row = 10
         and then Flow.State.Player_Col = 10
         and then Flow.State.Death_Timer = 3
         and then Flow.State.Steps = 7
         and then Flow.State.Lives = 2,
         "play actions are ignored on result screens");

      Game_Flow.Tick (Flow);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Level_Complete
         and then Flow.State.Player_Dead
         and then Flow.State.Death_Timer = 3
         and then Flow.State.Steps = 7,
         "tick is ignored on result screens");

      Flow.Phase := Game_Flow.Quit;

      Game_Flow.Handle_Play_Action (Flow, Input.Restart_Level);
      Game_Flow.Handle_Result_Action (Flow, Input.Restart);
      Game_Flow.Tick (Flow);

      Test_Support.Assert
        (Flow.Phase = Game_Flow.Quit
         and then Flow.State.Player_Dead
         and then Flow.State.Death_Timer = 3
         and then Flow.State.Steps = 7,
         "actions and ticks are ignored after quit");
   end Test_Ignored_Actions;

   procedure Test_Result_Keys is
      Flow  : Game_Flow.Flow_State;
      State : Game_State;

      procedure Send_Result_Key (Ch : Character) is
      begin
         Game_Flow.Handle_Result_Action
           (Flow, Input.Map_Result_Action (Input.Char_Event (Ch)));
      end Send_Result_Key;
   begin
      State := Empty_State (10, 10);
      State.Lives := 2;
      Install_State (Flow, State, 4);
      Flow.State.Level_Complete := True;
      Game_Flow.Tick (Flow);

      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Level_Complete,
         "completed level waits on the result screen");
      Send_Result_Key ('x');
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Level_Complete,
         "unrelated key waits on the level complete screen");
      Send_Result_Key ('R');
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 5
         and then Flow.State.Lives = 2,
         "R advances from level complete while keeping lives");

      State := Empty_State (10, 10);
      State.Lives := 1;
      Install_State (Flow, State, 2);
      Flow.State.Player_Dead := True;
      Flow.State.Death_Timer := 1;
      Game_Flow.Handle_Play_Action (Flow, Input.No_Action);

      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Game_Over,
         "game over waits on the result screen");
      Send_Result_Key ('x');
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Game_Over,
         "unrelated key waits on the game over screen");
      Send_Result_Key ('Q');
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Quit,
         "Q quits from the game over screen");

      State := Empty_State (10, 10);
      State.Lives := 2;
      Install_State (Flow, State, Settings.Max_Levels);
      Flow.State.Level_Complete := True;
      Game_Flow.Tick (Flow);

      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Victory,
         "final level waits on the victory screen");
      Send_Result_Key ('x');
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Victory,
         "unrelated key waits on the victory screen");
      Send_Result_Key ('r');
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 1
         and then Flow.State.Lives = Settings.Start_Lives,
         "r starts a new game from the victory screen");
   end Test_Result_Keys;

   procedure Test_Level_Complete_And_Victory is
      Flow  : Game_Flow.Flow_State;
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Lives := 2;
      Install_State (Flow, State, 3);
      Flow.State.Level_Complete := True;

      Game_Flow.Tick (Flow);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Level_Complete,
         "completed non-final level shows level complete");

      Game_Flow.Handle_Result_Action (Flow, Input.Wait);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Level_Complete,
         "wait action keeps level complete screen");

      Game_Flow.Handle_Result_Action (Flow, Input.Restart);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 4
         and then Flow.State.Level = 4,
         "level complete restart advances to next level");
      Test_Support.Assert_Equal
        (Flow.State.Lives, 2, "advancing a level keeps remaining lives");
      Test_Support.Assert
        (not Flow.State.Level_Complete
         and then Flow.Initial_State.Level = 4
         and then Flow.Initial_State.Lives = 2,
         "next level starts with fresh snapshot and preserved lives");

      State := Empty_State (10, 10);
      State.Lives := 2;
      Install_State (Flow, State, Settings.Max_Levels);
      Flow.State.Level_Complete := True;

      Game_Flow.Tick (Flow);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Victory,
         "completing final level shows victory");

      Game_Flow.Handle_Result_Action (Flow, Input.Restart);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Playing
         and then Flow.Current_Level = 1
         and then Flow.State.Level = 1,
         "victory restart wraps to level 1");
      Test_Support.Assert_Equal
        (Flow.State.Lives, Settings.Start_Lives,
         "victory restart resets lives");

      Flow.State.Level_Complete := True;
      Game_Flow.Tick (Flow);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Showing_Level_Complete,
         "another completed level shows result screen");
      Game_Flow.Handle_Result_Action (Flow, Input.Quit_Game);
      Test_Support.Assert
        (Flow.Phase = Game_Flow.Quit,
         "quit action leaves the result screen");
   end Test_Level_Complete_And_Victory;

begin
   Test_Support.Start;

   Test_Start_Game;
   Test_Start_Level_Fallbacks;
   Test_Movement_And_Quit;
   Test_Death_Reset_And_Game_Over;
   Test_Restart_Level;
   Test_Ignored_Actions;
   Test_Result_Keys;
   Test_Level_Complete_And_Victory;

   Test_Support.Finish ("game flow");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Game_Flow;
