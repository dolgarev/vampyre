with Engine; use Engine;
with Settings;
with Test_Helpers; use Test_Helpers;
with Test_Support;

procedure Test_Tick is

   procedure Test_Death_Timer_Counts_Down is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Player_Dead := True;
      State.Death_Timer := Settings.Death_Animation_Ticks;
      State.Lives := 3;
      State.Ticks_Remaining := 7;

      Tick (State, Timer_Enabled => True);

      Test_Support.Assert
        (State.Player_Dead, "death timer: player remains dead during animation");
      Test_Support.Assert_Equal
        (State.Death_Timer, Settings.Death_Animation_Ticks - 1,
         "death timer: decrements by one");
      Test_Support.Assert_Equal
        (State.Lives, 3, "death timer: life is kept during animation");
      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 7, "death timer: level timer pauses during death");

      for I in 2 .. Settings.Death_Animation_Ticks loop
         Tick (State, Timer_Enabled => True);
      end loop;

      Test_Support.Assert
        (not State.Player_Dead, "death timer: animation finishes");
      Test_Support.Assert_Equal
        (State.Death_Timer, 0, "death timer: timer reaches zero");
      Test_Support.Assert_Equal
        (State.Lives, 2, "death timer: one life is lost after animation");
      Test_Support.Assert
        (not State.Game_Over, "death timer: remaining life continues game");
   end Test_Death_Timer_Counts_Down;

   procedure Test_Death_Last_Tick_Updates_State is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Player_Dead := True;
      State.Death_Timer := 1;
      State.Lives := 3;
      State.Ticks_Remaining := 10;

      Tick (State, Timer_Enabled => True);

      Test_Support.Assert
        (not State.Player_Dead, "death final tick: player becomes alive");
      Test_Support.Assert_Equal
        (State.Death_Timer, 0, "death final tick: death timer is zero");
      Test_Support.Assert_Equal
        (State.Lives, 2, "death final tick: life is decremented");
      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 10,
         "death final tick: level timer is not updated");
      Test_Support.Assert
        (not State.Game_Over, "death final tick: game is not over");
      Test_Support.Assert
        (not State.Level_Complete,
         "death final tick: level completion is unchanged");
   end Test_Death_Last_Tick_Updates_State;

   procedure Test_Last_Life_Triggers_Game_Over is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Player_Dead := True;
      State.Death_Timer := 1;
      State.Lives := 1;

      Tick (State);

      Test_Support.Assert
        (not State.Player_Dead, "last life: death animation ends");
      Test_Support.Assert_Equal
        (State.Lives, 0, "last life: lives reach zero");
      Test_Support.Assert
        (State.Game_Over, "last life: game over is set");
      Test_Support.Assert
        (not State.Level_Complete, "last life: level complete stays false");
   end Test_Last_Life_Triggers_Game_Over;

   procedure Test_Timer_Disabled_Does_Not_Expire is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Ticks_Remaining := 1;

      Tick (State);

      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 1, "timer default: disabled timer does not count");
      Test_Support.Assert
        (not State.Player_Dead, "timer default: no death starts");

      Tick (State, Timer_Enabled => False);

      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 1, "timer false: explicit false does not count");
      Test_Support.Assert
        (not State.Player_Dead, "timer false: no death starts");
      Test_Support.Assert_Equal
        (State.Lives, Settings.Start_Lives, "timer false: lives are unchanged");
   end Test_Timer_Disabled_Does_Not_Expire;

   procedure Test_Timer_Counts_Down_When_Enabled is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Ticks_Remaining := 3;

      Tick (State, Timer_Enabled => True);

      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 2, "timer enabled: counts down by one");
      Test_Support.Assert
        (not State.Player_Dead, "timer enabled: no death before expiry");
      Test_Support.Assert_Equal
        (State.Death_Timer, 0, "timer enabled: death timer stays zero");
      Test_Support.Assert
        (not State.Game_Over, "timer enabled: game over stays false");
      Test_Support.Assert
        (not State.Level_Complete, "timer enabled: level complete stays false");
   end Test_Timer_Counts_Down_When_Enabled;

   procedure Test_Timer_Expiry_Starts_Death is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Ticks_Remaining := 1;
      State.Lives := 3;

      Tick (State, Timer_Enabled => True);

      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 0, "timer expiry: countdown reaches zero");
      Test_Support.Assert
        (State.Player_Dead, "timer expiry: death animation starts");
      Test_Support.Assert_Equal
        (State.Death_Timer, Settings.Death_Animation_Ticks,
         "timer expiry: death timer is initialized");
      Test_Support.Assert_Equal
        (State.Lives, 3, "timer expiry: life is not lost immediately");
      Test_Support.Assert
        (not State.Game_Over, "timer expiry: game is not over yet");

      Tick (State, Timer_Enabled => True);

      Test_Support.Assert_Equal
        (State.Death_Timer, Settings.Death_Animation_Ticks - 1,
         "timer expiry: next tick advances death animation");
      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 0,
         "timer expiry: countdown does not go negative during death");
   end Test_Timer_Expiry_Starts_Death;

   procedure Test_Timer_Expiry_Leads_To_Life_Loss is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Ticks_Remaining := 1;
      State.Lives := 2;

      Tick (State, Timer_Enabled => True);
      for I in 1 .. Settings.Death_Animation_Ticks loop
         Tick (State, Timer_Enabled => True);
      end loop;

      Test_Support.Assert
        (not State.Player_Dead, "timer restart: death animation completes");
      Test_Support.Assert_Equal
        (State.Lives, 1, "timer restart: one life is lost");
      Test_Support.Assert
        (not State.Game_Over, "timer restart: game continues with a life left");
      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 0, "timer restart: countdown remains zero");
   end Test_Timer_Expiry_Leads_To_Life_Loss;

   procedure Test_Game_Over_Blocks_Tick is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Game_Over := True;
      State.Ticks_Remaining := 1;
      State.Lives := 2;

      Tick (State, Timer_Enabled => True);

      Test_Support.Assert
        (State.Game_Over, "game over guard: game over stays set");
      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 1, "game over guard: timer does not count");
      Test_Support.Assert_Equal
        (State.Lives, 2, "game over guard: lives are unchanged");
      Test_Support.Assert
        (not State.Player_Dead, "game over guard: no death starts");
      Test_Support.Assert_Equal
        (State.Death_Timer, 0, "game over guard: death timer is unchanged");
   end Test_Game_Over_Blocks_Tick;

   procedure Test_Level_Complete_Blocks_Tick is
      State : Game_State;
   begin
      State := Empty_State (10, 10);
      State.Level_Complete := True;
      State.Ticks_Remaining := 1;
      State.Lives := 3;

      Tick (State, Timer_Enabled => True);

      Test_Support.Assert
        (State.Level_Complete, "level complete guard: flag stays set");
      Test_Support.Assert_Equal
        (State.Ticks_Remaining, 1,
         "level complete guard: timer does not count");
      Test_Support.Assert_Equal
        (State.Lives, 3, "level complete guard: lives are unchanged");
      Test_Support.Assert
        (not State.Player_Dead, "level complete guard: no death starts");
      Test_Support.Assert
        (not State.Game_Over, "level complete guard: game over stays false");
      Test_Support.Assert_Equal
        (State.Death_Timer, 0, "level complete guard: death timer is unchanged");
   end Test_Level_Complete_Blocks_Tick;

begin
   Test_Support.Start;

   Test_Death_Timer_Counts_Down;
   Test_Death_Last_Tick_Updates_State;
   Test_Last_Life_Triggers_Game_Over;
   Test_Timer_Disabled_Does_Not_Expire;
   Test_Timer_Counts_Down_When_Enabled;
   Test_Timer_Expiry_Starts_Death;
   Test_Timer_Expiry_Leads_To_Life_Loss;
   Test_Game_Over_Blocks_Tick;
   Test_Level_Complete_Blocks_Tick;

   Test_Support.Finish ("tick");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Tick;
