with Engine; use Engine;
with Settings;
with Test_Support;

procedure Test_Level_Init is

   function Count_Entity
     (State : Game_State; Kind : Entity_Type) return Integer
   is
      Count : Integer := 0;
   begin
      for R in 1 .. Max_Rows loop
         for C in 1 .. Max_Cols loop
            if State.Map (R, C) = Kind then
               Count := Count + 1;
            end if;
         end loop;
      end loop;
      return Count;
   end Count_Entity;

   function Only_Border_Walls (State : Game_State) return Boolean is
   begin
      for R in 1 .. Max_Rows loop
         if State.Map (R, 1) /= Wall
           or else State.Map (R, Max_Cols) /= Wall
         then
            return False;
         end if;
      end loop;
      for C in 1 .. Max_Cols loop
         if State.Map (1, C) /= Wall
           or else State.Map (Max_Rows, C) /= Wall
         then
            return False;
         end if;
      end loop;
      for R in 2 .. Max_Rows - 1 loop
         for C in 2 .. Max_Cols - 1 loop
            if State.Map (R, C) = Wall then
               return False;
            end if;
         end loop;
      end loop;
      return True;
   end Only_Border_Walls;

   function Vampires_Match_Map (State : Game_State) return Boolean is
      Seen : array (1 .. Max_Rows, 1 .. Max_Cols) of Boolean :=
        [others => [others => False]];
      VR, VC : Integer;
   begin
      for I in 1 .. State.Num_Vampires loop
         VR := State.Vampires (I).Row;
         VC := State.Vampires (I).Col;
         if VR not in 2 .. Max_Rows - 1
           or else VC not in 2 .. Max_Cols - 1
         then
            return False;
         end if;
         if Seen (VR, VC) then
            return False;
         end if;
         if State.Map (VR, VC) /= Vampire then
            return False;
         end if;
         Seen (VR, VC) := True;
      end loop;
      return True;
   end Vampires_Match_Map;

   function All_Vampires_Reachable (State : Game_State) return Boolean is
      type Cell is record
         Row, Col : Integer;
      end record;
      type Cell_Array is array (1 .. Max_Rows * Max_Cols) of Cell;
      Dirs : constant array (1 .. 4) of Cell :=
        [(-1, 0), (1, 0), (0, -1), (0, 1)];
      Stack   : Cell_Array;
      Visited : array (1 .. Max_Rows, 1 .. Max_Cols) of Boolean :=
        [others => [others => False]];
      SP      : Integer := 1;
      CR, CC  : Integer;
      NR, NC  : Integer;
   begin
      Stack (1) := (State.Player_Row, State.Player_Col);
      Visited (State.Player_Row, State.Player_Col) := True;

      while SP > 0 loop
         CR := Stack (SP).Row;
         CC := Stack (SP).Col;
         SP := SP - 1;

         for D of Dirs loop
            NR := CR + D.Row;
            NC := CC + D.Col;
            if NR in 1 .. Max_Rows
              and then NC in 1 .. Max_Cols
              and then not Visited (NR, NC)
              and then State.Map (NR, NC) /= Wall
              and then State.Map (NR, NC) /= Block
            then
               Visited (NR, NC) := True;
               SP := SP + 1;
               Stack (SP) := (NR, NC);
            end if;
         end loop;
      end loop;

      for I in 1 .. State.Num_Vampires loop
         if not Visited
           (State.Vampires (I).Row, State.Vampires (I).Col)
         then
            return False;
         end if;
      end loop;
      return True;
   end All_Vampires_Reachable;

   procedure Check_Level (Level, Seed : Integer) is
      State : Game_State;
      Prefix : constant String :=
        "level" & Integer'Image (Level)
        & " seed" & Integer'Image (Seed) & ": ";
      Expected_Vampires : constant Integer :=
        Settings.Vampires_Start + Level - 1;
      Expected_Blocks : constant Integer :=
        Settings.Blocks_Start - (Level - 1) * Settings.Blocks_Step;
      Expected_Border_Walls : constant Integer :=
        2 * Max_Cols + 2 * (Max_Rows - 2);
      Expected_Player_Row : constant Integer := (Max_Rows + 1) / 2;
      Expected_Player_Col : constant Integer := (Max_Cols + 1) / 2;
   begin
      Init_Level (State, Level, Seed);

      Test_Support.Assert_Equal
        (State.Level, Level, Prefix & "level number is stored");
      Test_Support.Assert_Equal
        (State.Num_Vampires, Expected_Vampires,
         Prefix & "vampire count follows settings formula");
      Test_Support.Assert_Equal
        (State.Alive_Vampires, Expected_Vampires,
         Prefix & "all initial vampires are alive");
      Test_Support.Assert_Equal
        (State.Lives, Settings.Start_Lives,
         Prefix & "starting lives are initialised");
      Test_Support.Assert
        (State.Steps = 0
         and then State.Vampire_Ticker = 0
         and then not State.Is_Night
         and then not State.Player_Dead
         and then not State.Game_Over
         and then not State.Level_Complete,
         Prefix & "initial flags and counters are reset");

      Test_Support.Assert
        (Only_Border_Walls (State),
         Prefix & "map border is walls and interior has none");
      Test_Support.Assert_Equal
        (Count_Entity (State, Wall), Expected_Border_Walls,
         Prefix & "exact perimeter wall count");

      Test_Support.Assert
        (State.Player_Row = Expected_Player_Row
         and then State.Player_Col = Expected_Player_Col
         and then State.Map (State.Player_Row, State.Player_Col) = Player,
         Prefix & "player starts at the map centre");
      Test_Support.Assert_Equal
        (Count_Entity (State, Player), 1,
         Prefix & "exactly one player cell exists");

      Test_Support.Assert_Equal
        (Count_Entity (State, Vampire), Expected_Vampires,
         Prefix & "map contains exact vampire count");
      Test_Support.Assert
        (Vampires_Match_Map (State),
         Prefix & "vampire records match unique map cells");

      Test_Support.Assert_Equal
        (Count_Entity (State, Block), Expected_Blocks,
         Prefix & "block count follows settings formula");
      Test_Support.Assert
        (All_Vampires_Reachable (State),
         Prefix & "all vampires are reachable from the player");
   end Check_Level;

   procedure Test_All_Levels is
      Seeds : constant array (1 .. 2) of Integer := [1, 12345];
   begin
      for Level in 1 .. Settings.Max_Levels loop
         for Seed of Seeds loop
            Check_Level (Level, Seed);
         end loop;
      end loop;
   end Test_All_Levels;

   procedure Test_Deterministic_Levels is
      First, Second : Game_State;
   begin
      for Level in 1 .. Settings.Max_Levels loop
         Init_Level (First, Level, 2024 + Level);
         Init_Level (Second, Level, 2024 + Level);
         Test_Support.Assert
           (First = Second,
            "level" & Integer'Image (Level)
            & " determinism: same seed produces identical state");
      end loop;
   end Test_Deterministic_Levels;

begin
   Test_Support.Start;

   Test_All_Levels;
   Test_Deterministic_Levels;

   Test_Support.Finish ("level initialization");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Level_Init;
