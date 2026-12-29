package body Input is

   function Make_Event (Kind : Key_Kind) return Key_Event is
   begin
      return (Kind => Kind, Ch => ASCII.NUL);
   end Make_Event;

   function Char_Event (Ch : Character) return Key_Event is
   begin
      return (Kind => Character_Key, Ch => Ch);
   end Char_Event;

   function Key_From_Code (Code : Integer) return Key_Event is
   begin
      if Code in 0 .. 255 then
         return Char_Event (Character'Val (Code));
      else
         return Make_Event (Other_Key);
      end if;
   end Key_From_Code;

   function Map_Game_Action (Event : Key_Event) return Game_Action is
   begin
      case Event.Kind is
         when Cursor_Up =>
            return Move_Up;
         when Cursor_Down =>
            return Move_Down;
         when Cursor_Left =>
            return Move_Left;
         when Cursor_Right =>
            return Move_Right;
         when Character_Key =>
            case Event.Ch is
               when 'r' | 'R' =>
                  return Restart_Level;
               when 'q' | 'Q' =>
                  return Game_Quit;
               when others =>
                  return No_Action;
            end case;
         when Key_None | Other_Key =>
            return No_Action;
      end case;
   end Map_Game_Action;

   function Map_Result_Action (Event : Key_Event) return Result_Action is
   begin
      if Event.Kind = Character_Key then
         case Event.Ch is
            when 'r' | 'R' =>
               return Restart;
            when 'q' | 'Q' =>
               return Quit_Game;
            when others =>
               return Wait;
         end case;
      end if;
      return Wait;
   end Map_Result_Action;

end Input;
