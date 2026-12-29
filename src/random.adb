package body Random is

   procedure Reset (Seed : Integer := 0) is
   begin
      if Seed = 0 then
         Raw_Random.Reset (Generator);
      else
         Raw_Random.Reset (Generator, Seed);
      end if;
   end Reset;

   function Random_Int (Low, High : Integer) return Integer is
      Width        : constant Long_Long_Integer :=
        Long_Long_Integer (High) - Long_Long_Integer (Low) + 1;
      Limit        : Integer;
      Accept_Count : Integer;
      Val          : Value_Range;
   begin
      if Width <= 0 then
         raise Constraint_Error with "random range has low greater than high";
      elsif Width > Long_Long_Integer (Pool_Size) then
         raise Constraint_Error with "random range exceeds generator pool";
      end if;

      Limit := Integer (Width);
      Accept_Count := (Pool_Size / Limit) * Limit;
      loop
         Val := Raw_Random.Random (Generator);
         exit when Integer (Val) < Accept_Count;
      end loop;
      return Low + (Integer (Val) mod Limit);
   end Random_Int;

end Random;
