// CPU Emulator test script for the K=32 rectangle program
// Student: Bhavishya Makhija | Roll Number: 2501010332
// Start row 32: SCREEN + (32*32) = 17408; final row base = 18016.
// K mod 4 = 0, therefore exactly one 16-bit word is written per row.

load Box.hack,
output-file BoxTest.out,
compare-to BoxTest.cmp,
output-list RAM[24576]%D2.5.2 RAM[17407]%D2.5.2 RAM[17408]%D2.5.2 RAM[17409]%D2.5.2 RAM[18015]%D2.5.2 RAM[18016]%D2.5.2 RAM[18017]%D2.5.2;

// No key: rectangle is erased.
set RAM[24576] 0;
repeat 800 {
  ticktock;
}
output;

// Key pressed: the first and last rectangle words are black.
set RAM[24576] 75;
repeat 800 {
  ticktock;
}
output;

// Key released: rectangle is erased.
set RAM[24576] 0;
repeat 800 {
  ticktock;
}
output;

// Another key: rectangle is drawn again.
set RAM[24576] 89;
repeat 800 {
  ticktock;
}
output;
