format ELF64

extrn InitWindow
extrn CloseWindow
extrn WindowShouldClose
extrn BeginDrawing
extrn EndDrawing
extrn ClearBackground
extrn DrawRectangleV
extrn GetFrameTime
extrn GetScreenWidth
extrn GetScreenHeight
extrn _exit

section '.text' executable
public _start
_start:
  mov rdi, WINDOW_WIDTH
  mov rsi, WINDOW_HEIGHT
  mov rdx, title
  call InitWindow

.loop:
  call WindowShouldClose
  test rax, rax
  jnz .end

  call BeginDrawing

  mov rdi, COLOR_BASE
  call ClearBackground

  call GetScreenWidth
  mov [window_size.x], eax
  call GetScreenHeight
  mov [window_size.y], eax
  cvtdq2ps xmm0, [window_size]
  movaps [window_size], xmm0


  call GetFrameTime
  shufps xmm0, xmm0, 0
  mulps xmm0, [velocity]
  addps xmm0, [position] ; p' = p + v * dt

  pxor xmm1, xmm1
  cmpnleps xmm1, xmm0 ; p' < 0
  movaps xmm2, [window_size]
  movaps xmm3, xmm0
  addps xmm3, [size]
  cmpltps xmm2, xmm3 ; p' + s > w
  orps xmm1, xmm2 ; cond = p' < 0 || p' + s > w
  pxor xmm2, xmm2
  cmpeqps xmm2, xmm1 ; !cond

  movaps xmm3, [position]
  andps xmm3, xmm1
  andps xmm0, xmm2
  orps xmm0, xmm3 ; p' = (cond & p) | (!cond & p')

  movaps xmm3, [velocity]
  cmpeqps xmm4, xmm4
  cvtdq2ps xmm4, xmm4
  mulps xmm4, xmm3
  andps xmm4, xmm1
  andps xmm3, xmm2
  orps xmm3, xmm4 ; v  = (cond & (-v)) | (!cond & v)

  movaps [position], xmm0
  movaps [velocity], xmm3

  movq xmm0, [position]
  movq xmm1, [size]
  mov rdi, COLOR_RED
  call DrawRectangleV

  call EndDrawing

  jmp .loop
.end:
  call CloseWindow

  xor rdi, rdi
  call _exit

section '.data' writeable
WINDOW_WIDTH  = 800
WINDOW_HEIGHT = 600
COLOR_BASE    = 0xFF2E1E1E
COLOR_RED     = 0xFFA88BF3
struc vec2 x,y {
  .x dd x
  .y dd y
  dd 0, 0 ; padding
}
position    vec2 100.0, 100.0
velocity    vec2 150.0, 150.0
size        vec2 200.0, 200.0
window_size vec2 0.0, 0.0
title       db "My first program", 0
