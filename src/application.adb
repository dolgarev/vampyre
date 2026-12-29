with Game_Flow;
with Input;
with Renderer;
with Settings;
with Terminal_Interface.Curses; use Terminal_Interface.Curses;

package body Application is
   use type Game_Flow.Flow_Phase;
   use type Input.Result_Action;

   function To_Input_Event (Key : Key_Code) return Input.Key_Event is
   begin
      if Key = Key_Cursor_Up then
         return Input.Make_Event (Input.Cursor_Up);
      elsif Key = Key_Cursor_Down then
         return Input.Make_Event (Input.Cursor_Down);
      elsif Key = Key_Cursor_Left then
         return Input.Make_Event (Input.Cursor_Left);
      elsif Key = Key_Cursor_Right then
         return Input.Make_Event (Input.Cursor_Right);
      elsif Key = Key_None then
         return Input.Make_Event (Input.Key_None);
      else
         return Input.Key_From_Code (Integer (Key));
      end if;
   end To_Input_Event;

   procedure Wait_For_Any_Key (Win : Window) is
      Key : constant Key_Code := Get_Keystroke (Win);
      pragma Unreferenced (Key);
   begin
      null;
   end Wait_For_Any_Key;

   procedure Run is
      Win           : Window;
      Cur_Vis       : Cursor_Visibility := Invisible;
      Selected_Level : Integer;
      Flow          : Game_Flow.Flow_State;
   begin
      --  ncurses setup
      Init_Screen;
      Win := Standard_Window;
      Renderer.Initialize_Colors;
      Set_Echo_Mode (False);
      Set_KeyPad_Mode (Win, True);
      Set_Cursor_Visibility (Cur_Vis);

      --  Splash screen (blocking)
      Renderer.Show_Splash;
      Set_Timeout_Mode (Win, Blocking, 0);
      Wait_For_Any_Key (Win);

      --  Level selection menu
      Renderer.Show_Level_Selection (Selected_Level);
      if Selected_Level = 0 then
         End_Screen;
         return;
      end if;

      Game_Flow.Start_Game (Flow, Selected_Level);

      Main_Loop :
      loop
         exit Main_Loop when Flow.Phase = Game_Flow.Quit;

         if Flow.Phase = Game_Flow.Playing then
            Set_Timeout_Mode (Win, Delayed, Settings.Game_Tick_Ms);

            Play_Loop :
            loop
               Renderer.Draw_Game (Flow.State);

               declare
                  Key    : constant Key_Code := Get_Keystroke (Win);
                  Action : constant Input.Game_Action :=
                    Input.Map_Game_Action (To_Input_Event (Key));
               begin
                  Game_Flow.Handle_Play_Action (Flow, Action);
               end;

               exit Play_Loop when Flow.Phase /= Game_Flow.Playing;
            end loop Play_Loop;
         end if;

         exit Main_Loop when Flow.Phase = Game_Flow.Quit;

         --  Result screen, then wait for R/Q
         Set_Timeout_Mode (Win, Blocking, 0);
         case Flow.Phase is
            when Game_Flow.Showing_Game_Over =>
               Renderer.Show_Game_Over (Flow.State);
            when Game_Flow.Showing_Level_Complete =>
               Renderer.Show_Level_Complete (Flow.State);
            when Game_Flow.Showing_Victory =>
               Renderer.Show_Victory (Flow.State);
            when Game_Flow.Playing | Game_Flow.Quit =>
               null;
         end case;

         Wait_Loop :
         loop
            declare
               Key    : constant Key_Code := Get_Keystroke (Win);
               Action : constant Input.Result_Action :=
                 Input.Map_Result_Action (To_Input_Event (Key));
            begin
               Game_Flow.Handle_Result_Action (Flow, Action);
               exit Wait_Loop when Action /= Input.Wait;
            end;
         end loop Wait_Loop;
      end loop Main_Loop;

      End_Screen;
   end Run;

end Application;
