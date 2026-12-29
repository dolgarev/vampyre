with Engine;
with Formatting;
with Settings;
with Test_Helpers; use Test_Helpers;
with Test_Support;

procedure Test_Formatting is

   procedure Test_Pad_Zero is
   begin
      Test_Support.Assert
        (Formatting.Pad_Zero (0) = "00",
         "zero pads to two digits by default");
      Test_Support.Assert
        (Formatting.Pad_Zero (7) = "07",
         "single digit pads to two digits by default");
      Test_Support.Assert
        (Formatting.Pad_Zero (42) = "42",
         "two digit value fits the default width");
      Test_Support.Assert
        (Formatting.Pad_Zero (3, 4) = "0003",
         "custom width pads with leading zeroes");
      Test_Support.Assert
        (Formatting.Pad_Zero (12345, 5) = "12345",
         "value matching width is unchanged");
      Test_Support.Assert
        (Formatting.Pad_Zero (12345, 2) = "12345",
         "value wider than width is not truncated");
      Test_Support.Assert
        (Formatting.Pad_Zero (-5) = "-5",
         "negative value already fills the default width");
   end Test_Pad_Zero;

   procedure Test_Format_Time is
   begin
      Test_Support.Assert
        (Formatting.Format_Time (0) = "0000s",
         "zero ticks format as zero seconds");
      Test_Support.Assert
        (Formatting.Format_Time (9) = "0000s",
         "partial second is truncated");
      Test_Support.Assert
        (Formatting.Format_Time (987) = "0098s",
         "ticks convert to whole seconds");
      Test_Support.Assert
        (Formatting.Format_Time (1234) = "0123s",
         "seconds are zero-padded to four digits");
      Test_Support.Assert
        (Formatting.Format_Time
           (Settings.Level_Time_Sec * (1000 / Settings.Game_Tick_Ms)) = "0120s",
         "full level time formats as 120 seconds");
      Test_Support.Assert
        (Formatting.Format_Time (-10) = "0000s",
         "negative ticks are treated as zero");
   end Test_Format_Time;

   procedure Test_Status_Bar is
      State : Engine.Game_State := Empty_State (10, 10);
   begin
      State.Level          := 1;
      State.Steps          := 0;
      State.Lives          := 3;
      State.Num_Vampires   := 2;
      State.Alive_Vampires := 2;

      Test_Support.Assert
        (Formatting.Status_Bar (State) =
           " [D] LEVEL: 01  STEPS: 00000  LIVES: 03  TRAPPED: 00 ",
         "day status bar shows counters without time by default");
      Test_Support.Assert
        (Formatting.Status_Bar (State, Timer_Enabled => False) =
           " [D] LEVEL: 01  STEPS: 00000  LIVES: 03  TRAPPED: 00 ",
         "explicitly disabled timer omits the time part");
      Test_Support.Assert
        (Formatting.Status_Bar (State, Timer_Enabled => True) =
           " [D] LEVEL: 01  STEPS: 00000  TIME: 0000s" &
           "  LIVES: 03  TRAPPED: 00 ",
         "enabled timer inserts the formatted time part");

      State.Is_Night       := True;
      State.Level          := 10;
      State.Steps          := 12345;
      State.Lives          := 2;
      State.Num_Vampires   := 11;
      State.Alive_Vampires := 4;
      State.Ticks_Remaining := 735;

      Test_Support.Assert
        (Formatting.Status_Bar (State, Timer_Enabled => True) =
           " [N] LEVEL: 10  STEPS: 12345  TIME: 0073s" &
           "  LIVES: 02  TRAPPED: 07 ",
         "night status bar formats all fields and trapped count");
      Test_Support.Assert
        (Formatting.Status_Bar (State, Timer_Enabled => False) =
           " [N] LEVEL: 10  STEPS: 12345" &
           "  LIVES: 02  TRAPPED: 07 ",
         "disabled timer omits time on a populated night status bar");
   end Test_Status_Bar;

begin
   Test_Support.Start;

   Test_Pad_Zero;
   Test_Format_Time;
   Test_Status_Bar;

   Test_Support.Finish ("formatting");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Formatting;
