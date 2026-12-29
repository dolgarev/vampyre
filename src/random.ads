with Ada.Numerics.Discrete_Random;

package Random is

   --  Raw generator values span 0 .. Pool_Size - 1.
   Pool_Size : constant Integer := 2**30;

   --  Seed = 0 selects time-based seeding; other seeds are reproducible.
   procedure Reset (Seed : Integer := 0);

   --  Return a uniformly distributed value in Low .. High.
   function Random_Int (Low, High : Integer) return Integer;

private

   subtype Value_Range is Integer range 0 .. Pool_Size - 1;
   package Raw_Random is new Ada.Numerics.Discrete_Random (Value_Range);
   Generator : Raw_Random.Generator;

end Random;
