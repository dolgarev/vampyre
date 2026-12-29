with Settings;

package body Test_Helpers is

   function Empty_State
     (Player_Row, Player_Col : Integer) return Game_State
   is
      State : Game_State;
   begin
      State :=
        (Map             => [others => [others => Space]],
         Player_Row      => Player_Row,
         Player_Col      => Player_Col,
         Vampires        => [others => (Row => 0, Col => 0, Trapped => False)],
         Num_Vampires    => 0,
         Alive_Vampires  => 0,
         Steps           => 0,
         Vampire_Ticker  => 0,
         Lives           => Settings.Start_Lives,
         Level           => 1,
         Ticks_Remaining => 0,
         Player_Dead     => False,
         Death_Timer     => 0,
         Game_Over       => False,
         Level_Complete  => False,
         Is_Night        => False);

      for R in 1 .. Max_Rows loop
         State.Map (R, 1)        := Wall;
         State.Map (R, Max_Cols) := Wall;
      end loop;
      for C in 1 .. Max_Cols loop
         State.Map (1, C)        := Wall;
         State.Map (Max_Rows, C) := Wall;
      end loop;

      State.Map (Player_Row, Player_Col) := Player;
      return State;
   end Empty_State;

   procedure Add_Vampire
     (State : in out Game_State; Row, Col : Integer)
   is
      Idx : constant Integer := State.Num_Vampires + 1;
   begin
      State.Num_Vampires   := Idx;
      State.Alive_Vampires := State.Alive_Vampires + 1;
      State.Vampires (Idx) :=
        (Row => Row, Col => Col, Trapped => False);
      State.Map (Row, Col) := Vampire;
   end Add_Vampire;

   procedure Set_Block (State : in out Game_State; Row, Col : Integer) is
   begin
      State.Map (Row, Col) := Block;
   end Set_Block;

   procedure Clear_Cell (State : in out Game_State; Row, Col : Integer) is
   begin
      State.Map (Row, Col) := Space;
   end Clear_Cell;

end Test_Helpers;
