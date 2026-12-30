 DEVICE ZXSPECTRUM128
 ; Only the accepted [ / ] path at 7065 enters here. Keyboard handler
 ; 702B has saved BC/DE/HL/IX/IY. 4232 preserves the file handle in HL
 ; and uses the existing board-aware stop routine, including the PSG count.
 ; Silence the outgoing part BEFORE 700C starts any loader/VM work.
 ; Keep the ordinary reset in INIT and the error path. This fits exactly
 ; between the three saved pause volumes and the byte used by the VM.
 ORG #54f9
switch250:
 call #4232
 jp #700c
 ASSERT $==#54ff
 SAVEBIN "switch250.bin",switch250,$-switch250
