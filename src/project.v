/*
 * Copyright (c) 2024 Jimena Rivera
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_JimeRivera_tt_um_mi_proyecto(
  input  wire [7:0] ui_in,    // IN0..IN7
  output wire [7:0] uo_out,   // OUT0..OUT7
  input  wire [7:0] uio_in,   // D0..D7 como entrada
  output wire [7:0] uio_out,  // D0..D7 como salida
  output wire [7:0] uio_oe,   // 1 = salida, 0 = entrada
  input  wire       ena,      // always 1 when the design is powered, so you can ignore it
  input  wire       clk,      // clock
  input  wire       rst_n     // reset_n - low to reset
);

  // Memoria: estado y avance de la clave
  reg q1, q0, k;

  // Disparadores (D0..D3 son sensores de entrada)
  wire h   = ui_in[0] | uio_in[0] | uio_in[1];             // pide AYUDA
  wire e   = ui_in[1] | ui_in[6] | uio_in[2] | uio_in[3];  // pide EMERGENCIA

  // Clave A (IN4) y luego B (IN5)
  wire nu  = ~(ui_in[5] & k);                // 0 = clave correcta
  wire dk  = ~ui_in[5] & (ui_in[4] | k);

  // Siguiente estado
  wire d1  = nu & (q1 | e);
  wire d0  = nu & ~q1 & ~e & (h | q0);

  wire act = q1 | q0;

  always @(posedge clk) begin
    if (!rst_n) begin
      q1 <= 1'b0;
      q0 <= 1'b0;
      k  <= 1'b0;
    end else begin
      q1 <= d1;
      q0 <= d0;
      k  <= dk;
    end
  end

  // Salidas
  assign uo_out[0] = ~act;                 // listo (reposo)
  assign uo_out[1] = act & ~ui_in[7];      // sirena (bloqueada en modo prueba)
  assign uo_out[2] = q1;                   // luz estroboscópica
  assign uo_out[3] = q1;                   // transmisión radio
  assign uo_out[4] = act & ui_in[2];       // alerta médica
  assign uo_out[5] = act & ~ui_in[3];      // esperando respuesta
  assign uo_out[6] = act & ui_in[3];       // ayuda en camino (ACK)
  assign uo_out[7] = k;                    // clave en curso

  // Bidireccionales: D0..D3 entradas, D4..D7 salidas hacia el radio
  assign uio_out = {act, ui_in[2], q1, q0, 4'b0000};  // D7=ACT, D6=IN2, D5=Q1, D4=Q0
  assign uio_oe  = 8'b1111_0000;

  // Suppress unused signals warning
  wire _unused = &{ena, uio_in[7:4], 1'b0};

endmodule
