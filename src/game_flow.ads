with Engine;
with Input;

--  Pure game flow state machine: level lifecycle, lives preservation,
--  restart/death recovery and result screens. No terminal or ncurses
--  dependency so the flow can be tested directly.
package Game_Flow is

   type Flow_Phase is
     (Playing,
      Showing_Game_Over,
      Showing_Level_Complete,
      Showing_Victory,
      Quit);

   type Flow_State is record
      State         : Engine.Game_State;
      Initial_State : Engine.Game_State;
      Current_Level : Integer := 1;
      Phase         : Flow_Phase := Quit;
   end record;

   --  Start a new game at the selected level (1 .. Max_Levels; an invalid
   --  level falls back to 1) with fresh lives and a freshly generated layout.
   procedure Start_Game (Flow : out Flow_State; Level : Integer);

   --  Handle one action during play. Movement actions move and advance the
   --  clock; Restart resets the current level keeping lives and skips the
   --  tick; Quit exits immediately; No_Action just advances the clock.
   procedure Handle_Play_Action
     (Flow : in out Flow_State; Action : Input.Game_Action);

   --  Advance one clock tick while playing. Handles the death animation
   --  follow-up (life loss and level reset or game over) and updates Phase
   --  when the level is completed.
   procedure Tick (Flow : in out Flow_State);

   --  Handle R/Q on the game over, level complete and victory screens.
   procedure Handle_Result_Action
     (Flow : in out Flow_State; Action : Input.Result_Action);

end Game_Flow;
