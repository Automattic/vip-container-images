;; Regenerate with: wat2wasm tests/header.wat -o tests/1/header.wasm
(module
  (import "header" "set" (func $set_header (param i32 i32 i32 i32) (result i32)))
  ;; Room for the 2 MiB response body plus metadata and the result descriptor.
  (memory (export "memory") 33)
  (data (i32.const 32) "x-smoke-worker")
  (data (i32.const 48) "ran")
  (global $next (mut i32) (i32.const 128))
  (func (export "alloc") (param $size i32) (result i32)
    (global.get $next)
    (global.set $next (i32.add (global.get $next) (local.get $size))))

  (func (export "needs_client_response_body") (export "needs_origin_response_body"))
  (func (export "on_client_response") (export "on_origin_response")
    (param $meta i32) (param $meta_len i32) (param $body i32) (param $body_len i32) (result i64)
    (if (i32.eq (local.get $body_len) (i32.const 2097152))
      (then (drop (call $set_header (i32.const 32) (i32.const 14) (i32.const 48) (i32.const 3)))))
    ;; Return the original metadata and body in the five-word result descriptor at 0.
    (i32.store (i32.const 4) (local.get $meta))
    (i32.store (i32.const 8) (local.get $meta_len))
    (i32.store (i32.const 12) (local.get $body))
    (i32.store (i32.const 16) (local.get $body_len))
    (i64.const 0)))
