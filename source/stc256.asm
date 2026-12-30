; 256 STC TEST
    device zxspectrum128
; BaseConf, classic player 8. #4115 reloads DE with the file size and
; #411a..#411f verify the actual read. DE survives the two dispatchers
; at #677b and #7e01. Only STC (#00) needs this position list check.
; #41c4 is after CP 3. ASC still falls through, STP and SQT branch earlier.
    org #65eb
stc256:
    or a
    jr nz,.ok
    ld hl,(#8001)
    ld a,h
    or l
    jp z,#4218          ; old nonzero return to #4122 -> #414a
    sbc hl,de           ; OR cleared carry. Accept offset < bytes read.
    jp nc,#4218
.ok:
    xor a
    ret
stcEnd256:
    assert $ <= #65fe   ; channel mapping variables #65fe, #65ff
    savebin "stc256.bin",stc256,$-stc256
