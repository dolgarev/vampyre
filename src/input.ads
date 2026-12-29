--  Pure keyboard mapping. This package deliberately has no ncurses
--  dependency so input logic can be tested without a terminal.
package Input is

   type Key_Kind is
     (Key_None, Cursor_Up, Cursor_Down, Cursor_Left, Cursor_Right,
      Character_Key, Other_Key);

   type Key_Event is record
      Kind : Key_Kind := Key_None;
      Ch   : Character := ASCII.NUL;
   end record;

   function Make_Event (Kind : Key_Kind) return Key_Event;
   function Char_Event (Ch : Character) return Key_Event;

   --  Map a raw code in 0 .. 255 to a character event, otherwise Other_Key.
   function Key_From_Code (Code : Integer) return Key_Event;

   type Game_Action is
     (Move_Up, Move_Down, Move_Left, Move_Right,
      Restart_Level, Game_Quit, No_Action);

   function Map_Game_Action (Event : Key_Event) return Game_Action;

   type Result_Action is (Wait, Restart, Quit_Game);

   function Map_Result_Action (Event : Key_Event) return Result_Action;

end Input;
