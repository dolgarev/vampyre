with Engine; use Engine;
with Random;
with Settings;
with Test_Support;

procedure Test_Random is

   function Count_Blocks (State : Game_State) return Integer is
      Count : Integer := 0;
   begin
      for R in 1 .. Max_Rows loop
         for C in 1 .. Max_Cols loop
            if State.Map (R, C) = Block then
               Count := Count + 1;
            end if;
         end loop;
      end loop;
      return Count;
   end Count_Blocks;

   procedure Assert_Constraint_Error
     (Low, High : Integer; Message : String)
   is
      Raised : Boolean := False;

      function Call_Valid return Boolean is
      begin
         return Random.Random_Int (Low, High) in Low .. High;
      end Call_Valid;
   begin
      begin
         if Call_Valid then
            null;
         end if;
      exception
         when Constraint_Error =>
            Raised := True;
      end;
      Test_Support.Assert (Raised, Message);
   end Assert_Constraint_Error;

   procedure Test_Range_Bounds is
   begin
      Random.Reset (12345);

      for I in 1 .. 1000 loop
         declare
            Value : constant Integer := Random.Random_Int (3, 20);
         begin
            Test_Support.Assert
              (Value in 3 .. 20,
               "random range: value stays within low .. high");
         end;
      end loop;

      Test_Support.Assert_Equal
        (Random.Random_Int (7, 7), 7,
         "random range: single-value range returns that value");

      declare
         Value : constant Integer := Random.Random_Int (-5, 5);
      begin
         Test_Support.Assert
           (Value in -5 .. 5,
            "random range: negative bounds are supported");
      end;

      declare
         Value : constant Integer :=
           Random.Random_Int (0, Random.Pool_Size - 1);
      begin
         Test_Support.Assert
           (Value in 0 .. Random.Pool_Size - 1,
            "random range: full generator pool is accepted");
      end;

      Assert_Constraint_Error
        (5, 4, "random range: low greater than high raises");
      Assert_Constraint_Error
        (0, Random.Pool_Size,
         "random range: width larger than pool raises");
   end Test_Range_Bounds;

   procedure Test_Reproducible_Sequence is
      type Sample_Array is array (1 .. 8) of Integer;
      First, Second : Sample_Array;
   begin
      Random.Reset (42);
      for I in First'Range loop
         First (I) := Random.Random_Int (1, 1000);
      end loop;

      Random.Reset (42);
      for I in Second'Range loop
         Second (I) := Random.Random_Int (1, 1000);
      end loop;

      for I in First'Range loop
         Test_Support.Assert_Equal
           (First (I), Second (I),
            "random sequence: same seed reproduces each draw");
      end loop;
   end Test_Reproducible_Sequence;

   procedure Test_Time_Based_Reset is
   begin
      Random.Reset;
      for I in 1 .. 100 loop
         declare
            Value : constant Integer := Random.Random_Int (1, 6);
         begin
            Test_Support.Assert
              (Value in 1 .. 6,
               "random default reset: time-seeded draws stay in range");
         end;
      end loop;

      Random.Reset (0);
      Test_Support.Assert
        (Random.Random_Int (1, 6) in 1 .. 6,
         "random zero seed: explicit time-based reset works");
   end Test_Time_Based_Reset;

   procedure Test_Init_Level_Reproducible is
      State_A, State_B : Game_State;
      State_C          : Game_State;
      Later_A, Later_B : Game_State;
   begin
      Init_Level (State_A, 1, 12345);
      Init_Level (State_B, 1, 12345);
      Test_Support.Assert
        (State_A = State_B,
         "level seed: same seed and level produce identical state");

      Init_Level (State_C, 1, 54321);
      Test_Support.Assert
        (State_A /= State_C,
         "level seed: different seeds produce different layouts");

      Init_Level (Later_A, 5, 777);
      Init_Level (Later_B, 5, 777);
      Test_Support.Assert
        (Later_A = Later_B,
         "level seed: determinism holds for later levels");
   end Test_Init_Level_Reproducible;

   procedure Test_Default_Init_Level is
      State : Game_State;
   begin
      Init_Level (State, 2);

      Test_Support.Assert_Equal
        (State.Level, 2, "default init: requested level is stored");
      Test_Support.Assert_Equal
        (State.Lives, Settings.Start_Lives,
         "default init: starting lives are preserved");
      Test_Support.Assert_Equal
        (State.Num_Vampires, Settings.Vampires_Start + 1,
         "default init: level vampire count is preserved");
      Test_Support.Assert_Equal
        (State.Alive_Vampires, State.Num_Vampires,
         "default init: all vampires start alive");
      Test_Support.Assert_Equal
        (Count_Blocks (State),
         Settings.Blocks_Start - Settings.Blocks_Step,
         "default init: level block count is preserved");
      Test_Support.Assert
        (State.Map (State.Player_Row, State.Player_Col) = Player,
         "default init: player is placed on the map");

      Init_Level (State, 1, 0);
      Test_Support.Assert_Equal
        (State.Level, 1,
         "default init: zero seed still initialises the level");
   end Test_Default_Init_Level;

begin
   Test_Support.Start;

   Test_Range_Bounds;
   Test_Reproducible_Sequence;
   Test_Time_Based_Reset;
   Test_Init_Level_Reproducible;
   Test_Default_Init_Level;

   Test_Support.Finish ("random");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Random;
