with Settings;

package body Game_Flow is

   procedure Begin_Level
     (Flow        : in out Flow_State;
      Level       : Integer;
      Keep_Lives  : Boolean)
   is
      Saved_Lives : Integer := 0;
   begin
      if Keep_Lives then
         Saved_Lives := Flow.State.Lives;
      end if;

      Engine.Init_Level (Flow.State, Level);

      if Keep_Lives then
         Flow.State.Lives := Saved_Lives;
      end if;

      Flow.Initial_State := Flow.State;
      Flow.Current_Level := Level;
      Flow.Phase := Playing;
   end Begin_Level;

   procedure Reset_After_Death (Flow : in out Flow_State) is
      Saved_Lives : constant Integer := Flow.State.Lives;
   begin
      Flow.State := Flow.Initial_State;
      Flow.State.Lives := Saved_Lives;
   end Reset_After_Death;

   procedure Start_Game (Flow : out Flow_State; Level : Integer) is
      Actual_Level : constant Integer :=
        (if Level in 1 .. Settings.Max_Levels then Level else 1);
   begin
      Engine.Init_Level (Flow.State, Actual_Level);
      Flow.Initial_State := Flow.State;
      Flow.Current_Level := Actual_Level;
      Flow.Phase := Playing;
   end Start_Game;

   procedure Tick (Flow : in out Flow_State) is
      Was_Dead : constant Boolean := Flow.State.Player_Dead;
   begin
      if Flow.Phase /= Playing then
         return;
      end if;

      Engine.Tick (Flow.State);

      if Flow.State.Game_Over then
         Flow.Phase := Showing_Game_Over;
         return;
      end if;

      if Was_Dead and then not Flow.State.Player_Dead then
         Reset_After_Death (Flow);
      end if;

      if Flow.State.Level_Complete then
         if Flow.Current_Level = Settings.Max_Levels then
            Flow.Phase := Showing_Victory;
         else
            Flow.Phase := Showing_Level_Complete;
         end if;
      end if;
   end Tick;

   procedure Handle_Play_Action
     (Flow : in out Flow_State; Action : Input.Game_Action)
   is
   begin
      if Flow.Phase /= Playing then
         return;
      end if;

      case Action is
         when Input.Move_Up =>
            Engine.Move_Player (Flow.State, -1, 0);
         when Input.Move_Down =>
            Engine.Move_Player (Flow.State, 1, 0);
         when Input.Move_Left =>
            Engine.Move_Player (Flow.State, 0, -1);
         when Input.Move_Right =>
            Engine.Move_Player (Flow.State, 0, 1);
         when Input.Restart_Level =>
            Begin_Level
              (Flow, Flow.Current_Level, Keep_Lives => True);
            return;
         when Input.Game_Quit =>
            Flow.Phase := Quit;
            return;
         when Input.No_Action =>
            null;
      end case;

      Tick (Flow);
   end Handle_Play_Action;

   procedure Handle_Result_Action
     (Flow : in out Flow_State; Action : Input.Result_Action)
   is
   begin
      if Flow.Phase = Playing or else Flow.Phase = Quit then
         return;
      end if;

      case Action is
         when Input.Wait =>
            null;

         when Input.Quit_Game =>
            Flow.Phase := Quit;

         when Input.Restart =>
            case Flow.Phase is
               when Showing_Game_Over =>
                  Start_Game (Flow, 1);

               when Showing_Level_Complete =>
                  if Flow.Current_Level < Settings.Max_Levels then
                     Begin_Level
                       (Flow,
                        Flow.Current_Level + 1,
                        Keep_Lives => True);
                  else
                     Start_Game (Flow, 1);
                  end if;

               when Showing_Victory =>
                  Start_Game (Flow, 1);

               when Playing | Quit =>
                  null;
            end case;
      end case;
   end Handle_Result_Action;

end Game_Flow;
