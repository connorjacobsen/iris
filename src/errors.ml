(* The MIT License (MIT)
 *
 * Copyright (c) 2015 Connor Jacobsen
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies of substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 *)

(*
 * Errors
 *
 * Central reporting of compiler errors with the location (file, line,
 * and column) at which the error occurred. Parse errors previously
 * always reported line 1, col 1; the positions reported here are taken
 * from the lexer at the point of failure, so errors point at the
 * actual location in the source file.
 *)

(* A source position. Mirrors [Lexing.position] so that the lexer's
 * current position can be reported directly. *)
type position = {
  pos_filename : string;
  pos_lnum : int;
  pos_bol : int;
  pos_cnum : int;
  pos_cstart : int;
  pos_cstop : int;
}

let of_lexing_position (p : Lexing.position) : position =
  { pos_filename = p.Lexing.pos_filename;
    pos_lnum = p.Lexing.pos_lnum;
    pos_bol = p.Lexing.pos_bol;
    pos_cnum = p.Lexing.pos_cnum;
    pos_cstart = p.Lexing.pos_cstart;
    pos_cstop = p.Lexing.pos_cstop }

(* The position to report when no position is available. *)
let unknown : position =
  { pos_filename = "";
    pos_lnum = 1;
    pos_bol = 0;
    pos_cnum = 0;
    pos_cstart = 0;
    pos_cstop = 0 }

(* A human-readable rendering of a position, including the filename. *)
let string_of_position (p : position) : string =
  let filename =
    if String.length p.pos_filename = 0
    then "<unknown>"
    else p.pos_filename
  in
  Printf.sprintf "%s (line %d, col %d)" filename p.pos_lnum p.pos_cnum

(* Raised when the parser fails; carries the position at which the
 * error was detected. *)
exception Parse_error of position * string

(* Raise a parse error at [pos] with message [msg]. *)
let parse_error (pos : position) (msg : string) : 'a =
  raise (Parse_error (pos, msg))

(* Print a parse error at [pos] to stderr. *)
let report_parse_error (pos : position) (msg : string) : unit =
  Printf.eprintf "Syntax error at %s: %s\n" (string_of_position pos) msg
