(module
  (type (;0;) (func (param i32) (result i32)))
  (func (;0;) (type 0) (param i32) (result i32)
    local.get 0
    i32.const 23130
    i32.xor
    i32.const 1337
    i32.add
    i32.const 25321
    i32.eq)
  (export "verificar" (func 0)))
