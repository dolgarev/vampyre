with Engine;
with Settings;

--  Pure text formatting for the status bar and level menu. This package
--  deliberately has no ncurses dependency so it can be tested directly.
package Formatting is

   --  Right-justify Value in a field of at least Width characters, padding
   --  with leading zeroes.
   function Pad_Zero (Value : Integer; Width : Positive := 2) return String;

   --  Format the remaining level timer as whole zero-padded seconds, for
   --  example "0120s". Negative values are treated as zero.
   function Format_Time (Ticks_Remaining : Integer) return String;

   --  Build the one-line game status bar. The time part is included only
   --  when Timer_Enabled is True; the default follows Settings.
   function Status_Bar
     (State         : Engine.Game_State;
      Timer_Enabled : Boolean := Settings.Timer_Enabled) return String;

end Formatting;
