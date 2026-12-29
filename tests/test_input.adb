with Input; use Input;
with Test_Support;

procedure Test_Input is

   procedure Test_Events is
   begin
      Test_Support.Assert
        (Make_Event (Key_None).Kind = Key_None
         and then Make_Event (Key_None).Ch = ASCII.NUL,
         "events default to an empty none event");
      Test_Support.Assert
        (Char_Event ('r').Kind = Character_Key
         and then Char_Event ('r').Ch = 'r',
         "character events store kind and character");
   end Test_Events;

   procedure Test_Key_From_Code is
   begin
      Test_Support.Assert
        (Key_From_Code (-1).Kind = Other_Key
         and then Key_From_Code (-100).Kind = Other_Key,
         "negative key codes map to other keys");
      Test_Support.Assert
        (Key_From_Code (0).Kind = Character_Key
         and then Key_From_Code (0).Ch = ASCII.NUL,
         "key code zero maps to NUL");
      Test_Support.Assert
        (Key_From_Code (65).Kind = Character_Key
         and then Key_From_Code (65).Ch = 'A',
         "key code 65 maps to ASCII A");
      Test_Support.Assert
        (Key_From_Code (255).Kind = Character_Key
         and then Key_From_Code (255).Ch = Character'Val (255),
         "key code 255 maps to the highest character value");
      Test_Support.Assert
        (Key_From_Code (256).Kind = Other_Key
         and then Key_From_Code (1_000_000).Kind = Other_Key,
         "key codes above 255 map to other keys");
   end Test_Key_From_Code;

   procedure Test_Game_Actions is
   begin
      Test_Support.Assert
        (Map_Game_Action (Make_Event (Cursor_Up)) = Move_Up,
         "cursor up maps to move up");
      Test_Support.Assert
        (Map_Game_Action (Make_Event (Cursor_Down)) = Move_Down,
         "cursor down maps to move down");
      Test_Support.Assert
        (Map_Game_Action (Make_Event (Cursor_Left)) = Move_Left,
         "cursor left maps to move left");
      Test_Support.Assert
        (Map_Game_Action (Make_Event (Cursor_Right)) = Move_Right,
         "cursor right maps to move right");
      Test_Support.Assert
        (Map_Game_Action (Char_Event ('r')) = Restart_Level
         and then Map_Game_Action (Char_Event ('R')) = Restart_Level,
         "r and R restart the level");
      Test_Support.Assert
        (Map_Game_Action (Char_Event ('q')) = Game_Quit
         and then Map_Game_Action (Char_Event ('Q')) = Game_Quit,
         "q and Q quit the game");
      Test_Support.Assert
        (Map_Game_Action (Char_Event ('x')) = No_Action
         and then Map_Game_Action (Char_Event (' ')) = No_Action
         and then Map_Game_Action (Make_Event (Key_None)) = No_Action
         and then Map_Game_Action (Make_Event (Other_Key)) = No_Action,
         "unrelated game keys map to no action");
   end Test_Game_Actions;

   procedure Test_Non_Character_Events is
   begin
      Test_Support.Assert
        (Map_Game_Action ((Kind => Character_Key, Ch => ASCII.NUL)) = No_Action,
         "NUL character is not a game action");
      Test_Support.Assert
        (Map_Game_Action ((Kind => Other_Key, Ch => 'r')) = No_Action
         and then Map_Game_Action ((Kind => Key_None, Ch => 'q')) = No_Action,
         "game mapping ignores character data for non-character events");
      Test_Support.Assert
        (Map_Result_Action ((Kind => Other_Key, Ch => 'r')) = Wait
         and then Map_Result_Action ((Kind => Key_None, Ch => 'q')) = Wait
         and then Map_Result_Action
           ((Kind => Character_Key, Ch => ASCII.NUL)) = Wait,
         "result mapping ignores character data for non-character events");
   end Test_Non_Character_Events;

   procedure Test_Result_Actions is
   begin
      Test_Support.Assert
        (Map_Result_Action (Char_Event ('r')) = Restart
         and then Map_Result_Action (Char_Event ('R')) = Restart,
         "r and R restart or advance on result screens");
      Test_Support.Assert
        (Map_Result_Action (Char_Event ('q')) = Quit_Game
         and then Map_Result_Action (Char_Event ('Q')) = Quit_Game,
         "q and Q quit from result screens");
      Test_Support.Assert
        (Map_Result_Action (Char_Event ('x')) = Wait
         and then Map_Result_Action (Make_Event (Cursor_Up)) = Wait
         and then Map_Result_Action (Make_Event (Key_None)) = Wait
         and then Map_Result_Action (Make_Event (Other_Key)) = Wait,
         "unrelated result screen keys wait");
   end Test_Result_Actions;

begin
   Test_Support.Start;

   Test_Events;
   Test_Key_From_Code;
   Test_Game_Actions;
   Test_Non_Character_Events;
   Test_Result_Actions;

   Test_Support.Finish ("input");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Input;
