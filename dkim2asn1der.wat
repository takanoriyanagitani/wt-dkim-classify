(module

  (memory (export "memory") 1)

  (func $dkim2class (export "dkim2class") (param $val4bytes i32) (result i32)
    ;; $val4bytes: the value part of the dkim (1st 4bytes), little endian
    ;; Maps the input string representation to the DKIM class value.
    ;; Classes: 0=neutral, 1=pass, 2=fail

    local.get $val4bytes
    i32.const 0x73736170  ;; "pass"
    i32.eq
    if
      i32.const 1
      return
    end

    local.get $val4bytes
    i32.const 0x6c696166  ;; "fail"
    i32.eq
    if
      i32.const 2
      return
    end

    ;; If not recognized, default to 0 (neutral)
    i32.const 0
  )

  (func $dkim2asn1der (export "dkim2asn1der") (param $val4bytes i32) (result i32)
    ;; This function converts the DKIM class value (0, 1, or 2) into
    ;; the ASN.1 DER encoded integer format.
    ;; Logic: (class_value << 8) | 0x8000

    local.get $val4bytes
    call $dkim2class
    
    ;; Calculate (class_value * 2^8)
    i32.const 8
    i32.shl

    ;; Add the base offset 0x8000
    i32.const 0x0000_8000
    i32.or
  )

  (func $dkimptr2class (export "dkimptr2class")
    (param $ptr2dkimval i32)
    (result i32)
    local.get $ptr2dkimval
    i32.load
    call $dkim2class
  )

  (func $dkimptrs2classes (export "dkimptrs2classes")
    (param $offsets4x16bits i64)
    (result i32)
    ;; input: 4x 16-bit offsets to the dkim result values
    ;; output: 4x 8-bit enum values

    ;; process the 1st dkim value
    ;; load the value
    local.get $offsets4x16bits
    i64.const 0x0000_0000_0000_ffff
    i64.and
    i32.wrap_i64
    i32.load
    ;; compute the enum
    call $dkim2class

    ;; process the 2nd dkim value
    ;; load the value
    local.get $offsets4x16bits
    ;;i64.const 0x0000_0000_ffff_0000 ;; no need to mask(shift&cast enough)
    ;;i64.and
    i32.wrap_i64
    i32.const 16
    i32.shr_u
    i32.load
    ;; compute the enum
    call $dkim2class
    ;; pack
    i32.const 8
    i32.shl
    i32.or

    ;; process the 3rd dkim value
    ;; load the value
    local.get $offsets4x16bits
    i64.const 0x0000_ffff_0000_0000
    i64.and
    i64.const 32
    i64.shr_u
    i32.wrap_i64
    i32.load
    ;; compute the enum
    call $dkim2class
    ;; pack
    i32.const 16
    i32.shl
    i32.or

    ;; process the 4th dkim value
    ;; load the value
    local.get $offsets4x16bits
    i64.const 48
    i64.shr_u
    i32.wrap_i64
    i32.load
    ;; compute the enum
    call $dkim2class
    ;; pack
    i32.const 24
    i32.shl
    i32.or
  )

)
