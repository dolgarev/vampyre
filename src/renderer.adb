with Formatting;
with Settings;
with Terminal_Interface.Curses; use Terminal_Interface.Curses;

package body Renderer is

   -------------------------------------------------------------------------
   procedure Initialize_Colors is
   begin
      Start_Color;
      Init_Pair (Color_Pair (1), Red,     Black);  --  Walls
      Init_Pair (Color_Pair (2), Green,   Black);  --  Blocks
      Init_Pair (Color_Pair (3), Cyan,    Black);  --  Player (@)
      Init_Pair (Color_Pair (4), Magenta, Black);  --  Vampire (day)
      Init_Pair (Color_Pair (5), Yellow,  Black);  --  Status bar
      Init_Pair (Color_Pair (6), Red,     Black);  --  Dead player / alert
      Init_Pair (Color_Pair (7), Red,     Black);  --  Vampire (night) - red for danger
      Init_Pair (Color_Pair (8), Yellow,  Black);  --  Menu highlight
   end Initialize_Colors;

   -------------------------------------------------------------------------
   --  Clear the screen and return the top row for a block of content.
   --  Content is centred vertically where space allows; on a short terminal
   --  it starts at the top and individual rows are clipped by Center_Text.
   procedure Prepare_Screen
     (Win : Window; Half_Height : Integer; Top_Row : out Line_Position)
   is
      L : Line_Count;
      C : Column_Count;
   begin
      Get_Size (Win, L, C);
      Top_Row := Line_Position (Integer'Max (0, Integer (L) / 2 - Half_Height));
      Erase (Win);
   end Prepare_Screen;

   -------------------------------------------------------------------------
   --  Helper: print Text centred on Win at absolute row Row, clipping on
   --  both axes when the terminal is too small for the text.
   procedure Center_Text
     (Win : Window; Row : Line_Position; Text : String)
   is
      L             : Line_Count;
      C             : Column_Count;
      Visible_Length : Integer;
      Col           : Column_Position;
   begin
      if Text'Length = 0 then
         return;
      end if;

      Get_Size (Win, L, C);
      if Row < 0 or else Row >= Line_Position (L) then
         return;
      end if;

      --  Avoid the bottom-right cell: writing it makes ncurses return ERR.
      if Row = Line_Position (L) - 1 then
         Visible_Length := Integer'Min (Text'Length, Integer (C) - 1);
      else
         Visible_Length := Integer'Min (Text'Length, Integer (C));
      end if;
      if Visible_Length <= 0 then
         return;
      end if;

      Col := Column_Position ((Integer (C) - Visible_Length) / 2);
      Move_Cursor (Win, Row, Col);
      Add (Win, Text (Text'First .. Text'First + Visible_Length - 1));
   end Center_Text;

   -------------------------------------------------------------------------
   procedure Draw_Game (State : Game_State) is
      Win : constant Window := Standard_Window;
      L   : Line_Count;
      C   : Column_Count;

      --  Layout: 1 status row + Max_Rows map rows = Max_Rows + 1 total rows
      --          Max_Cols columns
      L_Off      : Line_Position;
      C_Off      : Column_Position;
      Screen_Row : Line_Position;
      Screen_Col : Column_Position;
      Status_Row : Line_Position;

   begin
      Get_Size (Win, L, C);

      --  Centre the field (map + 1 status line) vertically and horizontally.
      --  Total height needed = Max_Rows + 1; total width = Max_Cols.
      L_Off := Line_Position (Integer (L) - (Max_Rows + 1)) / 2;
      C_Off := Column_Position (Integer (C) - Max_Cols) / 2;
      if L_Off < 0 then L_Off := 0; end if;
      if C_Off < 0 then C_Off := 0; end if;

      Erase (Win);

      --  --- Draw map, clipped to the visible part of the terminal ---
      for R in 1 .. Max_Rows loop
         Screen_Row := L_Off + Line_Position (R - 1);
         exit when Screen_Row >= Line_Position (L);
         for Col in 1 .. Max_Cols loop
            Screen_Col := C_Off + Column_Position (Col - 1);
            exit when Screen_Col >= Column_Position (C)
              or else (Screen_Row = Line_Position (L) - 1
                       and then Screen_Col = Column_Position (C) - 1);
            Move_Cursor (Win, Screen_Row, Screen_Col);
            case State.Map (R, Col) is
               when Wall =>
                  Set_Character_Attributes (Win, Color => Color_Pair (1));
                  Add (Win, Settings.Char_Wall);

               when Block =>
                  Set_Character_Attributes (Win, Color => Color_Pair (2));
                  Add (Win, Settings.Char_Block);

               when Player =>
                  Set_Character_Attributes (Win, Color => Color_Pair (3));
                  Add (Win, Settings.Char_Player);

               when Vampire =>
                  if State.Is_Night then
                     Set_Character_Attributes (Win, Color => Color_Pair (7));
                  else
                     Set_Character_Attributes (Win, Color => Color_Pair (4));
                  end if;
                  Add (Win, Settings.Char_Vampire);

               when Space =>
                  Add (Win, ' ');
            end case;
         end loop;
      end loop;

      --  --- Death Animation Overlay ---
      if State.Player_Dead then
         Screen_Row := L_Off + Line_Position (State.Player_Row - 1);
         Screen_Col := C_Off + Column_Position (State.Player_Col - 1);
         if Screen_Row < Line_Position (L)
           and then Screen_Col < Column_Position (C)
           and then (Screen_Row < Line_Position (L) - 1
                     or else Screen_Col < Column_Position (C) - 1)
         then
            Move_Cursor (Win, Screen_Row, Screen_Col);
            if (State.Death_Timer mod 4) < 2 then
               Set_Character_Attributes
                 (Win,
                  Attr  => (Blink => True, others => False),
                  Color => Color_Pair (6));
               Add (Win, Settings.Char_Dead);
            else
               Set_Character_Attributes (Win, Color => Color_Pair (3));
               Add (Win, Settings.Char_Player);
            end if;
         end if;
      end if;

      --  --- Status bar (row directly below the map) ---
      Status_Row := L_Off + Line_Position (Max_Rows);
      if Status_Row < Line_Position (L)
        and then (Status_Row < Line_Position (L) - 1
                  or else Integer (C) > 1)
      then
         declare
            Bar        : constant String := Formatting.Status_Bar (State);
            Avail_Cols : constant Integer :=
              Integer'Max
                (0,
                 Integer (C) - Integer (C_Off)
                 - Boolean'Pos (Status_Row = Line_Position (L) - 1));
            Bar_Width  : constant Integer :=
              Integer'Min (Max_Cols, Avail_Cols);
            Bar_Len    : constant Integer :=
              Integer'Min (Bar'Length, Bar_Width);
            Pad_Len    : constant Integer := (Bar_Width - Bar_Len) / 2;
            S          : String (1 .. Bar_Width) := [others => ' '];
         begin
            if Bar_Len > 0 then
               S (Pad_Len + 1 .. Pad_Len + Bar_Len) :=
                 Bar (Bar'First .. Bar'First + Bar_Len - 1);
            end if;

            Move_Cursor (Win, Status_Row, C_Off);
            Set_Character_Attributes (Win, Color => Color_Pair (5));
            Add (Win, S);
         end;
      end if;

      Refresh (Win);
   end Draw_Game;

   -------------------------------------------------------------------------
   procedure Show_Splash is
      Win : constant Window := Standard_Window;
      Row : Line_Position;
   begin
      Prepare_Screen (Win, 8, Row);

      Set_Character_Attributes (Win, Color => Color_Pair (4));
      Center_Text (Win, Row + 0, " __   __ _    __  __ ____  ___ ___ ___ ");
      Center_Text (Win, Row + 1, " \ \ / // \  |  \/  |  _ \|_ _| _ \ __|");
      Center_Text (Win, Row + 2, "  \ V // _ \ | |\/| | |_) || ||   / _| ");
      Center_Text (Win, Row + 3, "   \_//_/ \_\|_|  |_|  __/|___|_|_\___|");
      Center_Text (Win, Row + 4, "               Vampyre |_|              ");

      Set_Character_Attributes (Win, Color => Color_Pair (5));
      Center_Text (Win, Row + 6, "A free implementation of the Agat-7 game Vampir (1987)");

      Set_Character_Attributes (Win, Color => Color_Pair (3));
      Center_Text (Win, Row + 8,  "CONTROLS:");
      Center_Text (Win, Row + 9,  "  Arrow keys  - move the hero (@)");
      Center_Text (Win, Row + 10, "  Push blocks (W) to trap vampires (V)");
      Center_Text (Win, Row + 11, "  Chains of blocks can be pushed at once");

      Set_Character_Attributes (Win, Color => Color_Pair (2));
      Center_Text (Win, Row + 13, "GOAL: surround every vampire with blocks!");

      Set_Character_Attributes (Win, Color => Color_Pair (5));
      Center_Text (Win, Row + 15, "R - restart level     Q - quit");

      Set_Character_Attributes (Win, Color => Color_Pair (1));
      Center_Text (Win, Row + 17, ">>>  Press any key to start  <<<");

      Refresh (Win);
   end Show_Splash;

   -------------------------------------------------------------------------
   procedure Show_Level_Complete (State : Game_State) is
      Win : constant Window := Standard_Window;
      Row : Line_Position;
   begin
      Prepare_Screen (Win, 3, Row);

      Set_Character_Attributes (Win, Color => Color_Pair (2));
      Center_Text (Win, Row, "  L E V E L   C L E A R E D  ");

      Set_Character_Attributes (Win, Color => Color_Pair (3));
      Center_Text (Win, Row + 2,
                   "Level: " & Integer'Image (State.Level) &
                   "     Steps taken: " & Integer'Image (State.Steps));

      Set_Character_Attributes (Win, Color => Color_Pair (5));
      Center_Text (Win, Row + 5, "R - next level     Q - quit");

      Refresh (Win);
   end Show_Level_Complete;

   -------------------------------------------------------------------------
   procedure Show_Game_Over (State : Game_State) is
      Win : constant Window := Standard_Window;
      Row : Line_Position;
   begin
      Prepare_Screen (Win, 3, Row);

      Set_Character_Attributes (Win, Color => Color_Pair (6));
      Center_Text (Win, Row, "  G A M E   O V E R  ");

      Set_Character_Attributes (Win, Color => Color_Pair (3));
      Center_Text (Win, Row + 2,
                   "Level reached: " & Integer'Image (State.Level) &
                   "     Steps: " & Integer'Image (State.Steps));

      Set_Character_Attributes (Win, Color => Color_Pair (5));
      Center_Text (Win, Row + 5, "R - new game     Q - quit");

      Refresh (Win);
   end Show_Game_Over;

   -------------------------------------------------------------------------
   procedure Show_Victory (State : Game_State) is
      Win : constant Window := Standard_Window;
      Row : Line_Position;
   begin
      Prepare_Screen (Win, 4, Row);

      Set_Character_Attributes (Win, Color => Color_Pair (4));
      Center_Text (Win, Row,     "  Y O U   W I N !  ");
      Center_Text (Win, Row + 1, "  All vampires have been destroyed!  ");

      Set_Character_Attributes (Win, Color => Color_Pair (2));
      Center_Text (Win, Row + 3, "All " & Integer'Image (Settings.Max_Levels) &
                                 " levels completed!");

      Set_Character_Attributes (Win, Color => Color_Pair (3));
      Center_Text (Win, Row + 5,
                   "Total steps: " & Integer'Image (State.Steps));

      Set_Character_Attributes (Win, Color => Color_Pair (5));
      Center_Text (Win, Row + 8, "R - play again     Q - quit");

      Refresh (Win);
   end Show_Victory;

   -------------------------------------------------------------------------
   procedure Show_Level_Selection (Selected_Level : out Integer) is
      Win : constant Window := Standard_Window;
      Row : Line_Position;
      Key : Key_Code;
      Current_Selection : Integer := 1;
   begin
      Prepare_Screen (Win, 4, Row);

      --  Main selection loop
      loop
         Erase (Win);

         Set_Character_Attributes (Win, Color => Color_Pair (4));
         Center_Text (Win, Row, "  S E L E C T   L E V E L  ");

         Set_Character_Attributes (Win, Color => Color_Pair (3));
         Center_Text (Win, Row + 2, "Choose a level from 1 to" &
                                    Integer'Image (Settings.Max_Levels));

         --  Display current selection with highlight
         Set_Character_Attributes (Win, Color => Color_Pair (8));  --  Highlighted
         Center_Text
           (Win, Row + 4,
            "> Level " & Formatting.Pad_Zero (Current_Selection, 2) & " <");

         Set_Character_Attributes (Win, Color => Color_Pair (5));
         Center_Text (Win, Row + 6, "UP/DOWN - select   ENTER/SPACE - confirm   Q - quit");

         Refresh (Win);

         --  Get user input
         Key := Get_Keystroke (Win);
         case Key is
            when Key_Cursor_Up =>
               if Current_Selection > 1 then
                  Current_Selection := Current_Selection - 1;
               end if;
            when Key_Cursor_Down =>
               if Current_Selection < Settings.Max_Levels then
                  Current_Selection := Current_Selection + 1;
               end if;
            when Character'Pos (' ') =>  --  Space to confirm
               Selected_Level := Current_Selection;
               exit;
            when Character'Pos (ASCII.LF) | Character'Pos (ASCII.CR) =>  --  Enter key
               Selected_Level := Current_Selection;
               exit;
            when Character'Pos ('q') | Character'Pos ('Q') =>
               Selected_Level := 0;  --  Signal to quit
               exit;
            when others =>
               null;
         end case;
      end loop;

      Erase (Win);
      Refresh (Win);
   end Show_Level_Selection;

end Renderer;
