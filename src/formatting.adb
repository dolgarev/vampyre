with Ada.Strings;
with Ada.Strings.Fixed;

package body Formatting is

   function Pad_Zero (Value : Integer; Width : Positive := 2) return String is
      S : constant String := Ada.Strings.Fixed.Trim (Value'Image, Ada.Strings.Both);
   begin
      if S'Length < Width then
         return [1 .. Width - S'Length => '0'] & S;
      else
         return S;
      end if;
   end Pad_Zero;

   function Format_Time (Ticks_Remaining : Integer) return String is
      Ticks_Per_Sec : constant Integer := 1000 / Settings.Game_Tick_Ms;
      Remaining     : constant Integer := Integer'Max (Ticks_Remaining, 0);
      Seconds_Left  : constant Integer := Remaining / Ticks_Per_Sec;
   begin
      return Pad_Zero (Seconds_Left, 4) & "s";
   end Format_Time;

   function Status_Bar
     (State         : Engine.Game_State;
      Timer_Enabled : Boolean := Settings.Timer_Enabled) return String
   is
      Time_Part : constant String :=
        (if Timer_Enabled
         then "  TIME: " & Format_Time (State.Ticks_Remaining)
         else "");
      Trapped : constant Integer :=
        State.Num_Vampires - State.Alive_Vampires;
   begin
      return
        " [" & (if State.Is_Night then "N" else "D") & "]" &
        " LEVEL: " & Pad_Zero (State.Level, 2) &
        "  STEPS: " & Pad_Zero (State.Steps, 5) &
        Time_Part &
        "  LIVES: " & Pad_Zero (State.Lives, 2) &
        "  TRAPPED: " & Pad_Zero (Trapped, 2) & " ";
   end Status_Bar;

end Formatting;
